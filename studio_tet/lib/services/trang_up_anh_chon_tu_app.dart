import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'photo_upload_page.dart';
import 'photo_upload_plan.dart';

class AppImageCollection {
  const AppImageCollection({
    required this.id,
    required this.title,
    required this.coverAsset,
    this.galleryAssets = const [],
  });

  final String id;
  final String title;
  final String coverAsset;
  final List<String> galleryAssets;

  List<String> get images =>
      galleryAssets.isEmpty ? [coverAsset] : galleryAssets;
}

void openAppImageCollection(
  BuildContext context,
  AppImageCollection collection, {
  UserSession? userSession,
  PhotoUploadPlan uploadPlan = PhotoUploadPlan.option1,
}) {
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => TrangUpAnhChonTuAppPage(
        collection: collection,
        userSession: userSession,
        uploadPlan: uploadPlan,
      ),
    ),
  );
}

class TrangUpAnhChonTuAppPage extends StatefulWidget {
  const TrangUpAnhChonTuAppPage({
    super.key,
    required this.collection,
    this.userSession,
    this.uploadPlan = PhotoUploadPlan.option1,
  });

  final AppImageCollection collection;
  final UserSession? userSession;
  final PhotoUploadPlan uploadPlan;

  @override
  State<TrangUpAnhChonTuAppPage> createState() =>
      _TrangUpAnhChonTuAppPageState();
}

class _TrangUpAnhChonTuAppPageState extends State<TrangUpAnhChonTuAppPage> {
  String? _selectedAsset;
  void _continueToUpload() {
    final selectedAsset = _selectedAsset;
    if (selectedAsset == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PhotoUploadPage(
          plan: widget.uploadPlan,
          userSession: widget.userSession,
          collectionId: widget.collection.id,
          collectionTitle: widget.collection.title,
          selectedAsset: selectedAsset,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final collection = widget.collection;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EF),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 20, 12),
                  child: Row(
                    children: [
                      IconButton(
                        key: const Key('collectionBackButton'),
                        tooltip: 'Quay lại',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      ),
                      Expanded(
                        child: Text(
                          collection.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            color: const Color(0xFF3A1E24),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      key: const Key('collectionIdLabel'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2E6D8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Bộ sưu tập · ${collection.id}',
                        style: const TextStyle(
                          color: Color(0xFF754B3E),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    key: const Key('collectionImageGrid'),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.82,
                        ),
                    itemCount: collection.images.length,
                    itemBuilder: (context, index) {
                      final asset = collection.images[index];
                      final selected = asset == _selectedAsset;

                      return Semantics(
                        label: 'Ảnh ${index + 1} của ${collection.title}',
                        button: true,
                        selected: selected,
                        child: GestureDetector(
                          key: ValueKey('collectionImage_$index'),
                          onTap: () => setState(() => _selectedAsset = asset),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: EdgeInsets.all(selected ? 3 : 0),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFE32636)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(asset, fit: BoxFit.cover),
                                  if (selected)
                                    const Positioned(
                                      top: 10,
                                      right: 10,
                                      child: CircleAvatar(
                                        radius: 14,
                                        backgroundColor: Color(0xFFE32636),
                                        child: Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              key: const Key('continueToPhotoUploadButton'),
              onPressed: _selectedAsset == null ? null : _continueToUpload,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Tiếp tục tải ảnh'),
            ),
          ),
        ),
      ),
    );
  }
}
