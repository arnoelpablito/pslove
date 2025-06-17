import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/sign_in/sign_in_bloc.dart';
import '../../components/my_text_field.dart';

class SignInScreen extends StatelessWidget {
  SignInScreen({super.key});

  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: BlocListener<SignInBloc, SignInState>(
        listener: (ctx, state) {
          if (state.status == SignInStatus.failure) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'Erreur Inconnue')),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MyTextField(
                controller: _email,
                hintText: 'Email',
                obscureText: false,
                keyboardType: TextInputType.emailAddress,
                validator:
                    (v) =>
                        v != null && v.contains('@') ? null : 'Email invalide',
                onChanged:
                    (v) =>
                        context.read<SignInBloc>().add(EmailChanged(v ?? '')),
              ),
              const SizedBox(height: 12),
              MyTextField(
                controller: _pass,
                hintText: 'Mot de passe',
                obscureText: true,
                keyboardType: TextInputType.visiblePassword,
                validator:
                    (v) =>
                        (v != null && v.length >= 6)
                            ? null
                            : 'Minimum 6 caractères',
                onChanged:
                    (v) => context.read<SignInBloc>().add(
                      PasswordChanged(v ?? ''),
                    ),
              ),
              const SizedBox(height: 24),
              BlocBuilder<SignInBloc, SignInState>(
                builder: (ctx, state) {
                  return state.status == SignInStatus.submitting
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            ctx.read<SignInBloc>().add(const SignInSubmitted());
                          }
                        },
                        child: const Text('Se connecter'),
                      );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
