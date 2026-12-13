import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/parametres_service.dart';
import '../utils/app_colors.dart';

/// Écran Paramètres : profil, rappels par défaut, réinitialisation, à propos.
class ParametresScreen extends StatelessWidget {
  const ParametresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListenableBuilder(
        listenable: ParametresService.changements,
        builder: (context, child) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              _titreSection('PROFIL'),
              _groupe([
                ListTile(
                  leading: _icone(Icons.person_outline, AppColors.primaire),
                  title: const Text('Modifier mon profil'),
                  subtitle: Text(ParametresService.nom),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showDialog(
                    context: context,
                    builder: (context) => const _DialogueProfil(),
                  ),
                ),
              ]),

              _titreSection('NOTIFICATIONS'),
              _groupe([
                SwitchListTile(
                  secondary: _icone(Icons.notifications_none, AppColors.accent),
                  title: const Text('Rappels d\'échéance'),
                  subtitle: const Text('Activés par défaut pour chaque nouveau devoir'),
                  value: ParametresService.rappelsParDefaut,
                  onChanged: ParametresService.modifierRappelsParDefaut,
                ),
              ]),

              _titreSection('DONNÉES'),
              _groupe([
                ListTile(
                  leading: _icone(Icons.restart_alt, AppColors.prioriteHaute),
                  title: const Text(
                    'Réinitialiser les données',
                    style: TextStyle(color: AppColors.prioriteHaute),
                  ),
                  subtitle: const Text('Efface tes cours et devoirs, puis remet les exemples'),
                  onTap: () => _confirmerReinitialisation(context),
                ),
              ]),

              _titreSection('À PROPOS'),
              _groupe([
                ListTile(
                  leading: _icone(Icons.info_outline, AppColors.texteSecondaire),
                  title: const Text('StudyFlow'),
                  subtitle: const Text('Version 1.0.0 · Données stockées localement (Hive)'),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }

  /// Demande confirmation, puis remet la base de données à zéro.
  Future<void> _confirmerReinitialisation(BuildContext context) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexteDialogue) => AlertDialog(
        title: const Text('Réinitialiser les données ?'),
        content: const Text(
          'Tous tes cours et devoirs seront supprimés et remplacés par les exemples de départ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexteDialogue, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(contexteDialogue, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.prioriteHaute),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );

    if (confirme != true) return;
    await DatabaseService.reinitialiser();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Données réinitialisées ✅')),
    );
  }

  Widget _titreSection(String titre) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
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

  /// Carte blanche arrondie qui regroupe plusieurs lignes.
  Widget _groupe(List<Widget> lignes) {
    return Container(
      clipBehavior: Clip.antiAlias, // pour que l'effet de clic respecte les coins arrondis
      decoration: BoxDecoration(
        color: AppColors.carte,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(children: lignes),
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

/// Fenêtre de modification du profil (formulaire avec validation).
/// C'est un StatefulWidget pour pouvoir libérer les contrôleurs dans dispose().
class _DialogueProfil extends StatefulWidget {
  const _DialogueProfil();

  @override
  State<_DialogueProfil> createState() => _DialogueProfilState();
}

class _DialogueProfilState extends State<_DialogueProfil> {
  final _cleFormulaire = GlobalKey<FormState>();
  late final TextEditingController _nomControleur =
      TextEditingController(text: ParametresService.nom);
  late final TextEditingController _programmeControleur =
      TextEditingController(text: ParametresService.programme);

  @override
  void dispose() {
    _nomControleur.dispose();
    _programmeControleur.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_cleFormulaire.currentState!.validate()) return;
    await ParametresService.modifierProfil(
      nom: _nomControleur.text.trim(),
      programme: _programmeControleur.text.trim(),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifier mon profil'),
      content: Form(
        key: _cleFormulaire,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nomControleur,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nom complet'),
              validator: (valeur) => (valeur == null || valeur.trim().isEmpty)
                  ? 'Le nom est obligatoire'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _programmeControleur,
              decoration: const InputDecoration(labelText: 'Programme'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: _enregistrer,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}