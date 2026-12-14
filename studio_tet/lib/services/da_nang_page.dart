import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'photo_upload_plan.dart';
import 'trang_up_anh_chon_tu_app.dart';

class DaNangPage extends StatelessWidget {
  const DaNangPage({
    super.key,
    this.userSession,
    this.uploadPlan = PhotoUploadPlan.option1,
  });

  final UserSession? userSession;
  final PhotoUploadPlan uploadPlan;

  static const _places = <AppImageCollection>[
    AppImageCollection(
      id: 'cau_rong',
      title: 'Cầu Rồng',
      coverAsset:
          'assets/images/locations/Da_nang/cau_rong/cau_rong_dai_dien.jpg',
    ),
    AppImageCollection(
      id: 'cau_tinh_yeu',
      title: 'Cầu Tình Yêu',
      coverAsset: 'assets/images/locations/Da_nang/cau_tinh_yeu/cau_tinh_yeu_dai_dien.webp',
    ),
    AppImageCollection(
      id: 'cho_han',
      title: 'Chợ Hàn',
      coverAsset:
          'assets/images/locations/Da_nang/cho_han/cho_han_dai_dien.jpg',
    ),
    AppImageCollection(
      id: 'duong_hoa_tet_song_han',
      title: 'Đường hoa Tết sông Hàn',
      coverAsset: 'assets/images/locations/Da_nang/duong_hoa_tet_song_han/duong_hoa_tet_song_han_dai_dien.jpg',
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
                            key: const Key('daNangBackButton'),
                            tooltip: 'Quay lại',
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 18,
                            ),
                          ),
                        ),
                        Text(
                          'Chọn địa điểm tại Đà Nẵng',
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
                              child: _DaNangPlaceCard(
                                key: ValueKey('daNangPlaceCard_$index'),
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

class _DaNangPlaceCard extends StatelessWidget {
  const _DaNangPlaceCard({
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
