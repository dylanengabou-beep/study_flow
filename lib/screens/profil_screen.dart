import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/parametres_service.dart';
import '../utils/app_colors.dart';
import '../widgets/avatar.dart';
import 'mes_cours_screen.dart';
import 'parametres_screen.dart';

/// Écran Profil : carte de l'étudiant, statistiques et raccourcis.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        DatabaseService.changements,
        ParametresService.changements,
      ]),
      builder: (context, child) {
        final devoirs = DatabaseService.getDevoirs();
        final nbCours = DatabaseService.getCours().length;
        final termines = devoirs.where((d) => d.estTermine).length;
        final points = termines * 20; // 20 points par devoir terminé (comme dans le prototype)

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            // ----- Titre + bouton Paramètres -----
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Profil',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.texte,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.carte,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.tune, color: AppColors.texte),
                    onPressed: () => _ouvrir(context, const ParametresScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ----- Carte de l'étudiant -----
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.carte,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Avatar(initiales: ParametresService.initiales, taille: 80),
                  const SizedBox(height: 14),
                  Text(
                    ParametresService.nom,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.texte,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ParametresService.programme,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire),
                  ),
                  const SizedBox(height: 20),
                  // IntrinsicHeight donne aux séparateurs la hauteur des statistiques
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(child: _statistique('$points', 'Points')),
                        const VerticalDivider(color: Color(0xFFE2E8F0)),
                        Expanded(child: _statistique('$termines', 'Terminés')),
                        const VerticalDivider(color: Color(0xFFE2E8F0)),
                        Expanded(child: _statistique('$nbCours', 'Cours')),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ----- Mon espace -----
            _titreSection('MON ESPACE'),
            _groupe([
              _ligne(
                icone: Icons.menu_book_outlined,
                couleur: AppColors.primaire,
                titre: 'Mes cours',
                valeur: '$nbCours',
                onTap: () => _ouvrir(context, const MesCoursScreen()),
              ),
              _ligne(
                icone: Icons.settings_outlined,
                couleur: AppColors.texteSecondaire,
                titre: 'Paramètres',
                onTap: () => _ouvrir(context, const ParametresScreen()),
              ),
            ]),

            // ----- Préférences -----
            _titreSection('PRÉFÉRENCES'),
            _groupe([
              SwitchListTile(
                secondary: _icone(Icons.notifications_none, AppColors.accent),
                title: const Text('Rappels d\'échéance'),
                value: ParametresService.rappelsParDefaut,
                onChanged: ParametresService.modifierRappelsParDefaut,
              ),
            ]),
          ],
        );
      },
    );
  }

  void _ouvrir(BuildContext context, Widget ecran) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => ecran));
  }

  Widget _statistique(String valeur, String libelle) {
    return Column(
      children: [
        Text(
          valeur,
          style: const TextStyle(
            fontSize: 18,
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
    );
  }

  Widget _titreSection(String titre) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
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

  Widget _groupe(List<Widget> lignes) {
    return Material(
      clipBehavior: Clip.antiAlias,
      color: AppColors.carte,
      borderRadius: BorderRadius.circular(18),
      child: Column(children: lignes),
    );
  }

  Widget _ligne({
    required IconData icone,
    required Color couleur,
    required String titre,
    String? valeur,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: _icone(icone, couleur),
      title: Text(titre),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (valeur != null)
            Text(valeur, style: const TextStyle(color: AppColors.texteSecondaire)),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, color: AppColors.texteSecondaire),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _icone(IconData icone, Color couleur) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icone, color: couleur, size: 22),
    );
  }
}
