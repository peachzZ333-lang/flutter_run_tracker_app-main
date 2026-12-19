import 'package:material_ui/material_ui.dart';

import 'run_logo.dart';

/// แสดงรูปการวิ่งจาก URL ของ Supabase Storage
/// ถ้าไม่มีรูป หรือโหลดรูปไม่สำเร็จ จะแสดงโลโก้แทน
class RunImage extends StatelessWidget {
  final String? imageUrl;
  final double size;
  final double borderRadius;

  const RunImage({
    super.key,
    required this.imageUrl,
    this.size = 50,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final Widget fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: RunLogo(size: size),
    );

    if (url == null || !url.startsWith('http')) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
