import 'dart:async';
import 'package:flutter/material.dart';
import 'colors.dart';
import 'game_service.dart';

class FinishScreen extends StatefulWidget {
  const FinishScreen({super.key});

  @override
  State<FinishScreen> createState() => _FinishScreenState();
}

class _FinishScreenState extends State<FinishScreen> {
  List<Map<String, dynamic>> _leaderboard = [];
  bool _allFinished = false;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    final cached = GameService().lastLeaderboard;
    if (cached != null && cached.isNotEmpty) {
      _leaderboard = cached;
      _allFinished = true;
    }
    _sub = GameService().events.listen((msg) {
      if (!mounted) return;
      switch (msg['type']) {
        case 'GAME_OVER':
          setState(() {
            _leaderboard =
                List<Map<String, dynamic>>.from(msg['leaderboard'] ?? []);
            _allFinished = true;
          });
          break;

        case 'ROOM_RESET':
          GameService().lastLeaderboard = null;
          final svc = GameService();
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/lobby',
            (route) => false,
            arguments: {
              'username': svc.username,
              'roomId': svc.roomId,
              'isHost': svc.isHost,
            },
          );
          break;
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String username =
        args?['username'] ?? GameService().username ?? 'Player';
    final int myScore = args?['score'] ?? 0;
    final bool isHost = GameService().isHost;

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
          child: Center(
            child: Container(
              width: 340,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.containerBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'FINISH',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 32),

                  if (_allFinished && _leaderboard.isNotEmpty) ...[
                    ..._leaderboard.map((p) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildPlayerResult(
                            '${p['rank']}',
                            p['username'] ?? '',
                            '${p['score']}',
                            isMe: p['username'] == username,
                          ),
                        )),
                  ] else ...[
                    
                    _buildPlayerResult('?', username, '$myScore', isMe: true),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.gray),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Waiting for others...',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.white.withOpacity(0.7),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 40),

                  if (isHost && _allFinished)
                    GestureDetector(
                      onTap: () {
                        GameService().lastLeaderboard = null;
                        GameService().sendResetRoom();
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/lobby',
                          (route) => false,
                          arguments: {
                            'username': username,
                            'roomId': GameService().roomId,
                            'isHost': true,
                          },
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'PLAY AGAIN',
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
                  else if (!isHost)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: AppColors.containerBg.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppColors.gray.withOpacity(0.3)),
                      ),
                      child: const Text(
                        'WAITING FOR HOST',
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
      ),
    );
  }

  Widget _buildPlayerResult(String rank, String name, String score,
      {bool isMe = false}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: isMe
            ? AppColors.gray.withOpacity(0.25)
            : AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: isMe
            ? Border.all(color: AppColors.gray.withOpacity(0.5))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          Text(
            '$rank  ',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.gray,
            ),
          ),
          Expanded(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: const TextStyle(fontSize: 16, color: AppColors.gray),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 0,
            child: Text(
              score,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.gray,
              ),
            ),
          ),
        ],
      ),
    );
  }
}