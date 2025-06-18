// lib/app_view.dart — version sécurisée (logout crash fix)
// -----------------------------------------------------------------------------
// Ajout : on s’assure que "state.user" n’est jamais déréférencé s'il est null.
// Ainsi la déconnexion via FirebaseAuth.instance.signOut() ne provoque plus
// d'erreur "Null check operator used on a null value".
// -----------------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import 'blocs/authentication/authentication_bloc.dart';
import 'blocs/setup_data_bloc/setup_data_bloc.dart';
import 'components/persistent_nav.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/profile/profile_screen.dart';

class MyAppView extends StatelessWidget {
  const MyAppView({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Auth',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.light(
          surface: Colors.grey.shade200,
          onSurface: Colors.black,
          primary: const Color(0xFF1D4596),
          onPrimary: Colors.black,
          secondary: const Color(0xFF424242),
          onSecondary: Colors.white,
          tertiary: const Color.fromRGBO(255, 204, 128, 1),
          error: Colors.red,
          outline: const Color(0xFF424242),
        ),
      ),
      home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
        builder: (context, state) {
          // DEBUG
          print('[AppView] auth status = ${state.status}');
          print('[AppView] user        = ${state.user}');

          // ----------------------------------------------------------
          // 1. Utilisateur authentifié + objet "user" non nul
          // ----------------------------------------------------------
          if (state.status == AuthenticationStatus.authenticated &&
              state.user != null) {
            final user = state.user!;

            // -- Profil incomplet ------------------------------------
            if (!user.isProfileComplete) {
              return BlocProvider(
                create:
                    (_) => SetupDataBloc(
                      context.read<AuthenticationBloc>().userRepository,
                    ),
                child: const ProfileScreen(),
              );
            }

            // -- Profil complet → Home ---------------------------
            return FutureBuilder<Position>(
              future: _determinePosition(),
              builder: (context, snap) {
                if (snap.hasData) {
                  final pos = snap.data!;
                  context
                      .read<AuthenticationBloc>()
                      .userRepository
                      .setupLocation(pos.latitude, pos.longitude, user);
                }
                return const PersistentTabScreen();
              },
            );
          }

          // ----------------------------------------------------------
          // 2. Non connecté → WelcomeScreen
          // ----------------------------------------------------------
          return const WelcomeScreen();
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Fonction de géolocalisation (inchangée)
// -----------------------------------------------------------------------------
Future<Position> _determinePosition() async {
  bool serviceEnabled;
  LocationPermission permission;

  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return Future.error('Location services are disabled.');
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error('Location permissions are denied');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    return Future.error(
      'Location permissions are permanently denied, we cannot request permissions.',
    );
  }

  return await Geolocator.getCurrentPosition();
}
