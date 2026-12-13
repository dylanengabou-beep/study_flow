import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/parametres_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatage.dart';
import '../widgets/avatar.dart';
import '../widgets/carte_cours.dart';
import '../widgets/carte_devoir.dart';
import '../widgets/carte_statistique.dart';
import 'detail_cours_screen.dart';
import 'mes_cours_screen.dart';
import 'notifications_screen.dart';

/// Écran Accueil : salutation, progression, statistiques, cours et devoirs à venir.
class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Se redessine si la BD change OU si le profil change (nom)
    return ListenableBuilder(
      listenable: Listenable.merge([
        DatabaseService.changements,
        ParametresService.changements,
      ]),
      builder: (context, child) {
        final devoirs = DatabaseService.getDevoirs();
        final cours = DatabaseService.getCours();

        // Calculs pour les statistiques
        final total = devoirs.length;
        final termines = devoirs.where((d) => d.estTermine).length;
        final pourAujourdHui = devoirs
            .where((d) => !d.estTermine && Formatage.estAujourdHui(d.echeance))
            .length;
        final enRetard = devoirs.where((d) => d.estEnRetard).length;
        final aFaireBientot = devoirs.where((d) => !d.estTermine).take(3).toList();
        final nbAlertes = devoirs.where((d) => d.estEnRetard || d.estBientot).length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _entete(context, nbAlertes),
            const SizedBox(height: 20),
            _carteProgression(termines, total),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CarteStatistique(
                    icone: Icons.access_time,
                    couleur: AppColors.primaire,
                    valeur: '$pourAujourdHui',
                    libelle: "Aujourd'hui",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CarteStatistique(
                    icone: Icons.flag_outlined,
                    couleur: AppColors.prioriteHaute,
                    valeur: '$enRetard',
                    libelle: 'En retard',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CarteStatistique(
                    icone: Icons.check_circle_outline,
                    couleur: AppColors.prioriteBasse,
                    valeur: '$termines',
                    libelle: 'Terminés',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Titre « Mes cours » + lien « Tout voir » (comme dans le prototype)
            Row(
              children: [
                Expanded(child: _titreSection('Mes cours')),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const MesCoursScreen()),
                  ),
                  child: const Text('Tout voir'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Liste horizontale des cours
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cours.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final unCours = cours[index];
                  final devoirsDuCours =
                      devoirs.where((d) => d.coursId == unCours.id).toList();
                  final faits = devoirsDuCours.where((d) => d.estTermine).length;
                  final progression =
                      devoirsDuCours.isEmpty ? 0.0 : faits / devoirsDuCours.length;
                  return CarteCours(
                    cours: unCours,
                    progression: progression,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailCoursScreen(coursId: unCours.id!),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            _titreSection('À faire bientôt'),
            const SizedBox(height: 12),
            if (aFaireBientot.isEmpty)
              const Text(
                'Rien à faire pour le moment 🎉',
                style: TextStyle(color: AppColors.texteSecondaire),
              )
            else
              ...aFaireBientot.map((devoir) => CarteDevoir(devoir: devoir)),
          ],
        );
      },
    );
  }

  /// Avatar, date du jour, « Bonjour, [prénom] » et cloche des notifications.
  Widget _entete(BuildContext context, int nbAlertes) {
    return Row(
      children: [
        Avatar(initiales: ParametresService.initiales),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Formatage.dateLongue(DateTime.now()),
                style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire),
              ),
              Text(
                'Bonjour, ${ParametresService.prenom} 👋',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.texte,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.carte,
            borderRadius: BorderRadius.circular(14),
          ),
          child: IconButton(
            // Badge rouge avec le nombre d'alertes (caché s'il n'y en a aucune)
            icon: Badge(
              isLabelVisible: nbAlertes > 0,
              label: Text('$nbAlertes'),
              child: const Icon(Icons.notifications_none, color: AppColors.texte),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
            ),
          ),
        ),
      ],
    );
  }

  /// Grande carte bleue avec la progression et le pourcentage.
  Widget _carteProgression(int termines, int total) {
    final pourcentage = total == 0 ? 0.0 : termines / total;
    final restants = total - termines;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF3B6FE0), AppColors.primaire],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PROGRESSION GLOBALE',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$termines tâches sur $total',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      restants == 0
                          ? 'Tout est terminé, bravo !'
                          : 'Encore $restants pour tout terminer',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${(pourcentage * 100).round()} %',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: pourcentage,
              minHeight: 8,
              backgroundColor: Colors.white24,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _titreSection(String titre) {
    return Text(
      titre,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.texte,
      ),
    );
  }
}