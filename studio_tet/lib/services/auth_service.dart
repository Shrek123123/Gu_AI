import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthService {
  AuthService({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'http://10.0.2.2/gu_ai_api';
  final http.Client _client;

  Future<AuthResult> login({
    required String email,
    required String password,
  }) {
    return _post(
      'login.php',
      {'email': email.trim(), 'password': password},
      successMessage: 'Đăng nhập thành công.',
    );
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _post(
      'register.php',
      {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      },
      successMessage: 'Đăng ký thành công. Bạn có thể đăng nhập.',
    );
  }

  Future<AuthResult> _post(
    String endpoint,
    Map<String, String> payload, {
    required String successMessage,
  }) async {
    late final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$_baseUrl/$endpoint'),
            headers: const {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw const AuthServiceException(
        'Không thể kết nối máy chủ. Hãy kiểm tra Apache/XAMPP và địa chỉ API.',
      );
    } on TimeoutException {
      throw const AuthServiceException(
        'Máy chủ phản hồi quá lâu. Vui lòng thử lại.',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const AuthServiceException(
        'Máy chủ trả về dữ liệu không hợp lệ.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const AuthServiceException(
        'Máy chủ trả về dữ liệu không hợp lệ.',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw AuthServiceException(
        _errorMessage(
          response.statusCode,
          decoded['message'] is String ? decoded['message'] as String : null,
        ),
      );
    }

    return AuthResult(message: successMessage);
  }

  String _errorMessage(int statusCode, String? serverMessage) {
    if (statusCode == 400) {
      return 'Thông tin đăng ký không hợp lệ. Mật khẩu cần ít nhất 8 ký tự.';
    }
    if (statusCode == 401) return 'Email hoặc mật khẩu không chính xác.';
    if (statusCode == 409) return 'Email này đã được đăng ký.';
    if (statusCode >= 500) {
      return 'Lỗi máy chủ hoặc kết nối cơ sở dữ liệu.';
    }
    if (serverMessage != null && serverMessage.trim().isNotEmpty) {
      return serverMessage;
    }
    return 'Yêu cầu thất bại (HTTP $statusCode).';
  }

  void close() => _client.close();
}

class AuthResult {
  const AuthResult({required this.message});

  final String message;
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;
}
