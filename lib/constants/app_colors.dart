import 'package:material_ui/material_ui.dart';

/// สีหลักของแอป Run Tracker (โทนดำ-แดง ตามโลโก้ assets/Icon/Logo.png)
class AppColors {
  AppColors._();

  /// สีดำจากโลโก้: AppBar, หน้า Splash, ปุ่มบันทึก, ตัวหนังสือหัวข้อ
  static const Color primary = Color(0xFF16171B);

  /// สีแดงจากโลโก้: ปุ่ม +, จุดเน้น, ปุ่มยกเลิก/ลบ
  static const Color accent = Color(0xFFD2171E);

  static const Color background = Color(0xFFF4F4F5);
  static const Color itemBackground = Colors.white;
  static const Color save = primary;
  static const Color danger = accent;
}
