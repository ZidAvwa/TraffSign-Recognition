import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/round_icon_button.dart';
import '../../shared/widgets/sign_shape_icon.dart';
import 'widgets/analysis_tile.dart';
import 'widgets/info_block.dart';
import 'widgets/label_chip.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  static const _buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w800);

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RoundIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const Text(
                          'Result',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const RoundIconButton(
                          icon: Icons.ios_share_rounded,
                          tooltip: 'Share',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.butter,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: const Center(
                        child: SignShapeIcon(
                          shape: SignShape.circle,
                          size: 130,
                          label: '40',
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Speed Limit 40',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        LabelChip(label: 'Regulatory', color: AppColors.peach),
                        SizedBox(width: 8),
                        LabelChip(label: '96% match', color: AppColors.sage),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Expanded(
                          child: AnalysisTile(
                            tint: AppColors.peach,
                            label: 'Color',
                            value: 'Red, white',
                            visual: CircleAvatar(
                              radius: 9,
                              backgroundColor: AppColors.coral,
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: AnalysisTile(
                            tint: AppColors.sky,
                            label: 'Shape',
                            value: 'Circle',
                            visual: SignShapeIcon(
                              shape: SignShape.circle,
                              size: 22,
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: AnalysisTile(
                            tint: AppColors.butter,
                            label: 'Symbol',
                            value: 'Number 40',
                            visual: Text(
                              '40',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const InfoBlock(
                      title: 'What it means',
                      body: 'The maximum speed on this road is 40 km per hour.',
                    ),
                    const SizedBox(height: 16),
                    const InfoBlock(
                      title: 'What to do',
                      body:
                          'Slow down to 40 km/h or below until a sign ends the limit.',
                    ),
                    const SizedBox(height: 24),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: FilledButton(
                              onPressed: () => Navigator.of(context)
                                  .popUntil((route) => route.isFirst),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.sand,
                                foregroundColor: AppColors.ink,
                                shape: const StadiumBorder(),
                                textStyle: _buttonText,
                              ),
                              child: const Text('New photo'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: FilledButton(
                              onPressed: () {},
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.ink,
                                foregroundColor: AppColors.cream,
                                shape: const StadiumBorder(),
                                textStyle: _buttonText,
                              ),
                              child: const Text('Save to history'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
