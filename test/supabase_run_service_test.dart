import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_run_tracker_app/config/supabase_config.dart';
import 'package:flutter_run_tracker_app/services/supabase_run_service.dart';

void main() {
  test('แจ้งข้อผิดพลาดที่อ่านเข้าใจได้ ถ้ายังไม่ได้ตั้งค่า Supabase', () {
    if (SupabaseConfig.isConfigured) return; // ใส่ค่าแล้ว ไม่ต้องตรวจกรณีนี้
    expect(
      SupabaseRunService().getAllRuns(),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('env.json'),
        ),
      ),
    );
  });
}
