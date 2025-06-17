// lib/components/persistent_nav.dart
// -----------------------------------------------------------------------------
//  Barre de navigation maison SANS dépendance externe
//  – icônes pleines à l’état actif
//  – pastille bleue légèrement arrondie sous l’icône active
//  – barre plus haute & fond gris clair
// -----------------------------------------------------------------------------
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/authentication/authentication_bloc.dart';
import '../blocs/setup_data_bloc/setup_data_bloc.dart';
import '../blocs/sign_in/sign_in_bloc.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/likes/like_page.dart';

class PersistentTabScreen extends StatefulWidget {
  const PersistentTabScreen({super.key});

  @override
  State<PersistentTabScreen> createState() => _PersistentTabScreenState();
}

class _PersistentTabScreenState extends State<PersistentTabScreen>
    with TickerProviderStateMixin {
  int _current = 1; // index 1 = Home par défaut

  // Palette
  static const Color _iconColor = Color(0xFF1D4596); // bleu icônes
  static const Color _heartColor = Color(0xFFCB2626); // rouge cœur
  static const Color _barBg = Color(0xFFE9ECF1); // fond gris clair barre
  static const Color _pillColor = Color(0xFFCFE6F7); // bleu clair pastille

  late final AnimationController _pillAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );

  // -------------------------------------------------------------
  //  Pages à afficher dans l’IndexedStack
  // -------------------------------------------------------------
  List<Widget> _buildScreens(BuildContext ctx) => [
    const LikePage(),
    const HomeScreen(),
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (ctx) => SignInBloc(
                userRepository: ctx.read<AuthenticationBloc>().userRepository,
              ),
        ),
        BlocProvider(
          create:
              (ctx) =>
                  SetupDataBloc(ctx.read<AuthenticationBloc>().userRepository),
        ),
      ],
      child: const ProfileScreen(),
    ),
  ];

  // -------------------------------------------------------------
  //  Construction de la barre de navigation personnalisée
  // -------------------------------------------------------------
  Widget _buildNavBar(BuildContext context) {
    // Largeur disponible pour calculer la position de la pastille
    final width = MediaQuery.of(context).size.width;
    final itemWidth = width / 3;

    return SizedBox(
      height: 80, // barre plus haute
      child: Stack(
        children: [
          // Fond + bordure
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: _barBg,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade300, width: 1),
                ),
              ),
            ),
          ),
          // Pastille animée
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.ease,
            left: _current * itemWidth + (itemWidth - 60) / 2,
            top: 14,
            child: Container(
              width: 60,
              height: 50,
              decoration: BoxDecoration(
                color: _pillColor,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          // Icônes
          Row(
            children: [
              _NavItem(
                width: itemWidth,
                isActive: _current == 0,
                activeIcon: Icon(
                  CupertinoIcons.heart_solid,
                  size: 30,
                  color: _heartColor,
                ),
                inactiveIcon: Icon(
                  CupertinoIcons.heart,
                  size: 30,
                  color: _iconColor,
                ),
                onTap: () => _onTap(0),
              ),
              _NavItem(
                width: itemWidth,
                isActive: _current == 1,
                activeIcon: Icon(Icons.home, size: 30, color: _iconColor),
                inactiveIcon: Icon(
                  Icons.home_outlined,
                  size: 30,
                  color: _iconColor,
                ),
                onTap: () => _onTap(1),
              ),
              _NavItem(
                width: itemWidth,
                isActive: _current == 2,
                activeIcon: Icon(
                  CupertinoIcons.person_solid,
                  size: 30,
                  color: _iconColor,
                ),
                inactiveIcon: Icon(
                  CupertinoIcons.person,
                  size: 30,
                  color: _iconColor,
                ),
                onTap: () => _onTap(2),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _onTap(int i) {
    if (i == _current) return;
    setState(() => _current = i);
  }

  // -------------------------------------------------------------
  //  Build principal
  // -------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _current, children: _buildScreens(context)),
      bottomNavigationBar: _buildNavBar(context),
    );
  }

  @override
  void dispose() {
    _pillAnim.dispose();
    super.dispose();
  }
}

// -----------------------------------------------------------------------------
//  Élément d’icône cliquable
// -----------------------------------------------------------------------------
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.width,
    required this.isActive,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.onTap,
  });

  final double width;
  final bool isActive;
  final Widget activeIcon;
  final Widget inactiveIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: double.infinity,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(child: isActive ? activeIcon : inactiveIcon),
      ),
    );
  }
}
