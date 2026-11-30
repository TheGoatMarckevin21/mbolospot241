import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Service TCP pour dialoguer avec XMLForge (Port 3307)
class XmlForgeService {
  static const int MSG_AUTH = 1;
  static const int MSG_QUERY = 2;
  static const int MSG_RESPONSE = 3;
  static const int MSG_ERROR = 4;
  static const int MSG_CLOSE = 9;

  Socket? _socket;
  String? _sessionToken;
  
  final List<int> _buffer = [];
  Completer<dynamic>? _pendingCompleter;

  /// Connexion et authentification TCP + Sélection de la base
  Future<void> connect(String host, String username, String password) async {
    try {
      _socket = await Socket.connect(host, 3307, timeout: const Duration(seconds: 5));
      _socket!.listen(_handleData, onDone: disconnect, onError: (_) => disconnect());

      // 1. Authentification TCP avec la base MboloSpot241 directement dans le payload
      final authRes = await _sendAndWait(MSG_AUTH, {
        'username': username, 
        'password': password,
        'database': 'MboloSpot241'
      });
      
      if (authRes['status'] == 0 && authRes['session_token'] != null) {
        _sessionToken = authRes['session_token'];
        // 2. Double sécurité : envoi de la commande USE
        try {
          await query('USE MboloSpot241;');
        } catch (_) {}
        print("✅ Connecté et base sélectionnée avec succès !");
      } else {
        throw Exception("Échec de connexion : ${authRes['message']}");
      }
    } catch (e) {
      throw Exception("Erreur TCP / Auth : $e");
    }
  }

  /// Exécution d'une requête SQL stricte sur XMLForge
  Future<dynamic> query(String sql) async {
    if (_sessionToken == null) {
      throw Exception("Non authentifié sur XMLForge. Jalon de session absent.");
    }
    return _sendAndWait(MSG_QUERY, {'session_token': _sessionToken, 'query': sql});
  }

  Future<dynamic> _sendAndWait(int type, Map<String, dynamic> payload) {
    if (_socket == null) throw Exception("Socket non connecté.");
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
    print("🔴 Déconnecté du serveur XMLForge.");
  }
}
