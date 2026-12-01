import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/soft_card.dart';

enum StepStatus { done, working, waiting }

class ProcessingStep {
  const ProcessingStep({
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final String title;
  final String subtitle;
  final StepStatus status;
}

class ProcessingStepsCard extends StatelessWidget {
  const ProcessingStepsCard({super.key, required this.steps});

  final List<ProcessingStep> steps;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.sand),
            _StepRow(step: steps[i]),
          ],
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step});

  final ProcessingStep step;

  String get _statusLabel => switch (step.status) {
        StepStatus.done => 'Done',
        StepStatus.working => 'Working',
        StepStatus.waiting => 'Waiting',
      };

  Widget get _indicator => switch (step.status) {
        StepStatus.done => const Icon(
            Icons.check_rounded,
            size: 20,
            color: AppColors.ink,
          ),
        StepStatus.working => const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.amber,
              backgroundColor: AppColors.amberSoft,
            ),
          ),
        StepStatus.waiting => const SizedBox.shrink(),
      };

  Color get _tint => switch (step.status) {
        StepStatus.done => AppColors.sage,
        StepStatus.working => AppColors.butter,
        StepStatus.waiting => AppColors.sand,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: _tint, shape: BoxShape.circle),
            child: _indicator,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  step.subtitle,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Text(
            _statusLabel,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
