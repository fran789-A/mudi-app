import 'package:flutter/material.dart';
import 'mudi_theme.dart';

class MudiLogoSvg {
  MudiLogoSvg._();

  static const String teal = '''
<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">
  <!-- Cara superior -->
  <path d="M50 8 L86 27 C88 28 88 31 86 32 L50 51 L14 32 C12 31 12 28 14 27 Z" fill="#0D8C92"/>
  <!-- Cara izquierda -->
  <path d="M12 37 L46 55 L46 91 C46 93 43 94 41 93 L12 77 C10 76 10 74 10 72 L10 39 C10 37 11 36 12 37 Z" fill="#0D8C92"/>
  <!-- Cara derecha -->
  <path d="M88 37 L54 55 L54 91 C54 93 57 94 59 93 L88 77 C90 76 90 74 90 72 L90 39 C90 37 89 36 88 37 Z" fill="#0D8C92"/>
</svg>
''';
}

class MudiIsotipo extends StatelessWidget {
  const MudiIsotipo({
    super.key,
    this.size = 28,
    this.color = MudiColors.teal,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MudiIsotipoPainter(color),
    );
  }
}

class _MudiIsotipoPainter extends CustomPainter {
  _MudiIsotipoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // Cara superior
    final top = Path()
      ..moveTo(w * 0.50, h * 0.08)
      ..lineTo(w * 0.86, h * 0.27)
      ..lineTo(w * 0.50, h * 0.48)
      ..lineTo(w * 0.14, h * 0.27)
      ..close();
    canvas.drawPath(top, paint);

    // Cara izquierda
    final left = Path()
      ..moveTo(w * 0.11, h * 0.36)
      ..lineTo(w * 0.46, h * 0.55)
      ..lineTo(w * 0.46, h * 0.92)
      ..lineTo(w * 0.11, h * 0.74)
      ..close();
    canvas.drawPath(left, paint);

    // Cara derecha
    final right = Path()
      ..moveTo(w * 0.89, h * 0.36)
      ..lineTo(w * 0.54, h * 0.55)
      ..lineTo(w * 0.54, h * 0.92)
      ..lineTo(w * 0.89, h * 0.74)
      ..close();
    canvas.drawPath(right, paint);
  }

  @override
  bool shouldRepaint(covariant _MudiIsotipoPainter oldDelegate) =>
      oldDelegate.color != color;
}
