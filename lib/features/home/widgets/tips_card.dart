import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class TipsCard extends StatelessWidget {
  const TipsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tips for best results',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 6),
          Text(
            'Keep the sign centered and in the frame. Use good light and avoid blur. One sign per photo works best.',
            style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.body),
          ),
        ],
      ),
    );
  }
}
