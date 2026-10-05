import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'auth_service.dart';

/// What the PDF NOVA backend knows about the signed-in account.
@immutable
class AccountRemote {
  const AccountRemote({required this.uid, required this.serverPro, this.entitlementStatus = 'none'});

  factory AccountRemote.fromJson(Map<String, dynamic> j) {
    final ent = (j['entitlement'] as Map?)?.cast<String, dynamic>() ?? const {};
    return AccountRemote(uid: j['uid'] as String, serverPro: ent['pro'] == true, entitlementStatus: ent['status'] as String? ?? 'none');
  }

  final String uid;

  /// True only when the Worker verified a Play purchase for this account.
  final bool serverPro;
  final String entitlementStatus;
}

class AccountApiException implements Exception {
  AccountApiException(this.status, this.code);
  final int status;
  final String code;
  @override
  String toString() => 'AccountApiException($status, $code)';
}

/// Thin client for /v1/account/*. The ID token comes from [AuthService.idToken]; on a 401
/// the token is force-refreshed once (it may have expired between calls).
class AccountApi {
  AccountApi(this._auth, {http.Client? client, String base = AppConfig.aiBaseUrl}) : _client = client ?? http.Client(), _base = base;

  final AuthService _auth;
  final http.Client _client;
  final String _base;

  bool get configured => _base.isNotEmpty;

  /// [fresh]: ask Firebase for a new ID token first (after a re-authentication, so the server sees its auth_time).
  Future<Map<String, dynamic>> _send(String method, String path, [Object? body, bool fresh = false]) async {
    if (!configured) throw AccountApiException(0, 'backend_not_configured');
    for (var attempt = 0; attempt < 2; attempt++) {
      final token = await _auth.idToken(forceRefresh: fresh || attempt == 1);
      if (token == null) throw AccountApiException(401, 'signed_out');
      final req = http.Request(method, Uri.parse('$_base$path'))..headers['authorization'] = 'Bearer $token';
      if (body != null) {
        req.headers['content-type'] = 'application/json';
        req.body = jsonEncode(body);
      }
      final res = await http.Response.fromStream(await _client.send(req).timeout(const Duration(seconds: 20))).timeout(const Duration(seconds: 30));
      if (res.statusCode == 401 && attempt == 0) continue;
      final j = res.body.isEmpty ? <String, dynamic>{} : (jsonDecode(res.body) as Map).cast<String, dynamic>();
      if (res.statusCode >= 400) throw AccountApiException(res.statusCode, j['error'] as String? ?? 'http_${res.statusCode}');
      return j;
    }
    throw AccountApiException(401, 'invalid_token');
  }

  Future<AccountRemote> me() async => AccountRemote.fromJson(await _send('GET', '/v1/account/me'));

  /// Links this device's Play purchase to the account; returns whether the server now says Pro.
  Future<bool> linkPurchase({required String productId, required String purchaseToken}) async {
    final j = await _send('POST', '/v1/account/entitlement', {'productId': productId, 'purchaseToken': purchaseToken});
    return ((j['entitlement'] as Map?)?['pro']) == true;
  }

  Future<Map<String, dynamic>> prefs() async => ((await _send('GET', '/v1/account/prefs'))['prefs'] as Map).cast<String, dynamic>();

  Future<void> putPrefs(Map<String, dynamic> prefs) => _send('PUT', '/v1/account/prefs', {'prefs': prefs});

  /// Erases the account's server data (entitlement, prefs, vaults). The server only accepts it right after a
  /// sign-in / re-authentication (403 `recent_login_required` otherwise).
  Future<void> deleteServerData() => _send('DELETE', '/v1/account/me', null, true);
}

final accountApiProvider = Provider<AccountApi>((ref) => AccountApi(ref.read(authServiceProvider.notifier)));
