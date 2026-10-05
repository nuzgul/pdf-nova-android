import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glint_audio_pure/glint_audio_pure.dart';
import 'package:pdf_nova/core/tts/audio_export.dart';

/// A stand-in for the phone's TTS engine: writes a 24 kHz PCM16 WAV (a tone, 30 ms per character).
class _ToneTts implements AudioReaderProvider {
  final calls = <(String, String)>[];
  @override
  Future<void> synthesizeToWav(String text, String wavPath, {required String language, Map<String, String>? voice, double rate = 1, double pitch = 1}) async {
    calls.add((text, language));
    const rate24 = 24000;
    final n = rate24 * text.length * 30 ~/ 1000;
    final pcm = ByteData(n * 2);
    for (var i = 0; i < n; i++) {
      pcm.setInt16(i * 2, (8000 * sin(2 * pi * 220 * i / rate24)).round(), Endian.little);
    }
    final h = ByteData(44);
    void str(int o, String s) {
      for (final (i, c) in s.codeUnits.indexed) {
        h.setUint8(o + i, c);
      }
    }

    str(0, 'RIFF');
    h.setUint32(4, 36 + n * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    h.setUint32(16, 16, Endian.little);
    h.setUint16(20, 1, Endian.little);
    h.setUint16(22, 1, Endian.little);
    h.setUint32(24, rate24, Endian.little);
    h.setUint32(28, rate24 * 2, Endian.little);
    h.setUint16(32, 2, Endian.little);
    h.setUint16(34, 16, Endian.little);
    str(36, 'data');
    h.setUint32(40, n * 2, Endian.little);
    await File(wavPath).writeAsBytes([...h.buffer.asUint8List(), ...pcm.buffer.asUint8List()]);
  }
}

void main() {
  test('text is cut at sentence ends into pieces the TTS engine accepts', () {
    final text = List.generate(300, (i) => 'Sentence number $i is here.').join(' ');
    final chunks = ttsChunks(text, max: 1000);
    expect(chunks.length, greaterThan(5));
    expect(chunks.every((c) => c.length <= 1000), isTrue);
    expect(chunks.join(' ').replaceAll(RegExp(r'\s+'), ' '), text);
  });

  test('sample rates: speech engines (16–24 kHz) encode at 32 kHz; resampling keeps the duration', () {
    expect(mp3RateFor(24000), 32000);
    expect(mp3RateFor(22050), 32000);
    expect(mp3RateFor(16000), 32000);
    expect(mp3RateFor(44100), 44100);
    expect(mp3RateFor(48000), 48000);
    final x = Float64List.fromList(List.generate(24000, (i) => sin(i / 10)));
    expect(resample(x, 24000, 32000).length, 32000);
  });

  test('voice gender only from what the engine states', () {
    expect(voiceGender({'name': 'Samantha', 'gender': 'female'}), 'female');
    expect(voiceGender({'name': 'x', 'gender': 'male'}), 'male');
    expect(voiceGender({'name': 'en-us-x-sfg-local', 'features': 'networkTimeoutMs	gender=male'}), 'male');
    expect(voiceGender({'name': 'en-us-x-iob-local', 'features': 'female'}), 'female');
    expect(voiceGender({'name': 'en-us-x-tpf-local', 'features': 'networkTimeoutMs	networkRetriesCount'}), isNull, reason: 'never guessed from the name');
  });

  test('a long reading is cut into many sections, pipelined, and comes out complete and in order', () async {
    final dir = await Directory.systemTemp.createTemp('mp3');
    final tts = _ToneTts();
    final pages = [for (var p = 0; p < 3; p++) List.generate(12, (i) => 'Page $p sentence $i is spoken.').join(' ')];
    final done = <(int, int)>[];
    final out = await exportSpeechMp3(parts: pages, out: File('${dir.path}/long.mp3'), provider: tts, languageFor: (_) => 'en-US', onProgress: (d, t) => done.add((d, t)), pieceChars: 150);
    expect(tts.calls.length, greaterThan(3), reason: 'pages longer than a section are split');
    expect([for (final (d, _) in done) d], List.generate(tts.calls.length + 1, (i) => i), reason: '0 at the start, then each written section');
    expect(done.every((p) => p.$2 == tts.calls.length), isTrue);
    expect(tts.calls.map((c) => c.$1).join(' ').replaceAll(RegExp(r'\s+'), ' '), pages.join(' '), reason: 'every piece, in order');
    final decoded = mp3Decode(await out.readAsBytes());
    expect(decoded.sampleRate, 32000);
    final seconds = decoded.samples.length / decoded.channels / decoded.sampleRate;
    expect(seconds, closeTo(tts.calls.fold<int>(0, (n, c) => n + c.$1.length) * .03, .5));
    await dir.delete(recursive: true);
  });

  test('pages are spoken, encoded and appended into one playable MP3 of the right length', () async {
    final dir = await Directory.systemTemp.createTemp('mp3');
    final tts = _ToneTts();
    final pages = ['First page. It has two sentences.', 'Deuxième page en français.'];
    final done = <int>[];
    final out = await exportSpeechMp3(parts: pages, out: File('${dir.path}/out.mp3'), provider: tts, languageFor: (t) => t.contains('français') ? 'fr-FR' : 'en-US', onProgress: (d, t) => done.add(d));
    expect(tts.calls.map((c) => c.$2), ['en-US', 'fr-FR']);
    expect(done, [0, 1, 2]);
    final bytes = await out.readAsBytes();
    expect(bytes[0], 0xFF, reason: 'starts with an MPEG frame sync');
    expect(bytes[1] & 0xE0, 0xE0);
    final decoded = mp3Decode(bytes);
    final seconds = decoded.samples.length / decoded.channels / decoded.sampleRate;
    final expected = (pages[0].length + pages[1].length) * .03;
    expect(seconds, closeTo(expected, .15));
    expect(dir.listSync().whereType<Directory>(), isEmpty, reason: 'temporary WAV files removed');
    await dir.delete(recursive: true);
  });
}
