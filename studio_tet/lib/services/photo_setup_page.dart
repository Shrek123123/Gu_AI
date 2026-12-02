import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'home_page.dart';

class PhotoSetupPage extends StatefulWidget {
  const PhotoSetupPage({super.key, this.userSession});

  final UserSession? userSession;

  @override
  State<PhotoSetupPage> createState() => _PhotoSetupPageState();
}

class _PhotoSetupPageState extends State<PhotoSetupPage> {
  static const _options = <String>[
    'Đăng 1 ảnh chân dung của bạn + chọn ảnh người mẫu có sẵn của app đã có nền',
    'Đăng 2 ảnh của bạn gồm ảnh chân dung + ảnh có phong cảnh (không người mẫu)',
    'Đăng 2 ảnh của bạn gồm ảnh chân dung + ảnh có phong cảnh đích kèm người mẫu',
    'Đăng 2 ảnh của bạn gồm ảnh chân dung + ảnh người mẫu (chưa được ghép bối cảnh) + chọn ảnh nền có sẵn của app',
    'Đăng 3 ảnh của bạn: gồm ảnh chân dung của bạn + ảnh người mẫu (chưa được ghép bối cảnh) + ảnh nền',
  ];

  int _selectedOption = 0;

  void _continue() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HomePage(userSession: widget.userSession),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Quay lại',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      ),
                      const Expanded(
                        child: Text(
                          'Bước 1/3',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF3A1E24),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _continue,
                        child: const Text(
                          'Bỏ qua',
                          style: TextStyle(
                            color: Color(0xFF8A5143),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      for (var index = 0; index < 3; index++) ...[
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: index == 0
                                  ? const Color(0xFFE32636)
                                  : const Color(0xFFEADBCB),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        if (index < 2) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Bạn dùng GU.AI để làm gì?',
                        style: textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF3A1E24),
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Chọn cách bạn muốn chuẩn bị ảnh để tạo hình.',
                        style: textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF74635F),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    itemCount: _options.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final selected = _selectedOption == index;
                      return _PhotoOptionCard(
                        key: ValueKey('photoOption_$index'),
                        label: _options[index],
                        selected: selected,
                        onTap: () => setState(() => _selectedOption = index),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      key: const Key('photoSetupContinueButton'),
                      onPressed: _continue,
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
                      child: const Text('Tiếp tục'),
                    ),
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

class _PhotoOptionCard extends StatelessWidget {
  const _PhotoOptionCard({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFEFC),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected
                    ? const Color(0xFFE32636)
                    : const Color(0xFFEADBCB),
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFFFE6E4)
                        : const Color(0xFFFFF0EC),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.photo_camera_outlined,
                    color: selected
                        ? const Color(0xFFE32636)
                        : const Color(0xFFA92B27),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF3A1E24),
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected
                      ? const Color(0xFFE32636)
                      : const Color(0xFFEADBCB),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
