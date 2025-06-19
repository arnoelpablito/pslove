import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/messages/messages.dart';
import '../screens/reglement/reglement_page.dart';
import '../screens/aide/aide_page.dart';
import '../blocs/authentication/authentication_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Couleurs réutilisables -----------------------------------------------------
const kPrimaryBlue = Color(0xFF1D4596);
const kLightBlue = Color(0xFFCFE6F7);

/// Raccourci pour Poppins ------------------------------------------------------
TextStyle _poppins(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Colors.black,
}) => GoogleFonts.poppins(fontSize: size, fontWeight: weight, color: color);

/// ─────────────────────────────────────────────────────────────────────────────
///  Barre du haut (logo + actions)
/// ─────────────────────────────────────────────────────────────────────────────
class PslTopBar extends StatelessWidget implements PreferredSizeWidget {
  const PslTopBar({
    super.key,
    this.onSettings,
    this.onMail,
    this.backgroundColor,
    this.iconColor = kPrimaryBlue,
    this.height = 72,
    this.showMail = true,
  });

  // ---------------------------------------------------------------------------
  // Callbacks & settings
  // ---------------------------------------------------------------------------
  final VoidCallback? onSettings;
  final VoidCallback? onMail;
  final Color? backgroundColor;
  final Color iconColor;
  final double height;
  final bool showMail;

  // ---------------------------------------------------------------------------
  //  Drawer par défaut (réutilisable)
  // ---------------------------------------------------------------------------
  static Drawer defaultDrawer(
    BuildContext context, {
    Color iconColor = kPrimaryBlue,
  }) {
    return Drawer(
      child: Column(
        children: [
          // ────────── En-tête du drawer ──────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 52, 16, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: kLightBlue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Paramètres',
                  style: _poppins(
                    20,
                    weight: FontWeight.w600,
                    color: kPrimaryBlue,
                  ),
                ),
              ),
            ),
          ),

          // ────────── Partie haute (scrollable) ──────────
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: Icon(Icons.privacy_tip_outlined, color: iconColor),
                  title: Text('Règlement', style: _poppins(18)),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ReglementPage()),
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.help_outline, color: iconColor),
                  title: Text('Aide', style: _poppins(18)),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(
                      context,
                    ).push(MaterialPageRoute(builder: (_) => const AidePage()));
                  },
                ),
              ],
            ),
          ),

          // ────────── Déconnexion ancrée en bas ──────────
          ListTile(
            leading: Icon(Icons.logout, color: iconColor),
            title: Text('Déconnexion', style: _poppins(18)),
            onTap: () {
              print('[UI] Tap sur Déconnexion'); // (1)
              Navigator.of(context).pop();
              final bloc = context.read<AuthenticationBloc>();
              print('[UI] bloc = $bloc'); // (2)
              bloc.add(const AuthenticationLogoutRequested());
              print('[UI] Event envoyé'); // (3)
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  //  Barre du haut proprement dite
  // ---------------------------------------------------------------------------
  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              const SizedBox(width: 16),

              // Bouton "paramètres"
              IconButton(
                splashRadius: 22,
                icon: Icon(
                  CupertinoIcons.gear_solid,
                  size: 28,
                  color: iconColor,
                ),
                onPressed:
                    onSettings ?? () => Scaffold.of(context).openDrawer(),
              ),

              const Spacer(),

              // Logo applicatif
              SizedBox(
                height: height * 1.3,
                child: Image.asset(
                  'assets/images/logo_titre2.PNG',
                  height: 300,
                  fit: BoxFit.contain,
                ),
              ),

              const Spacer(),

              // Icône "mail" (optionnelle)
              if (showMail) ...[
                IconButton(
                  splashRadius: 22,
                  icon: Icon(Icons.mail, size: 28, color: iconColor),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const MessagesPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 16),
              ] else
                const SizedBox(width: 44),
            ],
          ),
        ),
      ),
    );
  }
}
