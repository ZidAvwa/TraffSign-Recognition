import 'package:flutter/material.dart';

import '../../core/api/recognition_api.dart';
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
            const SizedBox(height: 12),
            const _ServerCard(),
          ],
        ),
      ),
    );
  }
}

/// Lets the address of the Django server be changed without rebuilding the
/// app (the laptop's IP changes with every network).
class _ServerCard extends StatefulWidget {
  const _ServerCard();

  @override
  State<_ServerCard> createState() => _ServerCardState();
}

class _ServerCardState extends State<_ServerCard> {
  late final TextEditingController _controller;
  bool _busy = false;
  bool? _ok;
  String? _status;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ApiConfig.baseUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveAndTest() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _ok = null;
      _status = null;
    });

    await ApiConfig.save(_controller.text);
    _controller.text = ApiConfig.baseUrl;
    final ok = await RecognitionApi.isServerReady();
    if (!mounted) return;

    setState(() {
      _busy = false;
      _ok = ok;
      _status = ok
          ? 'Connected. The server and the model are ready.'
          : 'Cannot reach ${ApiConfig.baseUrl}. Check that the server is '
              'running and that the phone can reach the laptop.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Server address',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'The photo is analyzed by the Python server on the laptop. '
            'Enter the laptop IP, for example 192.168.1.13, or use '
            '127.0.0.1 with a USB cable.',
            style: TextStyle(fontSize: 13, height: 1.5, color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.url,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              hintText: 'http://192.168.1.13:8000',
              filled: true,
              fillColor: AppColors.sageSoft,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: FilledButton(
                    onPressed: _busy ? null : _saveAndTest,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      foregroundColor: AppColors.cream,
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: Text(_busy ? 'Testing...' : 'Save and test'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(
                          () => _controller.text = ApiConfig.defaultUrl,
                        ),
                child: const Text('USB (127.0.0.1)'),
              ),
            ],
          ),
          if (_status != null) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _ok == true
                      ? Icons.check_circle_rounded
                      : Icons.error_outline_rounded,
                  size: 18,
                  color: _ok == true ? AppColors.detectGreen : AppColors.coral,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _status!,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.body,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
