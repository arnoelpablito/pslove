// lib/components/persistent_nav.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:persistent_bottom_nav_bar_v2/persistent_bottom_nav_bar_v2.dart';

import '../blocs/setup_data_bloc/setup_data_bloc.dart';
import '../blocs/authentication/authentication_bloc.dart';
import '../blocs/sign_in/sign_in_bloc.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';

class PersistentTabScreen extends StatefulWidget {
  const PersistentTabScreen({super.key});

  @override
  State<PersistentTabScreen> createState() => _PersistentTabScreenState();
}

class _PersistentTabScreenState extends State<PersistentTabScreen> {
  /// Contrôleur des onglets
  final _controller = PersistentTabController(initialIndex: 0);

  /// Couleur dynamique du logo Tinder (actif / inactif)
  Color dynamicColor = const Color(0xFFFe3c72);

  /* ---------------------------------------------------------------------------
   * Onglets : chaque onglet est un `PersistentTabConfig`
   * ------------------------------------------------------------------------ */
  List<PersistentTabConfig> _tabs(BuildContext context) => [
    /* ---------- 1. Home ---------- */
    PersistentTabConfig(
      screen: const HomeScreen(),
      item: ItemConfig(
        icon: Image.asset(
          'assets/tinder_logo.png',
          scale: 16,
          color: dynamicColor,
        ),
      ),
    ),

    /* ---------- 2. Profile (avec MultiBlocProvider) ---------- */
    PersistentTabConfig(
      screen: MultiBlocProvider(
        providers: [
          BlocProvider(
            create:
                (ctx) => SignInBloc(
                  userRepository: ctx.read<AuthenticationBloc>().userRepository,
                ),
          ),
          BlocProvider(
            create:
                (ctx) => SetupDataBloc(
                  ctx.read<AuthenticationBloc>().userRepository,
                ),
          ),
        ],
        child: const ProfileScreen(),
      ),
      item: ItemConfig(
        icon: const Icon(CupertinoIcons.person_fill, size: 30),
        activeForegroundColor: Theme.of(context).colorScheme.primary,
        inactiveForegroundColor: Colors.grey,
      ),
    ),
  ];

  /* ---------------------------------------------------------------------------
   * Navigation bar : en v 6 le style se choisit via un widget StyleXBottomNavBar
   * ------------------------------------------------------------------------ */
  Widget _navBarBuilder(NavBarConfig navBarConfig) => Style8BottomNavBar(
    navBarConfig: navBarConfig,
    navBarDecoration: NavBarDecoration(
      border: Border(top: BorderSide(color: Colors.grey.shade300, width: 2)),
      color: Colors.white, // ex-`colorBehindNavBar` —> propriété `color` en v6
    ),
    itemAnimationProperties: const ItemAnimation(
      duration: Duration(milliseconds: 200),
      curve: Curves.ease,
    ),
    // navBarAnimation a disparu en v6 : animation intégrée
  );

  /* ---------------------------------------------------------------------------
   * Build
   * ------------------------------------------------------------------------ */
  @override
  Widget build(BuildContext context) {
    return PersistentTabView(
      controller: _controller,

      /* ---------- nouveaux noms de props ---------- */
      tabs: _tabs(context), // remplace l’ancien `screens` + `items`
      navBarBuilder: _navBarBuilder, // remplace `navBarStyle`
      onTabChanged: (index) {
        // remplace `onItemSelected`
        setState(() {
          dynamicColor =
              index == 0 ? Theme.of(context).colorScheme.primary : Colors.grey;
        });
      },

      /* ---------- options de base ---------- */
      backgroundColor: Theme.of(context).colorScheme.surface,
      resizeToAvoidBottomInset: true,
      stateManagement: true,
    );
  }
}
