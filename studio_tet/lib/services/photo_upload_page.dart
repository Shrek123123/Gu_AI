import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'photo_upload_plan.dart';
import 'photo_upload_service.dart';

typedef PhotoUploadCallback = Future<PhotoUploadResult> Function({
  required List<XFile> images,
  required List<String> imageLabels,
  required String flowId,
  required UserSession userSession,
  String? collectionId,
});

class PhotoUploadPage extends StatefulWidget {
  const PhotoUploadPage({
    super.key,
    required this.plan,
    this.userSession,
    this.collectionId,
    this.collectionTitle,
    this.selectedAsset,
    this.pickImage,
    this.uploadPhotos,
  });

  final PhotoUploadPlan plan;
  final UserSession? userSession;
  final String? collectionId;
  final String? collectionTitle;
  final String? selectedAsset;
  final Future<XFile?> Function(int slotIndex)? pickImage;
  final PhotoUploadCallback? uploadPhotos;

  @override
  State<PhotoUploadPage> createState() => _PhotoUploadPageState();
}

class _PhotoUploadPageState extends State<PhotoUploadPage> {
  late final List<XFile?> _images = List<XFile?>.filled(
    widget.plan.slotLabels.length,
    null,
  );
  late final List<Uint8List?> _imageBytes = List<Uint8List?>.filled(
    widget.plan.slotLabels.length,
    null,
  );
  List<String>? _uploadedPaths;
  bool _isUploading = false;
  PhotoUploadService? _uploadService;

  bool get _hasAllImages => _images.every((image) => image != null);

  Future<void> _pickImage(int slotIndex) async {
    if (_isUploading) return;
    try {
      final picker = widget.pickImage;
      final image = picker == null
          ? await openFile(
              acceptedTypeGroups: const [
                XTypeGroup(
                  label: 'Ảnh',
                  extensions: ['jpg', 'jpeg', 'png', 'webp'],
                ),
              ],
            )
          : await picker(slotIndex);
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _images[slotIndex] = image;
        _imageBytes[slotIndex] = bytes;
        _uploadedPaths = null;
      });
    } on FileSystemException catch (error) {
      if (!mounted) return;
      _showMessage('Không thể đọc ảnh đã chọn: ${error.message}');
    } on PlatformException catch (error) {
      if (!mounted) return;
      _showMessage(
        'Không thể mở trình chọn tệp: ${error.message ?? error.code}',
      );
    }
  }

  Future<void> _upload() async {
    if (!_hasAllImages || _isUploading) return;
    final userSession = widget.userSession;
    if (userSession == null) {
      _showMessage('Vui lòng đăng nhập để tải ảnh lên máy chủ.');
      return;
    }

    setState(() => _isUploading = true);
    try {
      final images = _images.cast<XFile>();
      final upload = widget.uploadPhotos;
      final result = upload != null
          ? await upload(
              images: images,
              imageLabels: widget.plan.slotLabels,
              flowId: widget.plan.id,
              userSession: userSession,
              collectionId: widget.collectionId,
            )
          : await (_uploadService ??= PhotoUploadService()).uploadPhotos(
              images: images,
              imageLabels: widget.plan.slotLabels,
              flowId: widget.plan.id,
              userSession: userSession,
              collectionId: widget.collectionId,
            );
      if (!mounted) return;
      setState(() {
        _uploadedPaths = result.paths;
        _isUploading = false;
      });
    } on PhotoUploadException catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      _showMessage('Tải ảnh thất bại: ${error.message}');
    } on FileSystemException catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      _showMessage('Không thể đọc ảnh đã chọn: ${error.message}');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _createImage() {
    final title = widget.collectionTitle;
    if (title == null) return;
    _showMessage('Chức năng tạo ảnh với mẫu $title chưa được kết nối máy chủ.');
  }

  @override
  void dispose() {
    _uploadService?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                        key: const Key('photoUploadBackButton'),
                        tooltip: 'Quay lại',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      ),
                      Expanded(
                        child: Text(
                          widget.collectionTitle ?? 'Tải ảnh lên',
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tải ảnh theo lựa chọn của bạn',
                        style: textTheme.titleMedium?.copyWith(
                          color: const Color(0xFF3A1E24),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Chọn đúng ${widget.plan.slotLabels.length} ảnh. '
                        'Mỗi khung chỉ nhận một ảnh.',
                        style: textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF74635F),
                        ),
                      ),
                      if (widget.selectedAsset != null) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            widget.selectedAsset!,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    itemCount: widget.plan.slotLabels.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final bytes = _imageBytes[index];
                      final uploaded =
                          _uploadedPaths != null &&
                          _uploadedPaths!.length == _images.length;
                      return _PhotoUploadSlot(
                        key: ValueKey('uploadSlot_$index'),
                        index: index,
                        label: widget.plan.slotLabels[index],
                        imageBytes: bytes,
                        uploaded: uploaded,
                        onTap: () => _pickImage(index),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_uploadedPaths != null &&
                          widget.collectionTitle != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              key: const Key('createImageWithCollectionButton'),
                              onPressed: _createImage,
                              icon: const Icon(Icons.auto_awesome),
                              label: Text(
                                'Tạo ảnh với mẫu ${widget.collectionTitle}',
                              ),
                            ),
                          ),
                        ),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          key: const Key('uploadPhotosButton'),
                          onPressed:
                              _hasAllImages &&
                                  !_isUploading &&
                                  _uploadedPaths == null
                              ? _upload
                              : null,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE32636),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          child: _isUploading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  _uploadedPaths == null
                                      ? 'Tải lên ${widget.plan.slotLabels.length} ảnh'
                                      : 'Đã tải lên ${_uploadedPaths!.length} ảnh',
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoUploadSlot extends StatelessWidget {
  const _PhotoUploadSlot({
    super.key,
    required this.index,
    required this.label,
    required this.imageBytes,
    required this.uploaded,
    required this.onTap,
  });

  final int index;
  final String label;
  final Uint8List? imageBytes;
  final bool uploaded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ảnh ${index + 1}: $label',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('photoUploadSlotTap_$index'),
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 128),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFEFC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: imageBytes == null
                    ? const Color(0xFFEADBCB)
                    : const Color(0xFFE32636),
                width: imageBytes == null ? 1 : 2,
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: imageBytes == null
                        ? const ColoredBox(
                            color: Color(0xFFFFF0EC),
                            child: Icon(
                              Icons.add,
                              color: Color(0xFFA92B27),
                              size: 34,
                            ),
                          )
                        : Image.memory(imageBytes!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Ảnh ${index + 1}',
                        style: const TextStyle(
                          color: Color(0xFF8A5143),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: const TextStyle(
                          color: Color(0xFF3A1E24),
                          fontSize: 14,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        uploaded
                            ? 'Đã tải lên'
                            : imageBytes == null
                            ? 'Nhấn dấu + để chọn ảnh'
                            : 'Nhấn để đổi ảnh',
                        style: TextStyle(
                          color: uploaded
                              ? const Color(0xFF34764D)
                              : const Color(0xFF74635F),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
