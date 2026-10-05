// Read Aloud → MP3 timing on a device: the voice engine alone, the encoder at the old 48 kHz and the new 32 kHz,
// the old sequential path (speak, then encode, piece by piece) and the new pipeline. Run in profile mode for
// release-like Dart speed:
//   flutter drive --profile --flavor prod -d <device> --driver=test_driver/integration_test.dart \
//     --target=integration_test/mp3_bench_test.dart
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glint_audio_pure/glint_audio_pure.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/core/tts/audio_export.dart';
import 'package:path_provider/path_provider.dart';

// Top-level so the isolate closure captures nothing but its arguments.
Uint8List _encode(Uint8List wav, int rate) {
  final d = readWavPcm16(wav);
  return mp3EncodeMono(resample(wavToMonoFloat(d), d.sampleRate, rate), sampleRate: rate, bitrate: 64);
}

Future<Uint8List> _encodeAt(Uint8List wav, int rate) => Isolate.run(() => _encode(wav, rate));

// ignore: avoid_print
void log(String s) => print('[bench] $s');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MP3 export timing', (t) async {
    final pages = [
      for (var n = 1; n <= 6; n++)
        [
          'Chapter $n',
          for (var i = 0; i < 7; i++) 'Paragraph $i of page $n. PDF NOVA reads this text aloud with the voice of the phone, and the reading view reflows it into comfortable lines.',
        ].join('\n'),
    ];
    await t.runAsync(() async {
      final dir = await getTemporaryDirectory();
      final tts = DeviceTtsAudioProvider();
      final pieces = [for (final p in pages) ...ttsChunks(p)];

      // Old path: speak a piece, then encode it at 48 kHz, one after the other.
      var w = Stopwatch()..start();
      var speak = 0, encode48 = 0, bytes48 = 0;
      final wavs = <Uint8List>[];
      for (final (i, piece) in pieces.indexed) {
        final s = Stopwatch()..start();
        await tts.synthesizeToWav(piece, '${dir.path}/b$i.wav', language: 'en-US');
        speak += s.elapsedMilliseconds;
        final wav = await File('${dir.path}/b$i.wav').readAsBytes();
        wavs.add(wav);
        final e = Stopwatch()..start();
        bytes48 += (await _encodeAt(wav, 48000)).length;
        encode48 += e.elapsedMilliseconds;
      }
      final oldTotal = w.elapsedMilliseconds;

      var encode32 = 0, bytes32 = 0;
      for (final wav in wavs) {
        final e = Stopwatch()..start();
        bytes32 += (await _encodeAt(wav, 32000)).length;
        encode32 += e.elapsedMilliseconds;
      }

      final out = File('${dir.path}/bench.mp3');
      w = Stopwatch()..start();
      await exportSpeechMp3(parts: pages, out: out, provider: tts, languageFor: (_) => 'en-US');
      final pipeline = w.elapsedMilliseconds;
      final seconds = wavs.fold<int>(0, (n, x) => n + x.length - 44) / 48000;
      log(
        'audio ${seconds.toStringAsFixed(0)} s in ${pieces.length} pieces · voice engine $speak ms · encode 48 kHz $encode48 ms ($bytes48 B) · '
        'encode 32 kHz $encode32 ms ($bytes32 B) · OLD sequential $oldTotal ms · NEW pipeline $pipeline ms (${await out.length()} B)',
      );
      expect(bytes32, greaterThan(seconds * 7000), reason: '64 kbps: a real encode, not an empty one');
      expect(pipeline, lessThan(oldTotal));
      await out.delete();
    });
  }, timeout: const Timeout(Duration(minutes: 15)));
}
