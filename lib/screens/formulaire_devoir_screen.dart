import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/devoir.dart';
import '../services/database_service.dart';
import '../services/parametres_service.dart';
import '../utils/app_colors.dart';

/// Formulaire pour AJOUTER un devoir (devoir == null)
/// ou MODIFIER un devoir existant (devoir != null).
class FormulaireDevoirScreen extends StatefulWidget {
  final Devoir? devoir;

  const FormulaireDevoirScreen({super.key, this.devoir});

  @override
  State<FormulaireDevoirScreen> createState() => _FormulaireDevoirScreenState();
}

class _FormulaireDevoirScreenState extends State<FormulaireDevoirScreen> {
  // Clé qui permet de valider tous les champs du formulaire d'un coup
  final _cleFormulaire = GlobalKey<FormState>();

  // Contrôleurs : ils contiennent le texte tapé dans les champs
  late final TextEditingController _titreControleur;
  late final TextEditingController _descriptionControleur;

  // Valeurs choisies dans le formulaire
  int? _coursId;
  late DateTime _date;
  late TimeOfDay _heure;
  late Priorite _priorite;
  late bool _rappel;

  bool get _estModification => widget.devoir != null;

  @override
  void initState() {
    super.initState();
    final devoir = widget.devoir;

    // En modification : on pré-remplit avec les valeurs du devoir.
    // En ajout : on met des valeurs par défaut.
    _titreControleur = TextEditingController(text: devoir?.titre ?? '');
    _descriptionControleur = TextEditingController(text: devoir?.description ?? '');
    _coursId = devoir?.coursId;

    final echeance = devoir?.echeance ?? DateTime.now().add(const Duration(days: 1));
    _date = DateTime(echeance.year, echeance.month, echeance.day);
    _heure = devoir != null
        ? TimeOfDay.fromDateTime(echeance)
        : const TimeOfDay(hour: 23, minute: 59);

    _priorite = devoir?.priorite ?? Priorite.moyenne;
    _rappel = devoir?.rappel ?? ParametresService.rappelsParDefaut;
  }

  @override
  void dispose() {
    // Libère la mémoire des contrôleurs quand l'écran se ferme
    _titreControleur.dispose();
    _descriptionControleur.dispose();
    super.dispose();
  }

  /// Ouvre le calendrier pour choisir la date.
  Future<void> _choisirDate() async {
    final choix = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (choix != null) setState(() => _date = choix);
  }

  /// Ouvre l'horloge pour choisir l'heure.
  Future<void> _choisirHeure() async {
    final choix = await showTimePicker(context: context, initialTime: _heure);
    if (choix != null) setState(() => _heure = choix);
  }

  /// Valide le formulaire puis ajoute ou modifie le devoir dans la BD.
  Future<void> _enregistrer() async {
    // validate() exécute tous les « validator » ; s'il y a une erreur, on arrête.
    if (!_cleFormulaire.currentState!.validate()) return;

    final echeance =
        DateTime(_date.year, _date.month, _date.day, _heure.hour, _heure.minute);

    final devoir = Devoir(
      id: widget.devoir?.id,
      titre: _titreControleur.text.trim(),
      coursId: _coursId!,
      echeance: echeance,
      priorite: _priorite,
      description: _descriptionControleur.text.trim(),
      rappel: _rappel,
      estTermine: widget.devoir?.estTermine ?? false,
    );

    if (_estModification) {
      await DatabaseService.modifierDevoir(devoir);
    } else {
      await DatabaseService.ajouterDevoir(devoir);
    }

    // Vérifie que l'écran existe encore avant d'utiliser le context
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_estModification ? 'Devoir modifié ✅' : 'Devoir ajouté ✅')),
    );
    Navigator.pop(context); // ferme le formulaire
  }

  @override
  Widget build(BuildContext context) {
    final listeCours = DatabaseService.getCours();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _estModification ? 'Modifier le devoir' : 'Nouveau devoir',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Form(
        key: _cleFormulaire,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            // ----- Titre -----
            _libelle('Titre'),
            TextFormField(
              controller: _titreControleur,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Ex. Lab PPP — PAP et CHAP',
                prefixIcon: Icon(Icons.edit_outlined),
              ),
              validator: (valeur) {
                if (valeur == null || valeur.trim().isEmpty) {
                  return 'Le titre est obligatoire';
                }
                if (valeur.trim().length < 3) {
                  return 'Le titre doit contenir au moins 3 caractères';
                }
                return null; // null = pas d'erreur
              },
            ),

            // ----- Cours (liste lue dans la BD) -----
            _libelle('Cours'),
            DropdownButtonFormField<int>(
              initialValue: _coursId,
              isExpanded: true,
              decoration: const InputDecoration(
                hintText: 'Choisir un cours',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
              items: listeCours
                  .map((cours) => DropdownMenuItem(
                        value: cours.id,
                        child: Text('${cours.code} — ${cours.nom}'),
                      ))
                  .toList(),
              onChanged: (id) => setState(() => _coursId = id),
              validator: (id) => id == null ? 'Choisis un cours' : null,
            ),

            // ----- Échéance + Heure -----
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _libelle('Échéance'),
                      _champCliquable(
                        icone: Icons.calendar_today_outlined,
                        texte: DateFormat('d MMM yyyy', 'fr_FR').format(_date),
                        onTap: _choisirDate,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _libelle('Heure'),
                      _champCliquable(
                        icone: Icons.access_time,
                        texte:
                            '${_heure.hour} h ${_heure.minute.toString().padLeft(2, '0')}',
                        onTap: _choisirHeure,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ----- Priorité -----
            _libelle('Priorité'),
            Row(
              children: [
                Expanded(child: _boutonPriorite(Priorite.basse, 'Basse')),
                const SizedBox(width: 8),
                Expanded(child: _boutonPriorite(Priorite.moyenne, 'Moyenne')),
                const SizedBox(width: 8),
                Expanded(child: _boutonPriorite(Priorite.haute, 'Haute')),
              ],
            ),

            // ----- Description -----
            _libelle('Description'),
            TextFormField(
              controller: _descriptionControleur,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Détails, consignes, fichiers à remettre…',
              ),
              validator: (valeur) {
                if (valeur != null && valeur.length > 500) {
                  return 'Maximum 500 caractères';
                }
                return null;
              },
            ),

            // ----- Rappel -----
            const SizedBox(height: 18),
            Material(
              color: AppColors.carte,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                value: _rappel,
                onChanged: (valeur) => setState(() => _rappel = valeur),
                secondary: const Icon(Icons.notifications_none, color: AppColors.accent),
                title: const Text('Rappel', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('1 jour avant l\'échéance'),
              ),
            ),

            // ----- Bouton -----
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _enregistrer,
              child: Text(
                _estModification ? 'Enregistrer les modifications' : 'Enregistrer le devoir',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Petit titre au-dessus de chaque champ.
  Widget _libelle(String texte) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        texte,
        style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.texte),
      ),
    );
  }

  /// Champ qui ressemble à une zone de saisie mais ouvre un sélecteur au clic.
  Widget _champCliquable({
    required IconData icone,
    required String texte,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: InputDecorator(
        decoration: InputDecoration(prefixIcon: Icon(icone)),
        child: Text(texte),
      ),
    );
  }

  /// Bouton de priorité : coloré quand il est sélectionné.
  Widget _boutonPriorite(Priorite priorite, String libelle) {
    final couleur = AppColors.pourPriorite(priorite);
    final estChoisi = _priorite == priorite;

    return InkWell(
      onTap: () => setState(() => _priorite = priorite),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: estChoisi ? couleur.withValues(alpha: 0.1) : AppColors.carte,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: estChoisi ? couleur : const Color(0xFFE2E8F0),
            width: estChoisi ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.circle, size: 8, color: couleur),
            const SizedBox(width: 6),
            Text(
              libelle,
              style: TextStyle(
                color: estChoisi ? couleur : AppColors.texte,
                fontWeight: estChoisi ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
