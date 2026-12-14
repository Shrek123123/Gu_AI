import 'dart:async';
import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'auth_http_client_factory.dart'
    if (dart.library.js_interop) 'auth_http_client_factory_web.dart'
    as client_factory;
import 'auth_service.dart';

class PhotoUploadService {
  PhotoUploadService({http.Client? client})
    : _client = client ?? client_factory.createClient();

  final http.Client _client;

  Future<PhotoUploadResult> uploadPhotos({
    required List<XFile> images,
    required List<String> imageLabels,
    required String flowId,
    required UserSession userSession,
    String? collectionId,
  }) async {
    const imageCounts = {
      'option_1': 1,
      'option_2': 2,
      'option_3': 2,
      'option_4': 2,
      'option_5': 3,
    };
    if (!imageCounts.containsKey(flowId) ||
        images.length != imageCounts[flowId] ||
        images.length != imageLabels.length) {
      throw const PhotoUploadException('Thông tin ảnh tải lên không hợp lệ.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('${AuthService.baseUrl}/upload_photos.php'),
    );
    final cookieHeader = userSession.cookieHeader;
    if (!kIsWeb && cookieHeader != null) {
      request.headers['Cookie'] = cookieHeader;
    }
    request.headers['Accept'] = 'application/json';
    request.fields['flow_id'] = flowId;
    request.fields['image_limit'] = '${images.length}';
    request.fields['image_labels'] = jsonEncode(imageLabels);
    if (collectionId != null) request.fields['collection_id'] = collectionId;

    for (final image in images) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'images[]',
          await image.readAsBytes(),
          filename: image.name.isEmpty ? 'image.jpg' : image.name,
        ),
      );
    }

    late final http.StreamedResponse streamedResponse;
    try {
      streamedResponse = await _client
          .send(request)
          .timeout(const Duration(seconds: 45));
    } on http.ClientException {
      throw const PhotoUploadException(
        'Không thể kết nối máy chủ để tải ảnh lên.',
      );
    } on TimeoutException {
      throw const PhotoUploadException(
        'Tải ảnh lên quá thời gian. Vui lòng thử lại.',
      );
    }

    late final http.Response response;
    try {
      response = await http.Response.fromStream(streamedResponse)
          .timeout(const Duration(seconds: 15));
    } on http.ClientException {
      throw const PhotoUploadException(
        'Kết nối bị gián đoạn khi nhận kết quả tải ảnh lên.',
      );
    } on TimeoutException {
      throw const PhotoUploadException(
        'Máy chủ không phản hồi sau khi nhận ảnh tải lên.',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(
        utf8.decode(response.bodyBytes, allowMalformed: true),
      );
    } on FormatException {
      throw PhotoUploadException(
        'Máy chủ trả về dữ liệu không hợp lệ (HTTP ${response.statusCode}).',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw PhotoUploadException(
        'Phản hồi tải ảnh lên không đúng định dạng (HTTP ${response.statusCode}).',
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      final message = decoded['message'];
      throw PhotoUploadException(
        message is String
            ? message
            : 'Không thể tải ảnh lên (HTTP ${response.statusCode}).',
      );
    }

    final paths = decoded['images'];
    if (paths is! List ||
        paths.length != images.length ||
        paths.any((path) => path is! String || path.isEmpty)) {
      throw const PhotoUploadException(
        'Máy chủ không trả đủ đường dẫn cho các ảnh đã tải lên.',
      );
    }

    return PhotoUploadResult(paths: List<String>.from(paths));
  }

  void close() => _client.close();
}

class PhotoUploadResult {
  const PhotoUploadResult({required this.paths});

  final List<String> paths;
}

class PhotoUploadException implements Exception {
  const PhotoUploadException(this.message);

  final String message;
}
