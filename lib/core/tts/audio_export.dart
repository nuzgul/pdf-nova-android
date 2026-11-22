import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:glint_audio_pure/glint_audio_pure.dart';
import 'package:path/path.dart' as p;

import 'sentences.dart';

/// Turns text into speech audio files. The app uses the phone's own text-to-speech engine; another engine
/// (e.g. a cloud voice) can implement the same interface.
abstract class AudioReaderProvider {
  /// Speaks [text] into a WAV file at [wavPath].
  Future<void> synthesizeToWav(String text, String wavPath, {required String language, Map<String, String>? voice, double rate = 1, double pitch = 1});
}

/// Android TextToSpeech.synthesizeToFile through flutter_tts (PCM WAV, the engine's sample rate). On the phone.
class DeviceTtsAudioProvider implements AudioReaderProvider {
  /// [tts]: the caller's own engine when it has one. flutter_tts routes every callback to the instance created last,
  /// so a second one silenced the reader's word highlighting for the rest of the session (audit 2026-11-21).
  DeviceTtsAudioProvider([FlutterTts? tts]) : _tts = tts ?? FlutterTts();
  final FlutterTts _tts;
  String? _lang;

  @override
  Future<void> synthesizeToWav(String text, String wavPath, {required String language, Map<String, String>? voice, double rate = 1, double pitch = 1}) async {
    await _tts.awaitSynthCompletion(true);
    if (language != _lang) {
      await _tts.setLanguage(language);
      _lang = language;
    }
    if (voice != null && (voice['locale'] ?? '').toLowerCase().startsWith(language.split('-').first.toLowerCase())) await _tts.setVoice(voice);
    await _tts.setSpeechRate(rate / 2); // the plugin doubles it on Android: 0.5 == normal
    await _tts.setPitch(pitch);
    final r = await _tts.synthesizeToFile(text, wavPath, true);
    if (r != 1 || !await File(wavPath).exists() || await File(wavPath).length() <= 44) {
      throw PlatformException(code: 'tts', message: 'speech synthesis produced no audio');
    }
  }
}

/// A voice's gender, only when the engine states it (iOS `gender`, or an engine feature such as `gender=female`);
/// null otherwise — names are never guessed from.
String? voiceGender(Map<dynamic, dynamic> voice) {
  for (final v in ['${voice['gender'] ?? ''}', ...'${voice['features'] ?? ''}'.split(RegExp(r'[\t,;]'))]) {
    final f = v.toLowerCase();
    if (f.contains('female')) return 'female';
    if (RegExp(r'(^|[^a-z])male').hasMatch(f)) return 'male';
  }
  return null;
}

/// Text cut into pieces the TTS engine accepts (Android: at most ~4000 characters), at sentence ends.
List<String> ttsChunks(String text, {int max = 3500}) {
  final out = <String>[];
  var buf = StringBuffer();
  for (final (s, e) in splitSentences(text)) {
    final sentence = text.substring(s, e);
    if (buf.length + sentence.length + 1 > max && buf.isNotEmpty) {
      out.add(buf.toString().trim());
      buf = StringBuffer();
    }
    if (sentence.length > max) {
      for (var i = 0; i < sentence.length; i += max) {
        out.add(sentence.substring(i, (i + max).clamp(0, sentence.length)));
      }
      continue;
    }
    buf
      ..write(sentence)
      ..write(' ');
  }
  if (buf.toString().trim().isNotEmpty) out.add(buf.toString().trim());
  return out;
}

/// The MPEG-1 sample rate the speech is encoded at. Speech engines give 16–24 kHz: 32 kHz keeps all of it
/// (voices carry nothing above ~11 kHz) with a third fewer frames to encode than 48 kHz. Higher rates keep an exact
/// multiple when there is one.
int mp3RateFor(int rate) => rate <= 32000 ? 32000 : (44100 % rate == 0 || rate <= 44100 ? 44100 : 48000);

/// Linear-interpolation resampling (speech: fine at these ratios).
Float64List resample(Float64List x, int from, int to) {
  if (from == to || x.isEmpty) return x;
  final n = (x.length * to / from).floor();
  final out = Float64List(n);
  final step = from / to;
  for (var i = 0; i < n; i++) {
    final pos = i * step;
    final j = pos.floor();
    final f = pos - j;
    final a = x[j.clamp(0, x.length - 1)], b = x[(j + 1).clamp(0, x.length - 1)];
    out[i] = a + (b - a) * f;
  }
  return out;
}

/// One WAV file → MP3 frames (mono, CBR 64 kbps). CBR frames have no header of their own, so the parts of a long
/// reading can simply follow each other in one .mp3 file. Runs in a background isolate.
Future<Uint8List> wavToMp3(Uint8List wav, {int bitrate = 64}) => Isolate.run(() {
  final data = readWavPcm16(wav);
  final mono = wavToMonoFloat(data);
  final rate = mp3RateFor(data.sampleRate);
  return mp3EncodeMono(resample(mono, data.sampleRate, rate), sampleRate: rate, bitrate: bitrate);
});

/// How many pieces may be encoding (background isolates, one per spare core) while the voice engine speaks the
/// next one. Encoding is the slow part (pure Dart), so it gets the cores; the bound keeps memory small.
final _encodeAhead = (Platform.numberOfProcessors - 1).clamp(2, 6);

/// Reads [parts] (page texts, in order) into one MP3 at [out]. Pipelined: while the voice engine (one at a time)
/// speaks piece n+1, the pieces before it are encoded to MP3 in background isolates, and finished pieces are
/// appended in order, so long documents never sit in memory at once. [onProgress] gets (done, total) pieces as
/// they are written (spoken and encoded: its pace is the real one); [cancelled] stops between pieces (the
/// partial file is removed).
Future<File> exportSpeechMp3({
  required List<String> parts,
  required File out,
  required AudioReaderProvider provider,
  required String Function(String text) languageFor,
  Map<String, String>? voice,
  double rate = 1,
  double pitch = 1,
  void Function(int done, int total)? onProgress,
  bool Function()? cancelled,
  int pieceChars = 900, // about a minute of speech: steady progress, and enough pieces to keep every core encoding
}) async {
  final pieces = [for (final t in parts) ...ttsChunks(t, max: pieceChars)];
  if (pieces.isEmpty) throw const FormatException('no text to read');
  final work = await Directory(p.join(out.parent.path, 'tts_${DateTime.now().microsecondsSinceEpoch}')).create(recursive: true);
  final sink = out.openWrite();
  final encoding = <Future<Uint8List>>[];
  var ok = false, written = 0;
  Future<void> flush(int keep) async {
    while (encoding.length > keep) {
      sink.add(await encoding.removeAt(0));
      onProgress?.call(++written, pieces.length);
    }
  }

  try {
    onProgress?.call(0, pieces.length);
    for (var i = 0; i < pieces.length; i++) {
      if (cancelled?.call() ?? false) throw const _Cancelled();
      final wav = p.join(work.path, '$i.wav');
      await provider.synthesizeToWav(pieces[i], wav, language: languageFor(pieces[i]), voice: voice, rate: rate, pitch: pitch);
      final bytes = await File(wav).readAsBytes();
      await File(wav).delete();
      encoding.add(wavToMp3(bytes));
      await flush(_encodeAhead);
    }
    await flush(0);
    ok = true;
  } finally {
    for (final e in encoding) {
      e.ignore(); // stopped early: encodes still running are dropped
    }
    await sink.close();
    await work.delete(recursive: true).catchError((_) => work);
    if (!ok && await out.exists()) await out.delete();
  }
  return out;
}

class _Cancelled implements Exception {
  const _Cancelled();
}

/// Plays an audio file with the platform player (preview of an exported MP3).
class AudioPreview {
  static const _ch = MethodChannel('pdfnova/audio');
  static Future<Map<String, Object?>> play(String path) async => ((await _ch.invokeMethod<Map>('play', {'path': path})) ?? const {}).cast<String, Object?>();
  static Future<Map<String, Object?>> pause() async => ((await _ch.invokeMethod<Map>('pause')) ?? const {}).cast<String, Object?>();
  static Future<Map<String, Object?>> resume() async => ((await _ch.invokeMethod<Map>('resume')) ?? const {}).cast<String, Object?>();
  static Future<Map<String, Object?>> seek(int ms) async => ((await _ch.invokeMethod<Map>('seek', {'ms': ms})) ?? const {}).cast<String, Object?>();
  static Future<Map<String, Object?>> state() async => ((await _ch.invokeMethod<Map>('state')) ?? const {}).cast<String, Object?>();
  static Future<void> stop() => _ch.invokeMethod<void>('stop');
}
