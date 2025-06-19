import 'dart:io';
import 'dart:math';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pslove/blocs/authentication/authentication_bloc.dart';
import 'package:pslove/blocs/setup_data_bloc/setup_data_bloc.dart';
import 'package:pslove/screens/profile/add_photo_screen.dart';
import '../../components/persistent_nav.dart';
import 'package:pslove/components/psl_top_bar.dart';
import 'package:user_repository/user_repository.dart';

/// ---------------------------------------------------------------------------
///  PROFILE SCREEN – infos + questions Hinge
/// ---------------------------------------------------------------------------
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Photos en cours d'édition
  final List<String> _draftPictures = [];

  // Clés pour récupérer les valeurs des sous‑widgets
  final GlobalKey<_InfoFormState> _infoKey = GlobalKey<_InfoFormState>();
  final GlobalKey<_DescriptionStepState> _descKey =
      GlobalKey<_DescriptionStepState>();

  // Clé pour ouvrir le Drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthenticationBloc>().state.user!;
    _draftPictures.addAll(List<String>.from(user.pictures));
  }

  @override
  void dispose() {
    super.dispose();
  }

  // -----------------------------------------------------------------
  // Gestion des photos
  // -----------------------------------------------------------------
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
    // ---------- Validation (infos générales + photos) -----------------------
    final info = _infoKey.currentState?.getInfo() ?? {};
    final hasAllGeneral = info.keys.toSet().containsAll({
      'Genre',
      'Orientation',
      'Recherche',
      'Région',
      'Université',
    });
    final hasPhoto = _draftPictures.isNotEmpty;

    // ---------- Réponses aux prompts ---------------------------------------
    final promptMap = _descKey.currentState?.getResponses() ?? {};
    final List<ProfilePrompt> promptList =
        promptMap.entries
            .where((e) => e.value.trim().isNotEmpty)
            .map(
              (e) => ProfilePrompt(
                id:
                    e.key.hashCode
                        .toString(), // id stable : ici hash du libellé
                question: e.key,
                answer: e.value.trim(),
              ),
            )
            .toList();
    final hasPrompt = promptList.isNotEmpty;

    if (!hasPhoto || !hasAllGeneral || !hasPrompt) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ajoute au moins une photo, remplis toutes les infos générales et réponds à au moins une question.',
          ),
        ),
      );
      return;
    }

    // ---------- Construction du nouvel utilisateur ------------------------
    final current = context.read<AuthenticationBloc>().state.user!;
    final updatedUser = current.copyWith(
      pictures: List<String>.from(_draftPictures),
      gender: info['Genre'],
      sexualOrientation: info['Orientation'],
      relationGoal: info['Recherche'],
      region: info['Région'],
      university: info['Université'],
      prompts: promptList, // <-- nouveau champ
    );

    // ---------- Persistance -------------------------------------------------
    context.read<SetupDataBloc>().add(SetupRequired(updatedUser));
  }

  // -----------------------------------------------------------------
  // UI
  // -----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).colorScheme.surface,
      drawer: PslTopBar.defaultDrawer(context),
      appBar: PslTopBar(
        onSettings: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onSave,
        child: const Icon(Icons.check_rounded, size: 28, color: Colors.white),
      ),
      body: BlocConsumer<SetupDataBloc, SetupDataState>(
        listener: (context, state) {
          if (state is SetupDataSuccess) {
            final u = state.myUser;
            if (u.pictures.isNotEmpty && u.prompts.isNotEmpty) {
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
                  // -------------------------- PHOTOS --------------------------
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

                  // ----------------------- INFO FORM ------------------------
                  InfoForm(key: _infoKey),

                  const SizedBox(height: 30),

                  // --------------------- DESCRIPTION STEP -------------------
                  DescriptionStep(key: _descKey),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

extension _CapExt on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

/// ---------------------------------------------------------------------------
///  PHOTO TILE
/// ---------------------------------------------------------------------------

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

/// ---------------------------------------------------------------------------
///  INFO FORM – Genre, Orientation, Objectif, Région, Université
/// ---------------------------------------------------------------------------
class InfoForm extends StatefulWidget {
  const InfoForm({super.key});

  @override
  State<InfoForm> createState() => _InfoFormState();
}

class _InfoFormState extends State<InfoForm> {
  // Options
  final List<String> _genders = ['Homme', 'Femme', 'Autre'];
  final List<String> _orientations = [
    'Hétérosexuel.le',
    'Homosexuel.le',
    'Bisexuel.le',
    'Pansexuel.le',
    'Asexuel.le',
    'Autre',
  ];
  final List<String> _relations = [
    'Relation longue',
    'Relation courte',
    "Coup d'un soir",
    'Amitié',
  ];
  final List<String> _regions = [
    'Auvergne‑Rhône‑Alpes',
    'Bourgogne‑Franche‑Comté',
    'Bretagne',
    'Centre‑Val de Loire',
    'Corse',
    'Grand Est',
    'Hauts‑de‑France',
    'Île‑de‑France',
    'Normandie',
    'Nouvelle‑Aquitaine',
    'Occitanie',
    'Pays de la Loire',
    'Provence‑Alpes‑Côte d’Azur',
  ];
  final List<String> _universitiesPool = [
    'CPES / SMD',
    'Dauphine Université',
    'ENS',
    'Mines Paris',
    'Observatoire de Paris',
    'École Nationale Supérieure de Chimie',
    'École des Chartres',
    'École pratique des hautes études',
    'ESPI',
    "École nationale supérieure d'architecture de Paris",
    'Conservatoire national supérieur art dramatique',
  ];

  late final List<String> _universities;

  String? _selectedGender;
  String? _selectedOrientation;
  String? _selectedRelation;
  String? _selectedRegion;
  String? _selectedUniversity;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Pré-renseigne les menus si l'utilisateur possède déjà des infos
    final user = context.read<AuthenticationBloc>().state.user;
    if (user != null) {
      setState(() {
        _selectedGender = user.gender;
        _selectedOrientation = user.sexualOrientation;
        _selectedRelation = user.relationGoal;
        _selectedRegion = user.region;
        _selectedUniversity = user.university;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _universities = _universitiesPool..shuffle(Random());
  }

  Map<String, String> getInfo() => {
    if (_selectedGender != null) 'Genre': _selectedGender!,
    if (_selectedOrientation != null) 'Orientation': _selectedOrientation!,
    if (_selectedRelation != null) 'Recherche': _selectedRelation!,
    if (_selectedRegion != null) 'Région': _selectedRegion!,
    if (_selectedUniversity != null) 'Université': _selectedUniversity!,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Infos générales',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 20),
          _buildDropdown(
            label: 'Genre',
            value: _selectedGender,
            items: _genders,
            onChanged: (v) => setState(() => _selectedGender = v),
          ),
          const SizedBox(height: 12),
          _buildDropdown(
            label: 'Orientation sexuelle',
            value: _selectedOrientation,
            items: _orientations,
            onChanged: (v) => setState(() => _selectedOrientation = v),
          ),
          const SizedBox(height: 12),
          _buildDropdown(
            label: 'Je cherche',
            value: _selectedRelation,
            items: _relations,
            onChanged: (v) => setState(() => _selectedRelation = v),
          ),
          const SizedBox(height: 12),
          _buildDropdown(
            label: 'Région',
            value: _selectedRegion,
            items: _regions,
            onChanged: (v) => setState(() => _selectedRegion = v),
          ),
          const SizedBox(height: 12),
          _buildDropdown(
            label: 'Université',
            value: _selectedUniversity,
            items: _universities,
            onChanged: (v) => setState(() => _selectedUniversity = v),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(labelText: label, border: InputBorder.none),
        value: value,
        isExpanded: true,
        icon: const Icon(Icons.expand_more),
        items:
            items
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
///  DESCRIPTION STEP – Prompts Hinge
/// ---------------------------------------------------------------------------
class DescriptionStep extends StatefulWidget {
  const DescriptionStep({super.key});

  @override
  State<DescriptionStep> createState() => _DescriptionStepState();
}

class _DescriptionStepState extends State<DescriptionStep> {
  final _prompts = <String>[
    'Mon coup de gueule :',
    'Je veux mourir en ...',
    'Ma phrase culte :',
    'Ma meilleure qualité :',
    'Mon péché mignon :',
    "Ma pire histoire d'amour :",
    'Je crush sur ...',
    'Mon dilemme préféré :',
    'Métro - Boulot - ...',
    "La musique que j'écoute en boucle :",
  ];

  late final List<_PromptField> _fields;

  @override
  void initState() {
    super.initState();

    // 1. Grab the current user (already loaded by AuthenticationBloc)
    final user = context.read<AuthenticationBloc>().state.user;

    // 2. Build a lookup: question → saved answer
    final storedAnswers = {
      for (final p in user?.prompts ?? <ProfilePrompt>[]) p.question: p.answer,
    };

    // 3. Create one controller per prompt, pre-filling it when possible
    _fields =
        _prompts.map((label) {
          final ctrl = TextEditingController(text: storedAnswers[label] ?? '');
          return _PromptField(prompt: label, controller: ctrl);
        }).toList();
  }

  @override
  void dispose() {
    for (final f in _fields) f.controller.dispose();
    super.dispose();
  }

  Map<String, String> getResponses() => {
    for (final f in _fields) f.prompt: f.controller.text.trim(),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'À propos de toi',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ..._fields.expand(
          (f) => [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                f.prompt,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextFormField(
                controller: f.controller,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Votre réponse (facultatif)',
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ],
    );
  }
}

class _PromptField {
  final String prompt;
  final TextEditingController controller;
  _PromptField({required this.prompt, required this.controller});
}
