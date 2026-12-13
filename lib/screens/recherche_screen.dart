import 'package:flutter/material.dart';
import '../models/cours.dart';
import '../models/devoir.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../widgets/carte_devoir.dart';
import '../widgets/puce_filtre.dart';
import 'detail_cours_screen.dart';

/// Ce qu'on cherche : tout, seulement les devoirs ou seulement les cours.
enum FiltreRecherche { tout, devoirs, cours }

/// Écran Recherche : cherche dans les devoirs et les cours pendant qu'on tape.
class RechercheScreen extends StatefulWidget {
  const RechercheScreen({super.key});

  @override
  State<RechercheScreen> createState() => _RechercheScreenState();
}

class _RechercheScreenState extends State<RechercheScreen> {
  final _controleur = TextEditingController();
  FiltreRecherche _filtre = FiltreRecherche.tout;

  /// Texte recherché, en minuscules et sans espaces autour.
  String get _texte => _controleur.text.trim().toLowerCase();

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  /// Vrai si la valeur contient le texte recherché (sans tenir compte des majuscules).
  bool _correspond(String valeur) => valeur.toLowerCase().contains(_texte);

  /// Devoirs dont le titre, la description ou le cours correspond.
  List<Devoir> _chercherDevoirs() {
    if (_texte.isEmpty || _filtre == FiltreRecherche.cours) return [];
    return DatabaseService.getDevoirs().where((devoir) {
      final cours = DatabaseService.getCoursParId(devoir.coursId);
      return _correspond(devoir.titre) ||
          _correspond(devoir.description) ||
          (cours != null && (_correspond(cours.code) || _correspond(cours.nom)));
    }).toList();
  }

  /// Cours dont le code, le nom ou le professeur correspond.
  List<Cours> _chercherCours() {
    if (_texte.isEmpty || _filtre == FiltreRecherche.devoirs) return [];
    return DatabaseService.getCours().where((cours) {
      return _correspond(cours.code) ||
          _correspond(cours.nom) ||
          _correspond(cours.professeur);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // Se redessine quand on tape (_controleur) OU quand la BD change
        child: ListenableBuilder(
          listenable: Listenable.merge([DatabaseService.changements, _controleur]),
          builder: (context, child) {
            final devoirs = _chercherDevoirs();
            final listeCours = _chercherCours();
            final total = devoirs.length + listeCours.length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                // ----- Champ de recherche + Annuler -----
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controleur,
                        autofocus: true, // le clavier s'ouvre tout de suite
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Rechercher un devoir, un cours…',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _texte.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: _controleur.clear,
                                ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Annuler'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ----- Filtres -----
                Wrap(
                  spacing: 8,
                  children: [
                    _puce('Tout', FiltreRecherche.tout),
                    _puce('Devoirs', FiltreRecherche.devoirs),
                    _puce('Cours', FiltreRecherche.cours),
                  ],
                ),
                const SizedBox(height: 20),

                // ----- Résultats -----
                if (_texte.isEmpty)
                  _message(
                    Icons.manage_search,
                    'Que cherches-tu ?',
                    'Tape un titre de devoir, un code de cours (ex. INF1097) ou un nom de professeur.',
                  )
                else if (total == 0)
                  _message(
                    Icons.search_off,
                    'Aucun résultat',
                    'Rien ne correspond à « ${_controleur.text.trim()} ».',
                  )
                else ...[
                  Text(
                    'Résultats · $total',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.texte,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...listeCours.map((cours) => _ligneCours(context, cours)),
                  ...devoirs.map((devoir) => CarteDevoir(devoir: devoir)),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _puce(String libelle, FiltreRecherche filtre) {
    return PuceFiltre(
      libelle: libelle,
      estActive: _filtre == filtre,
      onTap: () => setState(() => _filtre = filtre),
    );
  }

  /// Résultat de type « cours » : ouvre le détail du cours.
  Widget _ligneCours(BuildContext context, Cours cours) {
    final couleur = Color(cours.couleur);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      // Material (et non Container) pour que l'effet de clic reste visible
      child: Material(
        clipBehavior: Clip.antiAlias,
        color: AppColors.carte,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: couleur.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.menu_book_outlined, color: couleur),
          ),
          title: Text(cours.nom, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(
            cours.professeur.isEmpty ? cours.code : '${cours.code} · ${cours.professeur}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DetailCoursScreen(coursId: cours.id!)),
          ),
        ),
      ),
    );
  }

  /// Message centré (invitation à chercher ou aucun résultat).
  Widget _message(IconData icone, String titre, String texte) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Icon(icone, size: 56, color: AppColors.texteSecondaire),
          const SizedBox(height: 12),
          Text(
            titre,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            texte,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.texteSecondaire),
          ),
        ],
      ),
    );
  }
}