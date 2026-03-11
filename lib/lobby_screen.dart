import 'dart:async';
import 'package:flutter/material.dart';
import 'colors.dart';
import 'game_service.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final GameService _svc = GameService();
  List<Map<String, dynamic>> _players = [];
  StreamSubscription? _sub;
  bool _wsConnected = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _connectAndListen();
    });
  }

  void _connectAndListen() {
    setState(() {
      _players = [];
      _wsConnected = false;
    });

    _svc.connectWs();
    setState(() => _wsConnected = true);

    _sub = _svc.events.listen((msg) {
      if (!mounted) return;
      switch (msg['type']) {
        case 'ROOM_JOINED':
        case 'PLAYER_LIST':
          setState(() {
            _players = List<Map<String, dynamic>>.from(msg['players'] ?? []);
          });
          break;

        case 'COUNTDOWN_START':
        case 'GAME_START':
          Navigator.pushReplacementNamed(
            context,
            '/game',
            arguments: {'username': _svc.username},
          );
          break;

        case 'PLAYER_LEFT':
          setState(() {
            _players = List<Map<String, dynamic>>.from(msg['players'] ?? []);
          });
          break;

        case 'WS_DISCONNECTED':
          setState(() => _wsConnected = false);
          break;
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _startGame() {
    _svc.sendStartGame();
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String roomId = args?['roomId'] ?? _svc.roomId ?? '?';
    final bool isHost = args?['isHost'] ?? _svc.isHost;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.background,
          image: const DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: GestureDetector(
                    onTap: () {
                      _svc.sendLeaveRoom();
                      _svc.disconnect();
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/home', (route) => false);
                    },
                    child: const Icon(Icons.arrow_back_ios,
                        color: AppColors.black, size: 32),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: Container(
                    width: 320,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.containerBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'LOBBY',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 32),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              const Text(
                                'ROOM ID',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.gray,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                roomId,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.gray,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        Row(
                          children: [
                            Icon(
                              _wsConnected
                                  ? Icons.circle
                                  : Icons.circle_outlined,
                              size: 10,
                              color: _wsConnected ? Colors.green : Colors.red,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _wsConnected ? 'Connected' : 'Connecting...',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.white.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'PLAYERS {${_players.length}/4}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        ..._players.map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        p['username'] ?? '',
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            color: AppColors.gray),
                                      ),
                                    ),
                                    if (p['id'] == _svc.playerId ||
                                        (_players.isNotEmpty &&
                                            _players.first['id'] == p['id'])) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.gray.withOpacity(0.3),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          p['id'] == _svc.playerId && isHost
                                              ? 'HOST'
                                              : 'YOU',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.white,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            )),

                        const SizedBox(height: 40),

                        if (isHost)
                          GestureDetector(
                            onTap:
                                _players.isNotEmpty ? _startGame : null,
                            child: Container(
                              width: double.infinity,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'START',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.gray,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          )
                        else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: AppColors.containerBg.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppColors.gray.withOpacity(0.3)),
                            ),
                            child: const Text(
                              'WAITING FOR HOST...',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.gray,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}