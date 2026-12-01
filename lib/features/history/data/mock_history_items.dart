import '../../../shared/widgets/sign_shape_icon.dart';
import '../models/history_item.dart';

const mockHistoryItems = [
  HistoryItem(
    name: 'Speed Limit 40',
    category: SignCategory.regulatory,
    shape: SignShape.circle,
    day: 'Today',
    time: '09:41',
    confidence: 96,
  ),
  HistoryItem(
    name: 'Stop',
    category: SignCategory.regulatory,
    shape: SignShape.octagon,
    day: 'Today',
    time: '09:38',
    confidence: 98,
  ),
  HistoryItem(
    name: 'Pedestrian Crossing',
    category: SignCategory.warning,
    shape: SignShape.triangle,
    day: 'Today',
    time: '09:30',
    confidence: 91,
  ),
  HistoryItem(
    name: 'Parking Area',
    category: SignCategory.info,
    shape: SignShape.square,
    day: 'Yesterday',
    time: '17:20',
    confidence: 94,
    label: 'P',
  ),
  HistoryItem(
    name: 'No Parking',
    category: SignCategory.regulatory,
    shape: SignShape.circle,
    day: 'Yesterday',
    time: '17:12',
    confidence: 89,
  ),
];
