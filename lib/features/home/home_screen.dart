import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../processing/processing_screen.dart';
import 'widgets/photo_action_buttons.dart';
import 'widgets/photo_drop_zone.dart';
import 'widgets/tips_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final _picker = ImagePicker();

  Future<void> _pickPhoto(BuildContext context, ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final photo = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (photo == null) return;

      navigator.push(
        MaterialPageRoute(
          builder: (_) => ProcessingScreen(imagePath: photo.path),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Could not open the camera'
                : 'Could not open the gallery',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RoadLens',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            const Text(
              'Recognize a sign from a single photo',
              style: TextStyle(fontSize: 14, color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            const PhotoDropZone(),
            const SizedBox(height: 14),
            PhotoActionButtons(
              onTakePhoto: () => _pickPhoto(context, ImageSource.camera),
              onChooseFromGallery: () =>
                  _pickPhoto(context, ImageSource.gallery),
            ),
            const SizedBox(height: 14),
            const TipsCard(),
          ],
        ),
      ),
    );
  }
}
