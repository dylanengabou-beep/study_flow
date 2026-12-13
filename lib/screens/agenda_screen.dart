import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/devoir.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../utils/formatage.dart';
import 'detail_devoir_screen.dart';

/// Écran Agenda : semaine en cours, échéances du jour choisi et heure actuelle.
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  late DateTime _jourChoisi; // jour sélectionné (sans l'heure)

  @override
  void initState() {
    super.initState();
    _jourChoisi = _aujourdHui();
  }

  DateTime _aujourdHui() {
    final maintenant = DateTime.now();
    return DateTime(maintenant.year, maintenant.month, maintenant.day);
  }

  /// Lundi de la semaine du jour choisi.
  /// On utilise le constructeur DateTime(année, mois, jour) plutôt que
  /// subtract(Duration) pour éviter les décalages au changement d'heure.
  DateTime get _lundi => DateTime(
        _jourChoisi.year,
        _jourChoisi.month,
        _jourChoisi.day - (_jourChoisi.weekday - 1),
      );

  bool _memeJour(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Avance (+1) ou recule (-1) d'une semaine.
  void _changerSemaine(int sens) {
    setState(() {
      _jourChoisi = DateTime(
        _jourChoisi.year,
        _jourChoisi.month,
        _jourChoisi.day + 7 * sens,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DatabaseService.changements,
      builder: (context, child) {
        final devoirs = DatabaseService.getDevoirs(); // déjà triés par échéance
        final devoirsDuJour =
            devoirs.where((d) => _memeJour(d.echeance, _jourChoisi)).toList();

        // Les 7 jours de la semaine affichée
        final jours = List.generate(
          7,
          (i) => DateTime(_lundi.year, _lundi.month, _lundi.day + i),
        );

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            _entete(),
            const SizedBox(height: 20),
            Row(
              children: jours.map((jour) => Expanded(child: _caseJour(jour, devoirs))).toList(),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    Formatage.dateLongue(_jourChoisi),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.texte,
                    ),
                  ),
                ),
                Text(
                  '${devoirsDuJour.length} échéance(s)',
                  style: const TextStyle(fontSize: 13, color: AppColors.primaire),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (devoirsDuJour.isEmpty)
              _aucuneEcheance()
            else
              ..._chronologie(devoirsDuJour),
          ],
        );
      },
    );
  }

  /// Titre, mois en cours et flèches pour changer de semaine.
  Widget _entete() {
    final mois = DateFormat('MMMM yyyy', 'fr_FR').format(_jourChoisi);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Agenda',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.texte,
                ),
              ),
              Text(
                mois[0].toUpperCase() + mois.substring(1), // « Décembre 2026 »
                style: const TextStyle(fontSize: 13, color: AppColors.texteSecondaire),
              ),
            ],
          ),
        ),
        _boutonEntete(Icons.today, () => setState(() => _jourChoisi = _aujourdHui())),
        const SizedBox(width: 8),
        _boutonEntete(Icons.chevron_left, () => _changerSemaine(-1)),
        const SizedBox(width: 8),
        _boutonEntete(Icons.chevron_right, () => _changerSemaine(1)),
      ],
    );
  }

  Widget _boutonEntete(IconData icone, VoidCallback action) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.carte,
        borderRadius: BorderRadius.circular(14),
      ),
      child: IconButton(icon: Icon(icone, color: AppColors.texte), onPressed: action),
    );
  }

  /// Une case de la bande de la semaine : nom du jour, numéro et points colorés.
  Widget _caseJour(DateTime jour, List<Devoir> devoirs) {
    final estChoisi = _memeJour(jour, _jourChoisi);
    final estAujourdHui = Formatage.estAujourdHui(jour);

    // Une couleur par cours qui a une échéance ce jour-là (maximum 3 points)
    final couleursPoints = devoirs
        .where((d) => _memeJour(d.echeance, jour))
        .map((d) => Color(DatabaseService.getCoursParId(d.coursId)?.couleur ?? 0xFF828793))
        .toSet()
        .take(3)
        .toList();

    final nomJour = DateFormat('E', 'fr_FR').format(jour).replaceAll('.', ''); // « lun »

    return GestureDetector(
      onTap: () => setState(() => _jourChoisi = jour),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: estChoisi ? AppColors.primaire : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              nomJour[0].toUpperCase() + nomJour.substring(1),
              style: TextStyle(
                fontSize: 12,
                color: estChoisi ? Colors.white70 : AppColors.texteSecondaire,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${jour.day}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: estChoisi
                    ? Colors.white
                    : (estAujourdHui ? AppColors.primaire : AppColors.texte),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 6,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: couleursPoints
                    .map((couleur) => Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: estChoisi ? Colors.white : couleur,
                            shape: BoxShape.circle,
                          ),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Liste chronologique du jour, avec la ligne rouge « maintenant » si c'est aujourd'hui.
  List<Widget> _chronologie(List<Devoir> devoirsDuJour) {
    final elements = <Widget>[];
    final maintenant = DateTime.now();
    // Pas de ligne rouge si le jour choisi n'est pas aujourd'hui
    var ligneAjoutee = !Formatage.estAujourdHui(_jourChoisi);

    for (final devoir in devoirsDuJour) {
      // On place la ligne juste avant le premier devoir qui est encore à venir
      if (!ligneAjoutee && devoir.echeance.isAfter(maintenant)) {
        elements.add(_ligneMaintenant(maintenant));
        ligneAjoutee = true;
      }
      elements.add(_evenement(devoir));
    }
    if (!ligneAjoutee) elements.add(_ligneMaintenant(maintenant));
    return elements;
  }

  /// Ligne rouge de l'heure actuelle (ex. « 16:20 ● ——— »).
  Widget _ligneMaintenant(DateTime maintenant) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(
              DateFormat('HH:mm').format(maintenant),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
          ),
          Expanded(child: Container(height: 1.5, color: AppColors.accent)),
        ],
      ),
    );
  }

  /// Une échéance : heure à gauche, carte colorée à droite.
  Widget _evenement(Devoir devoir) {
    final cours = DatabaseService.getCoursParId(devoir.coursId);
    final couleur = Color(cours?.couleur ?? 0xFF828793);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 56,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('HH:mm').format(devoir.echeance),
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const Text(
                  'Échéance',
                  style: TextStyle(fontSize: 11, color: AppColors.texteSecondaire),
                ),
              ],
            ),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailDevoirScreen(devoirId: devoir.id!),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: couleur.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 40,
                      decoration: BoxDecoration(
                        color: couleur,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            devoir.titre,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.texte,
                              decoration:
                                  devoir.estTermine ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cours == null ? 'Sans cours' : '${cours.code} · ${cours.nom}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.texteSecondaire,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (devoir.estTermine)
                      const Icon(Icons.check_circle, color: AppColors.prioriteBasse, size: 20)
                    else if (devoir.estEnRetard)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.prioriteHaute,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'En retard',
                          style: TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Affiché quand le jour choisi n'a aucune échéance.
  Widget _aucuneEcheance() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.carte,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(Icons.event_available, size: 40, color: AppColors.texteSecondaire),
          SizedBox(height: 10),
          Text(
            'Aucune échéance ce jour-là',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4),
          Text(
            'Profites-en pour réviser ou prendre de l\'avance.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.texteSecondaire),
          ),
        ],
      ),
    );
  }
}
