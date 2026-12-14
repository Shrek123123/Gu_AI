import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'photo_upload_plan.dart';
import 'trang_up_anh_chon_tu_app.dart';

class HanoiPage extends StatelessWidget {
  const HanoiPage({
    super.key,
    this.userSession,
    this.uploadPlan = PhotoUploadPlan.option1,
  });

  final UserSession? userSession;
  final PhotoUploadPlan uploadPlan;

  static const _places = <AppImageCollection>[
    AppImageCollection(
      id: '7687811793376267540',
      title: 'Hàng Mã',
      coverAsset: 'assets/images/locations/Hanoi/hang_ma/hang_ma_dai_dien.png',
      galleryAssets: [
        'assets/images/locations/Hanoi/hang_ma/7687811793376267540_img_01.jpg',
        'assets/images/locations/Hanoi/hang_ma/7687811793376267540_img_05.jpg',
        'assets/images/locations/Hanoi/hang_ma/7687811793376267540_img_06.jpg',
        'assets/images/locations/Hanoi/hang_ma/7687811793376267540_img_07.jpg',
        'assets/images/locations/Hanoi/hang_ma/7687811793376267540_img_08.jpg',
      ],
    ),
    AppImageCollection(
      id: 'ho_guom',
      title: 'Hồ Gươm',
      coverAsset: 'assets/images/locations/Hanoi/ho_guom/ho_guom_dai_dien.jpg',
    ),
    AppImageCollection(
      id: 'phung_hung',
      title: 'Phố Phùng Hưng',
      coverAsset:
          'assets/images/locations/Hanoi/phung_hung/phung_hung_dai_dien.jpg',
    ),
    AppImageCollection(
      id: 'thung_lung_hoa',
      title: 'Thung lũng hoa',
      coverAsset: 'assets/images/locations/Hanoi/thung_lung_hoa/thung_lung_hoa_dai_dien.jpg',
    ),
    AppImageCollection(
      id: 'vuon_hoa_nhat_tan',
      title: 'Vườn hoa Nhật Tân',
      coverAsset: 'assets/images/locations/Hanoi/vuon_hoa_nhat_tan/vuon_dao_nhat_tan_dai_dien.jpg',
    ),
    AppImageCollection(
      id: 'lang_co_duong_lam',
      title: 'Làng cổ Đường Lâm',
      coverAsset: 'assets/images/locations/Hanoi/lang_co_duong_lam/lang_co_duong_lam_dai_dien.jpg',
    ),
    AppImageCollection(
      id: 'van_mieu_qtg',
      title: 'Văn Miếu - Quốc Tử Giám',
      coverAsset: 'assets/images/locations/Hanoi/van_mieu_qtg/van_mieu_qtg_dai_dien.jpg',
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
                            key: const Key('hanoiBackButton'),
                            tooltip: 'Quay lại',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 18,
                            ),
                          ),
                        ),
                        Text(
                          'Chọn địa điểm tại Hà Nội',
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
                            return _HanoiPlaceCard(
                              key: ValueKey('hanoiPlaceCard_$index'),
                              title: place.title,
                              imageAsset: place.coverAsset,
                              cardWidth: cardWidth,
                              onTap: () => openAppImageCollection(
                                context,
                                place,
                                userSession: userSession,
                                uploadPlan: uploadPlan,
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

class _HanoiPlaceCard extends StatelessWidget {
  const _HanoiPlaceCard({
    super.key,
    required this.title,
    required this.imageAsset,
    required this.cardWidth,
    required this.onTap,
  });

  final String title;
  final String imageAsset;
  final double cardWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final imageHeight = cardWidth < 150 ? 138.0 : 168.0;

    return Semantics(
      label: title,
      button: true,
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
