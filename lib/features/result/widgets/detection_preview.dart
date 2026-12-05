import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/api/recognition_api.dart';
import '../../../core/theme/app_colors.dart';

/// The user's photo with a box around every sign the server found.
/// The selected sign gets a thick box, the others a thin one.
class DetectionPreview extends StatelessWidget {
  const DetectionPreview({
    super.key,
    required this.imagePath,
    required this.imageWidth,
    required this.imageHeight,
    this.results = const [],
    this.selected = 0,
  });

  final String imagePath;
  final int imageWidth;
  final int imageHeight;
  final List<SignResult> results;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final ratio = (imageWidth > 0 && imageHeight > 0)
        ? imageWidth / imageHeight
        : 4 / 3;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(
        aspectRatio: ratio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(File(imagePath), fit: BoxFit.fill),
            CustomPaint(
              painter: _BoxPainter(
                results: results,
                selected: selected,
                imageWidth: imageWidth,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BoxPainter extends CustomPainter {
  const _BoxPainter({
    required this.results,
    required this.selected,
    required this.imageWidth,
  });

  final List<SignResult> results;
  final int selected;
  final int imageWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (imageWidth <= 0) return;
    final scale = size.width / imageWidth;
    for (var i = 0; i < results.length; i++) {
      final b = results[i].box;
      final rect = Rect.fromLTWH(
        b.x * scale,
        b.y * scale,
        b.w * scale,
        b.h * scale,
      );
      final isSelected = i == selected;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()
          ..color = isSelected
              ? AppColors.detectGreen
              : const Color(0x8C5DAA85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSelected ? 4 : 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BoxPainter old) =>
      old.results != results ||
      old.selected != selected ||
      old.imageWidth != imageWidth;
}
