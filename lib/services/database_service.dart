import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import '../models/cours.dart';
import '../models/devoir.dart';

/// Gère toutes les opérations sur la base de données locale Hive.
/// Les écrans n'accèdent JAMAIS directement à Hive : ils passent par ce service.
class DatabaseService {
  DatabaseService._();

  // Noms des « boîtes » Hive (l'équivalent des tables en SQL)
  static const String _nomBoiteCours = 'cours';
  static const String _nomBoiteDevoirs = 'devoirs';

  static Box get _boiteCours => Hive.box(_nomBoiteCours);
  static Box get _boiteDevoirs => Hive.box(_nomBoiteDevoirs);

  /// À appeler une seule fois au démarrage de l'application.
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_nomBoiteCours);
    await Hive.openBox(_nomBoiteDevoirs);

    // Au tout premier lancement, on ajoute quelques données d'exemple
    if (_boiteCours.isEmpty) {
      await _ajouterDonneesDeDepart();
    }
  }

  // ==================== COURS ====================

  /// Retourne tous les cours.
  static List<Cours> getCours() {
    return _boiteCours.keys.map((cle) {
      final map = Map<String, dynamic>.from(_boiteCours.get(cle));
      // La clé générée par Hive sert d'identifiant
      return Cours.fromMap(map).copyWith(id: cle as int);
    }).toList();
  }

  /// Retourne un cours selon son id (ou null s'il n'existe pas).
  static Cours? getCoursParId(int id) {
    final donnees = _boiteCours.get(id);
    if (donnees == null) return null;
    return Cours.fromMap(Map<String, dynamic>.from(donnees)).copyWith(id: id);
  }

  /// Ajoute un cours et retourne son nouvel id.
  static Future<int> ajouterCours(Cours cours) async {
    return await _boiteCours.add(cours.toMap());
  }

  /// Remplace un cours existant par sa version modifiée.
  static Future<void> modifierCours(Cours cours) async {
    await _boiteCours.put(cours.id, cours.toMap());
  }

  /// Supprime un cours ET tous ses devoirs (sinon il resterait des devoirs « orphelins »).
  static Future<void> supprimerCours(int id) async {
    final devoirsDuCours = getDevoirs().where((d) => d.coursId == id);
    for (final devoir in devoirsDuCours) {
      await _boiteDevoirs.delete(devoir.id);
    }
    await _boiteCours.delete(id);
  }

  // ==================== DEVOIRS ====================

  /// Retourne tous les devoirs, triés par échéance (le plus urgent en premier).
  static List<Devoir> getDevoirs() {
    final devoirs = _boiteDevoirs.keys.map((cle) {
      final map = Map<String, dynamic>.from(_boiteDevoirs.get(cle));
      return Devoir.fromMap(map).copyWith(id: cle as int);
    }).toList();
    devoirs.sort((a, b) => a.echeance.compareTo(b.echeance));
    return devoirs;
  }

  /// Retourne un devoir selon son id (ou null s'il n'existe plus).
  static Devoir? getDevoirParId(int id) {
    final donnees = _boiteDevoirs.get(id);
    if (donnees == null) return null;
    return Devoir.fromMap(Map<String, dynamic>.from(donnees)).copyWith(id: id);
  }

  static Future<int> ajouterDevoir(Devoir devoir) async {
    return await _boiteDevoirs.add(devoir.toMap());
  }

  static Future<void> modifierDevoir(Devoir devoir) async {
    await _boiteDevoirs.put(devoir.id, devoir.toMap());
  }

  static Future<void> supprimerDevoir(int id) async {
    await _boiteDevoirs.delete(id);
  }

  /// Coche ou décoche un devoir (terminé / pas terminé).
  static Future<void> basculerTermine(Devoir devoir) async {
    await modifierDevoir(devoir.copyWith(estTermine: !devoir.estTermine));
  }

  // ==================== ÉCOUTE DES CHANGEMENTS ====================

  /// Prévient les écrans dès qu'un cours ou un devoir est ajouté, modifié ou supprimé.
  /// Les écrans se redessinent alors tout seuls.
  static Listenable get changements => Listenable.merge([
        _boiteCours.listenable(),
        _boiteDevoirs.listenable(),
      ]);

  /// Efface tous les cours et devoirs, puis remet les données d'exemple.
  static Future<void> reinitialiser() async {
    await _boiteDevoirs.clear();
    await _boiteCours.clear();
    await _ajouterDonneesDeDepart();
  }

  // ==================== DONNÉES DE DÉPART ====================

  static Future<void> _ajouterDonneesDeDepart() async {
    final idReseau = await ajouterCours(
        Cours(code: 'INF1097', nom: 'Réseautique 3', couleur: 0xFFFF7A59));
    final idDesign = await ajouterCours(
        Cours(code: 'INF1083', nom: 'Design d\'interfaces', couleur: 0xFF7C5CFF));
    await ajouterCours(
        Cours(code: 'INF1085', nom: 'Administration Linux', couleur: 0xFFEC4899));

    final maintenant = DateTime.now();
    await ajouterDevoir(Devoir(
      titre: 'Évaluation sommative OSPF/ACL',
      coursId: idReseau,
      echeance: maintenant.add(const Duration(days: 1)),
      priorite: Priorite.haute,
      description: 'Configurer OSPF à zone unique et les ACL sur le réseau Skynet.',
    ));
    await ajouterDevoir(Devoir(
      titre: 'Lab PPP — PAP et CHAP',
      coursId: idReseau,
      echeance: maintenant.add(const Duration(days: 4)),
    ));
    await ajouterDevoir(Devoir(
      titre: 'Atelier 03 — Prototype Figma',
      coursId: idDesign,
      echeance: maintenant.add(const Duration(days: 6)),
      priorite: Priorite.basse,
    ));
  }
}