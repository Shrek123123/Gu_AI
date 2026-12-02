import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';
import 'photo_setup_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, this.authService});

  final AuthService? authService;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

enum _AuthMode { login, register }

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthService _authService;

  _AuthMode _mode = _AuthMode.login;
  bool _obscurePassword = true;
  bool _termsAccepted = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _authService.close();
    super.dispose();
  }

  void _setMode(_AuthMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _termsAccepted = false;
      _errorMessage = null;
    });
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_mode == _AuthMode.register && !_termsAccepted) {
      _showMessage('Vui lòng đồng ý Điều khoản và Chính sách bảo mật.');
      return;
    }

    final mode = _mode;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final result = mode == _AuthMode.login
          ? await _authService.login(
              email: _emailController.text,
              password: _passwordController.text,
            )
          : await _authService.register(
              name: _nameController.text,
              email: _emailController.text,
              password: _passwordController.text,
            );

      if (!mounted) return;
      if (mode == _AuthMode.login) {
        final userSession = result.userSession;
        if (userSession == null) {
          throw const AuthServiceException(
            'Đăng nhập thành công nhưng không nhận được phiên người dùng.',
          );
        }
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => PhotoSetupPage(userSession: userSession),
          ),
          (route) => false,
        );
      } else {
        setState(() {
          _mode = _AuthMode.login;
          _termsAccepted = false;
          _nameController.clear();
          _passwordController.clear();
        });
        _showMessage(result.message);
      }
    } on AuthServiceException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = _mode == _AuthMode.register;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _CompactTetHero(),
                      const SizedBox(height: 10),
                      Text(
                        isRegister
                            ? 'Tạo tài khoản Gu AI'
                            : 'Chào mừng trở lại',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall?.copyWith(
                          color: const Color(0xFF3A1E24),
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isRegister
                            ? 'Đăng ký để tạo ảnh Tết theo phong cách của bạn.'
                            : 'Tiếp tục tạo ảnh Tết bằng AI',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF74635F),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _ModeSwitch(
                        mode: _mode,
                        onChanged: (mode) {
                          if (!_isSubmitting) _setMode(mode);
                        },
                      ),
                      const SizedBox(height: 12),
                      Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isRegister) ...[
                              _AuthField(
                                key: const Key('nameField'),
                                controller: _nameController,
                                label: 'Họ và tên',
                                icon: Icons.person_outline,
                                textInputAction: TextInputAction.next,
                                validator: (value) {
                                  if ((value ?? '').trim().isEmpty) {
                                    return 'Vui lòng nhập họ và tên';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                            ],
                            _AuthField(
                              key: const Key('emailField'),
                              controller: _emailController,
                              label: 'Email',
                              icon: Icons.alternate_email,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (value) {
                                final email = (value ?? '').trim();
                                if (email.isEmpty) return 'Vui lòng nhập email';
                                if (!email.contains('@') ||
                                    !email.contains('.')) {
                                  return 'Email chưa đúng định dạng';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            _AuthField(
                              key: const Key('passwordField'),
                              controller: _passwordController,
                              label: 'Mật khẩu',
                              icon: Icons.lock_outline,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _submit(),
                              suffix: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Hiện mật khẩu'
                                    : 'Ẩn mật khẩu',
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                              validator: (value) {
                                if ((value ?? '').isEmpty) {
                                  return 'Vui lòng nhập mật khẩu';
                                }
                                final minLength = isRegister ? 8 : 6;
                                if ((value ?? '').length < minLength) {
                                  return isRegister
                                      ? 'Mật khẩu tối thiểu 8 ký tự'
                                      : 'Mật khẩu tối thiểu 6 ký tự';
                                }
                                return null;
                              },
                            ),
                            if (!isRegister)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => _showMessage(
                                    'Chức năng đặt lại mật khẩu chưa được kết nối.',
                                  ),
                                  child: const Text('Quên mật khẩu?'),
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 38,
                                      height: 38,
                                      child: Checkbox(
                                        value: _termsAccepted,
                                        onChanged: (value) => setState(
                                          () => _termsAccepted = value ?? false,
                                        ),
                                        side: const BorderSide(
                                          color: Color(0xFFA28D86),
                                        ),
                                      ),
                                    ),
                                    const Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 8),
                                        child: Text(
                                          'Tôi đồng ý với Điều khoản sử dụng và Chính sách bảo mật.',
                                          style: TextStyle(
                                            color: Color(0xFF74635F),
                                            fontSize: 13,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 8),
                            FilledButton(
                              key: const Key('primaryAuthButton'),
                              onPressed: _isSubmitting ? null : _submit,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                                backgroundColor: const Color(0xFFA92B27),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              child: _isSubmitting
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      isRegister
                                          ? 'Tạo tài khoản'
                                          : 'Đăng nhập',
                                    ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Expanded(
                                  child: Divider(
                                    color: Color(0xFFE3D5C8),
                                    thickness: 1,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Text(
                                    'hoặc',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: const Color(0xFF74635F),
                                    ),
                                  ),
                                ),
                                const Expanded(
                                  child: Divider(
                                    color: Color(0xFFE3D5C8),
                                    thickness: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => _showMessage(
                                'Google đăng nhập chưa được cấu hình.',
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
                                foregroundColor: const Color(0xFF3A1E24),
                                side: const BorderSide(
                                  color: Color(0xFFD8C8BA),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _GoogleMark(),
                                  SizedBox(width: 10),
                                  Text('Tiếp tục với Google'),
                                ],
                              ),
                            ),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF0EF),
                                  border: Border.all(
                                    color: const Color(0xFFC43D35),
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: SelectableText(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: Color(0xFF8F211D),
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});

  final _AuthMode mode;
  final ValueChanged<_AuthMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF2E6D8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTab(
              label: 'Đăng nhập',
              selected: mode == _AuthMode.login,
              onTap: () => onChanged(_AuthMode.login),
            ),
          ),
          Expanded(
            child: _ModeTab(
              label: 'Đăng ký',
              selected: mode == _AuthMode.register,
              onTap: () => onChanged(_AuthMode.register),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x1A7A5141),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFFA92B27) : const Color(0xFF74635F),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.validator,
    this.onSubmitted,
    this.suffix,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      autocorrect: false,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF9B7A70), size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE1D3C5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFA92B27), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFC43D35)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFC43D35), width: 1.5),
        ),
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CustomPaint(painter: _GoogleMarkPainter()),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    void arc(Color color, double start, double sweep) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt,
      );
    }

    arc(const Color(0xFF4285F4), -0.15, 1.45);
    arc(const Color(0xFF34A853), 1.30, 1.55);
    arc(const Color(0xFFFBBC05), 2.85, 1.38);
    arc(const Color(0xFFEA4335), 4.23, 1.78);
    canvas.drawLine(
      Offset(center.dx + 1, center.dy),
      Offset(size.width - 1, center.dy),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CompactTetHero extends StatelessWidget {
  const _CompactTetHero();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 108,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: CustomPaint(painter: _TetHeroPainter()),
            ),
          ),
          const Positioned(left: 18, top: 12, child: _BrandMark()),
          const Positioned(
            left: 18,
            bottom: 17,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Gu AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Studio ảnh Tết bằng AI',
                  style: TextStyle(
                    color: Color(0xFFFFEBCB),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset('assets/images/app_icon.jpg', fit: BoxFit.cover),
      ),
    );
  }
}

class _TetHeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()..color = const Color(0xFFA92B27);
    final deepRed = Paint()..color = const Color(0xFF7D2021);
    final gold = Paint()..color = const Color(0xFFDAB36A);
    final cream = Paint()..color = const Color(0xFFFFEBCB);
    final plum = Paint()..color = const Color(0xFF522A3A);

    canvas.drawRect(Offset.zero & size, red);

    final moonRect = Rect.fromCircle(
      center: Offset(size.width * 0.82, size.height * 0.42),
      radius: 29,
    );
    canvas.drawOval(moonRect, deepRed);
    canvas.drawOval(
      Rect.fromCircle(
        center: Offset(size.width * 0.86, size.height * 0.37),
        radius: 26,
      ),
      gold,
    );

    canvas.drawLine(
      Offset(size.width * 0.55, 12),
      Offset(size.width * 0.55, size.height),
      Paint()
        ..color = const Color(0xFF6F1E20)
        ..strokeWidth = 2,
    );

    for (var i = 0; i < 4; i++) {
      final x = size.width * (0.58 + i * 0.105);
      canvas.drawCircle(Offset(x, 28 + (i.isEven ? 8 : 0)), 3.5, cream);
      canvas.drawLine(
        Offset(x, 28),
        Offset(x - 8, 42),
        Paint()
          ..color = const Color(0xFFE1C27E)
          ..strokeWidth = 1.4,
      );
    }

    canvas.drawCircle(Offset(size.width * 0.67, size.height * 0.82), 4, cream);
    canvas.drawCircle(Offset(size.width * 0.73, size.height * 0.72), 3, gold);

    final lanternPaint = Paint()..color = const Color(0xFFFFD88A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(size.width * 0.94, size.height * 0.82),
          width: 25,
          height: 32,
        ),
        const Radius.circular(10),
      ),
      lanternPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.94, size.height * 0.82 - 16),
      Offset(size.width * 0.94, size.height * 0.82 - 26),
      Paint()
        ..color = gold.color
        ..strokeWidth = 2,
    );

    final branch = Paint()
      ..color = plum.color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.58, size.height),
      Offset(size.width * 0.72, size.height * 0.56),
      branch,
    );
    canvas.drawLine(
      Offset(size.width * 0.72, size.height * 0.56),
      Offset(size.width * 0.68, size.height * 0.32),
      branch,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
