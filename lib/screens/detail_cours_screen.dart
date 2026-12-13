import 'package:flutter/material.dart';
import '../models/cours.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../widgets/carte_devoir.dart';
import 'formulaire_cours_screen.dart';

/// Écran Détail d'un cours : en-tête coloré, statistiques et devoirs du cours.
class DetailCoursScreen extends StatelessWidget {
  final int coursId;

  const DetailCoursScreen({super.key, required this.coursId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DatabaseService.changements,
      builder: (context, child) {
        final cours = DatabaseService.getCoursParId(coursId);
        if (cours == null) return const Scaffold(); // sécurité si le cours n'existe plus

        // Devoirs de ce cours seulement + statistiques
        final devoirs =
            DatabaseService.getDevoirs().where((d) => d.coursId == coursId).toList();
        final total = devoirs.length;
        final faits = devoirs.where((d) => d.estTermine).length;
        final enRetard = devoirs.where((d) => d.estEnRetard).length;
        final progression = total == 0 ? 0.0 : faits / total;

        return Scaffold(
          body: Column(
            children: [
              _entete(context, cours, progression, faits, total, enRetard),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  children: [
                    const Text(
                      'Devoirs',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.texte,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (devoirs.isEmpty)
                      const Text(
                        'Aucun devoir pour ce cours. Touche le + pour en ajouter un.',
                        style: TextStyle(color: AppColors.texteSecondaire),
                      )
                    else
                      ...devoirs.map((devoir) => CarteDevoir(devoir: devoir)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// En-tête de la couleur du cours, avec retour, menu et 3 statistiques.
  Widget _entete(
    BuildContext context,
    Cours cours,
    double progression,
    int faits,
    int total,
    int enRetard,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Color(cours.couleur),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Bouton retour
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(14),
                    child: _fondTransparent(const Icon(Icons.arrow_back, color: Colors.white)),
                  ),
                  const Spacer(),
                  // Menu « ... » : Modifier / Supprimer
                  PopupMenuButton<String>(
                    onSelected: (choix) {
                      if (choix == 'modifier') _modifier(context, cours);
                      if (choix == 'supprimer') _confirmerSuppression(context, cours, total);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'modifier',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Modifier le cours'),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'supprimer',
                        child: ListTile(
                          leading: Icon(Icons.delete_outline, color: AppColors.prioriteHaute),
                          title: Text(
                            'Supprimer le cours',
                            style: TextStyle(color: AppColors.prioriteHaute),
                          ),
                        ),
                      ),
                    ],
                    child: _fondTransparent(const Icon(Icons.more_horiz, color: Colors.white)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                cours.code,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                cours.nom,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (cours.professeur.isNotEmpty)
                Text(
                  cours.professeur,
                  style: const TextStyle(color: Colors.white70),
                ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _caseStatistique('${(progression * 100).round()} %', 'Progression'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _caseStatistique('$faits / $total', 'Devoirs')),
                  const SizedBox(width: 10),
                  Expanded(child: _caseStatistique('$enRetard', 'En retard')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== ACTIONS ====================

  /// MODIFICATION : ouvre le formulaire pré-rempli avec ce cours.
  void _modifier(BuildContext context, Cours cours) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormulaireCoursScreen(cours: cours)),
    );
  }

  /// SUPPRESSION : avertit que les devoirs du cours seront aussi supprimés.
  Future<void> _confirmerSuppression(BuildContext context, Cours cours, int nbDevoirs) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexteDialogue) => AlertDialog(
        title: const Text('Supprimer ce cours ?'),
        content: Text(
          nbDevoirs == 0
              ? '« ${cours.nom} » sera supprimé définitivement.'
              : '« ${cours.nom} » et ses $nbDevoirs devoir(s) seront supprimés définitivement.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexteDialogue, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(contexteDialogue, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.prioriteHaute),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme != true || !context.mounted) return;

    final messager = ScaffoldMessenger.of(context);
    Navigator.pop(context); // on quitte le détail AVANT de supprimer
    await DatabaseService.supprimerCours(cours.id!);
    messager.showSnackBar(const SnackBar(content: Text('Cours supprimé 🗑️')));
  }

  // ==================== OUTILS D'AFFICHAGE ====================

  /// Carré blanc transparent derrière les icônes de l'en-tête.
  Widget _fondTransparent(Widget icone) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: icone,
    );
  }

  /// Petite case de statistique dans l'en-tête (ex. « 55 % — Progression »).
  Widget _caseStatistique(String valeur, String libelle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            valeur,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            libelle,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}