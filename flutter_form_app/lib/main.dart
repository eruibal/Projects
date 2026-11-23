import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/policy_review_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const InsurancePolicyApp());
}

class InsurancePolicyApp extends StatelessWidget {
  const InsurancePolicyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Póliza & Recibos Reviewer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B365D), // Azul institucional póliza
          primary: const Color(0xFF1B365D),
          secondary: const Color(0xFF0D6EFD),
          surface: const Color(0xFFF8FAFC),
        ),
        fontFamily: 'Roboto',
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
      ),
      home: const PolicyReviewScreen(),
    );
  }
}
