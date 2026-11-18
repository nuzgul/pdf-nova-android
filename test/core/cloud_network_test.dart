// Network failure handling of the drive clients (SPEC 24) against HTTP-level fakes: rate limits with Retry-After,
// deadlines (no eternal spinner), stalled downloads, a chunk lost in the middle of an upload session (retried, or
// the session cancelled so nothing half-written stays on the drive), cancel. No credentials, no network.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/cloud/cloud_client_base.dart';
import 'package:pdf_nova/core/cloud/cloud_drives.dart';
import 'package:pdf_nova/core/cloud/dropbox_client.dart';
import 'package:pdf_nova/core/cloud/graph_client.dart';

import 'cloud_clients_test.dart' show FakeApi, FakeAppAuth, MemStore, json, tmp;

Matcher kind(CloudErrorKind k) => throwsA(isA<CloudException>().having((e) => e.kind, 'kind', k));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, http.Response Function(http.Request)> dropboxAuth() => {
    'POST api.dropboxapi.com/oauth2/token': (r) => json({'access_token': 'AT1', 'refresh_token': 'RT', 'expires_in': 14400}),
    'POST api.dropboxapi.com/2/users/get_current_account': (r) => json({'email': 'ana@example.com'}),
  };

  group('rate limits', () {
    test('429 + Retry-After: waits what the server asked, then retries; a wait over 30 s is reported instead', () async {
      var calls = 0;
      var retryAfter = '2';
      final api = FakeApi({
        ...dropboxAuth(),
        'POST api.dropboxapi.com/2/files/list_folder': (r) => calls++ == 0 ? json({'error_summary': 'too_many_requests/'}, 429, {'retry-after': retryAfter}) : json({'entries': [], 'has_more': false}),
      });
      final c = DropboxClient(store: MemStore(), appKey: 'K', client: api.client, authorize: FakeAppAuth().call);
      final waits = <Duration>[];
      c.wait = (d) async => waits.add(d);
      await c.connect();
      expect((await c.list(null)).entries, isEmpty);
      expect(waits, [const Duration(seconds: 2)]);
      expect(calls, 2);

      calls = 0;
      retryAfter = '120';
      waits.clear();
      await expectLater(c.list(null), throwsA(isA<CloudException>().having((e) => e.kind, 'kind', CloudErrorKind.rateLimited).having((e) => e.detail, 'detail', 'retry after 120s')));
      expect(waits, isEmpty, reason: 'no 2-minute spinner: the user is told to try later');
    });

    test('Retry-After as seconds or HTTP date; still limited after two retries → rateLimited', () async {
      expect(CloudClientBase.retryAfter('7'), const Duration(seconds: 7));
      final at = HttpDate.format(DateTime.now().toUtc().add(const Duration(seconds: 20)));
      expect(CloudClientBase.retryAfter(at)!.inSeconds, inInclusiveRange(18, 20));
      expect(CloudClientBase.retryAfter('soon'), isNull);
      var calls = 0;
      final api = FakeApi({
        ...dropboxAuth(),
        'POST api.dropboxapi.com/2/files/list_folder': (r) {
          calls++;
          return json({'error_summary': 'too_many_requests/'}, 429); // no Retry-After: 2 s, then 4 s
        },
      });
      final c = DropboxClient(store: MemStore(), appKey: 'K', client: api.client, authorize: FakeAppAuth().call);
      final waits = <Duration>[];
      c.wait = (d) async => waits.add(d);
      await c.connect();
      await expectLater(c.list(null), kind(CloudErrorKind.rateLimited));
      expect(waits, [const Duration(seconds: 2), const Duration(seconds: 4)]);
      expect(calls, 3);
    });
  });

  group('deadlines', () {
    test('a server that never answers → timeout, not an endless spinner', () async {
      final never = Completer<http.Response>();
      final api = FakeApi({...dropboxAuth(), 'POST api.dropboxapi.com/2/files/list_folder': (r) => throw StateError('unused')});
      final c = DropboxClient(store: MemStore(), appKey: 'K', client: api.client, authorize: FakeAppAuth().call);
      await c.connect();
      final hanging = DropboxClient(store: c.store, appKey: 'K', client: MockClient((_) => never.future));
      hanging.deadline = (_) => const Duration(milliseconds: 80);
      final sw = Stopwatch()..start();
      await expectLater(hanging.list(null), kind(CloudErrorKind.timeout));
      expect(sw.elapsed, lessThan(const Duration(seconds: 5)));
      expect(CloudClientBase.deadlineFor(http.Request('GET', Uri.parse('https://x'))), CloudClientBase.responseTimeout);
      final upload = http.StreamedRequest('PUT', Uri.parse('https://x'))..contentLength = 32 * 1024 * 600;
      expect(CloudClientBase.deadlineFor(upload), const Duration(minutes: 12), reason: 'uploads get time for their size');
    });

    test('a download that stalls mid-way → timeout, the partial file is removed', () async {
      final store = MemStore();
      final auth = DropboxClient(store: store, appKey: 'K', client: FakeApi(dropboxAuth()).client, authorize: FakeAppAuth().call);
      await auth.connect();
      final body = StreamController<List<int>>();
      body.add(List.filled(1000, 1)); // then nothing more, connection left open
      final c = DropboxClient(store: store, appKey: 'K', client: MockClient.streaming((r, _) async => http.StreamedResponse(body.stream, 200, contentLength: 5000)));
      c.idle = const Duration(milliseconds: 100);
      final dir = await tmp();
      final seen = <int>[];
      await expectLater(
        c.download(
          const CloudEntry(id: '/a.pdf', name: 'a.pdf'),
          dir,
          onProgress: (d, _) => seen.add(d),
        ),
        kind(CloudErrorKind.timeout),
      );
      expect(seen, [1000]);
      expect(dir.listSync(), isEmpty, reason: 'no partial file left behind');
      await dir.delete(recursive: true);
      await body.close();
    });

    test('a download whose connection ends early (offline mid-way) → offline, never a truncated file', () async {
      // Round 23: the stream ended "normally" after 1000 of 5000 bytes and the cut file was returned as the document.
      final store = MemStore();
      final auth = DropboxClient(store: store, appKey: 'K', client: FakeApi(dropboxAuth()).client, authorize: FakeAppAuth().call);
      await auth.connect();
      final c = DropboxClient(
        store: store,
        appKey: 'K',
        client: MockClient.streaming((r, _) async => http.StreamedResponse(Stream.value(List.filled(1000, 1)), 200, contentLength: 5000)),
      );
      final dir = await tmp();
      await expectLater(c.download(const CloudEntry(id: '/a.pdf', name: 'a.pdf'), dir), kind(CloudErrorKind.offline));
      expect(dir.listSync(), isEmpty, reason: 'no partial file left behind');
      await dir.delete(recursive: true);
    });
  });

  group('OneDrive upload session (partial failures)', () {
    const session = 'https://sn3302.up.1drv.com/up/SESSION';
    final size = 3 * GraphClient.chunk + 1000; // 4 chunks
    Future<(GraphClient, File, Directory)> setUpClient(http.Response Function(http.Request r, int put) onPut, List<String> log) async {
      var puts = 0;
      final api = FakeApi({
        'POST login.microsoftonline.com/common/oauth2/v2.0/token': (r) => json({'access_token': 'MS1', 'refresh_token': 'RT1', 'expires_in': 3600}),
        'GET graph.microsoft.com/v1.0/me': (r) => json({'mail': 'ana@contoso.com'}),
        'POST graph.microsoft.com/v1.0/me/drive/root:/big.pdf:/createUploadSession': (r) => json({'uploadUrl': session}),
        'PUT sn3302.up.1drv.com/up/SESSION': (r) {
          log.add('PUT ${r.headers['Content-Range']}');
          return onPut(r, ++puts);
        },
        'DELETE sn3302.up.1drv.com/up/SESSION': (r) {
          log.add('DELETE session');
          return http.Response('', 204);
        },
      });
      final c = GraphClient(CloudDrive.oneDrive, store: MemStore(), clientId: 'MSID', client: api.client, authorize: FakeAppAuth().call);
      c.wait = (d) async => log.add('wait ${d.inSeconds}s');
      await c.connect();
      final dir = await tmp();
      final f = File('${dir.path}/big.pdf')..writeAsBytesSync(List.filled(size, 7));
      return (c, f, dir);
    }

    http.Response accepted(http.Request r) {
      final m = RegExp(r'bytes (\d+)-(\d+)/(\d+)').firstMatch(r.headers['Content-Range']!)!;
      final end = int.parse(m[2]!), total = int.parse(m[3]!);
      return end + 1 == total
          ? json({'id': 'BIG', 'name': 'big.pdf', 'size': total, 'file': {}}, 201)
          : json({
              'nextExpectedRanges': ['${end + 1}-'],
            }, 202);
    }

    test('a chunk lost on the way (network drop, then 500) is sent again; the upload completes', () async {
      final log = <String>[];
      final (c, f, dir) = await setUpClient((r, n) {
        if (n == 2) throw const SocketException('connection reset');
        if (n == 3) return json({'error': 'server'}, 500);
        return accepted(r);
      }, log);
      final progress = <int>[];
      final up = await c.upload(f, name: 'big.pdf', conflict: CloudConflict.replace, onProgress: (d, _) => progress.add(d));
      expect(up.id, 'BIG');
      final second = 'PUT bytes ${GraphClient.chunk}-${2 * GraphClient.chunk - 1}/$size';
      expect(log.where((l) => l == second), hasLength(3), reason: 'the same range again, until it is accepted');
      expect(log, containsAllInOrder([second, 'wait 1s', second, 'wait 2s', second]));
      expect(log, isNot(contains('DELETE session')));
      expect(progress.last, size);
      await dir.delete(recursive: true);
    });

    test('a chunk that keeps failing: 3 tries, then the session is cancelled and the error reported', () async {
      final log = <String>[];
      final (c, f, dir) = await setUpClient((r, n) => n >= 2 ? json({'error': 'down'}, 502) : accepted(r), log);
      await expectLater(c.upload(f, name: 'big.pdf', conflict: CloudConflict.replace), kind(CloudErrorKind.unknown));
      expect(log.where((l) => l.startsWith('PUT')), hasLength(4), reason: '1 accepted + 3 tries of the second chunk');
      expect(log.last, 'DELETE session', reason: 'no half-uploaded file stays on the drive');
      await dir.delete(recursive: true);
    });

    test('cancel during the upload → cancelled, session cancelled', () async {
      final log = <String>[];
      final cancel = CloudCancel();
      final (c, f, dir) = await setUpClient((r, n) {
        cancel.cancel(); // the user taps Cancel while the first chunk is being sent
        return accepted(r);
      }, log);
      await expectLater(c.upload(f, name: 'big.pdf', conflict: CloudConflict.replace, cancel: cancel), kind(CloudErrorKind.cancelled));
      expect(log.last, 'DELETE session');
      await dir.delete(recursive: true);
    });
  });
}
