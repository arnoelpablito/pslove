import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../screens/messages/messages.dart';
import '../screens/reglement/reglement_page.dart';  // placez l’import en haut du fichier
import '../screens/aide/aide_page.dart';


/// Barre du haut (logo + actions).
///
/// ┌  settings  ───────  PSL❤VE  ───────  mail  ┐
class PslTopBar extends StatelessWidget implements PreferredSizeWidget {
  const PslTopBar({
    super.key,
    this.onSettings,
    this.onMail,
    this.backgroundColor,
    this.iconColor = const Color(0xFF1D4596),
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
    Color iconColor = const Color(0xFF1D4596),
  }) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: const Color(0xFFCFE6F7),
            padding: const EdgeInsets.fromLTRB(16, 48, 16, 8),
            alignment: Alignment.centerLeft,
            child: const Text('Paramètres', style: TextStyle(fontSize: 24)),
          ),
          ListTile(
            leading: Icon(Icons.privacy_tip, color: iconColor),
            title: const Text('Règles de confidentialité'),
            onTap: () {
              Navigator.of(context).pop();           // ferme le drawer
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReglementPage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.help_outline, color: iconColor),
            title: const Text('Aide'),
            onTap: () {
              Navigator.of(context).pop();                // ferme le drawer
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AidePage()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.logout, color: iconColor),
            title: const Text('Déconnexion'),
            onTap: () async {
              // Ferme d'abord le drawer
              Navigator.of(context).pop();
              // Déconnexion Firebase ➜ AuthenticationBloc émettra "unauthenticated"
              await FirebaseAuth.instance.signOut();
              // Aucune navigation manuelle nécessaire : MyAppView détecte l'état
            },
          ),
        ],
      ),
    );
  }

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
              // --------------------------------------------------------------
              // Bouton "paramètres"
              // --------------------------------------------------------------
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

              // --------------------------------------------------------------
              // Logo applicatif
              // --------------------------------------------------------------
              SizedBox(
                height: height * 1.3,
                child: Image.asset(
                  'assets/images/logo_titre2.PNG',
                  height: 300,
                  fit: BoxFit.contain,
                ),
              ),

              const Spacer(),

              // --------------------------------------------------------------
              // Icône "mail" (optionnelle)
              // --------------------------------------------------------------
              if (showMail) ...[
                IconButton(
                  splashRadius: 22,
                  icon: Icon(
                    CupertinoIcons.mail_solid,
                    size: 28,
                    color: iconColor,
                  ),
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
