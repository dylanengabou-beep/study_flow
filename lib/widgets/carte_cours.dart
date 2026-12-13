import 'package:flutter/material.dart';
import '../models/cours.dart';
import '../utils/app_colors.dart';

/// Carte d'un cours avec sa barre de progression (devoirs terminés / total).
class CarteCours extends StatelessWidget {
  final Cours cours;
  final double progression; // entre 0.0 et 1.0
  final VoidCallback? onTap;

  const CarteCours({
    super.key,
    required this.cours,
    required this.progression,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final couleur = Color(cours.couleur);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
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
              child: Icon(Icons.menu_book_outlined, color: couleur, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              cours.code,
              style: TextStyle(fontSize: 12, color: couleur, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              cours.nom,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.texte),
            ),
            const Spacer(), // pousse la barre de progression en bas de la carte
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progression,
                minHeight: 5,
                color: couleur,
                backgroundColor: couleur.withValues(alpha: 0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
