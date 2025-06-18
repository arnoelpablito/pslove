// =========================  like_page.dart  =========================
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:pslove/components/psl_top_bar.dart';
import 'package:pslove/blocs/authentication/authentication_bloc.dart';
import 'package:user_repository/user_repository.dart';

/// ---------------------------------------------------------------------------
/// Modèle de profil (vue) – simplifié pour l'affichage de LikePage
/// ---------------------------------------------------------------------------
class Profile {
  final String firstName;
  final int age;
  final String university;
  final String photoUrl;

  const Profile({
    required this.firstName,
    required this.age,
    required this.university,
    required this.photoUrl,
  });
}

/// ---------------------------------------------------------------------------
/// Carte affichant un utilisateur qui t'a liké
/// ---------------------------------------------------------------------------
class ProfileFlashCard extends StatelessWidget {
  const ProfileFlashCard({super.key, required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final imageProvider =
        profile.photoUrl.startsWith('http')
            ? NetworkImage(profile.photoUrl)
            : AssetImage(profile.photoUrl) as ImageProvider;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(image: imageProvider, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black87, Colors.transparent],
                stops: [0.0, 0.6],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${profile.firstName}, ${profile.age}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile.university,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    shadows: [Shadow(blurRadius: 6, color: Colors.black54)],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Page des likes reçus – temps réel depuis Firestore
/// ---------------------------------------------------------------------------
class LikePage extends StatelessWidget {
  const LikePage({super.key});

  @override
  Widget build(BuildContext context) {
    final myUid = context.select<AuthenticationBloc, String?>(
      (bloc) => bloc.state.user?.userId,
    );

    if (myUid == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final likesRepo = LikesRepository();
    final scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).colorScheme.surface,
      drawer: PslTopBar.defaultDrawer(context),
      appBar: PslTopBar(
        onSettings: () => scaffoldKey.currentState?.openDrawer(),
        showMail: false,
      ),
      body: StreamBuilder<List<Like>>(
        stream: likesRepo.incomingLikes(myUid),
        builder: (ctx, snap) {
          // -------------------------------------------------------------
          // DEBUG snapshot state
          // -------------------------------------------------------------
          print(
            '[LikePage] Stream connState=${snap.connectionState} '
            'hasData=${snap.hasData} hasError=${snap.hasError}',
          );

          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final likes = snap.data!;
          print('[LikePage] Likes reçus = ${likes.length}');

          if (likes.isEmpty) {
            return const Center(
              child: Text('Personne ne t\'a liké pour l\'instant'),
            );
          }

          return FutureBuilder<List<MyUser>>(
            future: _fetchProfiles(likes.map((l) => l.fromUid).toList()),
            builder: (ctx, profSnap) {
              if (profSnap.hasError) {
                print('[LikePage] _fetchProfiles error: ${profSnap.error}');
                return Center(child: Text('Erreur: ${profSnap.error}'));
              }
              if (!profSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final users = profSnap.data!;
              print('[LikePage] Profils récupérés = ${users.length}');
              return _buildGrid(users);
            },
          );
        },
      ),
    );
  }

  /* ------------------------------------------------------------------------
   * Helpers
   * ---------------------------------------------------------------------*/
  Future<List<MyUser>> _fetchProfiles(List<String> uids) async {
    final db = FirebaseFirestore.instance;
    final List<MyUser> result = [];
    try {
      for (var i = 0; i < uids.length; i += 10) {
        final chunk = uids.sublist(
          i,
          i + 10 > uids.length ? uids.length : i + 10,
        );
        final snap =
            await db
                .collection('users')
                .where(FieldPath.documentId, whereIn: chunk)
                .get();
        result.addAll(
          snap.docs.map(
            (d) => MyUser.fromEntity(MyUserEntity.fromDocument(d.data())),
          ),
        );
      }
    } catch (e) {
      print('[LikePage] _fetchProfiles exception: $e');
    }
    return result;
  }

  Widget _buildGrid(List<MyUser> users) {
    final profiles =
        users
            .map(
              (u) => Profile(
                firstName: u.name,
                age: u.age,
                university: u.university ?? '',
                photoUrl:
                    u.pictures.isNotEmpty
                        ? u.pictures.first as String
                        : 'https://placehold.co/600x800?text=No+Image',
              ),
            )
            .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: GridView.builder(
        itemCount: profiles.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (_, i) => ProfileFlashCard(profile: profiles[i]),
      ),
    );
  }
}
