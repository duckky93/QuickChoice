// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get modeChoose => 'Choisir';

  @override
  String get modeTeams => 'Équipes';

  @override
  String get modeOrder => 'Ordre';

  @override
  String winners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gagnants',
      one: '$count gagnant',
    );
    return '$_temp0';
  }

  @override
  String teams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count équipes',
      one: '$count équipe',
    );
    return '$_temp0';
  }

  @override
  String get fewer => 'Moins';

  @override
  String get more => 'Plus';

  @override
  String get settings => 'Paramètres';

  @override
  String hintChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Posez tous un doigt sur l\'écran.\n$count personnes seront choisies.',
      one: 'Posez tous un doigt sur l\'écran.\nUne personne sera choisie.',
    );
    return '$_temp0';
  }

  @override
  String hintTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Posez tous un doigt sur l\'écran.\nVous serez répartis en $count équipes.',
      one: 'Posez tous un doigt sur l\'écran.\nVous formerez $count équipe.',
    );
    return '$_temp0';
  }

  @override
  String get hintOrder =>
      'Posez tous un doigt sur l\'écran.\nUn ordre de passage sera tiré au sort.';

  @override
  String hintMoreFingers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il faut au moins $count doigts',
      one: 'Il faut au moins $count doigt',
    );
    return '$_temp0';
  }

  @override
  String hintTouchLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ce téléphone ne détecte que $count doigts à la fois.\nJouez à $count personnes maximum.',
      one: 'Ce téléphone ne détecte que $count doigt à la fois.',
    );
    return '$_temp0';
  }

  @override
  String get adBreakTitle => 'Courte pause publicitaire';

  @override
  String get adBreakBody => 'La prochaine manche commence juste après.';

  @override
  String get close => 'Fermer';

  @override
  String get language => 'Langue';

  @override
  String get systemLanguage => 'Langue de l\'appareil';

  @override
  String get fingerColors => 'Couleurs des doigts';

  @override
  String get paletteNeon => 'Néon';

  @override
  String get palettePastel => 'Pastel';

  @override
  String get paletteJewel => 'Joyaux';

  @override
  String get paletteColorBlind => 'Adapté au daltonisme';

  @override
  String get background => 'Arrière-plan';

  @override
  String get backgroundBlack => 'Noir';

  @override
  String get backgroundMidnight => 'Violet nuit';

  @override
  String get backgroundNavy => 'Bleu marine';

  @override
  String get backgroundCharcoal => 'Anthracite';

  @override
  String get privacy => 'Confidentialité';

  @override
  String get adPrivacyChoices => 'Choix publicitaires';

  @override
  String get privacyBody =>
      'QuickChoice ne crée aucun compte, et son développeur ne collecte ni ne conserve aucune donnée sur vous. Vos appuis et vos réglages restent sur cet appareil.\n\nLes publicités sont fournies par Google AdMob. Pour les afficher, les mesurer et prévenir la fraude, Google peut collecter votre adresse IP (qui peut indiquer votre position approximative), des identifiants d\'appareil et publicitaires, vos interactions avec les publicités et des informations de diagnostic.\n\nComment Google utilise ces données :\npolicies.google.com/technologies/partner-sites\n\nVous pouvez réinitialiser ou supprimer votre identifiant publicitaire dans les réglages de votre appareil. Des questions ? Utilisez le contact du développeur sur la page de l\'application dans la boutique.';
}
