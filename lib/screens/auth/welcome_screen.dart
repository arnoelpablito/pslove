import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pslove/blocs/authentication/authentication_bloc.dart';
import '/app_view.dart';

import '../../blocs/sign_in/sign_in_bloc.dart';
import '../../blocs/sign_up/sign_up_bloc.dart';
import 'sign_in_screen.dart';
import 'sign_up_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthenticationBloc, AuthenticationState>(
      listenWhen:
          (prev, curr) =>
              prev.status != curr.status &&
              curr.status == AuthenticationStatus.authenticated,
      listener: (context, state) {
        // Remplace tout le stack par l'app principale
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MyAppView()),
          (_) => false,
        );
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 32),
              TabBar(
                controller: _tabs,
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor: Theme.of(context).hintColor,
                tabs: const [
                  Tab(text: 'Se connecter'),
                  Tab(text: 'S\'inscrire'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    BlocProvider(
                      create:
                          (ctx) => SignInBloc(
                            userRepository:
                                ctx.read<AuthenticationBloc>().userRepository,
                          ),
                      child: SignInScreen(),
                    ),
                    BlocProvider(
                      create:
                          (ctx) => SignUpBloc(
                            userRepository:
                                ctx.read<AuthenticationBloc>().userRepository,
                          ),
                      child: const SignUpScreen(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
