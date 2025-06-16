import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:user_repository/user_repository.dart';
import '/blocs/authentication/authentication_bloc.dart';
import '/blocs/setup_data_bloc/setup_data_bloc.dart';

class CompleteProfileScreen extends StatefulWidget {
  final MyUser initialUser;
  const CompleteProfileScreen({super.key, required this.initialUser});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _descCtrl = TextEditingController();
  File? _pickedImage;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null) setState(() => _pickedImage = File(picked.path));
  }

  void _submit() {
    if (_pickedImage == null || _descCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Description et photo requises')),
      );
      return;
    }

    final updated = widget.initialUser.copyWith(
      description: _descCtrl.text.trim(),
      pictures: [_pickedImage!.path],
    );

    context.read<SetupDataBloc>().add(SetupRequired(updated));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compléter le profil'),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Déconnecte l’utilisateur et renvoie vers WelcomeScreen
              context.read<AuthenticationBloc>().userRepository.logOut();
            },
          ),
        ],
      ),
      body: BlocConsumer<SetupDataBloc, SetupDataState>(
        listener: (context, state) {
          if (state is SetupDataSuccess) {
            Navigator.of(
              context,
            ).pushReplacementNamed('/'); // rebâtit MyAppView
          } else if (state is SetupDataFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Erreur de sauvegarde')),
            );
          }
        },
        builder: (context, state) {
          if (state is SetupDataLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage:
                        _pickedImage != null ? FileImage(_pickedImage!) : null,
                    child:
                        _pickedImage == null
                            ? const Icon(Icons.add_a_photo, size: 32)
                            : null,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Décris-toi en quelques mots',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Enregistrer'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
