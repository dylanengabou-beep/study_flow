import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Préférences de l'utilisateur (nom, programme, rappels),
/// enregistrées dans une 3e boîte Hive.
class ParametresService {
  ParametresService._();

  static const String _nomBoite = 'parametres';
  static Box get _boite => Hive.box(_nomBoite);

  /// À appeler au démarrage, APRÈS DatabaseService.init() (qui initialise Hive).
  static Future<void> init() async {
    await Hive.openBox(_nomBoite);
  }

  // ----- Lecture (avec une valeur par défaut si rien n'est encore enregistré) -----

  static String get nom =>
      _boite.get('nom', defaultValue: 'Dylane Ngabou') as String;

  static String get programme =>
      _boite.get('programme', defaultValue: 'TSIQ · Collège Boréal · 2e année') as String;

  /// Rappel activé par défaut pour chaque nouveau devoir.
  static bool get rappelsParDefaut =>
      _boite.get('rappelsParDefaut', defaultValue: true) as bool;

  /// Premier mot du nom (ex. « Dylane »).
  static String get prenom => nom.trim().split(' ').first;

  /// Initiales (ex. « Dylane Ngabou » → « DN »).
  static String get initiales {
    final mots = nom.trim().split(' ').where((mot) => mot.isNotEmpty).toList();
    if (mots.isEmpty) return '?';
    return mots.take(2).map((mot) => mot[0].toUpperCase()).join();
  }

  // ----- Écriture -----

  static Future<void> modifierProfil({
    required String nom,
    required String programme,
  }) async {
    await _boite.put('nom', nom);
    await _boite.put('programme', programme);
  }

  static Future<void> modifierRappelsParDefaut(bool valeur) async {
    await _boite.put('rappelsParDefaut', valeur);
  }

  /// Prévient les écrans quand une préférence change.
  static Listenable get changements => _boite.listenable();
}