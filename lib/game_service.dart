import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GameService {
  static String get _serverIp => dotenv.env['SERVER_IP'] ?? '';
  static String get _serverPort => dotenv.env['SERVER_PORT'] ?? '3000';

  static String get httpBase => 'http://$_serverIp:$_serverPort';
  static String get wsBase => 'ws://$_serverIp:$_serverPort';

  static final GameService _instance = GameService._internal();
  factory GameService() => _instance;
  GameService._internal();

  WebSocketChannel? _channel;
  final StreamController<Map<String, dynamic>> _streamController =
      StreamController.broadcast();

  String? roomId;
  String? playerId;
  String? username;
  bool isHost = false;

  List<Map<String, dynamic>>? lastLeaderboard;

  Stream<Map<String, dynamic>> get events => _streamController.stream;

  Future<String> fetchRoomId() async {
    final res = await http.get(Uri.parse('$httpBase/room-id'));
    final data = jsonDecode(res.body);
    return data['roomId'].toString();
  }

  Future<Map<String, dynamic>> createRoom(String uname) async {
    final res = await http.post(
      Uri.parse('$httpBase/create-room'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': uname}),
    );
    final data = jsonDecode(res.body);

    if (res.statusCode == 200 || res.statusCode == 201) {
      roomId = data['roomId'].toString();
      playerId = data['playerId'];
      username = uname;
      isHost = true;
      return data;
    }
    throw Exception(data['error'] ?? 'Gagal membuat room');
  }

  Future<Map<String, dynamic>> joinRoom(String uname, String rId) async {
    final res = await http.post(
      Uri.parse('$httpBase/join-room'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': uname, 'roomId': rId}),
    );
    final data = jsonDecode(res.body);

    if (res.statusCode == 200) {
      roomId = rId;
      playerId = data['playerId'];
      username = uname;
      isHost = false;
      return data;
    }
    throw Exception(data['error'] ?? 'Gagal join room');
  }

  void connectWs() {
    _channel?.sink.close();
    _channel = WebSocketChannel.connect(Uri.parse(wsBase));

    _channel!.stream.listen(
      (raw) {
        try {
          final msg = jsonDecode(raw) as Map<String, dynamic>;

          if (msg['type'] == 'GAME_OVER') {
            lastLeaderboard =
                List<Map<String, dynamic>>.from(msg['leaderboard'] ?? []);
          }

          _streamController.add(msg);
        } catch (_) {}
      },
      onDone: () {
        _streamController.add({'type': 'WS_DISCONNECTED'});
      },
      onError: (_) {
        _streamController.add({'type': 'WS_ERROR'});
      },
    );

    _send({
      'type': 'JOIN_ROOM',
      'roomId': roomId,
      'playerId': playerId,
      'username': username,
    });
  }

  void _send(Map<String, dynamic> data) {
    if (_channel != null) {
      _channel!.sink.add(jsonEncode(data));
    }
  }

  void sendStartGame() {
    _send({'type': 'START_GAME', 'roomId': roomId, 'playerId': playerId});
  }

  void sendScoreUpdate(int score) {
    _send({
      'type': 'SCORE_UPDATE',
      'roomId': roomId,
      'playerId': playerId,
      'score': score,
    });
  }

  void sendGameOver(int score) {
    _send({
      'type': 'PLAYER_GAME_OVER',
      'roomId': roomId,
      'playerId': playerId,
      'score': score,
    });
  }

  void sendResetRoom() {
    _send({'type': 'RESET_ROOM', 'roomId': roomId, 'playerId': playerId});
  }

  void sendLeaveRoom() {
    _send({'type': 'LEAVE_ROOM', 'roomId': roomId, 'playerId': playerId});
  }

  void ping() {
    _send({'type': 'PING'});
  }

  void disconnect() {
    _channel?.sink.close();
    _channel = null;
    roomId = null;
    playerId = null;
    username = null;
    isHost = false;
    lastLeaderboard = null;
  }
}