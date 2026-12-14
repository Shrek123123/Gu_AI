import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'photo_upload_plan.dart';
import 'trang_up_anh_chon_tu_app.dart';

class HoChiMinhPage extends StatelessWidget {
  const HoChiMinhPage({
    super.key,
    this.userSession,
    this.uploadPlan = PhotoUploadPlan.option1,
  });

  final UserSession? userSession;
  final PhotoUploadPlan uploadPlan;

  static const _places = <AppImageCollection>[
    AppImageCollection(
      id: 'hoi_hoa_xuan_phu_my_hung',
      title: 'Hội hoa xuân Phú Mỹ Hưng',
      coverAsset: 'assets/images/locations/Ho_chi_minh/hoi_hoa_xuan_phu_my_hung/hoi_hoa_xuan_phu_my_hung_dai_dien.webp',
    ),
    AppImageCollection(
      id: 'cho_hoa_ho_thi_ky',
      title: 'Chợ hoa Hồ Thị Kỷ',
      coverAsset: 'assets/images/locations/Ho_chi_minh/cho_hoa_ho_thi_ky/cho_hoa_ho_thi_ky_dai_dien.jpg',
    ),
    AppImageCollection(
      id: 'cong_vien_tao_dan',
      title: 'Công viên Tao Đàn',
      coverAsset: 'assets/images/locations/Ho_chi_minh/cong_vien_tao_dan/cong_vien_tao_dan_dai_dien.webp',
    ),
    AppImageCollection(
      id: 'duong_hoa_nguyen_hue',
      title: 'Đường hoa Nguyễn Huệ',
      coverAsset: 'assets/images/locations/Ho_chi_minh/duong_hoa_nguyen_hue/duong_hoa_nguyen_hue_dai_dien.webp',
    ),
    AppImageCollection(
      id: 'ben_binh_dong',
      title: 'Bến Bình Đông',
      coverAsset: 'assets/images/locations/Ho_chi_minh/ben_binh_dong/ben_binh_dong_dai_dien.jpg',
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
                            key: const Key('hoChiMinhBackButton'),
                            tooltip: 'Quay lại',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 18,
                            ),
                          ),
                        ),
                        Text(
                          'Chọn địa điểm tại TP. Hồ Chí Minh',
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
                          itemCount: _places.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: cardHeight,
                              ),
                          itemBuilder: (context, index) {
                            final place = _places[index];
                            return GestureDetector(
                              onTap: () => openAppImageCollection(
                                context,
                                place,
                                userSession: userSession,
                                uploadPlan: uploadPlan,
                              ),
                              child: _HoChiMinhPlaceCard(
                                key: ValueKey('hoChiMinhPlaceCard_$index'),
                                title: place.title,
                                imageAsset: place.coverAsset,
                                cardWidth: cardWidth,
                              ),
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

class _HoChiMinhPlaceCard extends StatelessWidget {
  const _HoChiMinhPlaceCard({
    super.key,
    required this.title,
    required this.imageAsset,
    required this.cardWidth,
  });

  final String title;
  final String imageAsset;
  final double cardWidth;

  @override
  Widget build(BuildContext context) {
    final imageHeight = cardWidth < 150 ? 138.0 : 168.0;

    return Semantics(
      label: title,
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
                  border: Border.all(color: const Color(0xFFE1D3C5), width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    imageAsset,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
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
    );
  }
}
