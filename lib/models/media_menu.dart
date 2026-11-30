
class MediaMenu {
  final String id;
  final String structureId;
  final String titre;
  final double prix;
  final String photoUrl;

  MediaMenu({
    required this.id,
    required this.structureId,
    required this.titre,
    required this.prix,
    required this.photoUrl,
  });


  factory MediaMenu.fromJson(Map<String, dynamic> json) {
    return MediaMenu(
      id: json['id'] as String,
      structureId: json['structureId'] as String,
      titre: json['titre'] as String,
      prix: (json['prix'] as num).toDouble(),
      photoUrl: json['photoUrl'] as String,
    );
  }
}
