import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class SignScenePreview extends StatelessWidget {
  const SignScenePreview({super.key, this.imagePath});

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 260,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.card, width: 3),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: imagePath == null
          ? const CustomPaint(painter: _ScenePainter())
          : Image.file(
              File(imagePath!),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 344;
    final dy = (size.height - 256 * s) / 2 - 64 * s;
    Offset p(double x, double y) => Offset(x * s, y * s + dy);
    Rect r(double x, double y, double w, double h) =>
        Rect.fromLTWH(x * s, y * s + dy, w * s, h * s);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.sceneSky,
    );
    canvas.drawOval(
      Rect.fromCenter(center: p(70, 90), width: 92 * s, height: 28 * s),
      Paint()..color = const Color(0xB3FFFFFF),
    );
    canvas.drawOval(
      Rect.fromCenter(center: p(100, 270), width: 380 * s, height: 140 * s),
      Paint()..color = AppColors.sceneHill,
    );

    final road = Path()
      ..moveTo(p(110, 384).dx, p(110, 384).dy)
      ..lineTo(p(234, 384).dx, p(234, 384).dy)
      ..lineTo(p(190, 250).dx, p(190, 250).dy)
      ..lineTo(p(154, 250).dx, p(154, 250).dy)
      ..close();
    canvas.drawPath(road, Paint()..color = AppColors.sceneRoad);

    canvas.drawRRect(
      RRect.fromRectAndRadius(r(236, 170, 8, 120), Radius.circular(3 * s)),
      Paint()..color = AppColors.scenePost,
    );

    canvas.drawCircle(p(240, 132), 42 * s, Paint()..color = AppColors.card);
    canvas.drawCircle(
      p(240, 132),
      42 * s,
      Paint()
        ..color = AppColors.coral
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9 * s,
    );

    final text = TextPainter(
      text: TextSpan(
        text: '40',
        style: TextStyle(
          color: AppColors.ink,
          fontSize: 38 * s,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, p(240, 132) - Offset(text.width / 2, text.height / 2));

    canvas.drawRRect(
      RRect.fromRectAndRadius(r(186, 78, 108, 108), Radius.circular(14 * s)),
      Paint()
        ..color = AppColors.detectGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * s,
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => false;
}
