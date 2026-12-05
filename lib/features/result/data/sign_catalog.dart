import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/sign_shape_icon.dart';
import '../../history/models/history_item.dart';

/// Everything the app shows about one of the 8 signs. The server only sends
/// the class id, name, category and driver action; the rest is fixed here.
class SignInfo {
  const SignInfo({
    required this.shape,
    required this.stroke,
    required this.colorLabel,
    required this.shapeLabel,
    required this.symbolLabel,
    required this.meaning,
    this.pointDown = false,
    this.iconLabel,
    this.symbolText,
    this.symbolIcon,
  });

  final SignShape shape;
  final Color stroke;
  final String colorLabel;
  final String shapeLabel;
  final String symbolLabel;
  final String meaning;
  final bool pointDown;
  final String? iconLabel; // text drawn inside the big sign icon
  final String? symbolText; // text shown in the "Symbol" tile
  final IconData? symbolIcon; // or an icon shown in the "Symbol" tile
}

class SignCatalog {
  SignCatalog._();

  static const String supportedSigns =
      'RoadLens knows 8 signs: Stop, Give way, No entry, Speed limit 30, '
      'Speed limit 50, Proceed straight, Turn right and Railway crossing.';

  static SignInfo of(String classId) => _items[classId] ?? _fallback;

  /// The server's four groups become the app's three filter groups.
  static SignCategory categoryOf(String serverCategory) =>
      serverCategory == 'Warning'
          ? SignCategory.warning
          : SignCategory.regulatory;

  static const _fallback = SignInfo(
    shape: SignShape.circle,
    stroke: AppColors.ink,
    colorLabel: 'Unknown',
    shapeLabel: 'Unknown',
    symbolLabel: 'Unknown',
    meaning: 'This sign is not in the list of signs RoadLens knows.',
  );

  static const _items = <String, SignInfo>{
    'II-2': SignInfo(
      shape: SignShape.octagon,
      stroke: AppColors.coral,
      colorLabel: 'Red, white',
      shapeLabel: 'Octagon',
      symbolLabel: 'Word STOP',
      symbolIcon: Icons.front_hand_rounded,
      meaning:
          'Drivers must stop completely at the line and give way to all '
          'traffic on the road ahead.',
    ),
    'II-1': SignInfo(
      shape: SignShape.triangle,
      pointDown: true,
      stroke: AppColors.coral,
      colorLabel: 'Red, white',
      shapeLabel: 'Triangle (pointing down)',
      symbolLabel: 'Plain triangle',
      symbolIcon: Icons.arrow_downward_rounded,
      meaning:
          'You must give way to traffic on the road you are joining or '
          'crossing.',
    ),
    'II-4': SignInfo(
      shape: SignShape.circle,
      stroke: AppColors.coral,
      colorLabel: 'Red, white',
      shapeLabel: 'Circle',
      symbolLabel: 'White bar',
      symbolIcon: Icons.remove_rounded,
      meaning: 'Vehicles may not enter this road from this direction.',
    ),
    'II-30-50': SignInfo(
      shape: SignShape.circle,
      stroke: AppColors.coral,
      colorLabel: 'Red, white',
      shapeLabel: 'Circle',
      symbolLabel: 'Number 50',
      iconLabel: '50',
      symbolText: '50',
      meaning: 'The maximum speed on this road is 50 km per hour.',
    ),
    'II-30-30': SignInfo(
      shape: SignShape.circle,
      stroke: AppColors.coral,
      colorLabel: 'Red, white',
      shapeLabel: 'Circle',
      symbolLabel: 'Number 30',
      iconLabel: '30',
      symbolText: '30',
      meaning: 'The maximum speed on this road is 30 km per hour.',
    ),
    'II-45': SignInfo(
      shape: SignShape.circle,
      stroke: AppColors.signBlue,
      colorLabel: 'Blue, white',
      shapeLabel: 'Circle',
      symbolLabel: 'Arrow up',
      symbolIcon: Icons.arrow_upward_rounded,
      meaning: 'Vehicles must continue straight ahead and may not turn here.',
    ),
    'II-45.2': SignInfo(
      shape: SignShape.circle,
      stroke: AppColors.signBlue,
      colorLabel: 'Blue, white',
      shapeLabel: 'Circle',
      symbolLabel: 'Arrow right',
      symbolIcon: Icons.arrow_forward_rounded,
      meaning: 'Vehicles must turn right here.',
    ),
    'I-1': SignInfo(
      shape: SignShape.triangle,
      stroke: AppColors.coral,
      colorLabel: 'Red, white',
      shapeLabel: 'Triangle',
      symbolLabel: 'Train',
      symbolIcon: Icons.train_rounded,
      meaning:
          'A railway line with a single track crosses the road ahead. '
          'Trains may pass.',
    ),
  };
}
