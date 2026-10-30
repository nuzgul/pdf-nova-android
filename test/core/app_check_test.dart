import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/auth/app_check.dart';

void main() {
  Future<Map<String, String>> sent(Future<String?> Function() token) async {
    late Map<String, String> headers;
    final c = WorkerClient(
      inner: MockClient((req) async {
        headers = req.headers;
        return http.Response('{}', 200);
      }),
      token: token,
    );
    await c.post(Uri.parse('https://api.test/v1/ai/summarize'), headers: {'content-type': 'application/json'}, body: '{}');
    return headers;
  }

  test('adds the App Check token to Worker requests', () async {
    final h = await sent(() async => 'tok.en.sig');
    expect(h['X-Firebase-AppCheck'], 'tok.en.sig');
    expect(h['content-type'], startsWith('application/json'));
  });

  test('no token (no Firebase, no Play services, offline): the request still goes, without the header', () async {
    expect((await sent(() async => null)).containsKey('X-Firebase-AppCheck'), isFalse);
    expect((await sent(() async => '')).containsKey('X-Firebase-AppCheck'), isFalse);
  });

  test('App Check never activated (tests, no Firebase defines) → no token', () async {
    expect(await AppCheck.token(), isNull);
  });
}
