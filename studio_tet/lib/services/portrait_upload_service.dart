import 'dart:async';
import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

class PortraitUploadService {
  PortraitUploadService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  Future<PortraitUploadResult> uploadPortrait(
    XFile image, {
    required UserSession userSession,
    required String collectionId,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AuthService.baseUrl}/upload_portrait.php'),
    );
    final cookieHeader = userSession.cookieHeader;
    if (cookieHeader != null) request.headers['Cookie'] = cookieHeader;
    request.headers['Accept'] = 'application/json';
    request.fields['collection_id'] = collectionId;

    request.files.add(
      http.MultipartFile.fromBytes(
        'portrait',
        await image.readAsBytes(),
        filename: image.name.isEmpty ? 'portrait.jpg' : image.name,
      ),
    );

    late final http.StreamedResponse streamedResponse;
    try {
      streamedResponse = await _client
          .send(request)
          .timeout(const Duration(seconds: 45));
    } on http.ClientException {
      throw const PortraitUploadException(
        'Không thể kết nối máy chủ để tải ảnh lên.',
      );
    } on TimeoutException {
      throw const PortraitUploadException(
        'Tải ảnh lên quá thời gian. Vui lòng thử lại.',
      );
    }

    late final http.Response response;
    try {
      response = await http.Response.fromStream(streamedResponse)
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw const PortraitUploadException(
        'Kết nối bị gián đoạn khi nhận kết quả tải ảnh lên.',
      );
    } on TimeoutException {
      throw const PortraitUploadException(
        'Máy chủ không phản hồi sau khi nhận ảnh tải lên.',
      );
    }
    final responseBody = utf8.decode(response.bodyBytes, allowMalformed: true);

    dynamic decoded;
    try {
      decoded = jsonDecode(responseBody);
    } on FormatException {
      throw PortraitUploadException(
        'Máy chủ trả về dữ liệu không hợp lệ khi tải ảnh lên '
        '(HTTP ${response.statusCode}).',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw PortraitUploadException(
        'Phản hồi tải ảnh lên không đúng định dạng (HTTP ${response.statusCode}).',
      );
    }

    final message = decoded['message'] is String
        ? decoded['message'] as String
        : 'Không thể tải ảnh lên (HTTP ${response.statusCode}).';
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw PortraitUploadException(message);
    }

    final imageData = decoded['image'];
    final path = imageData is Map<String, dynamic> ? imageData['path'] : null;
    if (path is! String || path.isEmpty) {
      throw const PortraitUploadException(
        'Máy chủ xác nhận tải ảnh nhưng không trả về đường dẫn ảnh.',
      );
    }

    return PortraitUploadResult(path: path);
  }

  void close() => _client.close();
}

class PortraitUploadResult {
  const PortraitUploadResult({required this.path});

  final String path;
}

class PortraitUploadException implements Exception {
  const PortraitUploadException(this.message);

  final String message;
}
