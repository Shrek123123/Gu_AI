import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studio_tet/services/auth_service.dart';

void main() {
  test(
    'API host uses localhost on desktop and the emulator bridge on Android',
    () {
      final previousPlatform = debugDefaultTargetPlatformOverride;
      addTearDown(() => debugDefaultTargetPlatformOverride = previousPlatform);

      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(AuthService.baseUrl, 'http://localhost/AI_Studio/gu_ai_api');

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(AuthService.baseUrl, 'http://10.0.2.2/AI_Studio/gu_ai_api');
    },
  );

  test('login posts email and password to the PHP endpoint', () async {
    final service = AuthService(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), '${AuthService.baseUrl}/login.php');
        expect(request.headers['content-type'], contains('application/json'));
        expect(jsonDecode(request.body), {
          'email': 'person@example.com',
          'password': 'secret123',
        });
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Login successful',
            'user': {'id': 42},
          }),
          200,
          headers: const {'set-cookie': 'PHPSESSID=session-token; path=/'},
        );
      }),
    );

    final result = await service.login(
      email: ' person@example.com ',
      password: 'secret123',
    );

    expect(result.message, 'Đăng nhập thành công.');
    expect(result.userSession?.userId, '42');
    expect(result.userSession?.cookieHeader, 'PHPSESSID=session-token');
    service.close();
  });

  test(
    'login rejects a success response without an authenticated session',
    () async {
      final service = AuthService(
        client: MockClient((_) async {
          return http.Response(
            jsonEncode({
              'success': true,
              'user': {'id': 42},
            }),
            200,
          );
        }),
      );

      await expectLater(
        service.login(email: 'person@example.com', password: 'secret123'),
        throwsA(
          isA<AuthServiceException>().having(
            (error) => error.message,
            'message',
            contains('thiếu user ID hoặc phiên PHP'),
          ),
        ),
      );
      service.close();
    },
  );

  test('web login accepts a session cookie managed by the browser', () async {
    final service = AuthService(
      browserManagedCookies: true,
      client: MockClient((_) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Login successful',
            'user': {'id': 42},
          }),
          200,
        );
      }),
    );

    final result = await service.login(
      email: 'person@example.com',
      password: 'secret123',
    );

    expect(result.userSession?.userId, '42');
    expect(result.userSession?.cookieHeader, isNull);
    service.close();
  });

  test('registration reports duplicate email from the PHP endpoint', () async {
    final service = AuthService(
      client: MockClient((request) async {
        expect(request.url.path, '/AI_Studio/gu_ai_api/register.php');
        expect(jsonDecode(request.body), {
          'name': 'Nguyen An',
          'email': 'person@example.com',
          'password': 'secret123',
        });
        return http.Response(
          jsonEncode({'success': false, 'message': 'Email already exists'}),
          409,
        );
      }),
    );

    await expectLater(
      service.register(
        name: ' Nguyen An ',
        email: 'person@example.com',
        password: 'secret123',
      ),
      throwsA(
        isA<AuthServiceException>().having(
          (error) => error.message,
          'message',
          allOf(
            contains('Email này đã được đăng ký.'),
            contains('Email already exists'),
          ),
        ),
      ),
    );
    service.close();
  });

  test('invalid API response includes status and response body', () async {
    final service = AuthService(
      client: MockClient((_) async {
        return http.Response(
          '<br />Warning: PDOException: Unknown database gu_ai',
          500,
          headers: const {'content-type': 'text/html; charset=UTF-8'},
        );
      }),
    );

    await expectLater(
      service.register(
        name: 'Nguyen An',
        email: 'person@example.com',
        password: 'secret123',
      ),
      throwsA(
        isA<AuthServiceException>()
            .having((error) => error.message, 'message', contains('HTTP 500'))
            .having(
              (error) => error.message,
              'message',
              contains('Warning: PDOException: Unknown database gu_ai'),
            )
            .having(
              (error) => error.message,
              'message',
              contains('register.php'),
            )
            .having((error) => error.message, 'message', contains('text/html')),
      ),
    );
    service.close();
  });
}
