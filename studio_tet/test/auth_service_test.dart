import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studio_tet/services/auth_service.dart';

void main() {
  test('login posts email and password to the PHP endpoint', () async {
    final service = AuthService(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'http://10.0.2.2/gu_ai_api/login.php');
        expect(request.headers['content-type'], contains('application/json'));
        expect(jsonDecode(request.body), {
          'email': 'person@example.com',
          'password': 'secret123',
        });
        return http.Response(
          jsonEncode({'success': true, 'message': 'Login successful'}),
          200,
        );
      }),
    );

    final result = await service.login(
      email: ' person@example.com ',
      password: 'secret123',
    );

    expect(result.message, 'Đăng nhập thành công.');
    service.close();
  });

  test('registration reports duplicate email from the PHP endpoint', () async {
    final service = AuthService(
      client: MockClient((request) async {
        expect(request.url.path, '/gu_ai_api/register.php');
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
          'Email này đã được đăng ký.',
        ),
      ),
    );
    service.close();
  });
}
