/// Représente un établissement (Restaurant, Hôtel, Bar, Salle de sport, Aire de jeu) au Gabon.
class Structure {
  final String id;
  final String nom;
  final String categorie;
  final String quartier; // Ex: Glass, Louis, Sablière, Charbonnages, Angondjé
  final double prixMoyen;
  final String description;
  final String photoPrincipale;
  final String gestionnaireId;

  Structure({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.quartier,
    required this.prixMoyen,
    required this.description,
    required this.photoPrincipale,
    required this.gestionnaireId,
  });

  /// Convertit un dictionnaire de type clé/valeur (JSON) en un objet [Structure].
  factory Structure.fromJson(Map<String, dynamic> json) {
    return Structure(
      id: json['id'].toString(),
      nom: json['nom']?.toString() ?? '',
      categorie: json['categorie']?.toString() ?? '',
      quartier: json['quartier']?.toString() ?? '',
      prixMoyen: (json['prixMoyen'] as num?)?.toDouble() ?? 0.0,
      description: json['description']?.toString() ?? '',
      photoPrincipale: json['photoPrincipale']?.toString() ?? '',
      gestionnaireId: json['gestionnaireId']?.toString() ?? '',
    );
  }
}
