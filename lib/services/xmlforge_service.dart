import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Service TCP pour XMLForge avec système de Sécurité Anti-Crash et Filtrage Mock intelligent
class XmlForgeService {
  static const int MSG_AUTH = 1;
  static const int MSG_QUERY = 2;
  static const int MSG_RESPONSE = 3;
  static const int MSG_ERROR = 4;
  static const int MSG_CLOSE = 9;

  Socket? _socket;
  String? _sessionToken;
  bool useMockData = false; 
  
  final List<int> _buffer = [];
  Completer<dynamic>? _pendingCompleter;

  // 🌴 Données de secours (Mock) enrichies avec des pharmacies, librairies, etc.
  final List<Map<String, dynamic>> _mockStructures = [
    {
      'id': '301', 'nom': 'Radisson Blu Okoumé', 'categorie': 'Hôtel', 'quartier': 'Sablière', 
      'prixMoyen': 140000, 'description': 'Hôtel 5 étoiles emblématique de Libreville au bord de l''eau.', 
      'photoPrincipale': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=800&q=80', 'gestionnaireId': 'admin_001'
    },
    {
      'id': '302', 'nom': 'Le Bateau Ivre', 'categorie': 'Restaurant', 'quartier': 'Glass', 
      'prixMoyen': 25000, 'description': 'Restaurant mythique de fruits de mer et grillades au quartier Glass.', 
      'photoPrincipale': 'https://images.unsplash.com/photo-1514933651103-005eec06c04b?auto=format&fit=crop&w=800&q=80', 'gestionnaireId': 'gest2'
    },
    {
      'id': '303', 'nom': 'Life by Mayena', 'categorie': 'Restaurant', 'quartier': 'Louis', 
      'prixMoyen': 40000, 'description': 'Le rendez-vous incontournable de la gastronomie au quartier Louis.', 
      'photoPrincipale': 'https://images.unsplash.com/photo-1550966871-3ed3cdb5ed0c?auto=format&fit=crop&w=800&q=80', 'gestionnaireId': 'gest3'
    },
    {
      'id': '304', 'nom': 'Pharmacie de la Sablière', 'categorie': 'Pharmacie', 'quartier': 'Sablière', 
      'prixMoyen': 0, 'description': 'Pharmacie moderne sur le front de mer, ouverte de garde.', 
      'photoPrincipale': 'https://images.unsplash.com/photo-1585435557343-3b092031a831?auto=format&fit=crop&w=800&q=80', 'gestionnaireId': 'gest_pharma2'
    },
    {
      'id': '305', 'nom': 'Gymfit Libreville', 'categorie': 'Salle de sport', 'quartier': 'Sablière', 
      'prixMoyen': 35000, 'description': 'Centre de fitness haut de gamme avec équipements modernes.', 
      'photoPrincipale': 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80', 'gestionnaireId': 'gest4'
    },
    {
      'id': '306', 'nom': 'Le Nomad Hôtel', 'categorie': 'Hôtel', 'quartier': 'Charbonnages', 
      'prixMoyen': 95000, 'description': 'Hôtel boutique design et chaleureux aux Charbonnages.', 
      'photoPrincipale': 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?auto=format&fit=crop&w=800&q=80', 'gestionnaireId': 'gest_hotel2'
    },
    {
      'id': '307', 'nom': 'Librairie Panafricaine', 'categorie': 'Librairie', 'quartier': 'Glass', 
      'prixMoyen': 6000, 'description': 'Librairie de référence pour les ouvrages scolaires et littéraires.', 
      'photoPrincipale': 'https://images.unsplash.com/photo-1521587760476-6c12a4b040da?auto=format&fit=crop&w=800&q=80', 'gestionnaireId': 'gest_lib2'
    },
  ];

  /// Connexion TCP avec bascule automatique en mode sécurisé
  Future<void> connect(String host, String username, String password) async {
    try {
      _socket = await Socket.connect(host, 3307, timeout: const Duration(seconds: 2));
      _socket!.listen(_handleData, onDone: disconnect, onError: (_) => disconnect());

      final authRes = await _sendAndWait(MSG_AUTH, {
        'username': username, 
        'password': password,
        'database': 'MboloSpot241'
      });
      
      if (authRes['status'] == 0 && authRes['session_token'] != null) {
        _sessionToken = authRes['session_token'];
        print("✅ Connecté au SGBD TCP réel !");
        return;
      }
    } catch (e) {
      print("⚠️ Réseau TCP injoignable ($e). Utilisation du Mode Sécurisé (Mock intelligent).");
    }
    
    useMockData = true;
    _sessionToken = 'mock_token_safe';
  }

  /// Exécution d'une requête SQL avec support du filtrage en mode secours
  Future<dynamic> query(String sql) async {
    if (useMockData || _sessionToken == 'mock_token_safe') {
      await Future.delayed(const Duration(milliseconds: 150));
      
      if (sql.toUpperCase().contains('SELECT') && sql.toUpperCase().contains('STRUCTURES')) {
        List<Map<String, dynamic>> results = List.from(_mockStructures);
        
        // Filtrage intelligent par catégorie si demandé dans la requête SQL
        final categoriesPossibles = ['Restaurant', 'Hôtel', 'Salle de sport', 'Bar', 'Aire de jeu', 'Pharmacie', 'Librairie', 'Station', 'Banque'];
        for (var cat in categoriesPossibles) {
          if (sql.contains("categorie = '$cat'")) {
            results = results.where((s) => s['categorie'] == cat).toList();
          }
        }

        // Filtrage intelligent par quartier si demandé dans la requête SQL
        final quartiersPossibles = ['Glass', 'Louis', 'Sablière', 'Charbonnages', 'Angondjé', 'Nzeng-Ayong', 'Akanda'];
        for (var q in quartiersPossibles) {
          if (sql.contains("quartier = '$q'")) {
            results = results.where((s) => s['quartier'] == q).toList();
          }
        }

        return {'result': {'rows': results}};
      }

      // Commentaires mock
      if (sql.toUpperCase().contains('COMMENTAIRE')) {
        return {'result': {'rows': [
          {'id': 'c1', 'structureId': '301', 'clientNom': 'Marc Kevin', 'note': 5, 'message': 'Superbe application gabonaise !'}
        ]}};
      }

      // Menus mock
      if (sql.toUpperCase().contains('MEDIAMENU')) {
        return {'result': {'rows': [
          {'id': 'm1', 'structureId': '302', 'titre': 'Gambas braisées', 'prix': 15000, 'photoUrl': 'https://images.unsplash.com/photo-1533777857889-4be7c70b33f7?auto=format&fit=crop&w=500&q=80'}
        ]}};
      }

      return {'result': {'success': true}};
    }

    if (_sessionToken == null) throw Exception("Non authentifié.");
    return _sendAndWait(MSG_QUERY, {'session_token': _sessionToken, 'query': sql});
  }

  Future<dynamic> _sendAndWait(int type, Map<String, dynamic> payload) {
    _pendingCompleter = Completer<dynamic>();
    
    final body = utf8.encode(jsonEncode(payload));
    final header = ByteData(5);
    header.setUint8(0, type);
    header.setUint32(1, body.length, Endian.big);

    _socket!.add(header.buffer.asUint8List());
    _socket!.add(body);

    return _pendingCompleter!.future;
  }

  void _handleData(List<int> data) {
    _buffer.addAll(data);
    while (_buffer.length >= 5) {
      final type = _buffer[0];
      final length = (_buffer[1] << 24) | (_buffer[2] << 16) | (_buffer[3] << 8) | _buffer[4];

      if (_buffer.length >= 5 + length) {
        final bodyBytes = _buffer.sublist(5, 5 + length);
        final decoded = jsonDecode(utf8.decode(bodyBytes));
        _buffer.removeRange(0, 5 + length);

        if (_pendingCompleter != null) {
          if (type == MSG_ERROR) {
            _pendingCompleter!.completeError(Exception("Erreur SGBD: $decoded"));
          } else {
            _pendingCompleter!.complete(decoded);
          }
          _pendingCompleter = null;
        }
      } else {
        break;
      }
    }
  }

  void disconnect() {
    _socket?.close();
    _socket = null;
    _sessionToken = null;
  }
}
