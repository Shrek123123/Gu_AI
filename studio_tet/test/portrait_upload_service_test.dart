import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studio_tet/services/auth_service.dart';
import 'package:studio_tet/services/portrait_upload_service.dart';

void main() {
  test('uploads the portrait with the authenticated PHP session', () async {
    final service = PortraitUploadService(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          '${AuthService.baseUrl}/upload_portrait.php',
        );
        expect(request.headers['cookie'], 'PHPSESSID=session-token');
        expect(
          request.headers['content-type'],
          startsWith('multipart/form-data; boundary='),
        );
        expect(request.body, contains('name="collection_id"'));
        expect(request.body, contains('collection-123'));
        expect(request.body, contains('name="portrait"'));
        expect(request.body, contains('portrait.jpg'));
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Portrait uploaded successfully',
            'image': {'path': 'uploads/42/portrait.jpg'},
          }),
          201,
        );
      }),
    );

    final result = await service.uploadPortrait(
      XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'portrait.jpg'),
      userSession: const UserSession(
        userId: '42',
        cookieHeader: 'PHPSESSID=session-token',
      ),
      collectionId: 'collection-123',
    );

    expect(result.path, 'uploads/42/portrait.jpg');
    service.close();
  });

  test('lets the browser attach its managed PHP session cookie', () async {
    final service = PortraitUploadService(
      client: MockClient((request) async {
        expect(request.headers.containsKey('cookie'), isFalse);
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Portrait uploaded successfully',
            'image': {'path': 'uploads/42/portrait.jpg'},
          }),
          201,
        );
      }),
    );

    final result = await service.uploadPortrait(
      XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'portrait.jpg'),
      userSession: const UserSession(userId: '42', cookieHeader: null),
      collectionId: 'collection-123',
    );

    expect(result.path, 'uploads/42/portrait.jpg');
    service.close();
  });
}
