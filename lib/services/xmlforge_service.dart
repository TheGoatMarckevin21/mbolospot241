import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../models/structure.dart';

/// Service gérant la connexion TCP au SGBD personnalisé XMLForge
class XmlForgeService {
  // Types de messages du protocole binaire
  static const int MSG_AUTH = 1;
  static const int MSG_QUERY = 2;
  static const int MSG_RESPONSE = 3;
  static const int MSG_ERROR = 4;
  static const int MSG_CLOSE = 9;

  /// Mode présentation : si activé, simule les données sans chercher à joindre le serveur.
  bool useMockData = false;

  Socket? _socket;
  String? _sessionToken;
  
  // Buffer pour réassembler les paquets TCP fragmentés
  final List<int> _buffer = [];
  Completer<dynamic>? _pendingCompleter;

  // --------------------------------------------------------
  // MOCK DATA (Pour la présentation)
  // --------------------------------------------------------
  final List<Structure> _mockStructures = [
    Structure(
      id: '1',
      nom: 'Radisson Blu Okoumé Palace',
      categorie: 'Hôtel',
      quartier: 'Sablière',
      prixMoyen: 150000.0,
      description: 'Hôtel de luxe offrant une vue magnifique sur l\'océan et un service haut de gamme.',
      photoPrincipale: 'https://via.placeholder.com/400x200.png?text=Radisson+Blu',
      gestionnaireId: 'gest1',
    ),
    Structure(
      id: '2',
      nom: 'Life by Mayena',
      categorie: 'Restaurant',
      quartier: 'Louis',
      prixMoyen: 35000.0,
      description: 'Cuisine gastronomique raffinée dans une ambiance feutrée, le cœur battant de Libreville.',
      photoPrincipale: 'https://via.placeholder.com/400x200.png?text=Life+by+Mayena',
      gestionnaireId: 'gest2',
    ),
    Structure(
      id: '3',
      nom: 'Le Bateau Ivre',
      categorie: 'Restaurant',
      quartier: 'Glass',
      prixMoyen: 25000.0,
      description: 'Spécialités de fruits de mer et grillades dans un cadre détendu.',
      photoPrincipale: 'https://via.placeholder.com/400x200.png?text=Bateau+Ivre',
      gestionnaireId: 'gest3',
    ),
    Structure(
      id: '4',
      nom: 'No Stress Bar',
      categorie: 'Bar',
      quartier: 'Charbonnages',
      prixMoyen: 10000.0,
      description: 'Lounge bar chaleureux pour se détendre après le travail avec de bons cocktails.',
      photoPrincipale: 'https://via.placeholder.com/400x200.png?text=No+Stress',
      gestionnaireId: 'gest4',
    ),
    Structure(
      id: '5',
      nom: 'Stade de l\'Amitié (Terrains annexes)',
      categorie: 'Aire de jeu',
      quartier: 'Angondjé',
      prixMoyen: 5000.0,
      description: 'Complexes sportifs pour le football et basketball, ouvert aux locations horaires.',
      photoPrincipale: 'https://via.placeholder.com/400x200.png?text=Stade+Amitie',
      gestionnaireId: 'gest5',
    ),
    Structure(
      id: '6',
      nom: 'Gymfit Libreville',
      categorie: 'Salle de sport',
      quartier: 'Sablière',
      prixMoyen: 45000.0,
      description: 'Salle de fitness moderne et équipée avec des coachs professionnels.',
      photoPrincipale: 'https://via.placeholder.com/400x200.png?text=Gymfit',
      gestionnaireId: 'gest6',
    ),
  ];

  // --------------------------------------------------------
  // MÉTHODES RÉSEAU
  // --------------------------------------------------------

  /// Connecte le client au serveur XMLForge et gère l'authentification.
  Future<void> connect(String host, String username, String password) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 800)); // Simulation de latence
      _sessionToken = 'mock_token_12345';
      print("🔌 [MOCK] Connecté à XMLForge (Mode Démo)");
      return;
    }

    try {
      _socket = await Socket.connect(host, 3307);
      _socket!.listen(_handleIncomingData, onDone: disconnect, onError: (e) => disconnect());

      // 1. Envoi du message d'authentification
      final authResponse = await _sendFrameAndWait(MSG_AUTH, {
        'username': username,
        'password': password,
      });

      // 2. Traitement de la réponse d'authentification
      if (authResponse['status'] == 0 && authResponse['session_token'] != null) {
        _sessionToken = authResponse['session_token'];
        print("✅ Authentification XMLForge réussie. Token: $_sessionToken");
        
        // 3. Sélection de la base de données MboloSpot241
        await query('USE MboloSpot241;');
        print("📂 Base de données MboloSpot241 sélectionnée.");
      } else {
        throw Exception("Échec de l'authentification : ${authResponse['message']}");
      }
    } catch (e) {
      throw Exception("Erreur de connexion au serveur XMLForge (port 3307): $e");
    }
  }

  /// Exécute une requête SQL-like sur le SGBD XMLForge.
  Future<dynamic> query(String queryString) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      // Petit mock de requête SELECT
      if (queryString.toUpperCase().contains('SELECT') && queryString.toUpperCase().contains('STRUCTURE')) {
        return _mockStructures.map((s) => {
          'id': s.id,
          'nom': s.nom,
          'categorie': s.categorie,
          'quartier': s.quartier,
          'prixMoyen': s.prixMoyen,
          'description': s.description,
          'photoPrincipale': s.photoPrincipale,
          'gestionnaireId': s.gestionnaireId,
        }).toList();
      }
      return {'status': 0, 'message': 'Mock query executée'};
    }

    if (_sessionToken == null) {
      throw Exception("Non authentifié sur XMLForge. Veuillez vous connecter.");
    }

    return _sendFrameAndWait(MSG_QUERY, {
      'session_token': _sessionToken,
      'query': queryString,
    });
  }

  /// Envoie une trame et attend la réponse asynchrone (ping-pong).
  Future<dynamic> _sendFrameAndWait(int type, Map<String, dynamic> payload) {
    if (_socket == null) throw Exception("Socket non connecté.");
    if (_pendingCompleter != null) {
      throw Exception("Une requête est déjà en attente de réponse.");
    }

    _pendingCompleter = Completer<dynamic>();
    _sendFrame(type, payload);
    return _pendingCompleter!.future;
  }

  /// Construit et envoie la trame binaire sur le socket TCP.
  void _sendFrame(int type, Map<String, dynamic> payload) {
    final String jsonString = jsonEncode(payload);
    final List<int> payloadBytes = utf8.encode(jsonString);
    final int length = payloadBytes.length;

    // Header : [type: 1 octet] + [length: uint32 big-endian (4 octets)] = 5 octets
    final ByteData header = ByteData(5);
    header.setUint8(0, type);
    header.setUint32(1, length, Endian.big);

    _socket!.add(header.buffer.asUint8List());
    _socket!.add(payloadBytes);
  }

  /// Gère les paquets entrants du flux TCP (peut recevoir les données en plusieurs fragments).
  void _handleIncomingData(List<int> data) {
    _buffer.addAll(data);

    // Tant que le buffer contient au moins un en-tête complet (5 octets)
    while (_buffer.length >= 5) {
      final int type = _buffer[0];
      
      // Lecture de la taille (4 octets en big-endian) manuellement via des opérations bit à bit
      final int length = (_buffer[1] << 24) | (_buffer[2] << 16) | (_buffer[3] << 8) | _buffer[4];

      if (_buffer.length >= 5 + length) {
        // La trame complète est arrivée
        final payloadBytes = _buffer.sublist(5, 5 + length);
        final String jsonString = utf8.decode(payloadBytes);
        final dynamic decodedData = jsonDecode(jsonString);

        // Nettoyage de la trame lue du buffer
        _buffer.removeRange(0, 5 + length);

        if (_pendingCompleter != null) {
          if (type == MSG_ERROR) {
            _pendingCompleter!.completeError(Exception("Erreur SGBD: $decodedData"));
          } else {
            _pendingCompleter!.complete(decodedData);
          }
          _pendingCompleter = null; // Libère le verrou pour la prochaine requête
        }
      } else {
        // Paquet fragmenté, on attend le reste des données du flux
        break;
      }
    }
  }

  /// Ferme la connexion proprement
  void disconnect() {
    if (_socket != null) {
      try {
        _sendFrame(MSG_CLOSE, {});
      } catch (_) {}
      _socket!.close();
      _socket = null;
    }
    _sessionToken = null;
    if (_pendingCompleter != null && !_pendingCompleter!.isCompleted) {
      _pendingCompleter!.completeError(Exception("Connexion interrompue brutalement."));
      _pendingCompleter = null;
    }
    print("🔴 Déconnecté du serveur XMLForge.");
  }

  /// Pour la démo, voici une méthode utilitaire exposant la liste des mock.
  Future<List<Structure>> getStructuresMock() async {
    final response = await query('SELECT * FROM STRUCTURES;');
    return (response as List).map((e) => Structure.fromJson(e)).toList();
  }
}
