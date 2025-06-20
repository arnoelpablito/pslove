import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';

/// Couleurs PSLOVE
const kPrimaryBlue = Color(0xFF1D4596);
const kLightBlue   = Color(0xFFCFE6F7);

class AddPhotoScreen extends StatefulWidget {
  const AddPhotoScreen({super.key});

  @override
  State<AddPhotoScreen> createState() => _AddPhotoScreenState();
}

class _AddPhotoScreenState extends State<AddPhotoScreen> {
  final List<String> _images = [];
  bool _busy = false;

  Future<void> _pickFromGallery() async {
    if (_busy) return;
    _busy = true;

    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked == null) return;

      final CroppedFile? cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: const CropAspectRatio(ratioX: 9, ratioY: 16),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: "Rogner l'image",
            toolbarColor: Colors.transparent,        // ← fond BLEU CLAIR
            toolbarWidgetColor: kPrimaryBlue, // ← icônes + texte BLEU FONCÉ
            statusBarColor: kLightBlue,       // (optionnel) même teinte pour la barre système
          ),
          IOSUiSettings(
            title: "Rogner l'image",          // iOS n'expose pas la couleur, mais on garde le titre
          ),
        ],
      );


      if (cropped != null) {
        _images.add(cropped.path);
        if (mounted) Navigator.pop(context, _images);
      }
    } on PlatformException catch (e) {
      debugPrint('Image picker error: ${e.code}');
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color bg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(CupertinoIcons.clear),
          onPressed: () => Navigator.pop(context),
          color: kPrimaryBlue,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─────── Titre avec fond bleu clair ───────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: kLightBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Ajouter une photo',
                style: GoogleFonts.poppins(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryBlue,
                ),
              ),
            ),
            const SizedBox(height: 4),
            // ─────── Sous-titre ───────
            Text(
              'Sélectionnez un type de contenu',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w300,
                color: kPrimaryBlue,
              ),
            ),

            const SizedBox(height: 16),

            // ─────── Bouton Galerie ───────
            GestureDetector(
              onTap: _pickFromGallery,
              child: _buildTile(
                asset: 'assets/pic.png',
                title1: 'Télécharger une',
                title2: 'Photo',
              ),
            ),
            const SizedBox(height: 20),

            // ─────── Bouton Caméra ───────
            GestureDetector(
              onTap: () => debugPrint('TODO : prendre depuis la caméra'),
              child: _buildTile(
                asset: 'assets/camera.png',
                title1: 'À partir de la',
                title2: 'Caméra',
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }

  // ─────────── Widget vignette ───────────
  Widget _buildTile({
    required String asset,
    required String title1,
    required String title2,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 120,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(asset, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title1,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    title2,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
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
