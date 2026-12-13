import 'package:flutter/material.dart';
import '../models/devoir.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatage.dart';
import 'formulaire_devoir_screen.dart';

/// Écran Détail : affiche un devoir et permet de le modifier,
/// le supprimer ou le marquer comme terminé.
class DetailDevoirScreen extends StatelessWidget {
  final int devoirId; // on garde l'id pour toujours relire la version à jour dans la BD

  const DetailDevoirScreen({super.key, required this.devoirId});

  @override
  Widget build(BuildContext context) {
    // Se redessine automatiquement après une modification
    return ListenableBuilder(
      listenable: DatabaseService.changements,
      builder: (context, child) {
        final devoir = DatabaseService.getDevoirParId(devoirId);
        if (devoir == null) return const Scaffold(); // sécurité si le devoir n'existe plus

        final cours = DatabaseService.getCoursParId(devoir.coursId);
        final couleurCours = Color(cours?.couleur ?? 0xFF828793);
        final couleurPriorite = AppColors.pourPriorite(devoir.priorite);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Détail', style: TextStyle(fontWeight: FontWeight.w600)),
            actions: [
              // Menu « ... » : Modifier / Supprimer
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_horiz),
                onSelected: (choix) {
                  if (choix == 'modifier') _modifier(context, devoir);
                  if (choix == 'supprimer') _confirmerSuppression(context, devoir);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'modifier',
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Modifier'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'supprimer',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline, color: AppColors.prioriteHaute),
                      title: Text(
                        'Supprimer',
                        style: TextStyle(color: AppColors.prioriteHaute),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              // Étiquettes : cours, priorité, terminé
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _etiquette('● ${cours?.code ?? 'Sans cours'}', couleurCours),
                  _etiquette('⚑ Priorité ${_nomPriorite(devoir.priorite)}', couleurPriorite),
                  if (devoir.estTermine) _etiquette('✓ Terminé', AppColors.prioriteBasse),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                devoir.titre,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.texte,
                ),
              ),
              if (cours != null) ...[
                const SizedBox(height: 4),
                Text(
                  '${cours.code} — ${cours.nom}',
                  style: const TextStyle(color: AppColors.texteSecondaire),
                ),
              ],
              const SizedBox(height: 20),

              // Deux cartes : échéance et temps restant
              Row(
                children: [
                  Expanded(
                    child: _carteInfo(
                      icone: Icons.calendar_today_outlined,
                      couleur: AppColors.primaire,
                      titre: 'Échéance',
                      valeur: _texteEcheance(devoir.echeance),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _carteInfo(
                      icone: Icons.timer_outlined,
                      couleur: devoir.estEnRetard
                          ? AppColors.prioriteHaute
                          : AppColors.prioriteMoyenne,
                      titre: 'Temps restant',
                      valeur: _tempsRestant(devoir),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Description
              const Text(
                'Description',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.texte,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                devoir.description.isEmpty ? 'Aucune description.' : devoir.description,
                style: const TextStyle(color: AppColors.texteSecondaire, height: 1.5),
              ),

              // Rappel (affiché seulement s'il est activé)
              if (devoir.rappel) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.carte,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.notifications_active_outlined, color: AppColors.accent),
                      SizedBox(width: 12),
                      Text('Rappel activé · 1 jour avant l\'échéance'),
                    ],
                  ),
                ),
              ],
            ],
          ),

          // Bouton en bas de l'écran
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: ElevatedButton(
                onPressed: () => _basculerTermine(context, devoir),
                style: devoir.estTermine
                    ? ElevatedButton.styleFrom(
                        backgroundColor: AppColors.texteSecondaire,
                      )
                    : null,
                child: Text(
                  devoir.estTermine ? 'Marquer comme non terminé' : 'Marquer comme terminé',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ==================== ACTIONS ====================

  /// MODIFICATION : ouvre le formulaire pré-rempli avec ce devoir.
  void _modifier(BuildContext context, Devoir devoir) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormulaireDevoirScreen(devoir: devoir)),
    );
  }

  /// SUPPRESSION : demande une confirmation avant de supprimer.
  Future<void> _confirmerSuppression(BuildContext context, Devoir devoir) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexteDialogue) => AlertDialog(
        title: const Text('Supprimer ce devoir ?'),
        content: Text('« ${devoir.titre} » sera supprimé définitivement.'),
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

    // L'utilisateur a annulé, ou l'écran n'existe plus
    if (confirme != true || !context.mounted) return;

    final messager = ScaffoldMessenger.of(context);
    Navigator.pop(context); // on quitte le détail AVANT de supprimer
    await DatabaseService.supprimerDevoir(devoir.id!);
    messager.showSnackBar(const SnackBar(content: Text('Devoir supprimé 🗑️')));
  }

  /// Coche ou décoche le devoir ; affiche les félicitations s'il vient d'être terminé.
  Future<void> _basculerTermine(BuildContext context, Devoir devoir) async {
    await DatabaseService.basculerTermine(devoir);
    if (!devoir.estTermine && context.mounted) {
      _afficherFelicitations(context, devoir);
    }
  }

  /// Fenêtre « Devoir terminé ! » (écran 17 du prototype).
  void _afficherFelicitations(BuildContext context, Devoir devoir) {
    final avance = devoir.echeance.difference(DateTime.now());
    final message = avance.isNegative
        ? '« ${devoir.titre} » est terminé. Mieux vaut tard que jamais !'
        : '« ${devoir.titre} » est terminé ${_formaterDuree(avance)} avant l\'échéance. Continue comme ça !';

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.carte,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (contexteFeuille) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.prioriteMoyenne.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_outlined,
                size: 42,
                color: AppColors.prioriteMoyenne,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Devoir terminé !',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.texte,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.texteSecondaire),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(contexteFeuille),
              child: const Text(
                'Super, merci !',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== OUTILS D'AFFICHAGE ====================

  String _nomPriorite(Priorite priorite) {
    switch (priorite) {
      case Priorite.basse:
        return 'basse';
      case Priorite.moyenne:
        return 'moyenne';
      case Priorite.haute:
        return 'haute';
    }
  }

  /// Ex. : « Demain · 23 h 59 » ou « Mar. 10 nov. · 23 h 59 »
  String _texteEcheance(DateTime echeance) {
    final texte = Formatage.echeance(echeance);
    return texte.contains('·') ? texte : '$texte · ${Formatage.heure(echeance)}';
  }

  /// Ex. : « 2 j 5 h », « 3 h 12 min » ou « En retard »
  String _tempsRestant(Devoir devoir) {
    if (devoir.estTermine) return 'Terminé';
    final ecart = devoir.echeance.difference(DateTime.now());
    if (ecart.isNegative) return 'En retard';
    return _formaterDuree(ecart);
  }

  String _formaterDuree(Duration duree) {
    if (duree.inDays >= 1) return '${duree.inDays} j ${duree.inHours % 24} h';
    if (duree.inHours >= 1) return '${duree.inHours} h ${duree.inMinutes % 60} min';
    return '${duree.inMinutes} min';
  }

  Widget _etiquette(String texte, Color couleur) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texte,
        style: TextStyle(color: couleur, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _carteInfo({
    required IconData icone,
    required Color couleur,
    required String titre,
    required String valeur,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.carte,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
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
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(fontSize: 12, color: AppColors.texteSecondaire),
                ),
                // Réduit un peu le texte s'il est trop long, au lieu de le couper
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    valeur,
                    maxLines: 1,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.texte,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
