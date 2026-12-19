import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../models/picked_image.dart';
import '../models/run.dart';
import '../services/run_service.dart';
import '../widgets/run_form_widgets.dart';

/// หน้าเพิ่มข้อมูลการวิ่ง
/// - จะถ่ายภาพ/เลือกภาพหรือไม่ก็ได้
/// - ตรวจสอบ (Validate) ข้อมูลก่อนบันทึก
/// - ปุ่มบันทึก: บันทึกลง Database และอัปโหลดรูป (ถ้ามี) ไปที่ Storage
/// - ปุ่มยกเลิก: ล้างข้อมูลที่ป้อนและรูปที่เลือก
class AddRunUi extends StatefulWidget {
  const AddRunUi({super.key});

  @override
  State<AddRunUi> createState() => _AddRunUiState();
}

class _AddRunUiState extends State<AddRunUi> {
  final _formKey = GlobalKey<FormState>();
  final _whereCtrl = TextEditingController();
  final _personCtrl = TextEditingController();
  final _distanceCtrl = TextEditingController();
  PickedImage? _image;
  bool _saving = false;

  @override
  void dispose() {
    _whereCtrl.dispose();
    _personCtrl.dispose();
    _distanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await pickRunImage(context);
    if (image != null) setState(() => _image = image);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await RunService.instance.insertRun(
        Run(
          runWhere: _whereCtrl.text.trim(),
          runPerson: _personCtrl.text.trim(),
          runDistance: double.parse(_distanceCtrl.text.trim()),
        ),
        image: _image,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('บันทึกข้อมูลการวิ่งเรียบร้อยแล้ว')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('บันทึกไม่สำเร็จ: $e')));
    }
  }

  void _clear() {
    FocusScope.of(context).unfocus();
    _formKey.currentState!.reset();
    _whereCtrl.clear();
    _personCtrl.clear();
    _distanceCtrl.clear();
    setState(() => _image = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Run Tracker (เพิ่ม)')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RunImagePickerBox(pickedImage: _image, onTap: _pickImage),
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
                  text: _saving ? 'กำลังบันทึก...' : 'บันทึกการวิ่ง',
                  color: AppColors.save,
                  onPressed: _saving ? null : _save,
                ),
                const SizedBox(height: 12),
                RunButton(
                  text: 'ยกเลิก',
                  color: AppColors.danger,
                  onPressed: _saving ? null : _clear,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
