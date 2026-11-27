import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_tet/main.dart';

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
}
