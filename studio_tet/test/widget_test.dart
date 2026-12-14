import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_tet/main.dart';
import 'package:studio_tet/services/auth_page.dart';
import 'package:studio_tet/services/auth_service.dart';
import 'package:studio_tet/services/da_nang_page.dart';
import 'package:studio_tet/services/hanoi_page.dart';
import 'package:studio_tet/services/home_page.dart';
import 'package:studio_tet/services/ho_chi_minh_page.dart';
import 'package:studio_tet/services/hue_page.dart';
import 'package:studio_tet/services/mien_tay_page.dart';
import 'package:studio_tet/services/photo_setup_page.dart';
import 'package:studio_tet/services/photo_upload_page.dart';
import 'package:studio_tet/services/photo_upload_plan.dart';
import 'package:studio_tet/services/photo_upload_service.dart';
import 'package:studio_tet/services/tay_bac_bo_page.dart';
import 'package:studio_tet/services/trang_up_anh_chon_tu_app.dart';

void main() {
  testWidgets('Gu AI auth screen renders login and switches modes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GuAiApp());

    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsWidgets);

    await tester.tap(find.text('Đăng ký').last);
    await tester.pumpAndSettle();

    expect(find.text('Tạo tài khoản Gu AI'), findsOneWidget);
    expect(find.text('Họ và tên'), findsOneWidget);
    expect(find.text('Tiếp tục với Google'), findsOneWidget);
  });

  testWidgets('auth submit validates credentials before sending a request', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const GuAiApp());

    await tester.tap(find.byKey(const Key('primaryAuthButton')));
    await tester.pump();

    expect(find.text('Vui lòng nhập email'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
  });

  testWidgets('home page shows all six requested locations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );

    expect(find.text('Chọn khu vực muốn tạo ảnh'), findsOneWidget);
    expect(find.text('Hà Nội'), findsOneWidget);
    expect(find.text('TP. Hồ Chí Minh'), findsOneWidget);
    expect(find.text('Đà Nẵng'), findsOneWidget);
    expect(find.text('Huế'), findsOneWidget);
    expect(find.text('Hội An'), findsNothing);
    expect(find.text('Miền Tây'), findsOneWidget);
    expect(find.text('Tây Bắc Bộ'), findsOneWidget);
  });

  testWidgets('Hanoi place opens its collection with the real collection ID', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );

    await tester.tap(find.byKey(const ValueKey('locationCard_0')));
    await tester.pumpAndSettle();

    expect(find.byType(HanoiPage), findsOneWidget);
    expect(find.text('Chọn địa điểm tại Hà Nội'), findsOneWidget);
    expect(find.text('Hàng Mã'), findsOneWidget);
    expect(find.text('Hồ Gươm'), findsOneWidget);
    expect(find.text('Phố Phùng Hưng'), findsOneWidget);
    expect(find.text('Thung lũng hoa'), findsOneWidget);
    expect(find.text('Vườn hoa Nhật Tân'), findsOneWidget);
    expect(find.text('Làng cổ Đường Lâm'), findsOneWidget);
    expect(find.text('Văn Miếu - Quốc Tử Giám'), findsOneWidget);

    final imagePaths = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as AssetImage).assetName)
        .toList();
    expect(imagePaths, [
      'assets/images/locations/Hanoi/hang_ma/hang_ma_dai_dien.png',
      'assets/images/locations/Hanoi/ho_guom/ho_guom_dai_dien.jpg',
      'assets/images/locations/Hanoi/phung_hung/phung_hung_dai_dien.jpg',
      'assets/images/locations/Hanoi/thung_lung_hoa/thung_lung_hoa_dai_dien.jpg',
      'assets/images/locations/Hanoi/vuon_hoa_nhat_tan/vuon_dao_nhat_tan_dai_dien.jpg',
      'assets/images/locations/Hanoi/lang_co_duong_lam/lang_co_duong_lam_dai_dien.jpg',
      'assets/images/locations/Hanoi/van_mieu_qtg/van_mieu_qtg_dai_dien.jpg',
    ]);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('hanoiPlaceCard_0')));
    await tester.pumpAndSettle();
    expect(find.byType(TrangUpAnhChonTuAppPage), findsOneWidget);
    expect(find.text('Bộ sưu tập · 7687811793376267540'), findsOneWidget);
    final lastCollectionImage = find.byKey(const Key('collectionImage_4'));
    await tester.scrollUntilVisible(
      lastCollectionImage,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(lastCollectionImage, findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('collectionBackButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hanoiBackButton')));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Ho Chi Minh card opens five locations with local images', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );

    await tester.tap(find.byKey(const ValueKey('locationCard_1')));
    await tester.pumpAndSettle();

    expect(find.byType(HoChiMinhPage), findsOneWidget);
    expect(find.text('Chọn địa điểm tại TP. Hồ Chí Minh'), findsOneWidget);
    expect(find.text('Hội hoa xuân Phú Mỹ Hưng'), findsOneWidget);
    expect(find.text('Chợ hoa Hồ Thị Kỷ'), findsOneWidget);
    expect(find.text('Công viên Tao Đàn'), findsOneWidget);
    expect(find.text('Đường hoa Nguyễn Huệ'), findsOneWidget);
    expect(find.text('Bến Bình Đông'), findsOneWidget);

    final imagePaths = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as AssetImage).assetName)
        .toList();
    expect(imagePaths, [
      'assets/images/locations/Ho_chi_minh/hoi_hoa_xuan_phu_my_hung/hoi_hoa_xuan_phu_my_hung_dai_dien.webp',
      'assets/images/locations/Ho_chi_minh/cho_hoa_ho_thi_ky/cho_hoa_ho_thi_ky_dai_dien.jpg',
      'assets/images/locations/Ho_chi_minh/cong_vien_tao_dan/cong_vien_tao_dan_dai_dien.webp',
      'assets/images/locations/Ho_chi_minh/duong_hoa_nguyen_hue/duong_hoa_nguyen_hue_dai_dien.webp',
      'assets/images/locations/Ho_chi_minh/ben_binh_dong/ben_binh_dong_dai_dien.jpg',
    ]);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('hoChiMinhPlaceCard_0')));
    await tester.pumpAndSettle();
    expect(find.text('Bộ sưu tập · hoi_hoa_xuan_phu_my_hung'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collectionBackButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hoChiMinhBackButton')));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Da Nang card opens four locations with local images', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );

    await tester.tap(find.byKey(const ValueKey('locationCard_2')));
    await tester.pumpAndSettle();

    expect(find.byType(DaNangPage), findsOneWidget);
    expect(find.text('Chọn địa điểm tại Đà Nẵng'), findsOneWidget);
    expect(find.text('Cầu Rồng'), findsOneWidget);
    expect(find.text('Cầu Tình Yêu'), findsOneWidget);
    expect(find.text('Chợ Hàn'), findsOneWidget);
    expect(find.text('Đường hoa Tết sông Hàn'), findsOneWidget);

    final imagePaths = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as AssetImage).assetName)
        .toList();
    expect(imagePaths, [
      'assets/images/locations/Da_nang/cau_rong/cau_rong_dai_dien.jpg',
      'assets/images/locations/Da_nang/cau_tinh_yeu/cau_tinh_yeu_dai_dien.webp',
      'assets/images/locations/Da_nang/cho_han/cho_han_dai_dien.jpg',
      'assets/images/locations/Da_nang/duong_hoa_tet_song_han/duong_hoa_tet_song_han_dai_dien.jpg',
    ]);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('daNangPlaceCard_0')));
    await tester.pumpAndSettle();
    expect(find.text('Bộ sưu tập · cau_rong'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collectionBackButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('daNangBackButton')));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Hue card opens five locations with exact local image paths', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );

    await tester.tap(find.byKey(const ValueKey('locationCard_3')));
    await tester.pumpAndSettle();

    expect(find.byType(HuePage), findsOneWidget);
    expect(find.text('Chọn địa điểm tại Huế'), findsOneWidget);
    expect(find.text('Sông Hương - Trường Tiền'), findsOneWidget);
    expect(find.text('Làng hương Thủy Xuân'), findsOneWidget);
    expect(find.text('Đại Nội Huế'), findsOneWidget);
    expect(find.text('Chợ Đông Ba'), findsOneWidget);
    expect(find.text('Cung An Định'), findsOneWidget);

    final imagePaths = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as AssetImage).assetName)
        .toList();
    expect(imagePaths, [
      'assets/images/locations/Hue/song_huong_truong_tien/song_huong_truong_tien_dai_dien.jpg',
      'assets/images/locations/Hue/lang_huong_thuy_xuan/lang_huong_thuy_xuan_dai_dien.jpg',
      'assets/images/locations/Hue/dai_noi_hue/dai_noi_hue_dai_dien.jpg',
      'assets/images/locations/Hue/cho_dong_ba/cho_dong_ba_dai_dien.webp',
      'assets/images/locations/Hue/an_dinh_palace/an_dinh_palace_dai_dien.webp',
    ]);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('huePlaceCard_0')));
    await tester.pumpAndSettle();
    expect(find.text('Bộ sưu tập · song_huong_truong_tien'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collectionBackButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hueBackButton')));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Mekong Delta card opens five locations with local images', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );

    final mienTayCard = find.byKey(const ValueKey('locationCard_4'));
    await tester.ensureVisible(mienTayCard);
    await tester.tap(mienTayCard);
    await tester.pumpAndSettle();

    expect(find.byType(MienTayPage), findsOneWidget);
    expect(find.text('Chọn địa điểm tại Miền Tây'), findsOneWidget);
    expect(find.text('Bến Ninh Kiều'), findsOneWidget);
    expect(find.text('Chợ nổi Cái Răng'), findsOneWidget);
    expect(find.text('Chùa Som Rong'), findsOneWidget);
    expect(find.text('Chùa Xiêm Cán'), findsOneWidget);
    expect(find.text('Làng hoa Sa Đéc'), findsOneWidget);

    final imagePaths = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as AssetImage).assetName)
        .toList();
    expect(imagePaths, [
      'assets/images/locations/Mien_tay/ben_ninh_kieu/ben_ninh_kieu_dai_dien.jpg',
      'assets/images/locations/Mien_tay/cho_noi_cai_rang/cho_noi_cai_rang_dai_dien.jpg',
      'assets/images/locations/Mien_tay/chua_som_rong/chua_som_rong_dai_dien.jpg',
      'assets/images/locations/Mien_tay/chua_xiem_can/chua_xiem_can_dai_dien.webp',
      'assets/images/locations/Mien_tay/lang_hoa_sa_dec/lang_hoa_sa_dec_dai_dien.jpg',
    ]);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('mienTayPlaceCard_0')));
    await tester.pumpAndSettle();
    expect(find.text('Bộ sưu tập · ben_ninh_kieu'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collectionBackButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mienTayBackButton')));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Northwest card opens five locations with exact image paths', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );

    final tayBacBoCard = find.byKey(const ValueKey('locationCard_5'));
    await tester.ensureVisible(tayBacBoCard);
    await tester.tap(tayBacBoCard);
    await tester.pumpAndSettle();

    expect(find.byType(TayBacBoPage), findsOneWidget);
    expect(find.text('Chọn địa điểm tại Tây Bắc Bộ'), findsOneWidget);
    expect(find.text('Tà Xùa'), findsOneWidget);
    expect(find.text('Làng Lô Lô Chải'), findsOneWidget);
    expect(find.text('Đồi chè trái tim'), findsOneWidget);
    expect(find.text('Bản Cát Cát'), findsOneWidget);
    expect(find.text('Chợ Bắc Hà'), findsOneWidget);

    final imagePaths = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as AssetImage).assetName)
        .toList();
    expect(imagePaths, [
      'assets/images/locations/Tay_bac_bo/ta_xua/ta_xua_dai_dien.jpg',
      'assets/images/locations/Tay_bac_bo/lang_lo_lo_chai/lang_lo_lo_chai_dai_dien.jpg',
      'assets/images/locations/Tay_bac_bo/doi_che_trai_tim/doi_che_trai_tim_dai_dien.jpg',
      'assets/images/locations/Tay_bac_bo/ban_cat_cat/ban_cat_cat_dai_dien.jpg',
      'assets/images/locations/Tay_bac_bo/cho_bac_ha/cho_bac_ha_dai_dien.jpg',
    ]);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('tayBacBoPlaceCard_0')));
    await tester.pumpAndSettle();
    expect(find.text('Bộ sưu tập · ta_xua'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collectionBackButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tayBacBoBackButton')));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('collection selection continues to the single upload page', (
    WidgetTester tester,
  ) async {
    const collection = AppImageCollection(
      id: '7687811793376267540',
      title: 'Hàng Mã',
      coverAsset: 'assets/images/locations/Hanoi/hang_ma/hang_ma_dai_dien.png',
      galleryAssets: [
        'assets/images/locations/Hanoi/hang_ma/7687811793376267540_img_01.jpg',
        'assets/images/locations/Hanoi/hang_ma/7687811793376267540_img_05.jpg',
      ],
    );

    await tester.pumpWidget(
      MaterialApp(home: TrangUpAnhChonTuAppPage(collection: collection)),
    );

    expect(find.text('Hàng Mã'), findsOneWidget);
    expect(find.text('Bộ sưu tập · 7687811793376267540'), findsOneWidget);
    expect(find.byKey(const Key('collectionImageGrid')), findsOneWidget);
    expect(find.byKey(const Key('collectionImage_0')), findsOneWidget);
    expect(find.byKey(const Key('collectionImage_1')), findsOneWidget);
    final continueButton = find.byKey(const Key('continueToPhotoUploadButton'));
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.tap(find.byKey(const Key('collectionImage_0')));
    await tester.pumpAndSettle();
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.byType(PhotoUploadPage), findsOneWidget);
    expect(find.text('Ảnh chân dung có mặt bạn'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('upload form shows the configured slots and uploads all images', (
    WidgetTester tester,
  ) async {
    var pickerCalls = 0;
    var uploadedCount = 0;
    final imageBytes = (await rootBundle.load('assets/images/app_icon.jpg'))
        .buffer
        .asUint8List();

    await tester.pumpWidget(
      MaterialApp(
        home: PhotoUploadPage(
          plan: PhotoUploadPlan.option2,
          userSession: const UserSession(
            userId: '42',
            cookieHeader: 'PHPSESSID=session-token',
          ),
          pickImage: (slotIndex) async {
            pickerCalls++;
            return XFile.fromData(imageBytes, name: 'image-$slotIndex.jpg');
          },
          uploadPhotos:
              ({
                required images,
                required imageLabels,
                required flowId,
                required userSession,
                collectionId,
              }) async {
                uploadedCount = images.length;
                expect(imageLabels, PhotoUploadPlan.option2.slotLabels);
                expect(flowId, 'option_2');
                expect(collectionId, isNull);
                return const PhotoUploadResult(
                  paths: ['uploads/42/one.jpg', 'uploads/42/two.jpg'],
                );
              },
        ),
      ),
    );

    expect(find.byKey(const ValueKey('uploadSlot_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('uploadSlot_1')), findsOneWidget);
    expect(find.textContaining('tối đa'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('uploadPhotosButton')))
          .onPressed,
      isNull,
    );

    await tester.tap(find.byKey(const ValueKey('photoUploadSlotTap_0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('photoUploadSlotTap_1')));
    await tester.pumpAndSettle();
    expect(pickerCalls, 2);

    await tester.tap(find.byKey(const Key('uploadPhotosButton')));
    await tester.pumpAndSettle();

    expect(uploadedCount, 2);
    expect(find.text('Đã tải lên 2 ảnh'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed image upload reports an error on the upload page', (
    WidgetTester tester,
  ) async {
    final imageBytes = (await rootBundle.load('assets/images/app_icon.jpg'))
        .buffer
        .asUint8List();

    await tester.pumpWidget(
      MaterialApp(
        home: PhotoUploadPage(
          plan: PhotoUploadPlan.option1,
          userSession: const UserSession(
            userId: '42',
            cookieHeader: 'PHPSESSID=session-token',
          ),
          pickImage: (_) async =>
              XFile.fromData(imageBytes, name: 'portrait.jpg'),
          uploadPhotos:
              ({
                required images,
                required imageLabels,
                required flowId,
                required userSession,
                collectionId,
              }) async {
                throw const PhotoUploadException('Upload rejected');
              },
        ),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('photoUploadSlotTap_0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('uploadPhotosButton')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Upload rejected'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('photo setup shows five selectable upload options', (
    WidgetTester tester,
  ) async {
    const optionLabels = [
      'Đăng 1 ảnh chân dung của bạn + chọn ảnh người mẫu có sẵn của app đã có nền',
      'Đăng 2 ảnh của bạn gồm ảnh chân dung + ảnh có phong cảnh (không người mẫu)',
      'Đăng 2 ảnh của bạn gồm ảnh chân dung + ảnh có phong cảnh đích kèm người mẫu',
      'Đăng 2 ảnh của bạn gồm ảnh chân dung + ảnh người mẫu (chưa được ghép bối cảnh) + chọn ảnh nền có sẵn của app',
      'Đăng 3 ảnh của bạn: gồm ảnh chân dung của bạn + ảnh người mẫu (chưa được ghép bối cảnh) + ảnh nền',
    ];

    await tester.pumpWidget(MaterialApp(home: const PhotoSetupPage()));

    expect(find.text('Bước 1/3'), findsOneWidget);
    final optionsList = find.byType(Scrollable).last;
    for (var index = 0; index < optionLabels.length; index++) {
      if (index > 0) {
        await tester.scrollUntilVisible(
          find.byKey(ValueKey('photoOption_$index')),
          240,
          scrollable: optionsList,
        );
      }
      expect(find.byKey(ValueKey('photoOption_$index')), findsOneWidget);
      expect(find.text(optionLabels[index]), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('photoOption_4')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
  });

  testWidgets('photo setup continues to location selection', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: const PhotoSetupPage()));

    await tester.tap(find.byKey(const Key('photoSetupContinueButton')));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(
      tester.widget<HomePage>(find.byType(HomePage)).uploadPlan.id,
      'option_1',
    );
    expect(find.text('Chọn khu vực muốn tạo ảnh'), findsOneWidget);

    await tester.tap(find.byKey(const Key('homeBackButton')));
    await tester.pumpAndSettle();

    expect(find.byType(PhotoSetupPage), findsOneWidget);
    expect(find.text('Bước 1/3'), findsOneWidget);
  });

  testWidgets('options 2, 3, and 5 open one upload page with fixed slots', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const cases = [
      (optionIndex: 1, flowId: 'option_2', slotCount: 2),
      (optionIndex: 2, flowId: 'option_3', slotCount: 2),
      (optionIndex: 4, flowId: 'option_5', slotCount: 3),
    ];

    for (final testCase in cases) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(testCase.flowId),
          home: const PhotoSetupPage(),
        ),
      );
      await tester.pumpAndSettle();
      final option = find.byKey(
        ValueKey('photoOption_${testCase.optionIndex}'),
      );
      await tester.tap(option);
      await tester.tap(find.byKey(const Key('photoSetupContinueButton')));
      await tester.pumpAndSettle();

      final page = tester.widget<PhotoUploadPage>(find.byType(PhotoUploadPage));
      expect(page.plan.id, testCase.flowId);
      expect(page.plan.slotLabels.length, testCase.slotCount);
      expect(find.byKey(const ValueKey('uploadSlot_0')), findsOneWidget);
      if (testCase.slotCount == 3) {
        expect(find.byKey(const ValueKey('uploadSlot_2')), findsOneWidget);
      }
    }
  });

  testWidgets(
    'option 4 keeps location flow and opens two labeled upload slots',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(home: const PhotoSetupPage()));
      await tester.pumpAndSettle();
      final option = find.byKey(const ValueKey('photoOption_3'));
      await tester.tap(option);
      await tester.tap(find.byKey(const Key('photoSetupContinueButton')));
      await tester.pumpAndSettle();

      final home = tester.widget<HomePage>(find.byType(HomePage));
      expect(home.uploadPlan.id, 'option_4');

      await tester.tap(find.byKey(const ValueKey('locationCard_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('hanoiPlaceCard_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('collectionImage_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('continueToPhotoUploadButton')));
      await tester.pumpAndSettle();

      final uploadPage = tester.widget<PhotoUploadPage>(
        find.byType(PhotoUploadPage),
      );
      expect(uploadPage.plan.id, 'option_4');
      expect(uploadPage.plan.slotLabels, [
        'Ảnh chân dung có mặt bạn',
        'Ảnh người mẫu theo dáng đích (chưa có phong cảnh)',
      ]);
    },
  );

  testWidgets('location cards use their named local image assets', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );
    await tester.pumpAndSettle();

    final imagePaths = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as AssetImage).assetName)
        .toList();

    expect(imagePaths, [
      'assets/images/locations/khung_hanoi_collection.jpg',
      'assets/images/locations/khung_ho_chi_minh_collection.jpg',
      'assets/images/locations/khung_da_nang_collection.jpg',
      'assets/images/locations/khung_hue_collection.jpg',
      'assets/images/locations/Mien_tay/cho_noi_cai_rang/cho_noi_cai_rang_dai_dien.jpg',
      'assets/images/locations/khung_tay_bac_bo_collection.jpg',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home content is centered on desktop', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );

    final columnRect = tester.getRect(
      find.byKey(const Key('homeContentColumn')),
    );
    expect(columnRect.width, 560);
    expect(columnRect.center.dx, closeTo(400, 0.1));
  });

  testWidgets('narrow home layout keeps two columns and long label visible', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: ThemeData(useMaterial3: true), home: const HomePage()),
    );

    final haNoiRect = tester.getRect(
      find.byKey(const ValueKey('locationCard_0')),
    );
    final hoChiMinhRect = tester.getRect(
      find.byKey(const ValueKey('locationCard_1')),
    );
    final daNangRect = tester.getRect(
      find.byKey(const ValueKey('locationCard_2')),
    );
    final hueRect = tester.getRect(
      find.byKey(const ValueKey('locationCard_3')),
    );
    final daLatRect = tester.getRect(
      find.byKey(const ValueKey('locationCard_4')),
    );

    expect(haNoiRect.left, lessThan(hoChiMinhRect.left));
    expect(daNangRect.left, lessThan(hueRect.left));
    expect(daLatRect.left, closeTo(haNoiRect.left, 0.1));
    expect(daLatRect.top, greaterThan(hueRect.bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('successful login opens photo setup', (
    WidgetTester tester,
  ) async {
    final service = AuthService(
      client: MockClient((request) async {
        return http.Response(
          '{"success": true, "message": "Login successful", "user": {"id": 42}}',
          200,
          headers: const {
            'content-type': 'application/json',
            'set-cookie': 'PHPSESSID=session-token; path=/',
          },
        );
      }),
    );

    await tester.pumpWidget(MaterialApp(home: AuthPage(authService: service)));

    await tester.enterText(
      find.byKey(const Key('emailField')),
      'person@example.com',
    );
    await tester.enterText(find.byKey(const Key('passwordField')), 'secret123');
    await tester.tap(find.byKey(const Key('primaryAuthButton')));
    await tester.pumpAndSettle();

    expect(find.byType(PhotoSetupPage), findsOneWidget);
    expect(find.text('Bước 1/3'), findsOneWidget);
    final photoSetup = tester.widget<PhotoSetupPage>(
      find.byType(PhotoSetupPage),
    );
    expect(photoSetup.userSession?.userId, '42');
    expect(photoSetup.userSession?.cookieHeader, 'PHPSESSID=session-token');
  });

  testWidgets('successful registration remains on login screen', (
    WidgetTester tester,
  ) async {
    final service = AuthService(
      client: MockClient((request) async {
        return http.Response(
          '{"success": true, "message": "Registration successful"}',
          200,
          headers: const {'content-type': 'application/json'},
        );
      }),
    );

    await tester.pumpWidget(MaterialApp(home: AuthPage(authService: service)));

    await tester.tap(find.text('Đăng ký').last);
    await tester.pump();
    await tester.enterText(find.byKey(const Key('nameField')), 'Nguyen An');
    await tester.enterText(
      find.byKey(const Key('emailField')),
      'person@example.com',
    );
    await tester.enterText(find.byKey(const Key('passwordField')), 'secret123');
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.byKey(const Key('primaryAuthButton')));
    await tester.pumpAndSettle();

    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    expect(find.text('Tạo tài khoản Gu AI'), findsNothing);
  });
}
