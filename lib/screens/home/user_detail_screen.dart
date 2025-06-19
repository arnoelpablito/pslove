import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:user_repository/user_repository.dart';
import 'package:pslove/blocs/likes/like_bloc.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final MyUser user;

  static const _heartBg = Color(0xFFCFE6F7); // cercle bleu clair
  static const _heartFill = Color(0xFFCB2626); // cœur rouge

  @override
  Widget build(BuildContext context) {
    final images = user.pictures.cast<String>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      /* ------------------------------------------------------------------
       *  BOUTON LIKE  (identique au HomeScreen)
       * ------------------------------------------------------------------ */
      floatingActionButton: CircleAvatar(
        radius: 28,
        backgroundColor: _heartBg,
        child: IconButton(
          icon: const Icon(Icons.favorite, color: _heartFill, size: 32),
          onPressed: () {
            // envoie le like puis ferme la fiche
            context.read<LikeBloc>().add(SendLikePressed(user.userId));
            Navigator.pop(context);
          },
        ),
      ),

      body: CustomScrollView(
        slivers: [
          /* ----------------------- PHOTOS ----------------------------- */
          SliverToBoxAdapter(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.55,
              child: PageView.builder(
                itemCount: images.isEmpty ? 1 : images.length,
                itemBuilder:
                    (_, i) => Image.network(
                      images.isEmpty
                          ? 'https://placehold.co/600x800?text=No+Image'
                          : images[i],
                      fit: BoxFit.cover,
                    ),
              ),
            ),
          ),

          /* ----------------------- INFOS ------------------------------ */
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Nom + âge
                Text(
                  '${user.name}, ${user.age}',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),

                _InfoRow(label: 'Université', value: user.university),
                _InfoRow(label: 'Genre', value: user.gender),
                _InfoRow(label: 'Orientation', value: user.sexualOrientation),
                _InfoRow(label: 'Recherche', value: user.relationGoal),
                _InfoRow(label: 'Région', value: user.region),

                const SizedBox(height: 24),
                if (user.description.trim().isNotEmpty)
                  Text(
                    user.description,
                    style: GoogleFonts.poppins(fontSize: 16),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            '$label : ',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          Expanded(child: Text(value!, style: GoogleFonts.poppins())),
        ],
      ),
    );
  }
}
