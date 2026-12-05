import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/round_icon_button.dart';
import '../../../shared/widgets/sign_shape_icon.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../result/data/sign_catalog.dart';
import '../models/history_item.dart';

class HistoryItemCard extends StatelessWidget {
  const HistoryItemCard({super.key, required this.item});

  final HistoryItem item;

  @override
  Widget build(BuildContext context) {
    final info = SignCatalog.of(item.classId);
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: item.category.tint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SignShapeIcon(
              shape: info.shape,
              size: 30,
              color: info.stroke,
              pointDown: info.pointDown,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.time} · ${item.category.label} · ${item.confidence}%',
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const RoundIconButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'View details',
          ),
        ],
      ),
    );
  }
}
