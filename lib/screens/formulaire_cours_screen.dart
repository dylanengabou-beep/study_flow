import 'package:flutter/material.dart';
import '../models/cours.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';

/// Formulaire pour AJOUTER un cours (cours == null) ou le MODIFIER (cours != null).
class FormulaireCoursScreen extends StatefulWidget {
  final Cours? cours;

  const FormulaireCoursScreen({super.key, this.cours});

  @override
  State<FormulaireCoursScreen> createState() => _FormulaireCoursScreenState();
}

class _FormulaireCoursScreenState extends State<FormulaireCoursScreen> {
  final _cleFormulaire = GlobalKey<FormState>();

  late final TextEditingController _codeControleur;
  late final TextEditingController _nomControleur;
  late final TextEditingController _professeurControleur;
  late int _couleur;

  // Couleurs proposées (reprises du prototype)
  static const List<int> _couleursDisponibles = [
    0xFFFF7A59, // orange
    0xFF7C5CFF, // violet
    0xFF14B8A6, // turquoise
    0xFFEC4899, // rose
    0xFF2B59C3, // bleu
    0xFFF59E0B, // jaune
  ];

  bool get _estModification => widget.cours != null;

  @override
  void initState() {
    super.initState();
    final cours = widget.cours;
    _codeControleur = TextEditingController(text: cours?.code ?? '');
    _nomControleur = TextEditingController(text: cours?.nom ?? '');
    _professeurControleur = TextEditingController(text: cours?.professeur ?? '');
    _couleur = cours?.couleur ?? _couleursDisponibles.first;
  }

  @override
  void dispose() {
    _codeControleur.dispose();
    _nomControleur.dispose();
    _professeurControleur.dispose();
    super.dispose();
  }

  /// Vrai si un AUTRE cours utilise déjà ce code.
  bool _codeExisteDeja(String code) {
    return DatabaseService.getCours().any(
      (c) => c.code == code && c.id != widget.cours?.id,
    );
  }

  Future<void> _enregistrer() async {
    if (!_cleFormulaire.currentState!.validate()) return;

    final cours = Cours(
      id: widget.cours?.id,
      code: _codeControleur.text.trim().toUpperCase(),
      nom: _nomControleur.text.trim(),
      professeur: _professeurControleur.text.trim(),
      couleur: _couleur,
    );

    if (_estModification) {
      await DatabaseService.modifierCours(cours);
    } else {
      await DatabaseService.ajouterCours(cours);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_estModification ? 'Cours modifié ✅' : 'Cours ajouté ✅')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _estModification ? 'Modifier le cours' : 'Nouveau cours',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Form(
        key: _cleFormulaire,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            // ----- Code -----
            _libelle('Code du cours'),
            TextFormField(
              controller: _codeControleur,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'Ex. INF1097',
                prefixIcon: Icon(Icons.tag),
              ),
              validator: (valeur) {
                final code = (valeur ?? '').trim().toUpperCase();
                if (code.isEmpty) return 'Le code est obligatoire';
                if (code.length < 4) return 'Le code doit contenir au moins 4 caractères';
                if (_codeExisteDeja(code)) return 'Ce code existe déjà';
                return null;
              },
            ),

            // ----- Nom -----
            _libelle('Nom du cours'),
            TextFormField(
              controller: _nomControleur,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Ex. Réseautique 3',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
              validator: (valeur) {
                if (valeur == null || valeur.trim().isEmpty) {
                  return 'Le nom est obligatoire';
                }
                return null;
              },
            ),

            // ----- Professeur -----
            _libelle('Professeur (facultatif)'),
            TextFormField(
              controller: _professeurControleur,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Ex. M. Ouellet',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),

            // ----- Couleur -----
            _libelle('Couleur'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _couleursDisponibles.map(_pastilleCouleur).toList(),
            ),

            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _enregistrer,
              child: Text(
                _estModification ? 'Enregistrer les modifications' : 'Ajouter le cours',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _libelle(String texte) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        texte,
        style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.texte),
      ),
    );
  }

  /// Rond de couleur ; affiche un crochet s'il est sélectionné.
  Widget _pastilleCouleur(int couleur) {
    final estChoisie = _couleur == couleur;
    return GestureDetector(
      onTap: () => setState(() => _couleur = couleur),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Color(couleur),
          shape: BoxShape.circle,
          border: Border.all(
            color: estChoisie ? AppColors.texte : Colors.transparent,
            width: 3,
          ),
        ),
        child: estChoisie ? const Icon(Icons.check, color: Colors.white) : null,
      ),
    );
  }
}