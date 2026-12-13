import 'package:flutter/material.dart';
import '../models/devoir.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatage.dart';
import 'detail_devoir_screen.dart';

/// Écran Notifications : alertes générées à partir des devoirs
/// (en retard, échéance dans moins de 48 h, rappels activés).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListenableBuilder(
        listenable: DatabaseService.changements,
        builder: (context, child) {
          final devoirs = DatabaseService.getDevoirs();
          final enRetard = devoirs.where((d) => d.estEnRetard).toList();
          final bientot = devoirs.where((d) => d.estBientot).toList();

          if (enRetard.isEmpty && bientot.isEmpty) return _etatVide();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              if (enRetard.isNotEmpty) ...[
                _titreSection('EN RETARD'),
                ...enRetard.map((devoir) => _notification(
                      context,
                      devoir,
                      icone: Icons.error_outline,
                      couleur: AppColors.prioriteHaute,
                      titre: 'Devoir en retard',
                    )),
              ],
              if (bientot.isNotEmpty) ...[
                _titreSection('DANS LES 48 PROCHAINES HEURES'),
                ...bientot.map((devoir) => _notification(
                      context,
                      devoir,
                      icone: devoir.rappel
                          ? Icons.notifications_active_outlined
                          : Icons.access_time,
                      couleur: devoir.rappel ? AppColors.accent : AppColors.prioriteMoyenne,
                      titre: devoir.rappel
                          ? 'Rappel · échéance dans ${_tempsRestant(devoir)}'
                          : 'Échéance dans ${_tempsRestant(devoir)}',
                    )),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Ex. : « 5 h » ou « 40 min »
  String _tempsRestant(Devoir devoir) {
    final ecart = devoir.echeance.difference(DateTime.now());
    if (ecart.inHours >= 1) return '${ecart.inHours} h';
    return '${ecart.inMinutes} min';
  }

  /// Une notification : icône colorée, titre et message ; ouvre le devoir au clic.
  Widget _notification(
    BuildContext context,
    Devoir devoir, {
    required IconData icone,
    required Color couleur,
    required String titre,
  }) {
    final cours = DatabaseService.getCoursParId(devoir.coursId);
    final message = '« ${devoir.titre} »${cours == null ? '' : ' (${cours.code})'} — '
        'échéance : ${Formatage.echeance(devoir.echeance)}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailDevoirScreen(devoirId: devoir.id!)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: couleur.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icone, color: couleur, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titre,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.texte,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.texteSecondaire,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _titreSection(String titre) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      child: Text(
        titre,
        style: const TextStyle(
          fontSize: 11,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
          color: AppColors.texteSecondaire,
        ),
      ),
    );
  }

  Widget _etatVide() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_off_outlined, size: 56, color: AppColors.texteSecondaire),
            SizedBox(height: 12),
            Text(
              'Tout est sous contrôle 👌',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text(
              'Aucun devoir en retard ni d\'échéance dans les 48 prochaines heures.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.texteSecondaire),
            ),
          ],
        ),
      ),
    );
  }
}
