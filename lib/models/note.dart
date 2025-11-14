class Note {
  final int? id;
  final String libelle;
  final String description;
  bool isFavoris;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int userId; 

  // Constructeur principal avec id
  Note({
    this.id,
    required this.libelle,
    this.description = '',
    this.isFavoris = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.userId,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Constructeur sans id
  Note.sansId({
    required this.libelle,
    this.description = '',
    this.isFavoris = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.userId,
  })  : id = null,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Conversion en Map pour l'insertion dans la base de données
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'libelle': libelle,
      'description': description,
      'isFavoris': isFavoris ? 1 : 0, 
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'user_id': userId,
    };
  }

  // Conversion d'un Map vers un objet Note
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      libelle: map['libelle'],
      description: map['description'] ?? '',
      isFavoris: (map['isFavoris'] ?? 0) == 1,
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] ?? '') ?? DateTime.now(),
      userId: map['user_id'],
    );
  }

  // Pour afficher facilement l'objet
  @override
  String toString() {
    return 'Note(id: $id, libelle: $libelle, description: $description, isFavoris: $isFavoris, userId: $userId, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  // (Optionnel) Méthode pratique pour créer une copie modifiée de la note
  Note copyWith({
    int? id,
    String? libelle,
    String? description,
    bool? isFavoris,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? userId,
  }) {
    return Note(
      id: id ?? this.id,
      libelle: libelle ?? this.libelle,
      description: description ?? this.description,
      isFavoris: isFavoris ?? this.isFavoris,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
    );
  }
}
