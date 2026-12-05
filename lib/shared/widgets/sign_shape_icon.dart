import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum SignShape { circle, triangle, octagon, square }

class SignShapeIcon extends StatelessWidget {
  const SignShapeIcon({
    super.key,
    required this.shape,
    required this.size,
    this.label,
    this.color,
    this.pointDown = false,
  });

  final SignShape shape;
  final double size;
  final String? label;

  /// Border color. Defaults to the usual color of the shape.
  final Color? color;

  /// Only for [SignShape.triangle]: the "give way" sign points down.
  final bool pointDown;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SignPainter(
        shape: shape,
        label: label,
        color: color,
        pointDown: pointDown,
      ),
    );
  }
}

class _SignPainter extends CustomPainter {
  const _SignPainter({
    required this.shape,
    this.label,
    this.color,
    this.pointDown = false,
  });

  final SignShape shape;
  final String? label;
  final Color? color;
  final bool pointDown;

  Color get _stroke =>
      color ??
      switch (shape) {
        SignShape.circle || SignShape.octagon => AppColors.coral,
        SignShape.triangle => AppColors.amber,
        SignShape.square => AppColors.signBlue,
      };

  Path _polygon(List<Offset> points, double w) {
    final path = Path()
      ..moveTo(points.first.dx * w, points.first.dy * w);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx * w, point.dy * w);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final strokeWidth = w * (w > 60 ? 0.08 : 0.12);
    final fill = Paint()..color = AppColors.card;
    final line = Paint()
      ..color = _stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;

    switch (shape) {
      case SignShape.circle:
        final center = Offset(w / 2, w / 2);
        final radius = w / 2 - strokeWidth / 2;
        canvas.drawCircle(center, radius, fill);
        canvas.drawCircle(center, radius, line);
      case SignShape.triangle:
        final path = _polygon(
          pointDown
              ? const [Offset(0.5, 0.87), Offset(0.9, 0.17), Offset(0.1, 0.17)]
              : const [Offset(0.5, 0.13), Offset(0.9, 0.83), Offset(0.1, 0.83)],
          w,
        );
        canvas.drawPath(path, fill);
        canvas.drawPath(path, line);
      case SignShape.octagon:
        final path = _polygon(
          const [
            Offset(10 / 30, 3 / 30),
            Offset(20 / 30, 3 / 30),
            Offset(27 / 30, 10 / 30),
            Offset(27 / 30, 20 / 30),
            Offset(20 / 30, 27 / 30),
            Offset(10 / 30, 27 / 30),
            Offset(3 / 30, 20 / 30),
            Offset(3 / 30, 10 / 30),
          ],
          w,
        );
        canvas.drawPath(path, fill);
        canvas.drawPath(path, line);
      case SignShape.square:
        final rrect = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 4 / 30, w * 4 / 30, w * 22 / 30, w * 22 / 30),
          Radius.circular(w * 4 / 30),
        );
        canvas.drawRRect(rrect, fill);
        canvas.drawRRect(rrect, line);
    }

    if (label != null) {
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: AppColors.ink,
            fontSize: w * 0.38,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        Offset((w - painter.width) / 2, (w - painter.height) / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SignPainter old) =>
      old.shape != shape ||
      old.label != label ||
      old.color != color ||
      old.pointDown != pointDown;
}
