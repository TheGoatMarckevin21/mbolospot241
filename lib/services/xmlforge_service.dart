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

  /// Étape 1 : Connexion et Authentification TCP
  Future<void> connect(String host, String username, String password) async {
    _socket = await Socket.connect(host, 3307);
    _socket!.listen(_handleData, onDone: disconnect, onError: (_) => disconnect());

    // Envoi des identifiants au format binaire
    final authRes = await _sendAndWait(MSG_AUTH, {'username': username, 'password': password});
    
    if (authRes['status'] == 0 && authRes['session_token'] != null) {
      _sessionToken = authRes['session_token'];
      // Sélection de la base de données
      await query('USE MboloSpot241;');
    } else {
      throw Exception("Échec de connexion : ${authRes['message']}");
    }
  }

  /// Étape 2 : Envoi d'une requête SQL
  Future<dynamic> query(String sql) async {
    if (_sessionToken == null) throw Exception("Non authentifié.");
    return _sendAndWait(MSG_QUERY, {'session_token': _sessionToken, 'query': sql});
  }

  /// Construction de la trame binaire [1 octet type][4 octets taille big-endian][contenu JSON]
  Future<dynamic> _sendAndWait(int type, Map<String, dynamic> payload) {
    _pendingCompleter = Completer<dynamic>();
    
    final bodyBytes = utf8.encode(jsonEncode(payload));
    final header = ByteData(5);
    header.setUint8(0, type);
    header.setUint32(1, bodyBytes.length, Endian.big);

    _socket!.add(header.buffer.asUint8List());
    _socket!.add(bodyBytes);

    return _pendingCompleter!.future;
  }

  /// Lecture et réassemblage des paquets TCP entrants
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
