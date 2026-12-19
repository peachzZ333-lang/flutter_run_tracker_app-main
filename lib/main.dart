import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'constants/app_colors.dart';
import 'views/splash_screen_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // เชื่อมต่อ Supabase ก่อนเปิดแอป
  // ค่ามาจาก env.json (flutter run --dart-define-from-file=env.json)
  // ถ้าไม่ได้ส่งค่ามา หน้ารายการจะแจ้งข้อผิดพลาดให้
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
  }

  runApp(const RunTrackerApp());
}

class RunTrackerApp extends StatelessWidget {
  const RunTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.accent).copyWith(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.accent,
        onSecondary: Colors.white,
        error: AppColors.accent,
      ),
    );

    return MaterialApp(
      title: 'Run Tracker',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        // ฟอนต์ Kanit ทั้งแอป (รองรับไทย-อังกฤษ สไตล์สปอร์ตเข้ากับโลโก้)
        textTheme: GoogleFonts.kanitTextTheme(baseTheme.textTheme),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          centerTitle: true,
          // เส้นแดงใต้ AppBar ให้เข้ากับโลโก้
          shape: const Border(
            bottom: BorderSide(color: AppColors.accent, width: 3),
          ),
          titleTextStyle: GoogleFonts.kanit(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.5,
          ),
        ),
      ),
      home: const SplashScreenUi(),
    );
  }
}
