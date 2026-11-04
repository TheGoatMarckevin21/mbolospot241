import 'dart:convert';
import 'package:crypto/crypto.dart';

import '../models/structure.dart';
import '../models/utilisateur.dart';
import '../models/commentaire.dart';
import '../models/media_menu.dart';
import '../services/xmlforge_service.dart';

/// Contrôleur principal de l'application MboloSpot241 (Architecture MVC).
/// Fait le pont entre les vues (UI) et le service de base de données XmlForge.
class MboloSpotController {
  final XmlForgeService _dbService;
  

  Utilisateur? utilisateurConnecte;

  MboloSpotController(this._dbService);

  // --------------------------------------------------------
  // SÉCURITÉ ET UTILITAIRES
  // --------------------------------------------------------

  /// Protège contre les injections SQL sur XMLForge.
  /// Double les apostrophes pour échapper les chaînes de caractères.
  String nettoyerSql(String input) {
    return input.replaceAll("'", "''");
  }

  /// Hache un mot de passe en SHA-256 pour un stockage et une comparaison sécurisés.
  String hacherMotDePasse(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // --------------------------------------------------------
  // MÉTHODES MÉTIER
  // --------------------------------------------------------

  /// 1. Cherche des structures selon plusieurs critères (Quartier, Catégorie, Budget).
  Future<List<Structure>> chercherStructures({
    String? quartier,
    String? categorie,
    int? budgetMax,
  }) async {
    // XMLForge refuse le format "WHERE 1=1 AND...".
    // Nous devons construire le WHERE dynamiquement.
    String sql = "SELECT * FROM structures";
    List<String> conditions = [];

    if (quartier != null && quartier.isNotEmpty) {
      conditions.add("quartier = '${nettoyerSql(quartier)}'");
    }
    if (categorie != null && categorie.isNotEmpty) {
      conditions.add("categorie = '${nettoyerSql(categorie)}'");
    }
    if (budgetMax != null) {
      conditions.add("prixMoyen <= $budgetMax");
    }

    if (conditions.isNotEmpty) {
      sql += " WHERE " + conditions.join(" AND ");
    }

    // Exécution de la requête via le service TCP
    try {
      final reponse = await _dbService.query(sql);

      // XMLForge renvoie { "status": 2, "result": { "rows": [...] } }
      if (reponse != null && reponse['result'] != null && reponse['result']['rows'] != null) {
        final rows = reponse['result']['rows'] as List;
        return rows.map((json) => Structure.fromJson(json as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      print("❌ Erreur SQL chercherStructures: $e");
      throw Exception("Erreur de récupération des données: $e");
    }
    return [];
  }

  /// 2. Ajoute une nouvelle structure (Hôtel, Restaurant...). 
  /// Réservé uniquement aux SUPER_ADMIN.
  Future<void> ajouterStructure({
    required String nom,
    required String categorie,
    required String quartier,
    required double prixMoyen,
    required String description,
    required String photoPrincipale,
    required String gestionnaireId,
  }) async {
    // Vérification stricte des droits (RBAC)
    if (utilisateurConnecte?.role != 'SUPER_ADMIN') {
      throw Exception("Accès refusé : Seul un SUPER_ADMIN peut ajouter une structure.");
    }

    // Génération d'un ID unique simple (timestamp)
    final id = DateTime.now().millisecondsSinceEpoch.toString();

    // Construction de la requête INSERT (chaque champ texte est sécurisé)
    final sql = """
      INSERT INTO structures (id, nom, categorie, quartier, prixMoyen, description, photoPrincipale, gestionnaireId) 
      VALUES (
        '$id', 
        '${nettoyerSql(nom)}', 
        '${nettoyerSql(categorie)}', 
        '${nettoyerSql(quartier)}', 
        $prixMoyen, 
        '${nettoyerSql(description)}', 
        '${nettoyerSql(photoPrincipale)}', 
        '${nettoyerSql(gestionnaireId)}'
      );
    """;

    await _dbService.query(sql);
  }

  /// 3. Ajoute un plat au menu ou une chambre pour une structure donnée.
  /// Vérifie que l'utilisateur est bien le gestionnaire assigné à cette structure.
  Future<void> ajouterMenuOuChambre({
    required Structure structure,
    required String titre,
    required double prix,
    required String photoUrl,
  }) async {
    // Vérification de la propriété
    if (utilisateurConnecte == null || utilisateurConnecte!.id != structure.gestionnaireId) {
      throw Exception("Accès refusé : Vous n'êtes pas le gestionnaire de cet établissement.");
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();

    final sql = """
      INSERT INTO MediaMenu (id, structureId, titre, prix, photoUrl) 
      VALUES (
        '$id', 
        '${nettoyerSql(structure.id)}', 
        '${nettoyerSql(titre)}', 
        $prix, 
        '${nettoyerSql(photoUrl)}'
      );
    """;

    await _dbService.query(sql);
  }

  Future<void> posterCommentaire({
    required String structureId,
    required String clientNom,
    required double note,
    required String message,
  }) async {

    if (note < 1 || note > 5) {
      throw Exception("Erreur : La note doit obligatoirement être comprise entre 1 et 5.");
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();

    final sql = """
      INSERT INTO Commentaire (id, structureId, clientNom, note, message) 
      VALUES (
        '$id', 
        '${nettoyerSql(structureId)}', 
        '${nettoyerSql(clientNom)}', 
        $note, 
        '${nettoyerSql(message)}'
      );
    """;

    await _dbService.query(sql);
  }


  Future<List<Commentaire>> getCommentaires(String structureId) async {
    final sql = "SELECT * FROM Commentaire WHERE structureId = '${nettoyerSql(structureId)}' ORDER BY id DESC";
    try {
      final reponse = await _dbService.query(sql);
      if (reponse != null && reponse['result'] != null && reponse['result']['rows'] != null) {
        final rows = reponse['result']['rows'] as List;
        return rows.map((json) => Commentaire.fromJson(json as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      print("❌ Erreur SQL getCommentaires: $e");
    }
    return [];
  }

  /// 6. Récupère la liste des menus/chambres/médias d'une structure donnée.
  Future<List<MediaMenu>> getMediaMenus(String structureId) async {
    final sql = "SELECT * FROM MediaMenu WHERE structureId = '${nettoyerSql(structureId)}'";
    try {
      final reponse = await _dbService.query(sql);
      if (reponse != null && reponse['result'] != null && reponse['result']['rows'] != null) {
        final rows = reponse['result']['rows'] as List;
        return rows.map((json) => MediaMenu.fromJson(json as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      print("❌ Erreur SQL getMediaMenus: $e");
    }
    return [];
  }


  Future<void> supprimerStructure(String id) async {
    if (utilisateurConnecte?.role != 'SUPER_ADMIN') {
      throw Exception("Accès refusé.");
    }

    final sql = "DELETE FROM structures WHERE id = '${nettoyerSql(id)}';";
    await _dbService.query(sql);
  }
}
