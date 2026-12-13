import 'package:flutter/material.dart';
import '../models/devoir.dart';
import '../screens/detail_devoir_screen.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatage.dart';

/// Carte d'un devoir : barre de priorité, case à cocher, titre, cours et échéance.
class CarteDevoir extends StatelessWidget {
  final Devoir devoir;
  final VoidCallback? onTap; // action quand on touche la carte (ouvrir le détail)

  const CarteDevoir({super.key, required this.devoir, this.onTap});

  @override
  Widget build(BuildContext context) {
    final cours = DatabaseService.getCoursParId(devoir.coursId);
    final couleurCours = Color(cours?.couleur ?? 0xFF828793);
    final couleurDate =
        devoir.estEnRetard ? AppColors.prioriteHaute : AppColors.texteSecondaire;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.carte,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          // Par défaut, toucher la carte ouvre le détail du devoir
          onTap: onTap ??
              () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailDevoirScreen(devoirId: devoir.id!),
                    ),
                  ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                // Barre verticale colorée selon la priorité
                Container(
                  width: 4,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.pourPriorite(devoir.priorite),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                // Case à cocher : marque le devoir comme terminé dans la BD
                Checkbox(
                  value: devoir.estTermine,
                  activeColor: AppColors.prioriteBasse,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  onChanged: (_) => DatabaseService.basculerTermine(devoir),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        devoir.titre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: devoir.estTermine ? AppColors.texteSecondaire : AppColors.texte,
                          decoration: devoir.estTermine ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          // Étiquette du cours (ex. « ● INF1097 »)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: couleurCours.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '● ${cours?.code ?? 'Sans cours'}',
                              style: TextStyle(
                                fontSize: 11,
                                color: couleurCours,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(Icons.access_time, size: 14, color: couleurDate),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              Formatage.echeance(devoir.echeance),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: couleurDate),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.texteSecondaire),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
