import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'portrait_upload_service.dart';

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
}) {
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => TrangUpAnhChonTuAppPage(
        collection: collection,
        userSession: userSession,
      ),
    ),
  );
}

class TrangUpAnhChonTuAppPage extends StatefulWidget {
  const TrangUpAnhChonTuAppPage({
    super.key,
    required this.collection,
    this.userSession,
    this.pickPortrait,
    this.uploadPortrait,
  });

  final AppImageCollection collection;
  final UserSession? userSession;
  final Future<XFile?> Function()? pickPortrait;
  final Future<PortraitUploadResult> Function(
    XFile image,
    AppImageCollection collection,
  )?
  uploadPortrait;

  @override
  State<TrangUpAnhChonTuAppPage> createState() =>
      _TrangUpAnhChonTuAppPageState();
}

class _TrangUpAnhChonTuAppPageState extends State<TrangUpAnhChonTuAppPage> {
  Uint8List? _portraitBytes;
  String? _selectedAsset;
  String? _uploadedPath;
  bool _isUploading = false;
  PortraitUploadService? _uploadService;

  Future<void> _pickPortrait() async {
    if (_isUploading) return;
    try {
      final image = await _selectPortrait();
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _portraitBytes = bytes;
        _uploadedPath = null;
        _isUploading =
            widget.userSession != null || widget.uploadPortrait != null;
      });

      final upload = widget.uploadPortrait;
      final userSession = widget.userSession;
      if (upload == null && userSession == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng đăng nhập để tải ảnh lên máy chủ.'),
          ),
        );
        return;
      }

      final result = upload != null
          ? await upload(image, widget.collection)
          : await (_uploadService ??= PortraitUploadService()).uploadPortrait(
              image,
              userSession: userSession!,
              collectionId: widget.collection.id,
            );
      if (!mounted) return;
      setState(() {
        _uploadedPath = result.path;
        _isUploading = false;
      });
    } on PortraitUploadException catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tải ảnh thất bại: ${error.message}')),
      );
    } on FileSystemException catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể đọc ảnh đã chọn: ${error.message}')),
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Không thể mở trình chọn tệp: ${error.message ?? error.code}',
          ),
        ),
      );
    }
  }

  Future<XFile?> _selectPortrait() {
    final customPicker = widget.pickPortrait;
    if (customPicker != null) return customPicker();

    return openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Ảnh', extensions: ['jpg', 'jpeg', 'png', 'webp']),
      ],
    );
  }

  void _createImage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Chức năng tạo ảnh với mẫu ${widget.collection.title} chưa được '
          'kết nối máy chủ.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _uploadService?.close();
    super.dispose();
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
                if (_portraitBytes != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            _portraitBytes!,
                            key: const Key('selectedPortraitPreview'),
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _uploadedPath == null
                                ? 'Ảnh chân dung đã chọn'
                                : 'Ảnh đã tải lên',
                            style: const TextStyle(
                              color: Color(0xFF3A1E24),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const Key('removePortraitButton'),
                          tooltip: 'Xóa ảnh đã chọn',
                          onPressed: _isUploading
                              ? null
                              : () => setState(() {
                                  _portraitBytes = null;
                                  _uploadedPath = null;
                                }),
                          icon: const Icon(Icons.close),
                        ),
                      ],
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
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_uploadedPath != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('createImageWithCollectionButton'),
                      onPressed: _createImage,
                      icon: const Icon(Icons.auto_awesome),
                      label: Text('Tạo ảnh với mẫu ${collection.title}'),
                    ),
                  ),
                ),
              SizedBox(
                height: 74,
                child: Center(
                  child: FloatingActionButton(
                    key: const Key('portraitUploadButton'),
                    heroTag: 'portraitUpload',
                    tooltip: 'Tải ảnh chân dung lên',
                    backgroundColor: const Color(0xFFE32636),
                    foregroundColor: Colors.white,
                    onPressed: _isUploading ? null : _pickPortrait,
                    child: _isUploading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Icon(Icons.add, size: 36),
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
