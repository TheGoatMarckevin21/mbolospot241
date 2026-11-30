import 'dart:convert';
import 'package:crypto/crypto.dart';

import '../models/structure.dart';
import '../models/utilisateur.dart';
import '../models/commentaire.dart';
import '../models/media_menu.dart';
import '../services/xmlforge_service.dart';

/// Contrôleur MVC : Fait le pont entre les Vues (UI) et le service de base de données.
class MboloSpotController {
  final XmlForgeService _dbService;
  Utilisateur? utilisateurConnecte;

  MboloSpotController(this._dbService);





  String nettoyerSql(String input) => input.replaceAll("'", "''");


  String hacherMotDePasse(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  Future<List<Structure>> chercherStructures({String? quartier, String? categorie, int? budgetMax}) async {
    String sql = "SELECT * FROM structures";
    List<String> conditions = [];

    if (quartier != null && quartier != 'Tous' && quartier.isNotEmpty) {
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

    final reponse = await _dbService.query(sql);
    if (reponse != null && reponse['result'] != null && reponse['result']['rows'] != null) {
      final rows = reponse['result']['rows'] as List;
      return rows.map((json) => Structure.fromJson(json as Map<String, dynamic>)).toList();
    }
    return [];
  }


  Future<void> ajouterStructure({
    required String nom,
    required String categorie,
    required String quartier,
    required double prixMoyen,
    required String description,
    required String photoPrincipale,
    required String gestionnaireId,
  }) async {
    if (utilisateurConnecte?.role != 'SUPER_ADMIN') {
      throw Exception("Accès refusé : Réservé au Super Admin.");
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final sql = """
      INSERT INTO structures (id, nom, categorie, quartier, prixMoyen, description, photoPrincipale, gestionnaireId) 
      VALUES ('$id', '${nettoyerSql(nom)}', '${nettoyerSql(categorie)}', '${nettoyerSql(quartier)}', $prixMoyen, '${nettoyerSql(description)}', '${nettoyerSql(photoPrincipale)}', '${nettoyerSql(gestionnaireId)}');
    """;

    await _dbService.query(sql);
  }


  Future<void> ajouterMenuOuChambre({
    required Structure structure,
    required String titre,
    required double prix,
    required String photoUrl,
  }) async {
    if (utilisateurConnecte == null || utilisateurConnecte!.id != structure.gestionnaireId) {
      throw Exception("Accès refusé : Vous n'êtes pas le gestionnaire de cet établissement.");
    }

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final sql = """
      INSERT INTO MediaMenu (id, structureId, titre, prix, photoUrl) 
      VALUES ('$id', '${nettoyerSql(structure.id)}', '${nettoyerSql(titre)}', $prix, '${nettoyerSql(photoUrl)}');
    """;

    await _dbService.query(sql);
  }

  /// 4. Poster un commentaire (Note entre 1 et 5)
  Future<void> posterCommentaire({
    required String structureId,
    required String clientNom,
    required double note,
    required String message,
  }) async {
    if (note < 1 || note > 5) throw Exception("La note doit être entre 1 et 5.");

    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final sql = """
      INSERT INTO Commentaire (id, structureId, clientNom, note, message) 
      VALUES ('$id', '${nettoyerSql(structureId)}', '${nettoyerSql(clientNom)}', $note, '${nettoyerSql(message)}');
    """;

    await _dbService.query(sql);
  }




  /// 5. Récupérer les commentaires d'une structure
  Future<List<Commentaire>> getCommentaires(String structureId) async {
    final sql = "SELECT * FROM Commentaire WHERE structureId = '${nettoyerSql(structureId)}' ORDER BY id DESC";
    final reponse = await _dbService.query(sql);
    if (reponse != null && reponse['result'] != null && reponse['result']['rows'] != null) {
      final rows = reponse['result']['rows'] as List;
      return rows.map((json) => Commentaire.fromJson(json as Map<String, dynamic>)).toList();
    }
    return [];
  }

  /// 6. Récupérer les menus d'une structure
  Future<List<MediaMenu>> getMediaMenus(String structureId) async {
    final sql = "SELECT * FROM MediaMenu WHERE structureId = '${nettoyerSql(structureId)}'";
    final reponse = await _dbService.query(sql);
    if (reponse != null && reponse['result'] != null && reponse['result']['rows'] != null) {
      final rows = reponse['result']['rows'] as List;
      return rows.map((json) => MediaMenu.fromJson(json as Map<String, dynamic>)).toList();
    }
    return [];
  }
}
