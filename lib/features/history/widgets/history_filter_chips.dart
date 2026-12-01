import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/history_item.dart';

class HistoryFilterChips extends StatelessWidget {
  const HistoryFilterChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final SignCategory? selected;
  final ValueChanged<SignCategory?> onChanged;

  Widget _chip(String text, bool isSelected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(text),
      selected: isSelected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: AppColors.sage,
      backgroundColor: AppColors.sand,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          _chip('All', selected == null, () => onChanged(null)),
          for (final category in SignCategory.values) ...[
            const SizedBox(width: 8),
            _chip(
              category.label,
              selected == category,
              () => onChanged(category),
            ),
          ],
        ],
      ),
    );
  }
}
