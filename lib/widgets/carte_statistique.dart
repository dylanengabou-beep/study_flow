import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

/// Petite carte de l'Accueil : icône + chiffre + libellé (ex. « 2 — En retard »).
class CarteStatistique extends StatelessWidget {
  final IconData icone;
  final Color couleur;
  final String valeur;
  final String libelle;

  const CarteStatistique({
    super.key,
    required this.icone,
    required this.couleur,
    required this.valeur,
    required this.libelle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.carte,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: couleur.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icone, color: couleur, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            valeur,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.texte,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            libelle,
            style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
          ),
        ],
      ),
    );
  }
}
