// lib/app_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/authentication/authentication_bloc.dart';
import 'blocs/setup_data_bloc/setup_data_bloc.dart'; // <-- IMPORT AJOUTÉ
import 'components/persistent_nav.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/profile/complete_profile_screen.dart';
import 'package:geolocator/geolocator.dart';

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
          primary: const Color(0xFFFe3c72),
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
          print('[AppView] auth status = ${state.status}'); // DEBUG
          print('[AppView] user        = ${state.user}'); // DEBUG
          if (state.status == AuthenticationStatus.authenticated) {
            final user = state.user!;

            // --------- redirection profil ---------
            if (!user.isProfileComplete) {
              return BlocProvider(
                create:
                    (_) => SetupDataBloc(
                      context.read<AuthenticationBloc>().userRepository,
                    ),
                child: CompleteProfileScreen(initialUser: user),
              );
            }
            // -------------- home ------------------
            return FutureBuilder<Position>(
              // <-- typage explicite
              future: _determinePosition(),
              builder: (context, snap) {
                if (snap.hasData) {
                  final pos = snap.data!; // <-- Position réel
                  context
                      .read<AuthenticationBloc>()
                      .userRepository
                      .setupLocation(pos.latitude, pos.longitude, user);
                }
                return const PersistentTabScreen();
              },
            );
          }
          // non connecté
          return const WelcomeScreen();
        },
      ),
    );
  }
}

/// -------------------------------------------------------------------------
/// FONCTION utilitaire inchangée (était déjà dans ta version d’origine)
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
