import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '/components/my_text_field.dart';
import '/blocs/sign_up/sign_up_bloc.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final passwordController = TextEditingController();
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  IconData iconPassword = CupertinoIcons.eye_fill;
  bool obscurePassword = true;
  bool signUpRequired = false;

  bool containsUpperCase = false;
  bool containsLowerCase = false;
  bool containsNumber = false;
  bool containsSpecialChar = false;
  bool contains8Length = false;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle(
      style: GoogleFonts.poppins(),
      child: BlocListener<SignUpBloc, SignUpState>(
        listener: (context, state) {
          if (state is SignUpSuccess) {
            setState(() => signUpRequired = false);
          } else if (state is SignUpProcess) {
            setState(() => signUpRequired = true);
          }
        },
        child: Form(
          key: _formKey,
          child: Center(
            child: Column(
              children: [
                const SizedBox(height: 20),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: MyTextField(
                    controller: emailController,
                    hintText: 'Email',
                    obscureText: false,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(CupertinoIcons.mail_solid),
                    validator: (val) {
                      if (val!.isEmpty) {
                        return 'Merci de remplir ce champ';
                      } else if (!RegExp(
                              r'^[\w-\.]+@([\w-]+.)+[\w-]{2,4}$')
                          .hasMatch(val)) {
                        return 'Merci de saisir un email valide';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 10),
                // --- champ mot de passe ---
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: MyTextField(
                    controller: passwordController,
                    hintText: 'Mot de passe',
                    obscureText: obscurePassword,
                    keyboardType: TextInputType.visiblePassword,
                    prefixIcon: const Icon(CupertinoIcons.lock_fill),
                    onChanged: _handlePasswordChange,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                          iconPassword = obscurePassword
                              ? CupertinoIcons.eye_fill
                              : CupertinoIcons.eye_slash_fill;
                        });
                      },
                      icon: Icon(iconPassword),
                    ),
                    validator: _passwordValidator,
                  ),
                ),
                const SizedBox(height: 10),
                _PasswordRulesList(
                  containsUpperCase: containsUpperCase,
                  containsLowerCase: containsLowerCase,
                  containsNumber: containsNumber,
                  containsSpecialChar: containsSpecialChar,
                  contains8Length: contains8Length,
                ),
                const SizedBox(height: 10),
                // --- champ nom ---
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: MyTextField(
                    controller: nameController,
                    hintText: 'Nom',
                    obscureText: false,
                    keyboardType: TextInputType.name,
                    prefixIcon: const Icon(CupertinoIcons.person_fill),
                    validator: (val) {
                      if (val!.isEmpty) return 'Merci de remplir ce champ';
                      if (val.length > 30) return 'Nom trop long';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 10),
                // --- champ âge ---
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: MyTextField(
                    controller: ageController,
                    hintText: 'Age',
                    obscureText: false,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(CupertinoIcons.checkmark_seal_fill),
                    validator: (val) {
                      if (val!.isEmpty) return 'Merci de remplir ce champ';
                      if (int.tryParse(val) == null) return 'Entrez un nombre';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 20),
                // --- bouton ---
                !signUpRequired
                    ? SizedBox(
                        width: MediaQuery.of(context).size.width * 0.5,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            elevation: 1,                             // même ombre douce
                            foregroundColor: Theme.of(context).primaryColor, // texte bleu foncé
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(60),
                              side: BorderSide(color: Colors.grey.shade300), // fin liseré gris
                            ),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 25, vertical: 5),
                            child: Text("S'inscrire"), // ← garde même casse/style
                          ),
                        ),

                      )
                    : const CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ----------- helpers -----------
  void _handlePasswordChange(String? val) {
    final v = val ?? '';
    setState(() {
      containsUpperCase = RegExp(r'[A-Z]').hasMatch(v);
      containsLowerCase = RegExp(r'[a-z]').hasMatch(v);
      containsNumber = RegExp(r'[0-9]').hasMatch(v);
      containsSpecialChar =
          RegExp(r'[!@#\$&*~`\)\%\-(_+=;:,.<>/?"\[\{\]\}\|^]').hasMatch(v);
      contains8Length = v.length >= 8;
    });
  }

  String? _passwordValidator(String? val) {
    if (val!.isEmpty) return 'Merci de remplir ce champ';
    final regex = RegExp(
        r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~`\)\%\-(_+=;:,.<>/?"\[\{\]\}\|^]).{8,}$');
    if (!regex.hasMatch(val)) {
      return 'Merci de saisir un mot de passe valide';
    }
    return null;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final myUser = MyUser.empty.copyWith(
        email: emailController.text,
        name: nameController.text,
        age: int.parse(ageController.text),
      );
      context.read<SignUpBloc>().add(
            SignUpRequired(myUser, passwordController.text),
          );
    }
  }
}

/// petit widget pour la liste de règles
class _PasswordRulesList extends StatelessWidget {
  final bool containsUpperCase,
      containsLowerCase,
      containsNumber,
      containsSpecialChar,
      contains8Length;

  const _PasswordRulesList({
    required this.containsUpperCase,
    required this.containsLowerCase,
    required this.containsNumber,
    required this.containsSpecialChar,
    required this.contains8Length,
  });

  @override
  Widget build(BuildContext context) {
    Color _c(bool ok) =>
        ok ? Colors.green : Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('⚈  1 majuscule', style: TextStyle(color: _c(containsUpperCase))),
            Text('⚈  1 minuscule', style: TextStyle(color: _c(containsLowerCase))),
            Text('⚈  1 numéro', style: TextStyle(color: _c(containsNumber))),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('⚈  1 caractère spécial',
                style: TextStyle(color: _c(containsSpecialChar))),
            Text('⚈  8 caractères minimum',
                style: TextStyle(color: _c(contains8Length))),
          ],
        ),
      ],
    );
  }
}
