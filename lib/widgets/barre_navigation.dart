import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

/// Barre du bas du prototype : 4 onglets + bouton « + » orange au centre.
class BarreNavigation extends StatelessWidget {
  final int indexActif;               // onglet actuellement sélectionné
  final ValueChanged<int> onChanger;  // appelé quand on touche un onglet
  final VoidCallback onAjouter;       // appelé quand on touche le bouton +

  const BarreNavigation({
    super.key,
    required this.indexActif,
    required this.onChanger,
    required this.onAjouter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 18),
      decoration: const BoxDecoration(
        color: AppColors.carte,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Color(0x14000000), blurRadius: 20, offset: Offset(0, -4)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _onglet(Icons.home_outlined, 'Accueil', 0),
          _onglet(Icons.checklist_rounded, 'Devoirs', 1),
          _boutonAjouter(),
          _onglet(Icons.calendar_today_outlined, 'Agenda', 2),
          _onglet(Icons.person_outline, 'Profil', 3),
        ],
      ),
    );
  }

  /// Un onglet : icône + texte, en bleu s'il est actif, en gris sinon.
  Widget _onglet(IconData icone, String libelle, int index) {
    final estActif = index == indexActif;
    final couleur = estActif ? AppColors.primaire : AppColors.texteSecondaire;

    return InkWell(
      onTap: () => onChanger(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, color: couleur),
            const SizedBox(height: 4),
            Text(
              libelle,
              style: TextStyle(
                fontSize: 12,
                color: couleur,
                fontWeight: estActif ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Le bouton orange central du prototype.
  Widget _boutonAjouter() {
    return GestureDetector(
      onTap: onAjouter,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x55FF7A59), blurRadius: 16, offset: Offset(0, 6)),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }
}