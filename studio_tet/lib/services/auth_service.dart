import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'auth_http_client_factory.dart'
    if (dart.library.js_interop) 'auth_http_client_factory_web.dart'
    as client_factory;

class AuthService {
  AuthService({http.Client? client, bool? browserManagedCookies})
    : _client = client ?? client_factory.createClient(),
      _browserManagedCookies = browserManagedCookies ?? kIsWeb;

  static String get baseUrl {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return 'http://localhost/AI_Studio/gu_ai_api';
    }
    return 'http://10.0.2.2/AI_Studio/gu_ai_api';
  }

  final http.Client _client;
  final bool _browserManagedCookies;

  Future<AuthResult> login({required String email, required String password}) {
    return _post(
      'login.php',
      {'email': email.trim(), 'password': password},
      successMessage: 'Đăng nhập thành công.',
      createSession: true,
    );
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _post('register.php', {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    }, successMessage: 'Đăng ký thành công. Bạn có thể đăng nhập.');
  }

  Future<AuthResult> _post(
    String endpoint,
    Map<String, String> payload, {
    required String successMessage,
    bool createSession = false,
  }) async {
    late final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('$baseUrl/$endpoint'),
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

    final responseBody = utf8.decode(response.bodyBytes, allowMalformed: true);
    dynamic decoded;
    try {
      decoded = jsonDecode(responseBody);
    } on FormatException {
      throw AuthServiceException(
        _invalidResponseMessage(
          response,
          responseBody,
          endpoint: endpoint,
          reason: 'Phản hồi không thể phân tích thành JSON.',
        ),
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw AuthServiceException(
        _invalidResponseMessage(
          response,
          responseBody,
          endpoint: endpoint,
          reason: 'JSON phải là object có trường success dạng boolean.',
        ),
      );
    }

    if (decoded['success'] is! bool) {
      throw AuthServiceException(
        _invalidResponseMessage(
          response,
          responseBody,
          endpoint: endpoint,
          reason: 'Phản hồi JSON thiếu trường success dạng boolean.',
        ),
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

    UserSession? userSession;
    if (createSession) {
      final user = decoded['user'];
      final rawId = user is Map<String, dynamic> ? user['id'] : null;
      final userId = rawId is int
          ? '$rawId'
          : rawId is String
          ? rawId
          : null;
      final cookie = _sessionCookie(response.headers['set-cookie']);
      if (userId == null ||
          !RegExp(r'^\d+$').hasMatch(userId) ||
          (!_browserManagedCookies && cookie == null)) {
        throw AuthServiceException(
          _invalidResponseMessage(
            response,
            responseBody,
            endpoint: endpoint,
            reason: 'Đăng nhập thành công nhưng thiếu user ID hoặc phiên PHP.',
          ),
        );
      }
      userSession = UserSession(userId: userId, cookieHeader: cookie);
    }

    return AuthResult(message: successMessage, userSession: userSession);
  }

  String? _sessionCookie(String? setCookieHeader) {
    if (setCookieHeader == null) return null;
    final cookie = setCookieHeader.split(';').first.trim();
    if (!cookie.startsWith('PHPSESSID=')) return null;
    if (cookie.substring('PHPSESSID='.length).isEmpty) return null;
    return cookie;
  }

  String _errorMessage(int statusCode, String? serverMessage) {
    final detail = serverMessage?.trim();

    String withServerDetail(String message) {
      if (detail == null || detail.isEmpty) return message;
      return '$message\n\nChi tiết từ máy chủ: $detail';
    }

    if (statusCode == 400) {
      return withServerDetail(
        'Thông tin đăng ký không hợp lệ. Mật khẩu cần ít nhất 8 ký tự.',
      );
    }
    if (statusCode == 401) {
      return withServerDetail('Email hoặc mật khẩu không chính xác.');
    }
    if (statusCode == 409) {
      return withServerDetail('Email này đã được đăng ký.');
    }
    if (statusCode >= 500) {
      return detail == null || detail.isEmpty
          ? 'Lỗi máy chủ hoặc kết nối cơ sở dữ liệu (HTTP $statusCode).'
          : 'Lỗi máy chủ (HTTP $statusCode): $detail';
    }
    if (detail != null && detail.isNotEmpty) {
      return 'HTTP $statusCode: $detail';
    }
    return 'Yêu cầu thất bại (HTTP $statusCode).';
  }

  String _invalidResponseMessage(
    http.Response response,
    String body, {
    required String endpoint,
    required String reason,
  }) {
    final contentType = response.headers['content-type'] ?? 'không có';
    final displayedBody = body.isEmpty
        ? '(response body rỗng)'
        : body.length > 4000
        ? '${body.substring(0, 4000)}\n… (phản hồi đã được rút gọn ở 4000 ký tự)'
        : body;

    return 'Máy chủ trả về dữ liệu không hợp lệ.\n'
        'Chi tiết: $reason\n'
        'Endpoint: $baseUrl/$endpoint\n'
        'HTTP ${response.statusCode}\n'
        'Content-Type: $contentType\n\n'
        'Phản hồi gốc từ máy chủ:\n$displayedBody';
  }

  void close() => _client.close();
}

class AuthResult {
  const AuthResult({required this.message, this.userSession});

  final String message;
  final UserSession? userSession;
}

class UserSession {
  const UserSession({required this.userId, required this.cookieHeader});

  final String userId;
  final String? cookieHeader;
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;
}
