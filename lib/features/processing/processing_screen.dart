import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/widgets/screen_header.dart';
import '../result/result_screen.dart';
import 'widgets/processing_steps_card.dart';
import 'widgets/sign_scene_preview.dart';

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  static const _steps = [
    ProcessingStep(
      title: 'Locate the sign',
      subtitle: '1 sign found in the photo',
      status: StepStatus.done,
    ),
    ProcessingStep(
      title: 'Check color and shape',
      subtitle: 'Red ring, circular shape',
      status: StepStatus.done,
    ),
    ProcessingStep(
      title: 'Read the symbol',
      subtitle: 'Running the classifier',
      status: StepStatus.working,
    ),
    ProcessingStep(
      title: 'Prepare the result',
      subtitle: 'Sign name and action',
      status: StepStatus.waiting,
    ),
  ];

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ResultScreen()),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ScreenHeader(
                      title: 'Analyzing photo',
                      subtitle: 'This only takes a moment',
                    ),
                    const SizedBox(height: 16),
                    SignScenePreview(imagePath: widget.imagePath),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: const LinearProgressIndicator(
                        value: 0.62,
                        minHeight: 8,
                        backgroundColor: AppColors.border,
                        color: AppColors.sageFill,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const ProcessingStepsCard(steps: _steps),
                    const SizedBox(height: 24),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.sand,
                          foregroundColor: AppColors.ink,
                          shape: const StadiumBorder(),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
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
