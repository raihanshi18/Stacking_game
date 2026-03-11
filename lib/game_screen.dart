import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'colors.dart';


class Block {
  final double x;
  final double width;
  final Color color;

  const Block({required this.x, required this.width, required this.color});
}


class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  static const double _blockHeight = 36.0;
  static const double _blockGap = 4.0;
  static const double _initialWidth = 0.6;
  static const double _minWidthFraction = 0.05;

  late double _gameWidth;
  late double _gameHeight;

  List<Block> _stack = [];
  late Block _movingBlock;
  double _movingX = 0.0;
  double _movingDirection = 1.0;
  double _movingSpeed = 180.0;

  Timer? _gameLoop;
  DateTime _lastTick = DateTime.now();

  bool _gameStarted = false;
  bool _gameOver = false;

  int _score = 0;

  bool _isCountingDown = false;
  int _countdownValue = 3;
  Timer? _countdownTimer;

  final List<Color> _palette = const [
    Color(0xFFFFE7E7),
    Color(0xFFFFCFCF),
    Color(0xFFFFB5B5),
    Color(0xFFE8A0A0),
    Color(0xFF928282),
    Color(0xFFB5A0A0),
    Color(0xFFD4BEBE),
    Color(0xFFF5DADA),
  ];

  int _colorIndex = 0;

  Color get _nextColor {
    final c = _palette[_colorIndex % _palette.length];
    _colorIndex++;
    return c;
  }

  late AnimationController _shakeController;
  late Animation<double> _shakeAnim;
  late AnimationController _dropController;
  late Animation<double> _dropAnim;
  bool _showPerfect = false;
  String _perfectText = '';


  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    _dropController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _dropAnim = Tween<double>(begin: 0, end: 1).animate(_dropController);
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    _countdownTimer?.cancel();
    _shakeController.dispose();
    _dropController.dispose();
    super.dispose();
  }


  void _initGame(double w, double h) {
    _gameWidth = w;
    _gameHeight = h;
    _colorIndex = 0;
    _score = 0;
    _movingSpeed = 180.0;

    final baseW = w * _initialWidth;
    final baseX = (w - baseW) / 2;
    _stack = [Block(x: baseX / w, width: _initialWidth, color: _nextColor)];

    _spawnMovingBlock();
    _gameOver = false;
    _gameStarted = true;

    _startCountdown();
  }

  void _startCountdown() {
    setState(() {
      _isCountingDown = true;
      _countdownValue = 3;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() => _countdownValue--);

      if (_countdownValue < 0) {
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 700), () {
          if (mounted) {
            setState(() => _isCountingDown = false);
            _startGameLoop();
          }
        });
      }
    });
  }

  void _spawnMovingBlock() {
    final prev = _stack.last;
    _movingBlock = Block(x: 0, width: prev.width, color: _nextColor);
    _movingX = 0;
    _movingDirection = 1.0;
    if (Random().nextBool()) {
      _movingX = _gameWidth;
      _movingDirection = -1.0;
    }
  }

  void _startGameLoop() {
    _lastTick = DateTime.now();
    _gameLoop?.cancel();
    _gameLoop = Timer.periodic(const Duration(milliseconds: 16), _tick);
  }

  void _tick(Timer t) {
    if (!mounted || _gameOver || _isCountingDown) return;

    final now = DateTime.now();
    final dt = now.difference(_lastTick).inMilliseconds / 1000.0;
    _lastTick = now;

    setState(() {
      _movingX += _movingDirection * _movingSpeed * dt;
      final movingPxWidth = _movingBlock.width * _gameWidth;

      if (_movingX < 0) {
        _movingX = 0;
        _movingDirection = 1;
      } else if (_movingX + movingPxWidth > _gameWidth) {
        _movingX = _gameWidth - movingPxWidth;
        _movingDirection = -1;
      }
    });
  }

  void _onTap() {
    if (_gameOver || _isCountingDown) return;

    final prev = _stack.last;
    final prevLeft = prev.x * _gameWidth;
    final prevRight = prevLeft + prev.width * _gameWidth;
    final curLeft = _movingX;
    final curRight = curLeft + _movingBlock.width * _gameWidth;

    final overlapLeft = max(prevLeft, curLeft);
    final overlapRight = min(prevRight, curRight);
    final overlapPx = overlapRight - overlapLeft;

    if (overlapPx <= 0) {
      _triggerGameOver();
      return;
    }

    final diff = (curLeft - prevLeft).abs();
    bool isPerfect = diff < 4.0;
    double finalLeft = isPerfect ? prevLeft : overlapLeft;
    double finalWidth = isPerfect ? prev.width * _gameWidth : overlapPx;

    if (finalWidth / _gameWidth < _minWidthFraction) {
      _triggerGameOver();
      return;
    }

    _dropController.forward(from: 0);

    if (isPerfect) {
      _showPerfectText('PERFECT!');
      finalWidth = min(finalWidth + 4, prev.width * _gameWidth);
    } else if (diff < 12) {
      _showPerfectText('NICE!');
    }

    final newBlock = Block(
      x: finalLeft / _gameWidth,
      width: finalWidth / _gameWidth,
      color: _movingBlock.color,
    );

    setState(() {
      _stack.add(newBlock);
      _score++;
      _movingSpeed = 180.0 + _score * 6.0;
    });

    _spawnMovingBlock();
  }

  void _showPerfectText(String text) {
    setState(() {
      _perfectText = text;
      _showPerfect = true;
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showPerfect = false);
    });
  }

  void _triggerGameOver() {
    _gameLoop?.cancel();
    _shakeController.forward(from: 0);
    setState(() => _gameOver = true);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final String username = args?['username'] ?? 'Player';
      Navigator.pushNamed(context, '/finish', arguments: {
        'username': username,
        'score': _score,
      });
    });
  }

  double _blockY(int stackIndex) {
    return _gameHeight - (stackIndex + 1) * (_blockHeight + _blockGap) - 40;
  }

  double get _movingBlockY => _blockY(_stack.length);

  double get _stackOffset {
    final topBlockY = _blockY(_stack.length - 1);
    const threshold = 200.0;
    if (topBlockY < threshold) return threshold - topBlockY;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        if (!_gameStarted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_gameStarted) _initGame(w, h);
          });
        }

        return GestureDetector(
          onTap: _gameStarted && !_gameOver && !_isCountingDown ? _onTap : null,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: w,
            height: h,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/background.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  Positioned(
                    top: 16,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: Text(
                          '$_score',
                          key: ValueKey(_score),
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            color: AppColors.black,
                            height: 1,
                            shadows: [
                              Shadow(
                                blurRadius: 20,
                                color: AppColors.gray,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_gameStarted)
                    AnimatedBuilder(
                      animation: _shakeAnim,
                      builder: (context, child) {
                        final shake = sin(_shakeAnim.value * pi * 6) * 8;
                        return Transform.translate(
                          offset: Offset(shake, 0),
                          child: child,
                        );
                      },
                      child: ClipRect(
                        child: Stack(
                          children: [
                            ..._stack.asMap().entries.map((e) {
                              final i = e.key;
                              final block = e.value;
                              return _buildBlock(
                                block: block,
                                y: _blockY(i) + _stackOffset,
                                w: w,
                                isTop: i == _stack.length - 1,
                              );
                            }),
                            if (!_gameOver)
                              _buildBlock(
                                block: _movingBlock,
                                y: _movingBlockY + _stackOffset,
                                w: w,
                                isMoving: true,
                                overrideX: _movingX,
                              ),
                          ],
                        ),
                      ),
                    ),

                  if (_showPerfect)
                    Positioned(
                      top: h * 0.35,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.5, end: 1.0),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.elasticOut,
                          builder: (_, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.containerBg,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: AppColors.gray.withOpacity(0.6),
                              ),
                            ),
                            child: Text(
                              _perfectText,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.white,
                                letterSpacing: 3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_isCountingDown) _buildCountdownOverlay(),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  // countdown overlay

  Widget _buildCountdownOverlay() {
    final isGo = _countdownValue <= 0;
    final displayText = isGo ? 'GO!' : '$_countdownValue';

    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: AppColors.containerBg.withOpacity(0.5),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) {
                return ScaleTransition(
                  scale: Tween<double>(begin: 1.6, end: 1.0).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOut),
                  ),
                  child: FadeTransition(opacity: anim, child: child),
                );
              },
              child: Text(
                displayText,
                key: ValueKey(displayText),
                style: TextStyle(
                  fontSize: 128,
                  fontWeight: FontWeight.w900,
                  color: isGo ? AppColors.background : AppColors.white,
                  height: 1,
                  shadows: [
                    Shadow(
                      blurRadius: 48,
                      color: isGo
                          ? AppColors.gray.withOpacity(0.9)
                          : AppColors.black.withOpacity(0.4),
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  //block widget
  Widget _buildBlock({
    required Block block,
    required double y,
    required double w,
    bool isTop = false,
    bool isMoving = false,
    double? overrideX,
  }) {
    final left = overrideX ?? block.x * w;
    final width = block.width * w;

    return Positioned(
      left: left,
      top: y,
      width: width,
      height: _blockHeight,
      child: AnimatedBuilder(
        animation: _dropController,
        builder: (context, child) => child!,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                block.color.withOpacity(0.85),
                BlendMode.modulate,
              ),
              child: Image.asset('assets/images/block.png', fit: BoxFit.fill),
            ),
            if (isMoving)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gray.withOpacity(0.45),
                      blurRadius: 18,
                      spreadRadius: 3,
                    ),
                  ],
                ),
              ),
            if (isTop && !isMoving)
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: AppColors.gray.withOpacity(0.5),
                    width: 2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}