/// ค่าการเชื่อมต่อ Supabase
///
/// URL และ Key ไม่ได้เขียนไว้ในโค้ด แต่อ่านจากไฟล์ env.json ตอนรันแอป
/// (env.json อยู่ใน .gitignore จึงไม่ขึ้น GitHub)
///
/// วิธีรัน:  flutter run --dart-define-from-file=env.json
///
/// ถ้ายังไม่มี env.json ให้คัดลอก env.example.json เป็น env.json แล้วใส่ค่าจาก
/// Supabase Dashboard > ปุ่ม Connect (Project URL และ Publishable key)
/// ห้ามใส่ secret key หรือ service_role key เด็ดขาด
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// ชื่อตารางและ bucket ที่สร้างไว้ใน Supabase
  static const String table = 'run_tb';
  static const String bucket = 'run_bk';

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
