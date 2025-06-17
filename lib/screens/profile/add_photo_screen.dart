import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // PlatformException
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class AddPhotoScreen extends StatefulWidget {
  const AddPhotoScreen({super.key});

  @override
  State<AddPhotoScreen> createState() => _AddPhotoScreenState();
}

class _AddPhotoScreenState extends State<AddPhotoScreen> {
  final List<String> _images = [];
  bool _busy = false; // ← verrou anti double-clic

  Future<void> _pickFromGallery() async {
    if (_busy) return; // ignoré si déjà ouvert
    _busy = true;

    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (picked == null) return; // annulation utilisateur

      final CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: const CropAspectRatio(ratioX: 9, ratioY: 16),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Rogner l\'image',
            toolbarColor: Theme.of(context).colorScheme.primary,
            toolbarWidgetColor: Colors.white,
          ),
          IOSUiSettings(title: 'Crop'),
        ],
      );

      if (cropped != null) {
        _images.add(cropped.path);
        if (mounted) Navigator.pop(context, _images); // renvoie la liste
      }
    } on PlatformException catch (e) {
      // déjà actif ou autre : on ignore juste le doublon
      debugPrint('Image picker error: ${e.code}');
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.clear),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ajouter une photo',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Sélectionnez un type de contenu',
              style: TextStyle(fontWeight: FontWeight.w300),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _pickFromGallery,
              child: _buildTile(
                asset: 'assets/pic.png',
                title1: 'Télécharger',
                title2: 'Photo',
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => debugPrint('TODO : prendre depuis la caméra'),
              child: _buildTile(
                asset: 'assets/camera.png',
                title1: 'Prendre une',
                title2: 'Camera',
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({
    required String asset,
    required String title1,
    required String title2,
  }) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title1,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              title2,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
