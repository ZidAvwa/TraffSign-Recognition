import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class InfoBlock extends StatelessWidget {
  const InfoBlock({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          body,
          style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.body),
        ),
      ],
    );
  }
}
