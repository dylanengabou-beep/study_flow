import 'package:flutter/material.dart';
import '../models/devoir.dart';

/// Couleurs de StudyFlow, reprises du prototype Figma.
class AppColors {
  AppColors._(); // constructeur privé : on n'a jamais besoin de créer un objet AppColors

  static const Color primaire = Color(0xFF2B59C3);        // boutons, onglet actif
  static const Color accent = Color(0xFFFF7A59);          // bouton « + » central
  static const Color fond = Color(0xFFF5F7FB);            // arrière-plan des écrans
  static const Color carte = Colors.white;                // fond des cartes
  static const Color texte = Color(0xFF0F172A);           // titres
  static const Color texteSecondaire = Color(0xFF828793); // sous-titres, dates

  // Couleurs des priorités de devoir
  static const Color prioriteHaute = Color(0xFFE5484D);
  static const Color prioriteMoyenne = Color(0xFFF59E0B);
  static const Color prioriteBasse = Color(0xFF16A34A);

  /// Retourne la couleur qui correspond à une priorité.
  static Color pourPriorite(Priorite priorite) {
    switch (priorite) {
      case Priorite.haute:
        return prioriteHaute;
      case Priorite.moyenne:
        return prioriteMoyenne;
      case Priorite.basse:
        return prioriteBasse;
    }
  }
}