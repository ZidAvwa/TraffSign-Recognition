import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

enum SignCategory {
  warning('Warning', AppColors.butter),
  regulatory('Regulatory', AppColors.peach),
  info('Info', AppColors.sky);

  const SignCategory(this.label, this.tint);

  final String label;
  final Color tint;
}

/// One saved recognition. The icon, shape and symbol are looked up from
/// [classId] in SignCatalog, so only the essentials are stored.
class HistoryItem {
  const HistoryItem({
    required this.classId,
    required this.name,
    required this.category,
    required this.savedAt,
    required this.confidence,
  });

  final String classId;
  final String name;
  final SignCategory category;
  final DateTime savedAt;
  final int confidence;

  String get day {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final saved = DateTime(savedAt.year, savedAt.month, savedAt.day);
    final diff = today.difference(saved).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${_two(savedAt.day)}/${_two(savedAt.month)}/${savedAt.year}';
  }

  String get time => '${_two(savedAt.hour)}:${_two(savedAt.minute)}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  Map<String, dynamic> toJson() => {
        'classId': classId,
        'name': name,
        'category': category.name,
        'savedAt': savedAt.toIso8601String(),
        'confidence': confidence,
      };

  factory HistoryItem.fromJson(Map<String, dynamic> j) => HistoryItem(
        classId: j['classId'] as String,
        name: j['name'] as String,
        category: SignCategory.values.firstWhere(
          (c) => c.name == j['category'],
          orElse: () => SignCategory.regulatory,
        ),
        savedAt: DateTime.parse(j['savedAt'] as String),
        confidence: (j['confidence'] as num).toInt(),
      );
}
