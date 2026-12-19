import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/picked_image.dart';
import '../models/run.dart';
import 'run_service.dart';

/// ทำงานกับ Supabase จริง
/// - Database: ตาราง run_tb (Create / Read / Update / Delete)
/// - Storage: bucket run_bk (Upload / Remove รูปภาพ)
class SupabaseRunService implements RunService {
  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError(
        'ยังไม่ได้ตั้งค่า Supabase\n'
        'กรุณารันด้วยคำสั่ง flutter run --dart-define-from-file=env.json',
      );
    }
    return Supabase.instance.client;
  }

  SupabaseQueryBuilder get _table => _client.from(SupabaseConfig.table);
  StorageFileApi get _bucket => _client.storage.from(SupabaseConfig.bucket);

  // ---------------- Database ----------------

  @override
  Future<List<Run>> getAllRuns() async {
    final rows = await _table.select().order(
      Run.colCreatedAt,
      ascending: false,
    );
    return rows.map(Run.fromJson).toList();
  }

  @override
  Future<void> insertRun(Run run, {PickedImage? image}) async {
    String? imageUrl;
    if (image != null) imageUrl = await _uploadImage(image);

    try {
      await _table.insert(run.copyWith(runImageUrl: imageUrl).toJson());
    } catch (_) {
      // บันทึกลง Database ไม่สำเร็จ: ลบรูปที่เพิ่งอัปโหลดออก ไม่ให้ค้างใน Storage
      if (imageUrl != null) await _removeImage(imageUrl);
      rethrow;
    }
  }

  @override
  Future<void> updateRun(Run run, {PickedImage? newImage}) async {
    final oldImageUrl = run.runImageUrl;
    var updated = run;

    if (newImage != null) {
      // อัปโหลดรูปใหม่ก่อน ถ้าไม่สำเร็จข้อมูลและรูปเดิมจะยังอยู่ครบ
      updated = run.copyWith(runImageUrl: await _uploadImage(newImage));
    }

    await _table.update(updated.toJson()).eq(Run.colId, run.id!);

    // แก้ไขสำเร็จแล้ว จึงลบรูปเก่าออกจาก Storage
    if (newImage != null && oldImageUrl != null) {
      await _removeImage(oldImageUrl);
    }
  }

  @override
  Future<void> deleteRun(Run run) async {
    await _table.delete().eq(Run.colId, run.id!);
    if (run.runImageUrl != null) await _removeImage(run.runImageUrl!);
  }

  // ---------------- Storage ----------------

  /// อัปโหลดรูป (เป็นไบต์ ใช้ได้ทั้งมือถือและ Web) ไปที่ bucket แล้วคืน Public URL
  Future<String> _uploadImage(PickedImage image) async {
    final fileName =
        'run_${DateTime.now().millisecondsSinceEpoch}.${image.extension}';

    await _bucket.uploadBinary(
      fileName,
      image.bytes,
      fileOptions: FileOptions(contentType: image.contentType),
    );
    return _bucket.getPublicUrl(fileName);
  }

  /// ลบรูปออกจาก bucket โดยแปลง Public URL กลับเป็นชื่อไฟล์
  /// ถ้าลบไม่สำเร็จจะไม่ทำให้การทำงานหลักล้มเหลว (ข้อมูลใน Database จัดการแล้ว)
  Future<void> _removeImage(String imageUrl) async {
    final path = _pathFromPublicUrl(imageUrl);
    if (path == null) return;
    try {
      await _bucket.remove([path]);
    } catch (e) {
      debugPrint('ลบรูป $path ออกจาก Storage ไม่สำเร็จ: $e');
    }
  }

  /// https://xxx.supabase.co/storage/v1/object/public/run_bk/run_123.jpg -> run_123.jpg
  String? _pathFromPublicUrl(String imageUrl) {
    final segments = Uri.tryParse(imageUrl)?.pathSegments ?? const [];
    final index = segments.indexOf(SupabaseConfig.bucket);
    if (index == -1 || index == segments.length - 1) return null;
    return segments.sublist(index + 1).join('/');
  }
}
