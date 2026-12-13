/// Représente un cours (ex. INF1097 — Réseautique 3).
class Cours {
  final int? id;       // null tant que le cours n'est pas enregistré dans la BD
  final String code;   // ex. INF1097
  final String nom;    // ex. Réseautique 3
  final int couleur;   // couleur du cours, stockée comme nombre (ex. 0xFFFF7A59)

  Cours({
    this.id,
    required this.code,
    required this.nom,
    required this.couleur,
  });

  /// Convertit l'objet en Map pour l'enregistrer dans la base de données.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'nom': nom,
      'couleur': couleur,
    };
  }

  /// Crée un objet Cours à partir d'une ligne lue dans la base de données.
  factory Cours.fromMap(Map<String, dynamic> map) {
    return Cours(
      id: map['id'] as int?,
      code: map['code'] as String,
      nom: map['nom'] as String,
      couleur: map['couleur'] as int,
    );
  }

  /// Retourne une copie avec certains champs modifiés (utile pour la modification).
  Cours copyWith({int? id, String? code, String? nom, int? couleur}) {
    return Cours(
      id: id ?? this.id,
      code: code ?? this.code,
      nom: nom ?? this.nom,
      couleur: couleur ?? this.couleur,
    );
  }
}