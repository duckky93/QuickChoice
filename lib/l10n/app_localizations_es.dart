// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get modeChoose => 'Elegir';

  @override
  String get modeTeams => 'Equipos';

  @override
  String get modeOrder => 'Orden';

  @override
  String winners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ganadores',
      one: '$count ganador',
    );
    return '$_temp0';
  }

  @override
  String teams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count equipos',
      one: '$count equipo',
    );
    return '$_temp0';
  }

  @override
  String get fewer => 'Menos';

  @override
  String get more => 'Más';

  @override
  String get settings => 'Ajustes';

  @override
  String hintChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Todos con un dedo en la pantalla.\nSe elegirá a $count personas.',
      one: 'Todos con un dedo en la pantalla.\nSe elegirá a una persona.',
    );
    return '$_temp0';
  }

  @override
  String hintTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Todos con un dedo en la pantalla.\nSe formarán $count equipos.',
      one: 'Todos con un dedo en la pantalla.\nSe formará $count equipo.',
    );
    return '$_temp0';
  }

  @override
  String get hintOrder =>
      'Todos con un dedo en la pantalla.\nSe sorteará el orden.';

  @override
  String hintMoreFingers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hacen falta al menos $count dedos',
      one: 'Hace falta al menos $count dedo',
    );
    return '$_temp0';
  }

  @override
  String hintTouchLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Este teléfono solo detecta $count dedos a la vez.\nMáximo $count personas por partida.',
      one: 'Este teléfono solo detecta $count dedo a la vez.',
    );
    return '$_temp0';
  }

  @override
  String get adBreakTitle => 'Breve pausa publicitaria';

  @override
  String get adBreakBody => 'La siguiente ronda empieza justo después.';

  @override
  String get close => 'Cerrar';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma del dispositivo';

  @override
  String get fingerColors => 'Colores de los dedos';

  @override
  String get paletteNeon => 'Neón';

  @override
  String get palettePastel => 'Pastel';

  @override
  String get paletteJewel => 'Joya';

  @override
  String get paletteColorBlind => 'Apto para daltonismo';

  @override
  String get background => 'Fondo';

  @override
  String get backgroundBlack => 'Negro';

  @override
  String get backgroundMidnight => 'Morado noche';

  @override
  String get backgroundNavy => 'Azul marino';

  @override
  String get backgroundCharcoal => 'Gris carbón';

  @override
  String get privacy => 'Privacidad';

  @override
  String get adPrivacyChoices => 'Opciones de anuncios';

  @override
  String get privacyBody =>
      'QuickChoice no tiene cuentas y su desarrollador no recopila ni guarda datos sobre ti. Tus toques y ajustes se quedan en este dispositivo.\n\nLos anuncios son de Google AdMob. Para mostrarlos, medirlos y evitar fraudes, Google puede recopilar tu dirección IP (que puede indicar tu ubicación aproximada), identificadores del dispositivo y de publicidad, cómo interactúas con los anuncios e información de diagnóstico.\n\nCómo usa Google estos datos:\npolicies.google.com/technologies/partner-sites\n\nPuedes restablecer o eliminar tu ID de publicidad en los ajustes del dispositivo. ¿Preguntas? Usa el contacto del desarrollador en la página de la aplicación en la tienda.';
}
