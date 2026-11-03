/// Représente un avis laissé par un client sur une [Structure].
class Commentaire {
  final String id;
  final String structureId;
  final String clientNom;
  final double note;
  final String message;

  Commentaire({
    required this.id,
    required this.structureId,
    required this.clientNom,
    required this.note,
    required this.message,
  });

  /// Convertit un dictionnaire de type clé/valeur (JSON) en un objet [Commentaire].
  factory Commentaire.fromJson(Map<String, dynamic> json) {
    return Commentaire(
      id: json['id'] as String,
      structureId: json['structureId'] as String,
      clientNom: json['clientNom'] as String,
      note: (json['note'] as num).toDouble(),
      message: json['message'] as String,
    );
  }
}
