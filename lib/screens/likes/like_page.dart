import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:pslove/components/psl_top_bar.dart';
import 'package:pslove/blocs/authentication/authentication_bloc.dart';
import 'package:user_repository/user_repository.dart';

import '../messages/messages.dart';
import '../home/user_detail_screen.dart';

/// ---------------------------------------------------------------------------
///  Modèle de profil simplifié pour LikePage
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
///  Carte qui affiche un utilisateur qui t'a liké
/// ---------------------------------------------------------------------------
class ProfileFlashCard extends StatelessWidget {
  const ProfileFlashCard({super.key, required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final imageProvider = profile.photoUrl.startsWith('http')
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
///  Page listant les likes reçus en temps réel depuis Firestore
/// ---------------------------------------------------------------------------
class LikePage extends StatelessWidget {
  const LikePage({super.key});

  @override
  Widget build(BuildContext context) {
    final myUid = context.select<AuthenticationBloc, String?>(
      (b) => b.state.user?.userId,
    );
    if (myUid == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final likesRepo = LikesRepository();
    final chatRepo = ChatRepository();
    final scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).colorScheme.surface,
      drawer: PslTopBar.defaultDrawer(context),
      appBar: PslTopBar(
        onSettings: () => scaffoldKey.currentState?.openDrawer(),
        showMail: true,
      ),
      body: StreamBuilder<List<Like>>(
        stream: likesRepo.incomingLikes(myUid),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final likes = snap.data!;
          if (likes.isEmpty) {
            return const Center(
              child: Text("Personne ne t'a liké pour l'instant"),
            );
          }

          return FutureBuilder<List<MyUser>>(
            future: _fetchProfiles(likes.map((l) => l.fromUid).toList()),
            builder: (_, profSnap) {
              if (profSnap.hasError) {
                return Center(child: Text('Erreur : ${profSnap.error}'));
              }
              if (!profSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final users = profSnap.data!;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: GridView.builder(
                  itemCount: users.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (_, i) {
                    final u = users[i];
                    final profile = Profile(
                      firstName: u.name,
                      age: u.age,
                      university: u.university ?? '',
                      photoUrl: u.pictures.isNotEmpty
                          ? u.pictures.first as String
                          : 'https://placehold.co/600x800?text=No+Image',
                    );

                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => UserDetailScreen(user: u)),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ProfileFlashCard(profile: profile),

                          // ---------- bouton mail, rond, fond transparent ----------
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Material(
                              color: const Color(0xFFD0E8FF), // bleu clair
                              shape: const CircleBorder(),
                              clipBehavior: Clip.hardEdge,
                              child: IconButton(
                                icon: Icon(
                                  Icons.mail,
                                  size: 26,
                                  color: Theme.of(context).primaryColor, // bleu foncé
                                ),
                                splashRadius: 24,
                                onPressed: () async {
                                  final chatId = await chatRepo.ensureChat(
                                    myUid,
                                    u.userId,
                                  );
                                  await likesRepo.acceptLike(
                                    fromUid: u.userId,
                                    toUid: myUid,
                                    chatId: chatId,
                                  );
                                  if (context.mounted) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ChatScreen(
                                          chatId: chatId,
                                          otherUid: u.userId,
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<List<MyUser>> _fetchProfiles(List<String> uids) async {
    final db = FirebaseFirestore.instance;
    final List<MyUser> out = [];
    for (var i = 0; i < uids.length; i += 10) {
      final chunk = uids.sublist(i, i + 10 > uids.length ? uids.length : i + 10);
      final qs = await db
          .collection('users')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      out.addAll(
        qs.docs.map(
          (d) => MyUser.fromEntity(MyUserEntity.fromDocument(d.data())),
        ),
      );
    }
    return out;
  }
}
