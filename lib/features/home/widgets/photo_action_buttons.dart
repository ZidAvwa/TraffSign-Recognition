import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class PhotoActionButtons extends StatelessWidget {
  const PhotoActionButtons({
    super.key,
    required this.onTakePhoto,
    required this.onChooseFromGallery,
  });

  final VoidCallback onTakePhoto;
  final VoidCallback onChooseFromGallery;

  static const _shape = StadiumBorder();
  static const _label = TextStyle(fontSize: 16, fontWeight: FontWeight.w800);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: onTakePhoto,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: AppColors.cream,
              shape: _shape,
              textStyle: _label,
            ),
            child: const Text('Take photo'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: onChooseFromGallery,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sand,
              foregroundColor: AppColors.ink,
              shape: _shape,
              textStyle: _label,
            ),
            child: const Text('Choose from gallery'),
          ),
        ),
      ],
    );
  }
}
