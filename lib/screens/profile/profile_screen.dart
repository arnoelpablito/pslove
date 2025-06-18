import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pslove/blocs/authentication/authentication_bloc.dart';
import 'package:pslove/blocs/setup_data_bloc/setup_data_bloc.dart';
import 'package:pslove/screens/profile/add_photo_screen.dart';
import '../../components/persistent_nav.dart';
import 'package:pslove/components/psl_top_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _descCtrl = TextEditingController();
  final List<String> _draftPictures = [];

  // Clé pour contrôler le Drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthenticationBloc>().state.user!;
    _descCtrl.text = user.description;
    _draftPictures.addAll(List<String>.from(user.pictures));
  }

  Future<void> _pickPhoto(int index) async {
    final photos = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute(builder: (_) => const AddPhotoScreen()),
    );
    if (!mounted || photos == null || photos.isEmpty) return;
    setState(() {
      if (index < _draftPictures.length) {
        _draftPictures[index] = photos.first;
      } else {
        _draftPictures.addAll(photos);
      }
    });
  }

  void _removePhoto(int index) =>
      setState(() => _draftPictures.removeAt(index));

  // -------------------------------------------------------------------------
  //  Enregistrement : on crée un nouvel objet MyUser immuable (copyWith)
  // -------------------------------------------------------------------------
  void _onSave() {
    final trimmedDesc = _descCtrl.text.trim();
    final authBloc = context.read<AuthenticationBloc>();
    final current = authBloc.state.user!;

    final updatedUser = current.copyWith(
      description: trimmedDesc,
      pictures: List<String>.from(_draftPictures),
    );

    // On déclenche le BLoC de setup pour persister les données
    context.read<SetupDataBloc>().add(SetupRequired(updatedUser));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).colorScheme.surface,

      // Drawer configuré via PslTopBar
      drawer: PslTopBar.defaultDrawer(context),
      appBar: PslTopBar(
        onSettings: () => _scaffoldKey.currentState?.openDrawer(),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _onSave,
        child: const Icon(CupertinoIcons.check_mark, color: Colors.white),
      ),

      body: BlocConsumer<SetupDataBloc, SetupDataState>(
        listener: (context, state) {
          if (state is SetupDataSuccess) {
            final u = state.myUser;
            if (u.pictures.isNotEmpty && u.description.isNotEmpty) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const PersistentTabScreen()),
              );
            }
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
          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Text(
                      'Photos',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 6,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 9 / 16,
                          ),
                      itemBuilder:
                          (context, i) => _PhotoTile(
                            index: i,
                            pictures: _draftPictures,
                            onAdd: () => _pickPhoto(i),
                            onRemove: () => _removePhoto(i),
                          ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Description',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    color: Colors.white,
                    child: TextFormField(
                      controller: _descCtrl,
                      maxLines: 10,
                      minLines: 1,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        hintText: 'Descris-toi en quelques mots',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tile photo (ajout / suppression)
// ---------------------------------------------------------------------------
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.index,
    required this.pictures,
    required this.onAdd,
    required this.onRemove,
  });

  final int index;
  final List<String> pictures;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = pictures.isNotEmpty && index < pictures.length;
    return GestureDetector(
      onTap: !hasPhoto ? onAdd : null,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child:
                hasPhoto
                    ? Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade300,
                        image: DecorationImage(
                          fit: BoxFit.cover,
                          image:
                              pictures[index].startsWith('https')
                                  ? NetworkImage(pictures[index])
                                  : FileImage(File(pictures[index]))
                                      as ImageProvider,
                        ),
                      ),
                    )
                    : DottedBorder(
                      color: Colors.grey.shade700,
                      borderType: BorderType.RRect,
                      radius: const Radius.circular(8),
                      dashPattern: const [6, 6, 6, 6],
                      padding: EdgeInsets.zero,
                      strokeWidth: 2,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(100),
              child: InkWell(
                onTap: hasPhoto ? onRemove : onAdd,
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        hasPhoto
                            ? Colors.white
                            : Theme.of(context).colorScheme.primary,
                    border: hasPhoto ? Border.all(color: Colors.grey) : null,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5.0),
                    child:
                        hasPhoto
                            ? Image.asset(
                              'assets/icons/clear.png',
                              color: Colors.grey,
                            )
                            : Image.asset(
                              'assets/icons/add.png',
                              color: Colors.white,
                            ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
