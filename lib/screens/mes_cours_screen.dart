import 'package:flutter/material.dart';
import '../models/cours.dart';
import '../models/devoir.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import 'detail_cours_screen.dart';
import 'formulaire_cours_screen.dart';

/// Écran « Mes cours » : liste des cours avec la progression des devoirs.
class MesCoursScreen extends StatelessWidget {
  const MesCoursScreen({super.key});

  void _ajouterCours(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FormulaireCoursScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes cours', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton.filled(
              icon: const Icon(Icons.add),
              onPressed: () => _ajouterCours(context),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: DatabaseService.changements,
        builder: (context, child) {
          final listeCours = DatabaseService.getCours();
          final devoirs = DatabaseService.getDevoirs();

          if (listeCours.isEmpty) return _etatVide(context);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Text(
                '${listeCours.length} cours inscrits',
                style: const TextStyle(color: AppColors.texteSecondaire),
              ),
              const SizedBox(height: 16),
              for (final cours in listeCours)
                _carteCours(
                  context,
                  cours,
                  devoirs.where((d) => d.coursId == cours.id).toList(),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Carte d'un cours : code, nom, professeur et « Devoirs remis x / y ».
  Widget _carteCours(BuildContext context, Cours cours, List<Devoir> devoirsDuCours) {
    final couleur = Color(cours.couleur);
    final total = devoirsDuCours.length;
    final faits = devoirsDuCours.where((d) => d.estTermine).length;
    final progression = total == 0 ? 0.0 : faits / total;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.carte,
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailCoursScreen(coursId: cours.id!),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: couleur.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.menu_book_outlined, color: couleur),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cours.code,
                          style: TextStyle(
                            fontSize: 12,
                            color: couleur,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          cours.nom,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.texte,
                          ),
                        ),
                        if (cours.professeur.isNotEmpty)
                          Text(
                            cours.professeur,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.texteSecondaire,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.texteSecondaire),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text(
                    'Devoirs remis',
                    style: TextStyle(fontSize: 13, color: AppColors.texteSecondaire),
                  ),
                  const Spacer(),
                  Text(
                    '$faits/$total',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progression,
                  minHeight: 6,
                  color: couleur,
                  backgroundColor: couleur.withValues(alpha: 0.15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _etatVide(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.school_outlined, size: 64, color: AppColors.texteSecondaire),
            const SizedBox(height: 16),
            const Text(
              'Aucun cours pour le moment',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => _ajouterCours(context),
              child: const Text('Ajouter un cours'),
            ),
          ],
        ),
      ),
    );
  }
}