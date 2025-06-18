import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';

/// Texte intégral des Conditions, Politique de confidentialité
/// et Règles de la communauté.
const String _reglementText = r'''
Conditions d’utilisation - Politique de Confidentialité - Règles de la communauté


# Conditions d’utilisation


## Acceptation
En accédant à PSLOVE, vous acceptez le présent Contrat, notre Politique de confidentialité, nos Règles de la communauté ci-dessous, ainsi que nos Conseils de sécurité (voir « Aide »). Toute condition applicable à des achats intégrés est également acceptée.




## Admissibilité
L’utilisation de PSLOVE est réservée aux personnes qui remplissent certaines conditions, notamment :

- Être âgé(e) d’au moins 18 ans  
- Ne pas avoir été reconnu(e) coupable d’infractions pénales ou sexuelles  
- Ne pas faire l’objet d’une interdiction d’utiliser nos services




## Modification et résiliation
PSLOVE se réserve le droit de modifier, suspendre ou interrompre ses services à tout moment. Vous pouvez supprimer votre compte via les paramètres. Nous nous réservons également le droit de le désactiver en cas de violation des Conditions ou de comportement inapproprié.




## Contenu
Vous êtes seul(e) responsable du contenu que vous publiez sur PSLOVE. Aucun contenu illégal, offensant ou contraire à nos règles ou celles de PSL ne sera toléré. Vous conservez les droits sur vos contenus, mais accordez à PSLOVE une licence d’utilisation dans le cadre des services (y compris pour l’affichage de votre profil).




## Sécurité
PSLOVE ne procède à aucune vérification systématique des antécédents des membres. L’entreprise décline toute responsabilité quant aux comportements ou actes des utilisateurs. Il est de votre responsabilité d’adopter une attitude prudente, tant sur la plateforme qu’en dehors, conformément à nos Conseils de sécurité (voir rubrique « Aide ») et nos Règles de la communauté ci-dessous.




## Utilisation autorisée
Une licence limitée d’utilisation de nos services vous est accordée dans les conditions définies par le Contrat. Sont notamment interdits : la sollicitation d’argent, le harcèlement, l’utilisation frauduleuse ou illégale du service. La liste exhaustive des restrictions est disponible dans le Contrat.




## Droits d’auteur
Si vous estimez que votre propriété intellectuelle a été utilisée sans autorisation sur PSLOVE, vous pouvez nous adresser une notification en soumettant une demande à **pslovecontact@gmail.com**.




## Clause de non-responsabilité
Les services sont fournis « en l’état », sans garantie quant à leur disponibilité, leur sécurité ou leur fiabilité.




## Limitation de responsabilité
Dans la limite autorisée par la loi, la responsabilité de PSLOVE est restreinte. Cela inclut notamment les réclamations liées à l’utilisation du service, aux comportements des autres membres ou à un accès non autorisé à votre contenu.




## Droit applicable et juridiction
Le présent Contrat est régi par le droit de l’État français, mais également les réglementations de PSL. En cas de litige, les tribunaux compétents sont situés à Paris, lesquels peuvent engager une procédure dans leur pays de résidence et au sein de l’université.




## Indemnisation
Vous vous engagez à indemniser PSLOVE en cas de réclamations ou litiges liés à l’utilisation du service, à vos contenus ou à toute violation du présent Contrat.




## Contact
Pour toute question ou demande relative à ces conditions, veuillez nous contacter à l’adresse suivante : **pslovecontact@gmail.com**.







# Politique de confidentialité
La présente Politique de confidentialité s’applique à l’entièreté des services de l’application, ainsi qu’à tout événement que nous exploitons sous la marque PSLOVE.




## Les données personnelles que nous recueillons
L’utilisation de notre application génère également certaines données : celles que vous fournissez lors de l’inscription et celles produites par votre activité pour vous aider à bâtir des relations enrichissantes.

- **Données du compte** : nom, prénom, adresse mail PSL, genre, orientation sexuelle, date de naissance (nous n’avons pas accès à vos mots de passe).  
- **Données relatives au contenu du profil** : description, études, ville, etc.  
- **Données de soutien à la clientèle** : échanges avec nos équipes, signalements reçus, etc.  
- **Données d’usage** : likes, messages envoyés, date et heure des interactions.




## Partage de données
PSLOVE respecte la confidentialité de ses utilisateurs ; les données ne sont pas partagées hors de PSLOVE, sauf réquisition légale.




## Vos droits
- **Accès / portabilité** : demandez vos données à **pslovecontact@gmail.com**.  
- **Rectification / limitation** : mettez à jour votre profil dans l’application ou par mail.  
- **Suppression / effacement** : supprimez votre compte dans l’app ou contactez-nous.




## Modifications de notre politique
Nous vous informerons avant que des modifications importantes ne prennent effet afin que vous puissiez les examiner.




## Comment nous contacter
Toute question ? Écrivez-nous : **pslovecontact@gmail.com**.




# Règles de la communauté
Afin de garantir un espace sûr, respectueux et propice à des connexions sincères, l’utilisation de PSLOVE est soumise à des règles strictes. Toute infraction peut entraîner la suppression du compte.


## 1. Respect des limites d’autrui
Aucune nudité ni contenu sexuellement explicite dans les profils ; discussions privées à caractère sexuel seulement si elles sont **clairement consensuelles**.




## 2. Contenus violents interdits
Aucun contenu violent, sanglant ou glorifiant l’automutilation. PSLOVE se réserve le droit d’alerter les services compétents en cas de danger imminent.




## 3. Authenticité avant opportunisme
Interdiction d’utiliser PSLOVE à des fins commerciales, politiques, de collecte de fonds ou de « sugar dating ».




## 4. Communication respectueuse
Sont interdits : harcèlement, menaces, chantage, propos haineux ou discriminatoires. Si un profil ne vous convient pas, ignorez-le plutôt que de le signaler sans raison.




## 5. Accès réservé aux adultes
PSLOVE est strictement réservé aux 18 ans et plus. Interdiction de publier des images de mineur·es non accompagné·es ou non vêtu·es (même soi-même enfant).




## Signalement
Utilisez la fonction de signalement pour tout comportement inapproprié ; chaque signalement est traité avec sérieux et confidentialité.




## Conséquences
Avertissements, suspensions ou suppression définitive du compte selon la gravité ou la répétition des infractions.




## Contact
Pour toute question, suggestion ou signalement complémentaire, contactez : **pslovecontact@gmail.com**
''';

/// Couleur principale PSLOVE : #FF1D4596
const Color _psloveColor = Color(0xFF1D4596);

/// Écran affichant le règlement complet.
class ReglementPage extends StatelessWidget {
  const ReglementPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Thème local : Poppins + texte bleu
    final ThemeData poppinsTheme = Theme.of(context).copyWith(
      textTheme: GoogleFonts.poppinsTextTheme(
        Theme.of(context).textTheme,
      ).apply(
        bodyColor: _psloveColor,
        displayColor: _psloveColor,
      ),
      appBarTheme: const AppBarTheme(foregroundColor: _psloveColor),
    );

    // Style Markdown (espacements personnalisés)
    final MarkdownStyleSheet mdStyle =
      MarkdownStyleSheet.fromTheme(poppinsTheme).copyWith(
    // marges modestes, proches des valeurs par défaut
    h1Padding: const EdgeInsets.only(top: 24, bottom: 8),
    h2Padding: const EdgeInsets.only(top: 20, bottom: 8),
    // (police inchangée)
    h1: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: _psloveColor),
    h2: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: _psloveColor),
    p : GoogleFonts.poppins(fontSize: 15, color: _psloveColor),
  );


    return Theme(
      data: poppinsTheme,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Règlement'),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0,
        ),
        body: SafeArea(
          child: Markdown(
            data: _reglementText,
            padding: const EdgeInsets.all(16),
            styleSheet: mdStyle,
            selectable: true,
          ),
        ),
      ),
    );
  }
}
