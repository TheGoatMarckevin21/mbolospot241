/// Représente un utilisateur de l'application MboloSpot241.
class Utilisateur {
  final String id;
  final String nom;
  final String email;
  /// Le rôle de l'utilisateur. Valeurs possibles : 'SUPER_ADMIN', 'GESTIONNAIRE', 'CLIENT'.
  final String role;

  Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
  });

  /// Convertit un dictionnaire de type clé/valeur (JSON) en un objet [Utilisateur].
  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'] as String,
      nom: json['nom'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
    );
  }
}
