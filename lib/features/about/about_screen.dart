import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/soft_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _goals = [
    'Detect where a traffic sign is located in a photo.',
    "Determine the sign's color and shape to narrow down its category.",
    "Classify the sign's inner content (symbol or number) with a machine learning model.",
    'Display the sign name and the action the user should take.',
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ScreenHeader(
              title: 'About',
              subtitle: 'How RoadLens works',
            ),
            const SizedBox(height: 16),
            const SoftCard(
              child: Text(
                'Drivers, especially new ones, often do not remember the meaning of every sign. RoadLens helps you recognize a sign from a single photo.',
                style: TextStyle(fontSize: 15, height: 1.5, color: AppColors.body),
              ),
            ),
            const SizedBox(height: 12),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'What RoadLens does',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  for (final goal in _goals)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            size: 20,
                            color: AppColors.detectGreen,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              goal,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: AppColors.body,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
