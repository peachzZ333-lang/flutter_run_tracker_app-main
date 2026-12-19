import 'package:flutter_run_tracker_app/models/picked_image.dart';
import 'package:flutter_run_tracker_app/models/run.dart';
import 'package:flutter_run_tracker_app/services/run_service.dart';

/// RunService ที่เก็บข้อมูลในหน่วยความจำ ใช้ใน test แทน Supabase
class InMemoryRunService implements RunService {
  final List<Run> _runs = [];
  int _nextId = 1;
  int _clock = 0;

  @override
  Future<List<Run>> getAllRuns() async {
    return [..._runs]..sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
  }

  @override
  Future<void> insertRun(Run run, {PickedImage? image}) async {
    _runs.add(
      run.copyWith(
        id: 'id-${_nextId++}',
        // เวลาเพิ่มขึ้นทีละ 1 วินาที ให้ลำดับ "ล่าสุดอยู่บนสุด" แน่นอน
        createdAt: DateTime(2026).add(Duration(seconds: _clock++)),
        runImageUrl: image == null ? null : 'https://example.com/${image.name}',
      ),
    );
  }

  @override
  Future<void> updateRun(Run run, {PickedImage? newImage}) async {
    final index = _runs.indexWhere((r) => r.id == run.id);
    if (index == -1) return;
    _runs[index] = newImage != null
        ? run.copyWith(runImageUrl: 'https://example.com/${newImage.name}')
        : run;
  }

  @override
  Future<void> deleteRun(Run run) async {
    _runs.removeWhere((r) => r.id == run.id);
  }
}
