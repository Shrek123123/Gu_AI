import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'da_nang_page.dart';
import 'hanoi_page.dart';
import 'ho_chi_minh_page.dart';
import 'hue_page.dart';
import 'mien_tay_page.dart';
import 'photo_upload_plan.dart';
import 'tay_bac_bo_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    this.userSession,
    this.uploadPlan = PhotoUploadPlan.option1,
  });

  final UserSession? userSession;
  final PhotoUploadPlan uploadPlan;

  static const _locations = <({String title, String imageAsset})>[
    (
      title: 'Hà Nội',
      imageAsset: 'assets/images/locations/khung_hanoi_collection.jpg',
    ),
    (
      title: 'TP. Hồ Chí Minh',
      imageAsset: 'assets/images/locations/khung_ho_chi_minh_collection.jpg',
    ),
    (
      title: 'Đà Nẵng',
      imageAsset: 'assets/images/locations/khung_da_nang_collection.jpg',
    ),
    (
      title: 'Huế',
      imageAsset: 'assets/images/locations/khung_hue_collection.jpg',
    ),
    (
      title: 'Miền Tây',
      imageAsset: 'assets/images/locations/Mien_tay/cho_noi_cai_rang/cho_noi_cai_rang_dai_dien.jpg',
    ),
    (
      title: 'Tây Bắc Bộ',
      imageAsset: 'assets/images/locations/khung_tay_bac_bo_collection.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              key: const Key('homeContentColumn'),
              constraints: const BoxConstraints(maxWidth: 560),
              child: SizedBox(
                width: double.infinity,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth = (constraints.maxWidth - 12) / 2;
                    final cardHeight = cardWidth < 150 ? 190.0 : 220.0;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            key: const Key('homeBackButton'),
                            tooltip: 'Quay lại',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 18,
                            ),
                          ),
                        ),
                        Text(
                          'Chọn khu vực muốn tạo ảnh',
                          style: textTheme.headlineMedium?.copyWith(
                            color: const Color(0xFF3A1E24),
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 22),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _locations.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: cardHeight,
                              ),
                          itemBuilder: (context, index) {
                            return _LocationCard(
                              key: ValueKey('locationCard_$index'),
                              title: _locations[index].title,
                              imageAsset: _locations[index].imageAsset,
                              cardWidth: cardWidth,
                              onTap: switch (_locations[index].title) {
                                'Hà Nội' => () {
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => HanoiPage(
                                        userSession: userSession,
                                        uploadPlan: uploadPlan,
                                      ),
                                    ),
                                  );
                                },
                                'TP. Hồ Chí Minh' => () {
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => HoChiMinhPage(
                                        userSession: userSession,
                                        uploadPlan: uploadPlan,
                                      ),
                                    ),
                                  );
                                },
                                'Đà Nẵng' => () {
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => DaNangPage(
                                        userSession: userSession,
                                        uploadPlan: uploadPlan,
                                      ),
                                    ),
                                  );
                                },
                                'Huế' => () {
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => HuePage(
                                        userSession: userSession,
                                        uploadPlan: uploadPlan,
                                      ),
                                    ),
                                  );
                                },
                                'Miền Tây' => () {
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => MienTayPage(
                                        userSession: userSession,
                                        uploadPlan: uploadPlan,
                                      ),
                                    ),
                                  );
                                },
                                'Tây Bắc Bộ' => () {
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => TayBacBoPage(
                                        userSession: userSession,
                                        uploadPlan: uploadPlan,
                                      ),
                                    ),
                                  );
                                },
                                _ => null,
                              },
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    super.key,
    required this.title,
    required this.imageAsset,
    required this.cardWidth,
    this.onTap,
  });

  final String title;
  final String imageAsset;
  final double cardWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final imageHeight = cardWidth < 150 ? 138.0 : 168.0;

    return Semantics(
      label: title,
      button: onTap != null,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE1D3C5)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F7A5141),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: imageHeight,
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2E6D8),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: const Color(0xFFE1D3C5),
                      width: 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      imageAsset,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return CustomPaint(painter: _EmptyImagePainter());
                      },
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF3A1E24),
                        fontSize: 15,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyImagePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xFFD6C4B2)
      ..strokeWidth = 1.2;

    final inset = 18.0;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      line..style = PaintingStyle.stroke,
    );

    final iconPaint = Paint()
      ..color = const Color(0xFFC7B7A7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final iconRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 38,
      height: 28,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(iconRect, const Radius.circular(5)),
      iconPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
