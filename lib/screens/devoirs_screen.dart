import 'package:flutter/material.dart';
import '../models/devoir.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatage.dart';
import '../widgets/carte_devoir.dart';
import 'recherche_screen.dart';

/// Les 4 filtres en haut de l'écran.
enum FiltreDevoirs { tous, aVenir, enRetard, termines }

/// Écran « Mes devoirs » : liste filtrable et regroupée par section.
class DevoirsScreen extends StatefulWidget {
  const DevoirsScreen({super.key});

  @override
  State<DevoirsScreen> createState() => _DevoirsScreenState();
}

class _DevoirsScreenState extends State<DevoirsScreen> {
  FiltreDevoirs _filtre = FiltreDevoirs.tous; // filtre actif

  // Ordre d'affichage des sections
  static const List<String> _ordreSections = [
    'EN RETARD',
    "AUJOURD'HUI",
    'CETTE SEMAINE',
    'PLUS TARD',
    'TERMINÉS',
  ];

  /// Garde seulement les devoirs qui correspondent au filtre choisi.
  List<Devoir> _appliquerFiltre(List<Devoir> devoirs) {
    switch (_filtre) {
      case FiltreDevoirs.tous:
        return devoirs;
      case FiltreDevoirs.aVenir:
        return devoirs.where((d) => !d.estTermine && !d.estEnRetard).toList();
      case FiltreDevoirs.enRetard:
        return devoirs.where((d) => d.estEnRetard).toList();
      case FiltreDevoirs.termines:
        return devoirs.where((d) => d.estTermine).toList();
    }
  }

  /// Vrai si l'échéance est dans les 7 prochains jours.
  bool _estCetteSemaine(Devoir d) {
    return d.echeance.difference(DateTime.now()).inDays < 7;
  }

  /// Retourne le nom de la section d'un devoir.
  String _section(Devoir d) {
    if (d.estTermine) return 'TERMINÉS';
    if (d.estEnRetard) return 'EN RETARD';
    if (Formatage.estAujourdHui(d.echeance)) return "AUJOURD'HUI";
    if (_estCetteSemaine(d)) return 'CETTE SEMAINE';
    return 'PLUS TARD';
  }

  /// Regroupe les devoirs par section : { "AUJOURD'HUI": [...], ... }
  Map<String, List<Devoir>> _grouper(List<Devoir> devoirs) {
    final groupes = <String, List<Devoir>>{};
    for (final devoir in devoirs) {
      groupes.putIfAbsent(_section(devoir), () => []).add(devoir);
    }
    return groupes;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DatabaseService.changements,
      builder: (context, child) {
        final tousLesDevoirs = DatabaseService.getDevoirs();
        final devoirsFiltres = _appliquerFiltre(tousLesDevoirs);
        final groupes = _grouper(devoirsFiltres);
        final nbCetteSemaine = tousLesDevoirs
            .where((d) => !d.estTermine && !d.estEnRetard && _estCetteSemaine(d))
            .length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _entete(tousLesDevoirs.length, nbCetteSemaine),
            ),
            const SizedBox(height: 16),
            _barreFiltres(tousLesDevoirs.length),
            const SizedBox(height: 8),
            Expanded(
              child: devoirsFiltres.isEmpty
                  ? _etatVide()
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        for (final section in _ordreSections)
                          if (groupes.containsKey(section)) ...[
                            _titreSection(section, groupes[section]!.length),
                            ...groupes[section]!.map((d) => CarteDevoir(devoir: d)),
                          ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  /// Titre, sous-titre et bouton de recherche.
  Widget _entete(int total, int nbCetteSemaine) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mes devoirs',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.texte,
                ),
              ),
              Text(
                '$total tâches · $nbCetteSemaine cette semaine',
                style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire),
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
            icon: const Icon(Icons.search, color: AppColors.texte),
                        onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const RechercheScreen()),
            ),
          ),
        ),
      ],
    );
  }

  /// Rangée horizontale des 4 filtres.
  Widget _barreFiltres(int total) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _puceFiltre('Tous · $total', FiltreDevoirs.tous),
          _puceFiltre('À venir', FiltreDevoirs.aVenir),
          _puceFiltre('En retard', FiltreDevoirs.enRetard),
          _puceFiltre('Terminés', FiltreDevoirs.termines),
        ],
      ),
    );
  }

  /// Un filtre : bleu plein s'il est actif, blanc sinon.
  Widget _puceFiltre(String libelle, FiltreDevoirs filtre) {
    final estActif = _filtre == filtre;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(libelle),
        selected: estActif,
        showCheckmark: false,
        selectedColor: AppColors.primaire,
        backgroundColor: AppColors.carte,
        labelStyle: TextStyle(
          color: estActif ? Colors.white : AppColors.texte,
          fontSize: 13,
        ),
        side: BorderSide(
          color: estActif ? AppColors.primaire : const Color(0xFFE2E8F0),
        ),
        shape: const StadiumBorder(),
        onSelected: (_) => setState(() => _filtre = filtre), // change le filtre
      ),
    );
  }

  /// Titre de section : « AUJOURD'HUI  2 ———— »
  Widget _titreSection(String titre, int nombre) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      child: Row(
        children: [
          Text(
            titre,
            style: const TextStyle(
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600,
              color: AppColors.texteSecondaire,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$nombre',
            style: const TextStyle(fontSize: 11, color: AppColors.texteSecondaire),
          ),
          const SizedBox(width: 10),
          const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
        ],
      ),
    );
  }

  /// État vide (écran 16 du prototype) : affiché quand le filtre ne trouve rien.
  Widget _etatVide() {
    final estFiltreRetard = _filtre == FiltreDevoirs.enRetard;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.primaire.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.task_alt,
                size: 56,
                color: AppColors.prioriteBasse,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              estFiltreRetard ? 'Rien en retard, bravo ! 🎉' : 'Aucun devoir ici',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.texte,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              estFiltreRetard
                  ? 'Tu es à jour dans tous tes cours. Profites-en pour prendre de l\'avance.'
                  : 'Touche le bouton + pour ajouter un devoir.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.texteSecondaire),
            ),
          ],
        ),
      ),
    );
  }
}
