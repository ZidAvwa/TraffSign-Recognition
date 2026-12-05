import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/api/recognition_api.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/soft_card.dart';
import '../result/data/sign_catalog.dart';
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
  RecognitionResponse? _response;
  String? _error;
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _cancelled = true;
    super.dispose();
  }

  Future<void> _run() async {
    setState(() {
      _error = null;
      _response = null;
    });

    try {
      final response = await RecognitionApi.recognize(File(widget.imagePath));
      if (!mounted || _cancelled) return;
      setState(() => _response = response);

      // Let the person see the finished steps for a moment.
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!mounted || _cancelled) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            imagePath: widget.imagePath,
            response: response,
          ),
        ),
      );
    } on RecognitionException catch (e) {
      if (!mounted || _cancelled) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted || _cancelled) return;
      setState(() => _error = 'Something went wrong. Please try again.');
    }
  }

  List<ProcessingStep> _buildSteps() {
    final r = _response;
    if (r == null) {
      return const [
        ProcessingStep(
          title: 'Locate the sign',
          subtitle: 'Sending the photo to the server',
          status: StepStatus.working,
        ),
        ProcessingStep(
          title: 'Check color and shape',
          subtitle: 'Red and blue areas',
          status: StepStatus.waiting,
        ),
        ProcessingStep(
          title: 'Read the symbol',
          subtitle: 'Running the classifier',
          status: StepStatus.waiting,
        ),
        ProcessingStep(
          title: 'Prepare the result',
          subtitle: 'Sign name and action',
          status: StepStatus.waiting,
        ),
      ];
    }

    final best = r.best;
    final info = best == null ? null : SignCatalog.of(best.classId);
    return [
      ProcessingStep(
        title: 'Locate the sign',
        subtitle: r.detected == 0
            ? 'No sign-like shape found'
            : '${r.detected} candidate${r.detected == 1 ? '' : 's'} found',
        status: StepStatus.done,
      ),
      ProcessingStep(
        title: 'Check color and shape',
        subtitle: info == null
            ? 'Nothing to check'
            : '${info.colorLabel}, ${info.shapeLabel.toLowerCase()}',
        status: StepStatus.done,
      ),
      ProcessingStep(
        title: 'Read the symbol',
        subtitle: info == null ? 'No known sign' : info.symbolLabel,
        status: StepStatus.done,
      ),
      ProcessingStep(
        title: 'Prepare the result',
        subtitle: best == null ? 'Sign not recognized' : best.name,
        status: StepStatus.done,
      ),
    ];
  }

  void _cancel() {
    _cancelled = true;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final failed = _error != null;
    const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w800);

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
                    ScreenHeader(
                      title: failed ? 'Something went wrong' : 'Analyzing photo',
                      subtitle: failed
                          ? 'The photo could not be analyzed'
                          : 'This only takes a moment',
                    ),
                    const SizedBox(height: 16),
                    SignScenePreview(imagePath: widget.imagePath),
                    const SizedBox(height: 16),
                    if (failed)
                      SoftCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.wifi_off_rounded,
                              size: 22,
                              color: AppColors.coral,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: AppColors.body,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          // null = moving bar while we wait for the server
                          value: _response == null ? null : 1,
                          minHeight: 8,
                          backgroundColor: AppColors.border,
                          color: AppColors.sageFill,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ProcessingStepsCard(steps: _buildSteps()),
                    ],
                    const SizedBox(height: 24),
                    const Spacer(),
                    if (failed) ...[
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: _run,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.ink,
                            foregroundColor: AppColors.cream,
                            shape: const StadiumBorder(),
                            textStyle: buttonText,
                          ),
                          child: const Text('Try again'),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _cancel,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.sand,
                          foregroundColor: AppColors.ink,
                          shape: const StadiumBorder(),
                          textStyle: buttonText,
                        ),
                        child: Text(failed ? 'Back' : 'Cancel'),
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
