import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:pslove/components/psl_top_bar.dart';

/// ---------------------------------------------------------------------------
/// Home screen (swipe page) – style global + drawer + top-bar personnalisée.
/// ---------------------------------------------------------------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /* ──────────────────────────────────────────────────────────────
     Données de démo – remplace par ton Repository plus tard
  ────────────────────────────────────────────────────────────── */
  final List<_Profile> _profiles = const [
    _Profile(
      name: 'Alice',
      age: 27,
      university: 'Sorbonne Université',
      bio: 'Aime la randonnée et le café de spécialité.',
      imageUrl:
          'https://images.unsplash.com/photo-1502685104226-ee32379fefbe?w=800',
    ),
    _Profile(
      name: 'Bob',
      age: 30,
      university: 'Université de Montréal',
      bio: 'Guitariste, fan de rock indé et de road-trips.',
      imageUrl:
          'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?w=800',
    ),
    _Profile(
      name: 'Clara',
      age: 25,
      university: 'PoliMi',
      bio: 'Designer UX, adore la photographie argentique.',
      imageUrl:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=800',
    ),
    _Profile(
      name: 'Daniel',
      age: 28,
      university: 'EPFL',
      bio: 'Coureur de trail et passionné de cuisine asiatique.',
      imageUrl:
          'https://images.unsplash.com/photo-1508214751196-bcfd4ca60f91?w=800',
    ),
  ];

  // Controller pour CardSwiper (swipe programmatique).
  final CardSwiperController _controller = CardSwiperController();

  // Pour contrôler le Drawer depuis `PslTopBar` (icône settings).
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Index courant dans la pile (pour la bio).
  int _currentIndex = 0;

  /* ───────────  palette réutilisée ─────────── */
  static const Color _iconColor = Color(0xFF1D4596);
  static const Color _heartColor = Color(0xFFCB2626);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,

      // ---------------------------------------------------------------------
      //                       TOP-BAR PERSONNALISÉE
      // ---------------------------------------------------------------------
      appBar: PslTopBar(
        onSettings: () => _scaffoldKey.currentState?.openDrawer(),
      ),

      // ---------------------------------------------------------------------
      //                               DRAWER
      // ---------------------------------------------------------------------
      drawer: PslTopBar.defaultDrawer(),

      // ---------------------------------------------------------------------
      //                                BODY
      // ---------------------------------------------------------------------
      body: Column(
        children: [
          Expanded(
            child: CardSwiper(
              controller: _controller,
              cardsCount: _profiles.length,
              numberOfCardsDisplayed: 3,
              isLoop: false,
              allowedSwipeDirection: const AllowedSwipeDirection.only(
                left: true,
                right: true,
                down: true,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              cardBuilder:
                  (ctx, i, h, v) => _ProfileCard(profile: _profiles[i]),
              onSwipe: (prev, curr, dir) {
                _currentIndex = curr ?? (_currentIndex + 1) % _profiles.length;
                return true;
              },
            ),
          ),
          // zone d’actions (tap → bio)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragEnd: (d) {
              if (d.primaryVelocity != null && d.primaryVelocity! < -200) {
                _showBioSheet(context, _profiles[_currentIndex]);
              }
            },
            child: Column(
              children: [
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ActionButton(
                      icon: Icons.close,
                      color: _iconColor,
                      onPressed:
                          () => _controller.swipe(CardSwiperDirection.left),
                    ),
                    const SizedBox(width: 32),
                    _ActionButton(
                      icon: Icons.mail,
                      color: _iconColor,
                      onPressed:
                          () => debugPrint(
                            'Message ${_profiles[_currentIndex].name}',
                          ),
                    ),
                    const SizedBox(width: 32),
                    _ActionButton(
                      icon: Icons.favorite,
                      color: _heartColor,
                      onPressed:
                          () => _controller.swipe(CardSwiperDirection.right),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /* ------------------------------------------------------------
   *                     BIO BOTTOM-SHEET
   * ------------------------------------------------------------ */
  void _showBioSheet(BuildContext ctx, _Profile p) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Theme.of(ctx).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder:
          (_) => DraggableScrollableSheet(
            expand: false,
            maxChildSize: .9,
            initialChildSize: .6,
            minChildSize: .4,
            builder:
                (_, c) => SingleChildScrollView(
                  controller: c,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        '${p.name}, ${p.age}',
                        style: Theme.of(ctx).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.university,
                        style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(p.bio, style: Theme.of(ctx).textTheme.bodyLarge),
                    ],
                  ),
                ),
          ),
    );
  }
}

/* ==========================================================================
 *  Small helper widgets / models
 * =========================================================================*/
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 28,
      backgroundColor: const Color(0xFFCFE6F7),
      child: IconButton(
        icon: Icon(icon, size: 32, color: color),
        onPressed: onPressed,
      ),
    );
  }
}

class _Profile {
  final String name;
  final int age;
  final String university;
  final String bio;
  final String imageUrl;
  const _Profile({
    required this.name,
    required this.age,
    required this.university,
    required this.bio,
    required this.imageUrl,
  });
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile});

  final _Profile profile;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(profile.imageUrl, fit: BoxFit.cover),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${profile.name}, ${profile.age}',
                  style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    color: Colors.white,
                    shadows: const [Shadow(blurRadius: 4)],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile.university,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
