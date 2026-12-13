/// Représente un cours (ex. INF1097 — Réseautique 3).
class Cours {
  final int? id;            // null tant que le cours n'est pas enregistré dans la BD
  final String code;        // ex. INF1097
  final String nom;         // ex. Réseautique 3
  final String professeur;  // ex. M. Ouellet (facultatif)
  final int couleur;        // couleur du cours, stockée comme nombre (ex. 0xFFFF7A59)

  Cours({
    this.id,
    required this.code,
    required this.nom,
    this.professeur = '',
    required this.couleur,
  });

  /// Convertit l'objet en Map pour l'enregistrer dans la base de données.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'nom': nom,
      'professeur': professeur,
      'couleur': couleur,
    };
  }

  /// Crée un objet Cours à partir d'une donnée lue dans la base de données.
  factory Cours.fromMap(Map<String, dynamic> map) {
    return Cours(
      id: map['id'] as int?,
      code: map['code'] as String,
      nom: map['nom'] as String,
      // Les cours créés avant ce champ n'ont pas de professeur : on met ''.
      professeur: map['professeur'] as String? ?? '',
      couleur: map['couleur'] as int,
    );
  }

  /// Retourne une copie avec certains champs modifiés (utile pour la modification).
  Cours copyWith({
    int? id,
    String? code,
    String? nom,
    String? professeur,
    int? couleur,
  }) {
    return Cours(
      id: id ?? this.id,
      code: code ?? this.code,
      nom: nom ?? this.nom,
      professeur: professeur ?? this.professeur,
      couleur: couleur ?? this.couleur,
    );
  }
}