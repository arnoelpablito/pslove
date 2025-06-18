import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';

/// Texte intégral de la page Aide (formaté en Markdown)
const String _aideText = r'''
## Bienvenue sur PSLOVE  
Pour des rencontres sûres, respectueuses et bienveillantes.  
Rencontrer de nouvelles personnes, flirter, échanger, découvrir… c’est tout ce que permet PSLOVE.  
Mais que ce soit derrière un écran ou lors d’une rencontre réelle, **le respect, le consentement et la sécurité doivent toujours rester une priorité.**

### 🔐 Consentement numérique : les mêmes règles que dans la vraie vie
Être en ligne ne change rien aux principes fondamentaux du respect de l’autre.  
Tu ne dois jamais faire ou dire en ligne ce que tu ne ferais pas en face-à-face.

- Le consentement est indispensable, notamment lorsqu’il s’agit de contenu intime.  
- Avant d’envoyer quelque chose de sexuellement explicite, **demande toujours l’autorisation claire** de la personne concernée.  
- Si elle dit non, ou ne répond pas : c’est **non**.

### 🔒 Ta sécurité avant tout
Voici quelques règles essentielles à garder en tête pour vivre une expérience positive et protégée sur PSLOVE :

- **🚫 N’envoie jamais d’argent**  
  Même si une personne semble en détresse ou convaincante, ne transfère jamais d’argent.  
  Les escroqueries sentimentales sont fréquentes, notamment via virement ou demande de dons.  
  - Une fois l’argent envoyé, il est souvent impossible de le récupérer.  
  - Signale immédiatement tout comportement de ce type à l’équipe PSLOVE.
- **🕵️‍♀️ Protège tes données personnelles**  
  Ne partage pas : adresse, lieu de travail, numéro de Sécurité sociale, routine quotidienne, infos sur tes enfants…  
  La prudence est un acte de protection, pas un manque de confiance.
- **💬 Reste sur la plateforme PSLOVE**  
  Notre système permet une modération sécurisée des messages.  
  Méfie-toi de ceux qui te demandent rapidement de passer à WhatsApp, Telegram…
- **🌍 Attention aux relations floues ou à distance**  
  Évite les personnes qui refusent les appels vidéo, évitent les rencontres ou te poussent à t’engager trop vite.



## 🚨 Signale tout comportement inapproprié
Tu as le droit d’être respecté·e.  
Si quelqu’un dépasse les limites, ne reste pas seul·e : **signale immédiatement** tout comportement suspect ou offensant.

Exemples :

- Demandes d’argent
- Utilisateurs mineurs
- Propos déplacés, harcèlement ou insultes
- Tentatives de manipulation ou pression psychologique
- Faux profils, usurpation d’identité
- Spam ou liens commerciaux



## 🧭 Besoin d’aide ? Tu n’es pas seul·e !
Si tu vis une situation inconfortable ou violente, en ligne ou IRL, tu as le droit d’en parler et d’être accompagné·e.

### 🆘 Ressources & soutien
- **Cellule d’écoute et de veille à PSL**  
  cev@psl.eu – réponse sous 7 jours ouvrés
- **Urgences violences sexistes et sexuelles**  
  3919 (anonyme & gratuit, 24h/24)
- **Danger immédiat** : 17 (police / gendarmerie)
- **Écoute psychologique**  
  - Fil Santé Jeunes : 0 800 235 236 (anonyme, gratuit)  
  - Nightline (écoute étudiante) : 01 88 32 12 32

### 📌 Contact PSLOVE
pslovecontact@gmail.com  
Pour tout signalement ou soutien, écris-nous : confidentialité, bienveillance, sérieux garantis.

> 🤝 Sur PSLOVE, tu mérites une expérience sûre et positive.  
> Fais confiance à ton instinct. Protège-toi. Et surtout : **respecte les autres comme tu veux être respecté·e.**



## 🌟 L’esprit PSLOVE : Respect, Bienveillance & Inclusion
PSLOVE n’est pas qu’une application de rencontres : c’est un **espace de confiance** pour des liens sains, sincères et respectueux.

### 💬 Bonnes pratiques
- ✅ Sois clair·e dans tes intentions.  
- ✅ Accepte le refus sans insister : **« non » est une réponse complète.**  
- ✅ Respecte l’identité et les limites des autres.  
- ✅ Signale les comportements problématiques.  
- ✅ Fais preuve de bienveillance.

### 🧠 Crée une expérience qui te ressemble
Sur PSLOVE, tu as le droit de :
- Te montrer vulnérable sans être jugé·e
- Prendre ton temps
- Dire non, ou changer d’avis
- Chercher une relation sérieuse, un échange profond ou simplement une conversation agréable

En construisant ensemble une communauté responsable, **nous faisons de PSLOVE un endroit plus sûr, plus humain, et plus respectueux pour tous.**



# FAQ

**L’application est-elle totalement gratuite ?**  
Oui, et elle le restera !

**Puis-je supprimer mon compte ?**  
Oui. Envoie un mail à pslovecontact@gmail.com avec ton nom, prénom et l’adresse mail utilisée.

**Puis-je modifier les informations de mon compte ?**  
Dans l’onglet *Profil* (sauf date de naissance et adresse mail, qui ne sont pas modifiables).

**Puis-je m’inscrire si je ne suis pas majeur ?**  
Non, PSLOVE est réservé aux 18 ans et plus.

**Quelles infos de mon compte sont visibles ?**  
Genre, âge et le contenu que tu renseignes dans ta description.

**Comment contacter PSLOVE ?**  
pslovecontact@gmail.com
''';

/// Couleur principale PSLOVE : #1D4596
const Color _psloveColor = Color(0xFF1D4596);

/// Écran Aide (même mise en forme que la page « Règlement »)
class AidePage extends StatelessWidget {
  const AidePage({super.key});

  @override
  Widget build(BuildContext context) {
    // ────────────────────────────────────────────────────────────────
    // Thème local : Poppins + couleur #1D4596 pour tout le texte
    // ────────────────────────────────────────────────────────────────
    final ThemeData poppinsTheme = Theme.of(context).copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(
        Theme.of(context).textTheme,
      ).apply(
        bodyColor: _psloveColor,
        displayColor: _psloveColor,
      ),
      appBarTheme: const AppBarTheme(foregroundColor: _psloveColor),
    );

    // ────────────────────────────────────────────────────────────────
    // Feuille de style Markdown : espacements « normaux »
    // ────────────────────────────────────────────────────────────────
    final MarkdownStyleSheet mdStyle =
        MarkdownStyleSheet.fromTheme(poppinsTheme).copyWith(
      h1Padding: const EdgeInsets.only(top: 24, bottom: 8),
      h2Padding: const EdgeInsets.only(top: 20, bottom: 8),
      p: GoogleFonts.poppins(fontSize: 15, color: _psloveColor),
      h1: GoogleFonts.poppins(
          fontSize: 22, fontWeight: FontWeight.w700, color: _psloveColor),
      h2: GoogleFonts.poppins(
          fontSize: 20, fontWeight: FontWeight.w600, color: _psloveColor),
    );

    return Theme(
      data: poppinsTheme,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Aide'),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
        ),
        body: SafeArea(
          child: Markdown(
            data: _aideText,
            padding: const EdgeInsets.all(16),
            styleSheet: mdStyle,
            selectable: true, // texte copiable si besoin
          ),
        ),
      ),
    );
  }
}
