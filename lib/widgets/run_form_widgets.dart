import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/picked_image.dart';
import 'run_image.dart';

/// ช่องกรอกข้อมูลพร้อมหัวข้อด้านบน
/// คำอธิบาย (hint) จะซ่อนเมื่อคลิกที่ช่อง และกลับมาแสดงเมื่อออกจากช่องโดยยังไม่กรอก
class RunTextField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const RunTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.validator,
  });

  @override
  State<RunTextField> createState() => _RunTextFieldState();
}

class _RunTextFieldState extends State<RunTextField> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            decoration: InputDecoration(
              hintText: _focusNode.hasFocus ? null : widget.hint,
              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ปุ่มเต็มความกว้าง
class RunButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback? onPressed;

  const RunButton({
    super.key,
    required this.text,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        onPressed: onPressed,
        child: Text(text, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}

/// กล่องรูปภาพที่กดเพื่อถ่ายภาพหรือเลือกภาพได้
/// - ถ้ามีรูปที่เพิ่งเลือก (pickedImage) จะแสดงรูปนั้น
/// - ถ้าไม่มี แต่มีรูปเดิม (imageUrl) จะแสดงรูปเดิม
/// - ถ้าไม่มีทั้งคู่ จะแสดง [placeholder] (ถ้ากำหนด) หรือไอคอนกล้อง
class RunImagePickerBox extends StatelessWidget {
  final PickedImage? pickedImage;
  final String? imageUrl;
  final VoidCallback onTap;
  final double size;
  final Widget? placeholder;

  const RunImagePickerBox({
    super.key,
    required this.pickedImage,
    required this.onTap,
    this.imageUrl,
    this.size = 150,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (pickedImage != null) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        // แสดงจากไบต์ (Image.memory) ใช้ได้ทั้งมือถือและ Web
        child: Image.memory(
          pickedImage!.bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    } else if (imageUrl != null && imageUrl!.isNotEmpty) {
      content = RunImage(imageUrl: imageUrl, size: size, borderRadius: 12);
    } else if (placeholder != null) {
      content = placeholder!;
    } else {
      content = Icon(
        Icons.add_a_photo,
        size: size * 0.75,
        color: Colors.grey.shade400,
      );
    }

    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              content,
              // ป้ายกล้องมุมขวาล่าง บอกว่าแตะเพื่อเปลี่ยนรูปได้
              if (pickedImage != null ||
                  (imageUrl != null && imageUrl!.isNotEmpty) ||
                  placeholder != null)
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.black54,
                    child: const Icon(
                      Icons.camera_alt,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// แสดงตัวเลือก กล้อง / คลังภาพ แล้วคืนรูปที่เลือก (หรือ null ถ้ายกเลิก)
Future<PickedImage?> pickRunImage(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('ถ่ายภาพ'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('เลือกจากคลังภาพ'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;

  final picked = await ImagePicker().pickImage(
    source: source,
    imageQuality: 75,
    maxWidth: 1080,
  );
  if (picked == null) return null;

  return PickedImage(
    bytes: await picked.readAsBytes(),
    name: picked.name,
    mimeType: picked.mimeType,
  );
}

/// ตรวจช่องข้อความว่าไม่ว่าง
String? requiredValidator(String? value, String message) {
  if (value == null || value.trim().isEmpty) return message;
  return null;
}

/// ตรวจระยะทางว่าเป็นตัวเลขมากกว่า 0
String? distanceValidator(String? value) {
  if (value == null || value.trim().isEmpty) return 'กรุณาป้อนระยะทาง';
  final distance = double.tryParse(value.trim());
  if (distance == null) return 'ระยะทางต้องเป็นตัวเลข';
  if (distance <= 0) return 'ระยะทางต้องมากกว่า 0';
  return null;
}

/// แปลงระยะทางให้อ่านง่าย เช่น 5.0 -> "5", 5.25 -> "5.25"
String formatDistance(double distance) {
  return distance == distance.roundToDouble()
      ? distance.toStringAsFixed(0)
      : distance.toString();
}
