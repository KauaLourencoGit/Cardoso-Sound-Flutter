import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Logo oficial do Cardoso Sound (círculo estilizado com "CS" e onda sonora),
/// fiel à tela inicial do protótipo no Figma.
class CardosoLogo extends StatelessWidget {
  final double size;
  final Color color;

  const CardosoLogo({
    super.key,
    this.size = 86,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CardosoLogoPainter(color: color),
      ),
    );
  }
}

class _CardosoLogoPainter extends CustomPainter {
  final Color color;

  _CardosoLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, h / 2);
    final double radius = math.min(w, h) * 0.44;

    final Paint strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.052
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Arco externo estilizado (com pequenas aberturas orgânicas como no Figma)
    final Rect outerRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(outerRect, -math.pi * 0.62, math.pi * 1.48, false, strokePaint);
    canvas.drawArc(outerRect, math.pi * 1.02, math.pi * 0.28, false, strokePaint);

    // Letra "C" à esquerda
    final Path cPath = Path()
      ..moveTo(w * 0.37, h * 0.34)
      ..cubicTo(w * 0.16, h * 0.34, w * 0.16, h * 0.66, w * 0.37, h * 0.66);
    canvas.drawPath(cPath, strokePaint);

    // Onda sonora central conectando C -> S
    final Path wavePath = Path()
      ..moveTo(w * 0.34, h * 0.50)
      ..lineTo(w * 0.41, h * 0.50)
      ..lineTo(w * 0.46, h * 0.31)
      ..lineTo(w * 0.52, h * 0.70)
      ..lineTo(w * 0.58, h * 0.40)
      ..lineTo(w * 0.63, h * 0.50);
    canvas.drawPath(wavePath, strokePaint);

    // Letra "S" à direita
    final Path sPath = Path()
      ..moveTo(w * 0.80, h * 0.37)
      ..cubicTo(w * 0.74, h * 0.30, w * 0.60, h * 0.34, w * 0.63, h * 0.45)
      ..cubicTo(w * 0.66, h * 0.53, w * 0.82, h * 0.52, w * 0.80, h * 0.63)
      ..cubicTo(w * 0.78, h * 0.71, w * 0.64, h * 0.71, w * 0.60, h * 0.64);
    canvas.drawPath(sPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _CardosoLogoPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
