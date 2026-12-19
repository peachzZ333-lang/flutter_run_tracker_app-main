import 'dart:typed_data';

/// รูปที่ผู้ใช้เพิ่งถ่าย/เลือก เก็บเป็นไบต์ จึงใช้ได้ทั้งบนมือถือและ Web
/// (Web ไม่มีไฟล์ในเครื่องให้ใช้ Image.file / dart:io File)
class PickedImage {
  final Uint8List bytes;

  /// ชื่อไฟล์เดิม เช่น IMG_0001.jpg (ใช้หานามสกุลไฟล์)
  final String name;
  final String? mimeType;

  const PickedImage({required this.bytes, required this.name, this.mimeType});

  /// นามสกุลไฟล์ (ตัวเล็ก) ถ้าไม่มีใช้ jpg
  String get extension {
    final dot = name.lastIndexOf('.');
    if (dot == -1 || dot == name.length - 1) return 'jpg';
    return name.substring(dot + 1).toLowerCase();
  }

  /// ประเภทไฟล์สำหรับส่งให้ Storage
  String get contentType {
    if (mimeType != null && mimeType!.startsWith('image/')) return mimeType!;
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      default:
        return 'image/jpeg';
    }
  }
}
