import 'package:flutter/material.dart';
import 'package:ayah_lock/core/constants/app_colors.dart';

/// Subtle geometric Islamic pattern background.
/// Draws repeating star/octagon patterns with low opacity.
class GeometricPattern extends StatelessWidget {
  const GeometricPattern({
    super.key,
    this.color,
    this.opacity = 0.05,
    this.patternSize = 60,
  });

  final Color? color;
  final double opacity;
  final double patternSize;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _IslamicPatternPainter(
        color: (color ?? AppColors.gold).withValues(alpha: opacity),
        patternSize: patternSize,
      ),
      size: Size.infinite,
    );
  }
}

class _IslamicPatternPainter extends CustomPainter {
  _IslamicPatternPainter({
    required this.color,
    required this.patternSize,
  });

  final Color color;
  final double patternSize;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final rows = (size.height / patternSize).ceil() + 1;
    final cols = (size.width / patternSize).ceil() + 1;

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final cx = col * patternSize + patternSize / 2;
        final cy = row * patternSize + patternSize / 2;
        _drawOctagonStar(canvas, paint, cx, cy, patternSize * 0.35);
      }
    }
  }

  void _drawOctagonStar(
    Canvas canvas,
    Paint paint,
    double cx,
    double cy,
    double radius,
  ) {
    // Draw an 8-pointed star (common Islamic geometric motif)
    final path = Path();
    const int points = 8;

    for (int i = 0; i < points; i++) {
      final angle = (i * 3.14159 * 2 / points) - 3.14159 / 2;
      final innerAngle = angle + 3.14159 / points;

      final outerX = cx + radius * _cos(angle);
      final outerY = cy + radius * _sin(angle);
      final innerX = cx + (radius * 0.5) * _cos(innerAngle);
      final innerY = cy + (radius * 0.5) * _sin(innerAngle);

      if (i == 0) {
        path.moveTo(outerX, outerY);
      } else {
        path.lineTo(outerX, outerY);
      }
      path.lineTo(innerX, innerY);
    }

    path.close();
    canvas.drawPath(path, paint);

    // Draw inner octagon
    final innerPath = Path();
    final innerRadius = radius * 0.3;

    for (int i = 0; i < 8; i++) {
      final angle = (i * 3.14159 * 2 / 8) - 3.14159 / 2;
      final x = cx + innerRadius * _cos(angle);
      final y = cy + innerRadius * _sin(angle);

      if (i == 0) {
        innerPath.moveTo(x, y);
      } else {
        innerPath.lineTo(x, y);
      }
    }
    innerPath.close();
    canvas.drawPath(innerPath, paint);
  }

  double _cos(double angle) => angle == 0 ? 1.0 : _cosImpl(angle);
  double _sin(double angle) => angle == 0 ? 0.0 : _sinImpl(angle);

  double _cosImpl(double angle) {
    // Simple cos approximation to avoid dart:math import in painter
    return _taylorCos(angle);
  }

  double _sinImpl(double angle) {
    return _taylorCos(angle - 3.14159 / 2) * -1;
  }

  double _taylorCos(double x) {
    // Normalize to [-pi, pi]
    while (x > 3.14159) {
      x -= 2 * 3.14159;
    }
    while (x < -3.14159) {
      x += 2 * 3.14159;
    }
    final x2 = x * x;
    return 1 - x2 / 2 + x2 * x2 / 24 - x2 * x2 * x2 / 720;
  }

  @override
  bool shouldRepaint(covariant _IslamicPatternPainter oldDelegate) {
    return color != oldDelegate.color ||
        patternSize != oldDelegate.patternSize;
  }
}
