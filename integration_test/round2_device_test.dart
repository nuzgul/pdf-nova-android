// Round 2 features on a real Android device / emulator (real engines, no mocks):
//  - on-device translation (ML Kit) in the six PDF NOVA languages, model download / reuse / delete;
//  - Read Aloud → MP3: the phone's TTS engine writes speech, it is encoded to MP3 and the platform player opens it;
//  - Android Keystore wrapping of the Vault Sync secrets, and an encrypted upload to the live Vault API;
//  - a modern (AES / PBES2) .p12 certificate imported through the Keystore re-encoding, then a real signature.
// Run: flutter test integration_test/round2_device_test.dart -d <device> [--dart-define=VAULT_JOIN=<code>]
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/core/ai/offline_translation.dart';
import 'package:pdf_nova/core/security/certificates.dart';
import 'package:pdf_nova/core/tts/audio_export.dart';
import 'package:pdf_nova/core/vault/vault_sync.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'p12_fixture.dart';

const _api = String.fromEnvironment('PDFNOVA_API_BASE_URL', defaultValue: 'https://pdf-nova-api.paperly-api-worker.workers.dev');
const _join = String.fromEnvironment('VAULT_JOIN'); // a vault code made by another device: download and check

/// The device's library for Vault Sync, in a temp folder.
class DeviceLibrary implements VaultLibrary {
  DeviceLibrary(this.root);
  final Directory root;
  final docs = <String, LocalDoc>{};
  var _n = 0;

  Future<LocalDoc> put(String name, List<int> bytes) async {
    final id = 'doc${_n++}';
    final f = File(p.join(root.path, '$id-$name'));
    await f.writeAsBytes(bytes);
    return docs[id] = LocalDoc(id: id, path: f.path, name: name);
  }

  @override
  Future<List<LocalDoc>> all() async => docs.values.toList();
  @override
  Future<LocalDoc?> byId(String id) async => docs[id];
  @override
  Future<LocalDoc> add(File content, Map<String, Object?> meta) async {
    final d = await put(meta['n'] as String, await content.readAsBytes());
    await content.delete();
    return d;
  }

  @override
  Future<void> replaceContent(String id, File content) async => content.copy(docs[id]!.path);
  @override
  Future<LocalDoc> applyMeta(String id, Map<String, Object?> meta) async {
    final d = docs[id]!;
    return docs[id] = LocalDoc(id: id, path: d.path, name: meta['n'] as String);
  }

  @override
  Future<void> rename(String id, String name) async {
    final d = docs[id]!;
    docs[id] = LocalDoc(id: id, path: d.path, name: name);
  }

  @override
  Future<void> delete(String id) async => docs.remove(id);
  @override
  Future<Directory> tempDir() async => root;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('on-device translation: models download, translate in the six languages without sending text, delete', (t) async {
    final ml = OfflineTranslation();
    const sample = {
      'en': 'The contract ends on the last day of the month.',
      'fr': 'Le contrat prend fin le dernier jour du mois.',
      'ar': 'ينتهي العقد في اليوم الأخير من الشهر.',
      'es': 'El contrato termina el último día del mes.',
      'de': 'Der Vertrag endet am letzten Tag des Monats.',
      'it': 'Il contratto termina l’ultimo giorno del mese.',
    };
    for (final code in OfflineTranslation.languages.where((c) => c != 'en')) {
      expect(await t.runAsync(() => ml.download(code)), isTrue, reason: 'model $code');
      expect(await t.runAsync(() => ml.isDownloaded(code)), isTrue);
      final to = (await t.runAsync(() => ml.translate(sample['en']!, from: 'en', to: code)))!;
      final back = (await t.runAsync(() => ml.translate(sample[code]!, from: code, to: 'en')))!;
      // ignore: avoid_print
      print('[translate] en→$code: $to | $code→en: $back');
      expect(to.trim(), isNotEmpty);
      expect(to, isNot(sample['en']));
      expect(back.toLowerCase(), contains('contract'), reason: '$code → en keeps the meaning');
    }
    // French → German goes through the downloaded models only.
    final frDe = (await t.runAsync(() => ml.translate(sample['fr']!, from: 'fr', to: 'de')))!;
    expect(frDe.toLowerCase(), contains('vertrag'));
    // Delete and re-check.
    expect(await t.runAsync(() => ml.delete('it')), isTrue);
    expect(await t.runAsync(() => ml.isDownloaded('it')), isFalse);
  }, timeout: const Timeout(Duration(minutes: 15)));

  testWidgets('Read Aloud → MP3: the phone voice is recorded, encoded and the file plays', (t) async {
    final dir = await getTemporaryDirectory();
    final out = File(p.join(dir.path, 'read_${DateTime.now().millisecondsSinceEpoch}.mp3'));
    final steps = <int>[];
    await t.runAsync(
      () => exportSpeechMp3(
        parts: ['PDF NOVA reads this page aloud. It is saved as an MP3 file.', 'Deuxième page, lue avec la voix française.'],
        out: out,
        provider: DeviceTtsAudioProvider(),
        languageFor: (s) => s.contains('Deuxième') ? 'fr-FR' : 'en-US',
        onProgress: (d, _) => steps.add(d),
      ),
    );
    final size = await out.length();
    // ignore: avoid_print
    print('[mp3] ${out.path}: $size bytes');
    expect(steps, [0, 1, 2]);
    expect(size, greaterThan(8000));
    final state = (await t.runAsync(() => AudioPreview.play(out.path)))!;
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
    final playing = (await t.runAsync(AudioPreview.state))!;
    await t.runAsync(AudioPreview.stop);
    // ignore: avoid_print
    print('[mp3] player: $state → $playing');
    expect((state['duration'] as int) > 2000, isTrue, reason: 'MediaPlayer decodes several seconds of speech');
    expect((playing['position'] as int) > 0, isTrue, reason: 'it really plays');
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('Vault Sync on the device: Android Keystore wraps the secrets; encrypted upload; another device can read it', (t) async {
    final keys = AndroidKeystoreWrapper();
    final secret = Uint8List.fromList(List.generate(32, (i) => i * 7 % 256));
    final wrapped = (await t.runAsync(() => keys.wrap(secret)))!;
    expect(wrapped, isNot(secret));
    expect(await t.runAsync(() => keys.unwrap(wrapped)), secret);

    final base = await getApplicationSupportDirectory();
    final root = await Directory(p.join(base.path, 'vault_it_${DateTime.now().millisecondsSinceEpoch}')).create(recursive: true);
    final lib = DeviceLibrary(await Directory(p.join(root.path, 'lib')).create());
    final vault = VaultSync(dir: Directory(p.join(root.path, 'state')), library: lib, wrapper: keys, baseUrl: _api);
    if (_join.isEmpty) {
      final r = Random(DateTime.now().millisecondsSinceEpoch);
      final bytes = List.generate(1500000, (_) => r.nextInt(256));
      await lib.put('from-android.pdf', bytes);
      final code = (await t.runAsync(() => vault.create('Android emulator')))!;
      await t.runAsync(vault.sync);
      expect(vault.status.value.phase, VaultPhase.idle, reason: '${vault.status.value.error}');
      // Reload from disk: the keys come back through the Keystore.
      final again = VaultSync(dir: Directory(p.join(root.path, 'state')), library: lib, wrapper: keys, baseUrl: _api);
      await t.runAsync(again.init);
      expect(again.configured, isTrue);
      expect(again.vaultCode, code);
      // ignore: avoid_print
      print('[vault] VAULT_CODE=$code SHA=${hash.sha256.convert(bytes)}');
    } else {
      // Second pass: join the vault another device (the host) wrote to, and check what it put there.
      await t.runAsync(() => vault.join(_join, 'Android emulator (2nd pass)'));
      await t.runAsync(vault.sync);
      expect(vault.status.value.phase, VaultPhase.idle, reason: '${vault.status.value.error}');
      for (final d in lib.docs.values) {
        // ignore: avoid_print
        print('[vault] got ${d.name} sha=${hash.sha256.convert(await File(d.path).readAsBytes())}');
      }
      expect(lib.docs.values.map((d) => d.name), contains('from-host.pdf'));
      await t.runAsync(vault.destroy);
    }
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('certificate: a modern AES .p12 is re-encoded through Android and signs a PDF', (t) async {
    final dir = await getTemporaryDirectory();
    final store = CertificateStore(Directory(p.join(dir.path, 'certs_it_${DateTime.now().millisecondsSinceEpoch}')));
    final p12 = base64.decode(testSignerP12Aes);
    final wrong = await t.runAsync(() async {
      try {
        await store.import(p12, 'aes.p12', 'wrong');
        return 'imported';
      } on CertificateOpenError {
        return 'refused';
      }
    });
    expect(wrong, 'refused', reason: 'a wrong password is refused');
    final c = (await t.runAsync(() => store.import(p12, 'aes.p12', 'nova1234')))!;
    expect(c.name, 'PDF NOVA Test Signer');
    final doc = PdfDocument()..pages.add();
    final pdf = await doc.save();
    doc.dispose();
    final signed = (await t.runAsync(() async => signPdfWithCertificate(pdf, await File(c.path).readAsBytes(), 'nova1234', reason: 'Device test')))!;
    final back = PdfDocument(inputBytes: signed);
    final fields = [for (var i = 0; i < back.form.fields.count; i++) back.form.fields[i]];
    expect(fields.whereType<PdfSignatureField>().single.isSigned, isTrue);
    back.dispose();
  });
}
