import 'package:flutter/material.dart';

import '../../core/api/recognition_api.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/round_icon_button.dart';
import '../../shared/widgets/sign_shape_icon.dart';
import '../history/data/history_store.dart';
import '../history/models/history_item.dart';
import 'data/sign_catalog.dart';
import 'widgets/analysis_tile.dart';
import 'widgets/detection_preview.dart';
import 'widgets/info_block.dart';
import 'widgets/label_chip.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.imagePath,
    required this.response,
  });

  final String imagePath;
  final RecognitionResponse response;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  static const _buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w800);

  int _selected = 0;
  final Set<int> _saved = {};

  RecognitionResponse get _r => widget.response;

  void _save() {
    final sign = _r.results[_selected];
    HistoryStore.instance.add(
      HistoryItem(
        classId: sign.classId,
        name: sign.name,
        category: SignCatalog.categoryOf(sign.category),
        savedAt: DateTime.now(),
        confidence: (sign.confidence * 100).round(),
      ),
    );
    setState(() => _saved.add(_selected));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to history')),
    );
  }

  Widget _topBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RoundIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        const Text(
          'Result',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const RoundIconButton(icon: Icons.ios_share_rounded, tooltip: 'Share'),
      ],
    );
  }

  Widget _photoSection(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        DetectionPreview(
          imagePath: widget.imagePath,
          imageWidth: _r.imageWidth,
          imageHeight: _r.imageHeight,
          results: _r.results,
          selected: _selected,
        ),
      ],
    );
  }

  Widget _newPhotoButton(String label, {required bool primary}) {
    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: () =>
            Navigator.of(context).popUntil((route) => route.isFirst),
        style: FilledButton.styleFrom(
          backgroundColor: primary ? AppColors.ink : AppColors.sand,
          foregroundColor: primary ? AppColors.cream : AppColors.ink,
          shape: const StadiumBorder(),
          textStyle: _buttonText,
        ),
        child: Text(label),
      ),
    );
  }

  Widget _notRecognized() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _topBar(),
        const SizedBox(height: 16),
        Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.sand,
            borderRadius: BorderRadius.circular(28),
          ),
          child: const Center(
            child: Icon(Icons.search_off_rounded, size: 64, color: AppColors.muted),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'No sign recognized',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          _r.message,
          style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.body),
        ),
        const SizedBox(height: 16),
        const InfoBlock(
          title: 'Tips',
          body: 'Move closer so the sign fills more of the photo, avoid strong '
              'glare, and keep the sign facing the camera.',
        ),
        const SizedBox(height: 16),
        const InfoBlock(
          title: 'Supported signs',
          body: SignCatalog.supportedSigns,
        ),
        const SizedBox(height: 16),
        _photoSection('Your photo'),
        const SizedBox(height: 24),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: _newPhotoButton('Try another photo', primary: true),
        ),
      ],
    );
  }

  Widget _recognized() {
    final sign = _r.results[_selected];
    final info = SignCatalog.of(sign.classId);
    final category = SignCatalog.categoryOf(sign.category);
    final saved = _saved.contains(_selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _topBar(),
        const SizedBox(height: 16),
        Container(
          height: 180,
          width: double.infinity,
          decoration: BoxDecoration(
            color: category.tint,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Center(
            child: SignShapeIcon(
              shape: info.shape,
              size: 130,
              label: info.iconLabel,
              color: info.stroke,
              pointDown: info.pointDown,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          sign.name,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            LabelChip(label: sign.category, color: category.tint),
            const SizedBox(width: 8),
            LabelChip(
              label: '${(sign.confidence * 100).round()}% match',
              color: AppColors.sage,
            ),
          ],
        ),
        if (_r.results.length > 1) ...[
          const SizedBox(height: 14),
          Text(
            '${_r.results.length} signs found, tap to switch',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _r.results.length; i++)
                GestureDetector(
                  onTap: () => setState(() => _selected = i),
                  child: LabelChip(
                    label: _r.results[i].name,
                    color: i == _selected ? AppColors.sageFill : AppColors.sand,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AnalysisTile(
                tint: AppColors.peach,
                label: 'Color',
                value: info.colorLabel,
                visual: CircleAvatar(radius: 9, backgroundColor: info.stroke),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AnalysisTile(
                tint: AppColors.sky,
                label: 'Shape',
                value: info.shapeLabel,
                visual: SignShapeIcon(
                  shape: info.shape,
                  size: 22,
                  color: info.stroke,
                  pointDown: info.pointDown,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AnalysisTile(
                tint: AppColors.butter,
                label: 'Symbol',
                value: info.symbolLabel,
                visual: info.symbolText != null
                    ? Text(
                        info.symbolText!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : Icon(info.symbolIcon, size: 18, color: AppColors.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        InfoBlock(title: 'What it means', body: info.meaning),
        const SizedBox(height: 16),
        InfoBlock(title: 'What to do', body: '${sign.action}.'),
        const SizedBox(height: 16),
        _photoSection('Found in your photo'),
        const SizedBox(height: 24),
        const Spacer(),
        Row(
          children: [
            Expanded(child: _newPhotoButton('New photo', primary: false)),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: saved ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.cream,
                    disabledBackgroundColor: AppColors.sand,
                    disabledForegroundColor: AppColors.muted,
                    shape: const StadiumBorder(),
                    textStyle: _buttonText,
                  ),
                  child: Text(saved ? 'Saved' : 'Save to history'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: _r.results.isEmpty ? _notRecognized() : _recognized(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
