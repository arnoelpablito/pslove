import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:pslove/components/psl_top_bar.dart';
import 'package:user_repository/user_repository.dart';
import 'package:pslove/blocs/likes/like_bloc.dart';
import 'package:pslove/blocs/authentication/authentication_bloc.dart';

/// ---------------------------------------------------------------------------
/// Home screen – flux temps réel des autres utilisateurs + swipe « like / skip »
/// ---------------------------------------------------------------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final CardSwiperController _controller = CardSwiperController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const Color _iconColor = Color(0xFF1D4596);
  static const Color _heartColor = Color(0xFFCB2626);

  @override
  Widget build(BuildContext context) {
    // Récupérer l'utilisateur connecté (sécurisé)
    final me = context.select<AuthenticationBloc, MyUser?>(
      (bloc) => bloc.state.user,
    );
    if (me == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      key: _scaffoldKey,
      appBar: PslTopBar(
        onSettings: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      drawer: PslTopBar.defaultDrawer(context),
      body: StreamBuilder<List<MyUser>>(
        // écoute en temps réel des autres profils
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
                      .toList(),
            ),
        builder: (ctx, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snap.data!;
          if (users.isEmpty) {
            return const Center(
              child: Text('Aucun utilisateur pour le moment'),
            );
          }

          return Column(
            children: [
              Expanded(
                child: CardSwiper(
                  controller: _controller,
                  cardsCount: users.length,
                  numberOfCardsDisplayed: 3,
                  isLoop: true,
                  allowedSwipeDirection: const AllowedSwipeDirection.only(
                    left: true,
                    right: true,
                    down: true,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 40,
                  ),
                  cardBuilder: (ctx, i, _, __) => _UserCard(user: users[i]),
                  onSwipe: (prev, curr, dir) {
                    if (dir == CardSwiperDirection.right && prev != null) {
                      context.read<LikeBloc>().add(
                        SendLikePressed(users[prev].userId),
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
    );
  }
}

/* --------------------------------------------------------------------------
 *  Widgets auxiliaires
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
            icon: Icons.mail,
            color: _iconColor,
            onPressed: () {}, // sera activé une fois like accepté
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

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});
  final MyUser user;

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        user.pictures.isNotEmpty
            ? user.pictures.first as String
            : 'https://placehold.co/600x800?text=No+Image';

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
                  '${user.name}, ${user.age}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    shadows: const [Shadow(blurRadius: 4)],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.location['city'] ?? '',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
