import 'package:flutter/material.dart';
import 'package:pslove/components/psl_top_bar.dart';

/* --------------------------------------------------------------------------
 * 1. Modèle de profil minimal
 * ------------------------------------------------------------------------*/
class Profile {
  final String firstName;
  final DateTime birthDate;
  final String school;
  final String photoUrl;

  const Profile({
    required this.firstName,
    required this.birthDate,
    required this.school,
    required this.photoUrl,
  });

  int get age {
    final now = DateTime.now();
    var y = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day))
      y--;
    return y;
  }
}

/* --------------------------------------------------------------------------
 * 2. Données factices (likes reçus)
 * ------------------------------------------------------------------------*/
final likedProfiles = <Profile>[
  Profile(
    firstName: 'Miku',
    birthDate: DateTime(2005, 6, 3),
    school: 'École de chant',
    photoUrl: 'https://images.unsplash.com/photo-1607746882042-944635dfe10e',
  ),
  Profile(
    firstName: 'Maomao',
    birthDate: DateTime(2004, 11, 12),
    school: 'Cour impériale',
    photoUrl: 'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e',
  ),
  Profile(
    firstName: 'Hakson',
    birthDate: DateTime(2004, 1, 22),
    school: 'Armée',
    photoUrl: 'https://images.unsplash.com/photo-1527980965255-d3b416303d12',
  ),
  Profile(
    firstName: 'Gojo',
    birthDate: DateTime(2002, 3, 14),
    school: 'École de sorciers',
    photoUrl: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1',
  ),
  Profile(
    firstName: 'Sana',
    birthDate: DateTime(2006, 4, 12),
    school: 'Twice',
    photoUrl: 'https://images.unsplash.com/photo-1502685104226-ee32379fefbe',
  ),
];

/* --------------------------------------------------------------------------
 * 3. Carte (flash‑card) d'un profil liké
 * ------------------------------------------------------------------------*/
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
                  profile.school,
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

/* --------------------------------------------------------------------------
 * 4. Page Likes (sans bottom‑nav, avec PslTopBar + Drawer)
 * ------------------------------------------------------------------------*/
class LikePage extends StatelessWidget {
  const LikePage({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: Theme.of(context).colorScheme.surface,
      drawer: PslTopBar.defaultDrawer(context),
      appBar: PslTopBar(
        onSettings: () => scaffoldKey.currentState?.openDrawer(),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Découvre qui t\'a donné du buzz',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final gridHeight = constraints.maxHeight;
                  final gridWidth = constraints.maxWidth;
                  final cardHeight = (gridHeight - 12) / 2;
                  final cardWidth = (gridWidth - 12) / 2;
                  final aspectRatio = cardWidth / cardHeight;

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: likedProfiles.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: aspectRatio,
                    ),
                    itemBuilder:
                        (_, i) => ProfileFlashCard(profile: likedProfiles[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
