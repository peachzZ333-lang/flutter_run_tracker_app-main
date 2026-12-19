import 'dart:async';

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../widgets/run_logo.dart';
import 'show_all_run_ui.dart';

/// หน้าแรกตอนเปิดแอป แสดงโลโก้ 3 วินาที แล้วไปหน้าแสดงรายการวิ่งทั้งหมด
class SplashScreenUi extends StatefulWidget {
  const SplashScreenUi({super.key});

  @override
  State<SplashScreenUi> createState() => _SplashScreenUiState();
}

class _SplashScreenUiState extends State<SplashScreenUi> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ShowAllRunUi()),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        // ให้ Column กว้างเต็มจอ เนื้อหาจึงอยู่กึ่งกลางแนวนอน
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              const Spacer(),
              const RunLogo(size: 180, onDark: true),
              const SizedBox(height: 28),
              Text.rich(
                TextSpan(
                  children: const [
                    TextSpan(text: 'RUN '),
                    TextSpan(
                      text: 'TRACKER',
                      style: TextStyle(color: AppColors.accent),
                    ),
                  ],
                  style: GoogleFonts.kanit(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              Text(
                'บันทึกทุกก้าวของการวิ่ง',
                style: GoogleFonts.kanit(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 24),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
              const Spacer(),
              Text(
                '© 2026 RUN TRACKER',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
              ),
              Text(
                'Powered by Flutter & Supabase',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
