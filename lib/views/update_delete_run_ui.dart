import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/picked_image.dart';
import '../models/run.dart';
import '../services/run_service.dart';
import '../widgets/run_form_widgets.dart';
import '../widgets/run_logo.dart';

/// หน้าแก้ไข/ลบข้อมูลการวิ่ง
/// - แก้ไขได้ทุกข้อมูล รวมถึงเปลี่ยนรูป
/// - บันทึกแก้ไข: ถ้าเปลี่ยนรูป จะลบรูปเก่าออกจาก Storage แล้วอัปโหลดรูปใหม่
/// - ลบ: ลบข้อมูลออกจาก Database และลบรูป (ถ้ามี) ออกจาก Storage
class UpdateDeleteRunUi extends StatefulWidget {
  final Run run;

  const UpdateDeleteRunUi({super.key, required this.run});

  @override
  State<UpdateDeleteRunUi> createState() => _UpdateDeleteRunUiState();
}

class _UpdateDeleteRunUiState extends State<UpdateDeleteRunUi> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _whereCtrl;
  late final TextEditingController _personCtrl;
  late final TextEditingController _distanceCtrl;
  PickedImage? _newImage;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _whereCtrl = TextEditingController(text: widget.run.runWhere);
    _personCtrl = TextEditingController(text: widget.run.runPerson);
    _distanceCtrl = TextEditingController(
      text: formatDistance(widget.run.runDistance),
    );
  }

  @override
  void dispose() {
    _whereCtrl.dispose();
    _personCtrl.dispose();
    _distanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await pickRunImage(context);
    if (image != null) setState(() => _newImage = image);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _update() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _busy = true);
    try {
      await RunService.instance.updateRun(
        widget.run.copyWith(
          runWhere: _whereCtrl.text.trim(),
          runPerson: _personCtrl.text.trim(),
          runDistance: double.parse(_distanceCtrl.text.trim()),
        ),
        newImage: _newImage,
      );
      if (!mounted) return;
      _showMessage('แก้ไขข้อมูลเรียบร้อยแล้ว');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage('แก้ไขไม่สำเร็จ: $e');
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: Text(
          'ต้องการลบข้อมูลการวิ่งที่ "${widget.run.runWhere}" ใช่ไหม?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await RunService.instance.deleteRun(widget.run);
      if (!mounted) return;
      _showMessage('ลบข้อมูลเรียบร้อยแล้ว');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showMessage('ลบไม่สำเร็จ: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Run Tracker (แก้ไข/ลบ)')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RunImagePickerBox(
                  pickedImage: _newImage,
                  imageUrl: widget.run.runImageUrl,
                  onTap: _pickImage,
                  // ไม่มีรูปเดิม: แสดงโลโก้ตามแบบ (แตะเพื่อถ่ายภาพ/เลือกภาพได้)
                  placeholder: const RunLogo(size: 150),
                ),
                const SizedBox(height: 24),
                RunTextField(
                  label: 'วิ่งที่ไหน',
                  hint: 'เช่น สวนลุมพินี, สนามกีฬากลางจังหวัด',
                  controller: _whereCtrl,
                  validator: (v) =>
                      requiredValidator(v, 'กรุณาป้อนสถานที่วิ่ง'),
                ),
                RunTextField(
                  label: 'วิ่งกับใคร',
                  hint: 'เช่น เพื่อน, ครอบครัว, คนเดียว',
                  controller: _personCtrl,
                  validator: (v) =>
                      requiredValidator(v, 'กรุณาป้อนชื่อคนที่วิ่งด้วย'),
                ),
                RunTextField(
                  label: 'ระยะทาง (กม.)',
                  hint: 'เช่น 5.2',
                  controller: _distanceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: distanceValidator,
                ),
                const SizedBox(height: 8),
                RunButton(
                  text: 'บันทึกแก้ไข',
                  color: AppColors.save,
                  onPressed: _busy ? null : _update,
                ),
                const SizedBox(height: 12),
                RunButton(
                  text: 'ลบข้อมูล',
                  color: AppColors.danger,
                  onPressed: _busy ? null : _delete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
