import 'package:material_ui/material_ui.dart';

/// โลโก้แอป (assets/Icon/Logo.png)
///
/// โลโก้เป็นสีดำ-แดงบนพื้นโปร่งใส ถ้าวางบนพื้นสีเข้ม (เช่นหน้า Splash)
/// ให้ใช้ [onDark] = true เพื่อวางโลโก้ไว้ในวงกลมสีขาว จะได้มองเห็นชัด
class RunLogo extends StatelessWidget {
  static const String assetPath = 'assets/Icon/Logo.png';

  final double size;
  final bool onDark;

  const RunLogo({super.key, this.size = 100, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    if (!onDark) {
      return Image.asset(assetPath, width: size, height: size);
    }

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.06),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Image.asset(assetPath),
    );
  }
}
