import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:xournalpp/src/GoogleDesktopAuthIO.dart';

class RealHttpOverrides extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'browser authorization uses PKCE and persists a refresh token',
    () async {
      Uri? authorization;
      final calls = <http.Request>[];
      final auth = GoogleDesktopAuth(
        clientId: 'desktop-id',
        clientSecret: 'desktop-credential',
        client: MockClient((request) async {
          calls.add(request);
          if (request.url.path == '/token') {
            return http.Response(
              jsonEncode({
                'access_token': 'access',
                'refresh_token': 'refresh',
                'expires_in': 3600,
              }),
              200,
            );
          }
          return http.Response(
            jsonEncode({
              'user': {
                'permissionId': 'account',
                'emailAddress': 'user@example.com',
              },
            }),
            200,
          );
        }),
        launch: (uri) async {
          authorization = uri;
          final params = uri.queryParameters;
          final callback = Uri.parse(params['redirect_uri']!).replace(
            queryParameters: {'code': 'code', 'state': params['state']!},
          );
          unawaited(
            HttpOverrides.runWithHttpOverrides(
              () => http.get(callback),
              RealHttpOverrides(),
            ),
          );
          return true;
        },
      );
      final account = await auth.connect();
      expect(account.id, 'account');
      expect(authorization!.queryParameters['code_challenge_method'], 'S256');
      expect(calls.first.bodyFields['code_verifier'], isNotEmpty);
      expect(calls.first.bodyFields['client_secret'], 'desktop-credential');
      expect(authorization!.queryParameters, isNot(contains('client_secret')));
      expect(await auth.accessToken(account), 'access');
      expect(
        await const FlutterSecureStorage().read(
          key: 'googleDrive.desktop.refresh.account',
        ),
        'refresh',
      );
      await auth.disconnect(account.id);
      expect(await auth.restore(account.id), isNull);
    },
  );

  test('restored credentials refresh and reuse the access token', () async {
    FlutterSecureStorage.setMockInitialValues({
      'googleDrive.desktop.refresh.account': 'refresh',
    });
    var count = 0;
    final auth = GoogleDesktopAuth(
      clientId: 'id',
      clientSecret: 'desktop-credential',
      client: MockClient((request) async {
        count++;
        expect(request.bodyFields['client_secret'], 'desktop-credential');
        expect(request.bodyFields['refresh_token'], 'refresh');
        return http.Response(
          jsonEncode({'access_token': 'renewed', 'expires_in': 3600}),
          200,
        );
      }),
    );
    final account = (await auth.restore('account'))!;
    expect(
      await Future.wait([auth.accessToken(account), auth.accessToken(account)]),
      ['renewed', 'renewed'],
    );
    expect(count, 1);
  });

  test(
    'missing desktop credential is reported without exposing secrets',
    () async {
      FlutterSecureStorage.setMockInitialValues({
        'googleDrive.desktop.refresh.account': 'refresh',
      });
      final auth = GoogleDesktopAuth(
        clientId: 'id',
        clientSecret: '',
        client: MockClient((request) async {
          expect(request.bodyFields, isNot(contains('client_secret')));
          expect(request.followRedirects, isFalse);
          return http.Response(
            jsonEncode({
              'error': 'invalid_request',
              'error_description': 'client_secret is missing. private-detail',
            }),
            400,
          );
        }),
      );
      final account = (await auth.restore('account'))!;
      await expectLater(
        auth.accessToken(account),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('Google token refresh failed (HTTP 400: invalid_request)'),
              contains('matching Desktop OAuth client secret'),
              isNot(contains('private-detail')),
              isNot(contains('refresh_token')),
            ),
          ),
        ),
      );
    },
  );

  test('unknown OAuth errors do not expose the response body', () async {
    FlutterSecureStorage.setMockInitialValues({
      'googleDrive.desktop.refresh.account': 'refresh',
    });
    final auth = GoogleDesktopAuth(
      clientId: 'id',
      clientSecret: 'desktop-credential',
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': 'private-error-code',
            'error_description': 'private-detail',
          }),
          400,
        ),
      ),
    );
    final account = (await auth.restore('account'))!;
    await expectLater(
      auth.accessToken(account),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'Google token refresh failed (HTTP 400). Reconnect in settings.',
        ),
      ),
    );
  });

  test('failed refresh does not remove the saved credential', () async {
    FlutterSecureStorage.setMockInitialValues({
      'googleDrive.desktop.refresh.account': 'refresh',
    });
    final auth = GoogleDesktopAuth(
      clientId: 'id',
      client: MockClient((_) async => http.Response('{}', 400)),
    );
    final account = (await auth.restore('account'))!;
    await expectLater(auth.accessToken(account), throwsStateError);
    expect(
      await const FlutterSecureStorage().read(
        key: 'googleDrive.desktop.refresh.account',
      ),
      'refresh',
    );
  });
}
