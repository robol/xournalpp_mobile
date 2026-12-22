import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:xournalpp/src/NextcloudConnection.dart';

void main() {
  test(
    'login flow uses the server subpath and polls until authorized',
    () async {
      var calls = 0;
      final client = MockClient((request) async {
        calls++;
        if (calls == 1) {
          expect(
            request.url.toString(),
            'https://cloud.example/next/index.php/login/v2',
          );
          return http.Response(
            jsonEncode({
              'login': 'https://cloud.example/next/login',
              'poll': {
                'endpoint': 'https://cloud.example/next/poll',
                'token': 'temporary',
              },
            }),
            200,
          );
        }
        expect(request.body, 'token=temporary');
        if (calls == 2) return http.Response('', 404);
        return http.Response(
          jsonEncode({
            'server': 'https://cloud.example/next',
            'loginName': 'user',
            'appPassword': 'secret',
          }),
          200,
        );
      });
      final connection = NextcloudConnection(client: client);
      final server = NextcloudConnection.serverUri(
        'https://cloud.example/next',
      );
      final login = await connection.startLogin(server);
      expect(await connection.pollLogin(server, login), isNull);
      final credentials = await connection.pollLogin(server, login);
      expect(credentials!.username, 'user');
      expect(credentials.server.toString(), 'https://cloud.example/next/');
      connection.close();
    },
  );

  group('login polling retries', () {
    final server = NextcloudConnection.serverUri('https://cloud.example/next');
    final login = NextcloudLogin(
      login: server.resolve('login'),
      pollEndpoint: server.resolve('poll'),
      token: 'temporary',
    );

    http.Response authorized() => http.Response(
      jsonEncode({
        'server': server.toString(),
        'loginName': 'user',
        'appPassword': 'secret',
      }),
      200,
    );

    test('retries DNS failures with the original poll token', () async {
      var calls = 0;
      final connection = NextcloudConnection(
        client: MockClient((request) async {
          expect(request.url, login.pollEndpoint);
          expect(request.method, 'POST');
          expect(request.body, 'token=temporary');
          expect(request.followRedirects, isFalse);
          calls++;
          if (calls == 1) return http.Response('', 404);
          if (calls == 2 || calls == 3) {
            throw http.ClientException(
              "Failed host lookup: 'cloud.example'",
              request.url,
            );
          }
          return authorized();
        }),
      );
      addTearDown(connection.close);

      final credentials = await connection.waitForLogin(
        server,
        login,
        maxAttempts: 5,
        pollInterval: Duration.zero,
      );
      expect(credentials!.username, 'user');
      expect(credentials.password, 'secret');
      expect(calls, 4);
    });

    test('reports persistent DNS errors after the polling budget', () async {
      var calls = 0;
      final error = http.ClientException(
        "Failed host lookup: 'cloud.example'",
        login.pollEndpoint,
      );
      final connection = NextcloudConnection(
        client: MockClient((_) async {
          calls++;
          throw error;
        }),
      );
      addTearDown(connection.close);

      await expectLater(
        connection.waitForLogin(
          server,
          login,
          maxAttempts: 3,
          pollInterval: Duration.zero,
        ),
        throwsA(same(error)),
      );
      expect(calls, 3);
    });

    test('pending authorization still times out normally', () async {
      var calls = 0;
      final connection = NextcloudConnection(
        client: MockClient((_) async {
          calls++;
          return http.Response('', 404);
        }),
      );
      addTearDown(connection.close);

      expect(
        await connection.waitForLogin(
          server,
          login,
          maxAttempts: 2,
          pollInterval: Duration.zero,
        ),
        isNull,
      );
      expect(calls, 2);
    });

    test('does not retry unrelated transport or HTTP failures', () async {
      var calls = 0;
      final error = http.ClientException(
        'Connection closed',
        login.pollEndpoint,
      );
      final connection = NextcloudConnection(
        client: MockClient((_) async {
          calls++;
          if (calls == 1) throw error;
          return http.Response('', 403);
        }),
      );
      addTearDown(connection.close);

      await expectLater(
        connection.waitForLogin(server, login, pollInterval: Duration.zero),
        throwsA(same(error)),
      );
      expect(calls, 1);
      await expectLater(
        connection.waitForLogin(server, login, pollInterval: Duration.zero),
        throwsA(
          isA<NextcloudException>().having(
            (error) => error.statusCode,
            'statusCode',
            403,
          ),
        ),
      );
      expect(calls, 2);
    });

    test('cancellation stops retrying after an in-flight DNS error', () async {
      var calls = 0;
      var cancelled = false;
      final connection = NextcloudConnection(
        client: MockClient((_) async {
          calls++;
          cancelled = true;
          throw http.ClientException("Failed host lookup: 'cloud.example'");
        }),
      );
      addTearDown(connection.close);

      expect(
        await connection.waitForLogin(
          server,
          login,
          isCancelled: () => cancelled,
          pollInterval: Duration.zero,
        ),
        isNull,
      );
      expect(calls, 1);
    });

    test(
      'cancellation ignores credentials returned by an in-flight poll',
      () async {
        var cancelled = false;
        final connection = NextcloudConnection(
          client: MockClient((_) async {
            cancelled = true;
            return authorized();
          }),
        );
        addTearDown(connection.close);

        expect(
          await connection.waitForLogin(
            server,
            login,
            isCancelled: () => cancelled,
            pollInterval: Duration.zero,
          ),
          isNull,
        );
      },
    );
  });

  test('rejects insecure and cross-origin login endpoints', () async {
    expect(
      () => NextcloudConnection.serverUri('http://cloud.example'),
      throwsFormatException,
    );
    final connection = NextcloudConnection(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'login': 'https://other.example/login',
            'poll': {'endpoint': 'https://cloud.example/poll', 'token': 'x'},
          }),
          200,
        ),
      ),
    );
    await expectLater(
      connection.startLogin(
        NextcloudConnection.serverUri('https://cloud.example'),
      ),
      throwsFormatException,
    );
    connection.close();
  });

  test('WebDAV folder listing returns only immediate child folders', () async {
    final connection = NextcloudConnection(
      client: MockClient((request) async {
        expect(request.method, 'PROPFIND');
        expect(request.headers['Depth'], '1');
        return http.Response(
          '''<d:multistatus xmlns:d="DAV:"><d:response><d:href>/next/remote.php/dav/files/user/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop></d:propstat></d:response><d:response><d:href>/next/remote.php/dav/files/user/My%20Notes/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop></d:propstat></d:response></d:multistatus>''',
          207,
        );
      }),
    );
    final folders = await connection.folders(
      NextcloudCredentials(
        server: NextcloudConnection.serverUri('https://cloud.example/next'),
        username: 'user',
        password: 'secret',
      ),
      [],
    );
    expect(folders.single.path, ['My Notes']);
    connection.close();
  });
}
