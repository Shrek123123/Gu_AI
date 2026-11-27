import 'package:material_ui/material_ui.dart';

import 'services/auth_page.dart';

void main() {
  runApp(const GuAiApp());
}

class GuAiApp extends StatelessWidget {
  const GuAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gu AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8EF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA92B27),
          surface: const Color(0xFFFFF8EF),
        ),
        fontFamily: 'Roboto',
      ),
      home: const AuthPage(),
    );
  }
}
