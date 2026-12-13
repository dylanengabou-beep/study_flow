import 'package:intl/intl.dart';

/// Fonctions pour afficher les dates comme dans le prototype.
class Formatage {
  Formatage._();

  /// Ex. : « Samedi 12 décembre »
  static String dateLongue(DateTime date) {
    return _majuscule(DateFormat('EEEE d MMMM', 'fr_FR').format(date));
  }

  /// Ex. : « 23 h 59 »
  static String heure(DateTime date) {
    return '${date.hour} h ${date.minute.toString().padLeft(2, '0')}';
  }

  /// Ex. : « Aujourd'hui · 23 h 59 », « Demain · 18 h 00 » ou « Mar. 10 nov. »
  static String echeance(DateTime date) {
    final ecartEnJours = _sansHeure(date).difference(_sansHeure(DateTime.now())).inDays;
    if (ecartEnJours == 0) return "Aujourd'hui · ${heure(date)}";
    if (ecartEnJours == 1) return 'Demain · ${heure(date)}';
    return _majuscule(DateFormat('E d MMM', 'fr_FR').format(date));
  }

  /// Vrai si la date tombe aujourd'hui.
  static bool estAujourdHui(DateTime date) {
    return _sansHeure(date) == _sansHeure(DateTime.now());
  }

  // Garde seulement l'année, le mois et le jour (pour comparer des jours).
  static DateTime _sansHeure(DateTime d) => DateTime(d.year, d.month, d.day);

  // Met la première lettre en majuscule (« mar. » → « Mar. »).
  static String _majuscule(String texte) {
    if (texte.isEmpty) return texte;
    return texte[0].toUpperCase() + texte.substring(1);
  }
}