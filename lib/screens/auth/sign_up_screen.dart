import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/sign_up/sign_up_bloc.dart';
import '../../blocs/sign_up/sign_up_event.dart';
import '../../blocs/sign_up/sign_up_state.dart';
import '../../components/my_text_field.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: BlocListener<SignUpBloc, SignUpState>(
        listener: (ctx, state) {
          if (state.status == SignUpStatus.failure) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'Unknown error')),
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
                        v != null && v.endsWith('@psl.eu')
                            ? null
                            : 'Use your @psl.eu email',
                onChanged:
                    (v) => context.read<SignUpBloc>().add(
                      SignUpEmailChanged(v ?? ''),
                    ),
              ),
              const SizedBox(height: 12),
              MyTextField(
                controller: _pass,
                hintText: 'Password',
                obscureText: true,
                keyboardType: TextInputType.visiblePassword,
                validator:
                    (v) => (v != null && v.length >= 8) ? null : 'Min 8 chars',
                onChanged:
                    (v) => context.read<SignUpBloc>().add(
                      SignUpPasswordChanged(v ?? ''),
                    ),
              ),
              const SizedBox(height: 24),
              BlocBuilder<SignUpBloc, SignUpState>(
                builder: (ctx, state) {
                  return state.status == SignUpStatus.submitting
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            ctx.read<SignUpBloc>().add(const SignUpSubmitted());
                          }
                        },
                        child: const Text('Sign up'),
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
