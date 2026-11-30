
class Utilisateur {
  final String id;
  final String nom;
  final String email;
  final String role;

  Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
  });

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'] as String,
      nom: json['nom'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
    );
  }
}
