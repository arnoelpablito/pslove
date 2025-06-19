import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:pslove/components/psl_top_bar.dart';
import 'package:user_repository/user_repository.dart';
import 'package:pslove/blocs/likes/like_bloc.dart';
import 'package:pslove/blocs/authentication/authentication_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'user_detail_screen.dart';
import 'package:pslove/screens/auth/welcome_screen.dart';

/// ---------------------------------------------------------------------------
/// Home screen – flux temps réel des autres utilisateurs + swipe « like / skip »
/// ---------------------------------------------------------------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final LikeBloc _likeBloc;
  final CardSwiperController _controller = CardSwiperController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const Color _iconColor = Color(0xFF1D4596);
  static const Color _heartColor = Color(0xFFCB2626);

  @override
  void initState() {
    super.initState();
    _likeBloc = LikeBloc(
      likesRepo: LikesRepository(),
      auth: context.read<AuthenticationBloc>(),
    );
  }

  @override
  void dispose() {
    _likeBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = context.select<AuthenticationBloc, MyUser?>(
      (bloc) => bloc.state.user,
    );

    // ------------------------------------------------------------------
    // 1. Utilisateur déconnecté -> on sort complètement de la nav principale
    // ------------------------------------------------------------------
    if (me == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
          (_) => false,
        );
      });
      return const SizedBox.shrink();
    }

    // ------------------------------------------------------------------
    // 2. Utilisateur loggé -> affichage classique Home
    // ------------------------------------------------------------------
    return BlocProvider.value(
      value: _likeBloc,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: PslTopBar(
          onSettings: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        drawer: PslTopBar.defaultDrawer(context),
        body: StreamBuilder<List<MyUser>>(
          // écoute en temps réel des profils
          stream: FirebaseFirestore.instance
              .collection('users')
              .snapshots()
              .map(
                (q) =>
                    q.docs
                        .where((d) => d.id != me.userId) // exclut moi-même
                        .map(
                          (d) => MyUser.fromEntity(
                            MyUserEntity.fromDocument(d.data()),
                          ),
                        )
                        .where((u) => u.isProfileComplete)
                        .toList(),
              ),
          builder: (ctx, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              // Toujours le loader tant que Firestore n’a pas encore répondu
              return const Center(child: CircularProgressIndicator());
            }
            final users = snap.data!;
            if (users.isEmpty) {
              return const Center(
                child: Text(
                  'Aucun profil disponible pour le moment 🙏',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              );
            }

            return Column(
              children: [
                Expanded(
                  child: CardSwiper(
                    controller: _controller,
                    cardsCount: users.length,
                    numberOfCardsDisplayed: min(3, users.length),
                    isLoop: false,
                    allowedSwipeDirection: const AllowedSwipeDirection.only(
                      left: true,
                      right: true,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 25,
                    ),
                    cardBuilder: (ctx, i, _, __) {
                      final user = users[i % users.length];
                      return _UserCard(key: ValueKey(user.userId), user: user);
                    },
                    onSwipe: (prev, curr, dir) {
                      if (dir == CardSwiperDirection.right && prev != null) {
                        _likeBloc.add(
                          SendLikePressed(users[prev % users.length].userId),
                        );
                      }
                      return true;
                    },
                  ),
                ),
                _ActionsRow(controller: _controller),
              ],
            );
          },
        ),
      ),
    );
  }
}

/* --------------------------------------------------------------------------
 * Widgets auxiliaires
 * ------------------------------------------------------------------------*/
class _ActionsRow extends StatelessWidget {
  const _ActionsRow({required this.controller});
  final CardSwiperController controller;

  static const Color _iconColor = Color(0xFF1D4596);
  static const Color _heartColor = Color(0xFFCB2626);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24, top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ActionButton(
            icon: Icons.close,
            color: _iconColor,
            onPressed: () => controller.swipe(CardSwiperDirection.left),
          ),
          const SizedBox(width: 32),
          _ActionButton(
            icon: Icons.favorite,
            color: _heartColor,
            onPressed: () => controller.swipe(CardSwiperDirection.right),
          ),
        ],
      ),
    );
  }
}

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

/* --------------------------------------------------------------------------
 * Carte utilisateur : swipe vertical interne pour afficher/masquer les détails.
 * ------------------------------------------------------------------------*/
class _UserCard extends StatefulWidget {
  const _UserCard({Key? key, required this.user}) : super(key: key);
  final MyUser user;

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  bool _showDetails = false;

  /// Hauteur de la bande fermée.
  static const double _collapsedHeight = 122;

  void _toggleDetails() => setState(() => _showDetails = !_showDetails);

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final imageUrl =
        user.pictures.isNotEmpty
            ? user.pictures.first as String
            : 'https://placehold.co/600x800?text=No+Image';

    return LayoutBuilder(
      builder: (context, constraints) {
        // Limite le panneau détaillé à 40 % de la hauteur de la carte
        const double _defaultExpanded = 220;
        final double maxAllowed = constraints.maxHeight * 0.40;
        final double expandedHeight = min(_defaultExpanded, maxAllowed);
        final double panelHeight =
            _showDetails ? expandedHeight : _collapsedHeight;

        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(imageUrl, fit: BoxFit.cover),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.6, 1.0],
                    colors: [Colors.transparent, Colors.black87],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: (details) {
                    if (details.delta.dy < -8 && !_showDetails)
                      _toggleDetails();
                    if (details.delta.dy > 8 && _showDetails) _toggleDetails();
                  },
                  onTap: () {
                    if (_showDetails) {
                      _toggleDetails();
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => UserDetailScreen(user: user),
                        ),
                      );
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    height: panelHeight,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.85),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child:
                        _showDetails
                            ? _FullInfo(user: user)
                            : _CompactInfo(user: user),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/* --------------------------------------------------------------------------
 * Widgets de contenu (compact vs complet)
 * ------------------------------------------------------------------------*/
class _CompactInfo extends StatelessWidget {
  const _CompactInfo({required this.user});
  final MyUser user;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '${user.name}, ${user.age}',
          style: GoogleFonts.poppins(
            fontSize: 24,
            color: Colors.white,
            fontWeight: FontWeight.w600,
            shadows: const [Shadow(blurRadius: 4)],
          ),
        ),
        const SizedBox(height: 4),
        if (user.university != null && user.university!.isNotEmpty)
          Text(
            user.university!,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
          ),
        const SizedBox(height: 4),
        Text(
          user.region ?? '',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
        ),
      ],
    );
  }
}

class _FullInfo extends StatelessWidget {
  const _FullInfo({required this.user});
  final MyUser user;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '${user.name}, ${user.age}',
            style: GoogleFonts.poppins(
              fontSize: 26,
              color: Colors.white,
              fontWeight: FontWeight.w600,
              shadows: const [Shadow(blurRadius: 4)],
            ),
          ),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.person,
            label: user.gender ?? 'Genre non précisé',
          ),
          _InfoRow(
            icon: Icons.favorite,
            label: user.sexualOrientation ?? 'Orientation non précisée',
          ),
          if (user.relationGoal != null && user.relationGoal!.isNotEmpty)
            _InfoRow(icon: Icons.link_rounded, label: user.relationGoal!),
          if (user.university != null && user.university!.isNotEmpty)
            _InfoRow(icon: Icons.school, label: user.university!),
          if (user.region != null && user.region!.isNotEmpty)
            _InfoRow(icon: Icons.location_pin, label: user.region!),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.white70),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
