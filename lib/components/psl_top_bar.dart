import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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
    this.height = 72, // on ne change pas la hauteur totale
    this.showMail = true,
  });

  final VoidCallback? onSettings;
  final VoidCallback? onMail;
  final Color? backgroundColor;
  final Color iconColor;
  final double height;
  final bool showMail;

  // ------------------------------------------------------------------
  //  Drawer par défaut (réutilisable)
  // ------------------------------------------------------------------
  static Drawer defaultDrawer({Color iconColor = const Color(0xFF1D4596)}) {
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
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.help_outline, color: iconColor),
            title: const Text('Aide'),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.logout, color: iconColor),
            title: const Text('Déconnexion'),
            onTap: () {},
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
              const SizedBox(width: 16), // padding gauche
              IconButton(
                splashRadius: 22,
                icon: Icon(
                  CupertinoIcons.gear_solid,
                  size: 28,
                  color: iconColor,
                ),
                onPressed: onSettings,
              ),
              const Spacer(),

              // -------------------- Logo ---------------------------
              // On le rend plus grand en hauteur (90% de la barre)
              // et on laisse la largeur s'ajuster à son ratio naturel.
              SizedBox(
                height: height * 1.3,
                child: Image.asset(
                  'assets/images/logo_titre2.PNG',
                  height: 300,
                  fit: BoxFit.contain,
                ),
              ),
              const Spacer(),

              // -------------------- Mail ---------------------------
              if (showMail) ...[
                IconButton(
                  splashRadius: 22,
                  icon: Icon(
                    CupertinoIcons.mail_solid,
                    size: 28,
                    color: iconColor,
                  ),
                  onPressed: onMail,
                ),
                const SizedBox(width: 16), // padding droite
              ] else
                const SizedBox(width: 44),
            ],
          ),
        ),
      ),
    );
  }
}
