import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/round_icon_button.dart';
import '../../shared/widgets/screen_header.dart';
import 'data/history_store.dart';
import 'models/history_item.dart';
import 'widgets/history_filter_chips.dart';
import 'widgets/history_item_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  SignCategory? _filter;

  List<Widget> _buildRows(List<HistoryItem> all) {
    final items = _filter == null
        ? all
        : all.where((item) => item.category == _filter).toList();

    final rows = <Widget>[];
    String? currentDay;
    for (final item in items) {
      if (item.day != currentDay) {
        currentDay = item.day;
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              item.day,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.muted,
              ),
            ),
          ),
        );
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: HistoryItemCard(item: item),
        ),
      );
    }

    if (rows.isEmpty) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 32),
          child: Center(
            child: Text(
              all.isEmpty
                  ? 'No signs saved yet'
                  : 'No signs in this category yet',
              style: const TextStyle(fontSize: 14, color: AppColors.muted),
            ),
          ),
        ),
      );
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: ScreenHeader(
              title: 'History',
              subtitle: 'Signs you have recognized',
              trailing: RoundIconButton(
                icon: Icons.search_rounded,
                tooltip: 'Search',
              ),
            ),
          ),
          HistoryFilterChips(
            selected: _filter,
            onChanged: (value) => setState(() => _filter = value),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: HistoryStore.instance,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                children: _buildRows(HistoryStore.instance.items),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
