import 'dart:convert';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studio_tet/services/auth_service.dart';
import 'package:studio_tet/services/photo_upload_plan.dart';
import 'package:studio_tet/services/photo_upload_service.dart';

void main() {
  const session = UserSession(
    userId: '42',
    cookieHeader: 'PHPSESSID=session-token',
  );

  test('uploads the selected plan slots as one request', () async {
    final service = PhotoUploadService(
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(
          request.url.toString(),
          '${AuthService.baseUrl}/upload_photos.php',
        );
        expect(request.headers['cookie'], 'PHPSESSID=session-token');
        expect(request.body, contains('name="flow_id"'));
        expect(request.body, contains('option_2'));
        expect(request.body, contains('name="image_limit"'));
        expect(request.body, contains('name="images[]"'));
        expect(
          RegExp('name="images\\[\\]"').allMatches(request.body).length,
          2,
        );
        expect(request.body, contains('Ảnh phong cảnh'));
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Images uploaded successfully',
            'images': ['uploads/42/one.jpg', 'uploads/42/two.jpg'],
          }),
          201,
        );
      }),
    );

    final result = await service.uploadPhotos(
      images: [
        XFile.fromData(Uint8List.fromList([1, 2]), name: 'portrait.jpg'),
        XFile.fromData(Uint8List.fromList([3, 4]), name: 'landscape.jpg'),
      ],
      imageLabels: PhotoUploadPlan.option2.slotLabels,
      flowId: PhotoUploadPlan.option2.id,
      userSession: session,
    );

    expect(result.paths, ['uploads/42/one.jpg', 'uploads/42/two.jpg']);
    service.close();
  });

  test('rejects uploads that do not match a configured flow', () async {
    var requestSent = false;
    final service = PhotoUploadService(
      client: MockClient((_) async {
        requestSent = true;
        return http.Response('{}', 200);
      }),
    );

    await expectLater(
      service.uploadPhotos(
        images: [
          XFile.fromData(Uint8List.fromList([1]), name: 'one.jpg'),
          XFile.fromData(Uint8List.fromList([2]), name: 'two.jpg'),
        ],
        imageLabels: PhotoUploadPlan.option1.slotLabels,
        flowId: PhotoUploadPlan.option1.id,
        userSession: session,
      ),
      throwsA(isA<PhotoUploadException>()),
    );

    expect(requestSent, isFalse);
    service.close();
  });
}
