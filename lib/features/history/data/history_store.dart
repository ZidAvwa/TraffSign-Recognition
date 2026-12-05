import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_item.dart';

/// Saved recognitions, newest first. Kept on the phone with shared_preferences.
class HistoryStore extends ChangeNotifier {
  HistoryStore._();

  static final HistoryStore instance = HistoryStore._();

  static const _prefsKey = 'history_items';
  static const _maxItems = 200;

  final List<HistoryItem> _items = [];

  List<HistoryItem> get items => List.unmodifiable(_items);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_prefsKey) ?? const [];
      _items.clear();
      for (final entry in raw) {
        try {
          _items.add(
            HistoryItem.fromJson(jsonDecode(entry) as Map<String, dynamic>),
          );
        } catch (_) {
          // Skip an entry that can no longer be read.
        }
      }
      notifyListeners();
    } catch (_) {
      // Start with an empty history if storage is not available.
    }
  }

  Future<void> add(HistoryItem item) async {
    _items.insert(0, item);
    if (_items.length > _maxItems) {
      _items.removeRange(_maxItems, _items.length);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _prefsKey,
        _items.map((item) => jsonEncode(item.toJson())).toList(),
      );
    } catch (_) {
      // The item stays in memory for this session.
    }
  }
}
