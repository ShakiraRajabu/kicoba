// lib/widgets/geometric_logo.dart
import 'package:flutter/material.dart';

// Geometric SVG-inspired logo using CustomPainter
class GeometricLogo extends StatelessWidget {
  const GeometricLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GeometricLogoPainter(),
      size: const Size(32, 32),
    );
  }
}

class _GeometricLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF2563EB);

    // Main diamond shape
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height / 2);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(0, size.height / 2);
    path.close();
    canvas.drawPath(path, paint);

    // Inner triangle (white accent)
    final innerPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.white;

    final innerPath = Path();
    final inset = size.width * 0.15;
    innerPath.moveTo(size.width / 2, inset);
    innerPath.lineTo(size.width - inset, size.height / 2);
    innerPath.lineTo(size.width / 2, size.height - inset);
    innerPath.lineTo(inset, size.height / 2);
    innerPath.close();
    canvas.drawPath(innerPath, innerPaint);

    // Small accent circle
    final circlePaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF2563EB);
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.08,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}