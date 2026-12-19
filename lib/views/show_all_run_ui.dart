import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/run.dart';
import '../services/run_service.dart';
import '../widgets/run_form_widgets.dart';
import '../widgets/run_image.dart';
import '../widgets/run_logo.dart';
import 'add_run_ui.dart';
import 'update_delete_run_ui.dart';

/// หน้าแสดงข้อมูลการวิ่งทั้งหมด
/// - ถ้ายังไม่มีข้อมูล แสดงแค่โลโก้และข้อความ "วิ่งกันเถอะ"
/// - กดที่รายการเพื่อไปหน้าแก้ไข/ลบ
/// - กดปุ่ม + เพื่อไปหน้าเพิ่มข้อมูล
class ShowAllRunUi extends StatefulWidget {
  const ShowAllRunUi({super.key});

  @override
  State<ShowAllRunUi> createState() => _ShowAllRunUiState();
}

class _ShowAllRunUiState extends State<ShowAllRunUi> {
  late Future<List<Run>> _runsFuture;

  @override
  void initState() {
    super.initState();
    _runsFuture = RunService.instance.getAllRuns();
  }

  void _reload() {
    setState(() {
      _runsFuture = RunService.instance.getAllRuns();
    });
  }

  Future<void> _openAddRun() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddRunUi()),
    );
    _reload();
  }

  Future<void> _openUpdateDeleteRun(Run run) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UpdateDeleteRunUi(run: run)),
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Run Tracker')),
      // ดึงลงเพื่อโหลดข้อมูลใหม่ได้ / โลโก้และหัวข้อเลื่อนไปพร้อมรายการ
      body: RefreshIndicator(
        color: AppColors.accent,
        onRefresh: () async {
          _reload();
          await _runsFuture;
        },
        child: FutureBuilder<List<Run>>(
          future: _runsFuture,
          builder: (context, snapshot) {
            final Widget content;
            if (snapshot.connectionState == ConnectionState.waiting) {
              content = const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Center(child: CircularProgressIndicator()),
              );
            } else if (snapshot.hasError) {
              content = Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'เกิดข้อผิดพลาด: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              );
            } else {
              final runs = snapshot.data ?? [];
              content = Column(
                children: [
                  for (final run in runs)
                    _RunItem(run: run, onTap: () => _openUpdateDeleteRun(run)),
                ],
              );
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                // รูปโลโก้มีขอบโปร่งใสด้านล่าง ตัดความสูงออก 15%
                // เพื่อให้ "วิ่งกันเถอะ" ขยับขึ้นมาชิดโลโก้
                const Align(
                  alignment: Alignment.topCenter,
                  heightFactor: 0.85,
                  child: RunLogo(size: 240),
                ),
                const Text(
                  'วิ่งกันเถอะ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                content,
              ],
            );
          },
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        tooltip: 'เพิ่มข้อมูลการวิ่ง',
        onPressed: _openAddRun,
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// รายการวิ่ง 1 รายการ
class _RunItem extends StatelessWidget {
  final Run run;
  final VoidCallback onTap;

  const _RunItem({required this.run, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.itemBackground,
      elevation: 1,
      shadowColor: Colors.black26,
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      // แถบแดงด้านซ้ายของแต่ละรายการ
      child: Container(
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: AppColors.accent, width: 4)),
        ),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          leading: RunImage(imageUrl: run.runImageUrl, size: 48),
          title: Text(
            'วิ่งที่: ${run.runWhere}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'วิ่งกับ: ${run.runPerson}  •  ระยะทาง ${formatDistance(run.runDistance)} กม.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: AppColors.danger,
          ),
        ),
      ),
    );
  }
}
