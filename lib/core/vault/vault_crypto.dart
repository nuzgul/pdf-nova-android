import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:cryptography/cryptography.dart';

/// End-to-end encryption of PDF NOVA Vault Sync.
///
/// A vault is a random 128-bit id and a random 256-bit vault key, created on the first device. Two keys are
/// derived from it with HKDF-SHA256: the encryption key (AES-256-GCM, never leaves the device) and the auth key
/// (its SHA-256 is all the server keeps, to admit another device). The vault code given to another device carries
/// the id + vault key; the server never sees it.
class VaultKeys {
  VaultKeys._(this.vaultId, this.vaultKey, this._enc, this.auth);

  final String vaultId; // 32 hex characters
  final Uint8List vaultKey; // 32 bytes
  final SecretKey _enc;
  final Uint8List auth; // 32 bytes, sent once to create / join the vault

  static final _aes = AesGcm.with256bits();
  static final _rng = Random.secure();

  static Uint8List randomBytes(int n) => Uint8List.fromList(List.generate(n, (_) => _rng.nextInt(256)));

  /// A random id for an item or an upload (URL-safe, 22 characters).
  static String newId() => base64Url.encode(randomBytes(16)).replaceAll('=', '');

  static Future<VaultKeys> create() => derive(_hex(randomBytes(16)), randomBytes(32));

  static Future<VaultKeys> derive(String vaultId, List<int> vaultKey) async {
    if (vaultKey.length != 32 || !RegExp(r'^[0-9a-f]{32}$').hasMatch(vaultId)) throw const FormatException('vault key');
    final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
    final salt = utf8.encode('pdfnova-vault:$vaultId');
    final secret = SecretKey(vaultKey);
    final enc = await hkdf.deriveKey(secretKey: secret, nonce: salt, info: utf8.encode('enc v1'));
    final auth = await (await hkdf.deriveKey(secretKey: secret, nonce: salt, info: utf8.encode('auth v1'))).extractBytes();
    return VaultKeys._(vaultId, Uint8List.fromList(vaultKey), SecretKey(await enc.extractBytes()), Uint8List.fromList(auth));
  }

  /// nonce (12) + ciphertext + tag (16). [aad] binds the bytes to where they belong (vault, item, upload, index).
  Future<Uint8List> seal(List<int> plain, String aad) async {
    final box = await _aes.encrypt(plain, secretKey: _enc, nonce: _aes.newNonce(), aad: utf8.encode(aad));
    return Uint8List.fromList([...box.nonce, ...box.cipherText, ...box.mac.bytes]);
  }

  /// Throws [SecretBoxAuthenticationError] when the bytes were changed or belong elsewhere.
  Future<Uint8List> open(List<int> sealed, String aad) async {
    if (sealed.length < 28) throw SecretBoxAuthenticationError();
    final box = SecretBox(sealed.sublist(12, sealed.length - 16), nonce: sealed.sublist(0, 12), mac: Mac(sealed.sublist(sealed.length - 16)));
    return Uint8List.fromList(await _aes.decrypt(box, secretKey: _enc, aad: utf8.encode(aad)));
  }

  String chunkAad(String itemId, String uploadId, int index, int count) => '$vaultId|$itemId|$uploadId|$index|$count';
  String metaAad(String itemId) => '$vaultId|$itemId|meta';

  Future<String> sealMeta(String itemId, Map<String, Object?> meta) async => base64.encode(await seal(utf8.encode(jsonEncode(meta)), metaAad(itemId)));

  Future<Map<String, Object?>> openMeta(String itemId, String sealed) async => (jsonDecode(utf8.decode(await open(base64.decode(sealed), metaAad(itemId)))) as Map).cast<String, Object?>();

  String get code => encodeVaultCode(vaultId, vaultKey);
}

String _hex(List<int> b) => [for (final x in b) x.toRadixString(16).padLeft(2, '0')].join();

const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ'; // Crockford base32: no I, L, O, U

/// The vault code: version + vault id + vault key + 2-byte checksum, in Crockford base32, grouped by 4
/// ("8F3K-…"). Typos are caught by the checksum.
String encodeVaultCode(String vaultId, List<int> vaultKey) {
  final id = [for (var i = 0; i < 32; i += 2) int.parse(vaultId.substring(i, i + 2), radix: 16)];
  final body = [1, ...id, ...vaultKey];
  final all = [...body, ...hash.sha256.convert(body).bytes.take(2)];
  var bits = 0, value = 0;
  final out = StringBuffer();
  for (final b in all) {
    value = (value << 8) | b;
    bits += 8;
    while (bits >= 5) {
      out.write(_alphabet[(value >> (bits - 5)) & 31]);
      bits -= 5;
    }
    value &= (1 << bits) - 1;
  }
  if (bits > 0) out.write(_alphabet[(value << (5 - bits)) & 31]);
  final s = out.toString();
  return [for (var i = 0; i < s.length; i += 4) s.substring(i, min(i + 4, s.length))].join('-');
}

/// Reads a vault code typed or pasted in any case, with or without separators; null when it isn't valid.
({String vaultId, Uint8List vaultKey})? decodeVaultCode(String code) {
  final clean = code.toUpperCase().replaceAll(RegExp(r'[\s\-_.]'), '').replaceAll('O', '0').replaceAll(RegExp('[IL]'), '1');
  var bits = 0, value = 0;
  final out = <int>[];
  for (final ch in clean.split('')) {
    final v = _alphabet.indexOf(ch);
    if (v < 0) return null;
    value = (value << 5) | v;
    bits += 5;
    if (bits >= 8) {
      out.add((value >> (bits - 8)) & 255);
      bits -= 8;
      value &= (1 << bits) - 1;
    }
  }
  if (out.length != 51 || out[0] != 1) return null;
  final body = out.sublist(0, 49);
  final sum = hash.sha256.convert(body).bytes;
  if (sum[0] != out[49] || sum[1] != out[50]) return null;
  return (vaultId: _hex(body.sublist(1, 17)), vaultKey: Uint8List.fromList(body.sublist(17, 49)));
}
