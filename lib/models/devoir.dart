/// Les trois niveaux de priorité du formulaire « Nouveau devoir ».
enum Priorite { basse, moyenne, haute }

/// Représente un devoir lié à un cours.
class Devoir {
  final int? id;
  final String titre;
  final int coursId;          // lien vers le cours (clé étrangère)
  final DateTime echeance;    // date et heure de remise
  final Priorite priorite;
  final String description;
  final bool rappel;          // rappel activé ou non
  final bool estTermine;      // coché quand le devoir est terminé

  Devoir({
    this.id,
    required this.titre,
    required this.coursId,
    required this.echeance,
    this.priorite = Priorite.moyenne,
    this.description = '',
    this.rappel = false,
    this.estTermine = false,
  });

  /// La base de données enregistre des types simples (texte, nombres) :
  /// on les convertit en int et en texte.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'coursId': coursId,
      'echeance': echeance.toIso8601String(), // ex. "2026-11-10T23:59:00.000"
      'priorite': priorite.index,             // basse = 0, moyenne = 1, haute = 2
      'description': description,
      'rappel': rappel ? 1 : 0,
      'estTermine': estTermine ? 1 : 0,
    };
  }

  /// Conversion inverse : de la ligne de la BD vers l'objet Devoir.
  factory Devoir.fromMap(Map<String, dynamic> map) {
    return Devoir(
      id: map['id'] as int?,
      titre: map['titre'] as String,
      coursId: map['coursId'] as int,
      echeance: DateTime.parse(map['echeance'] as String),
      priorite: Priorite.values[map['priorite'] as int],
      description: map['description'] as String? ?? '',
      rappel: map['rappel'] == 1,
      estTermine: map['estTermine'] == 1,
    );
  }

  /// Vrai si l'échéance est passée et que le devoir n'est pas terminé
  /// (utile pour le filtre « En retard »).
  bool get estEnRetard => !estTermine && echeance.isBefore(DateTime.now());

  /// Vrai si l'échéance arrive dans moins de 48 h (et que le devoir n'est pas terminé).
  bool get estBientot =>
      !estTermine && !estEnRetard && echeance.difference(DateTime.now()).inHours < 48;

  Devoir copyWith({
    int? id,
    String? titre,
    int? coursId,
    DateTime? echeance,
    Priorite? priorite,
    String? description,
    bool? rappel,
    bool? estTermine,
  }) {
    return Devoir(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      coursId: coursId ?? this.coursId,
      echeance: echeance ?? this.echeance,
      priorite: priorite ?? this.priorite,
      description: description ?? this.description,
      rappel: rappel ?? this.rappel,
      estTermine: estTermine ?? this.estTermine,
    );
  }
}