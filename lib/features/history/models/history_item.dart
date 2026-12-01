import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/sign_shape_icon.dart';

enum SignCategory {
  warning('Warning', AppColors.butter),
  regulatory('Regulatory', AppColors.peach),
  info('Info', AppColors.sky);

  const SignCategory(this.label, this.tint);

  final String label;
  final Color tint;
}

class HistoryItem {
  const HistoryItem({
    required this.name,
    required this.category,
    required this.shape,
    required this.day,
    required this.time,
    required this.confidence,
    this.label,
  });

  final String name;
  final SignCategory category;
  final SignShape shape;
  final String day;
  final String time;
  final int confidence;
  final String? label;
}
