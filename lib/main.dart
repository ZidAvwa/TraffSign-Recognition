import 'package:flutter/material.dart';

import 'app.dart';
import 'core/api/recognition_api.dart';
import 'features/history/data/history_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConfig.load();
  await HistoryStore.instance.load();
  runApp(const RoadLensApp());
}
