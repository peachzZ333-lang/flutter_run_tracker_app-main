import '../models/picked_image.dart';
import '../models/run.dart';
import 'supabase_run_service.dart';

/// บริการจัดการข้อมูลการวิ่ง (CRUD) ที่หน้าจอทุกหน้าเรียกใช้
///
/// ตัวที่ใช้งานจริงคือ [SupabaseRunService] (Database: run_tb, Storage: run_bk)
/// ใน test จะเปลี่ยน [instance] เป็นตัวเก็บข้อมูลในหน่วยความจำแทน
abstract class RunService {
  static RunService instance = SupabaseRunService();

  /// R - ดึงข้อมูลทั้งหมด (ล่าสุดอยู่บนสุด)
  Future<List<Run>> getAllRuns();

  /// C - เพิ่มข้อมูล ถ้ามีรูปจะอัปโหลดไปที่ Storage แล้วเก็บ URL ไว้ใน runImageUrl
  Future<void> insertRun(Run run, {PickedImage? image});

  /// U - แก้ไขข้อมูล ถ้ามีรูปใหม่จะอัปโหลดรูปใหม่และลบรูปเก่าออกจาก Storage
  Future<void> updateRun(Run run, {PickedImage? newImage});

  /// D - ลบข้อมูล และลบรูป (ถ้ามี) ออกจาก Storage
  Future<void> deleteRun(Run run);
}
