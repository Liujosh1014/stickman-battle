import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'stickman_game.dart';
import 'model.dart';

void main() {
  final game = StickmanGame();

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StickmanScaffold(game: game),
    ),
  );
}

class StickmanScaffold extends StatefulWidget {
  final StickmanGame game;
  const StickmanScaffold({super.key, required this.game});

  @override
  State<StickmanScaffold> createState() => _StickmanScaffoldState();
}

class _StickmanScaffoldState extends State<StickmanScaffold> {
  bool _started = false;
  late StickmanGame _game;

  @override
  void initState() {
    super.initState();
    _game = widget.game;
  }

  void _restartGame() {
    setState(() {
      _game = StickmanGame();
      _started = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _started ? _buildGameView() : _buildStartScreen(),
    );
  }

  Widget _buildStartScreen() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF101820), Color(0xFF1A1A1A), Color(0xFF000000)],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Stickman Battle',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '部署士兵、保護城堡，撐到敵方要塞倒下。',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 220,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amberAccent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      _started = true;
                    });
                  },
                  child: const Text(
                    '開始遊戲',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameView() {
    final game = _game;

    // 改用 Column 讓遊戲與 UI 徹底分離，不再重疊
    return Column(
      children: [
        // 1. 上方：遊戲區域 (佔據剩餘空間)
        Expanded(
          child: Stack(
            children: [
              GameWidget(game: game),
              // 頂部 HUD 依然可以用 Positioned 浮在上方，因為它不會擋到走路
              Positioned(
                top: 50,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusGroup(
                      title: "🏰 我方基地",
                      timeLeftListenable: game.timeLeft,
                      goldListenable: game.gold,
                      hpListenable: game.castleHp,
                      color: Colors.green,
                      isLeft: true,
                    ),
                    _buildStatusGroup(
                      title: "🚩 敵方要塞",
                      hpListenable: game.enemyCastleHp,
                      color: Colors.red,
                      isLeft: false,
                    ),
                  ],
                ),
              ),
              ValueListenableBuilder(
                valueListenable: game.isGameOver,
                builder: (context, gameOver, _) {
                  if (!gameOver) return const SizedBox.shrink();

                  return Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.65),
                      alignment: Alignment.center,
                      child: ValueListenableBuilder(
                        valueListenable: game.winnerText,
                        builder: (context, winner, __) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1A1A),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.amberAccent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  winner,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 30,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: 160,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.amberAccent,
                                      foregroundColor: Colors.black,
                                    ),
                                    onPressed: _restartGame,
                                    child: const Text(
                                      '重新開始',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // 2. 下方：操作面板 (固定高度，不重疊戰場)
        ValueListenableBuilder(
          valueListenable: game.isGameOver,
          builder: (context, gameOver, _) {
            return IgnorePointer(
              ignoring: gameOver,
              child: Opacity(
                opacity: gameOver ? 0.35 : 1,
                child: Container(
                  height: 120, // 稍微加高，讓按鈕更有空間
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A), // 深灰色背景
                    border: const Border(
                      top: BorderSide(color: Colors.amberAccent, width: 2),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _gameButton(
                          game,
                          "⚔️ 劍兵",
                          50,
                          Colors.blueGrey[800]!,
                          UnitType.sword,
                        ),
                        _gameButton(
                          game,
                          "⛏️ 礦工",
                          40,
                          Colors.orange[900]!,
                          UnitType.miner,
                        ),
                        _gameButton(
                          game,
                          "🏹 弓兵",
                          80,
                          Colors.green[900]!,
                          UnitType.archer,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // 封裝後的狀態群組
  Widget _buildStatusGroup({
    required String title,
    ValueListenable<int>? timeLeftListenable,
    ValueListenable<int>? goldListenable,
    required ValueListenable<double> hpListenable,
    required Color color,
    required bool isLeft,
  }) {
    return Column(
      crossAxisAlignment: isLeft
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        if (isLeft && timeLeftListenable != null)
          ValueListenableBuilder(
            valueListenable: timeLeftListenable,
            builder: (context, value, _) => Text(
              "⏰ 剩餘: ${value}s",
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        if (isLeft && goldListenable != null)
          ValueListenableBuilder(
            valueListenable: goldListenable,
            builder: (context, value, _) => Text(
              "💰 $value",
              style: const TextStyle(fontSize: 20, color: Colors.amberAccent),
            ),
          ),
        if (!isLeft)
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.redAccent,
              fontWeight: FontWeight.bold,
            ),
          ),

        const SizedBox(height: 8),
        _hpBar(hpListenable, color),

        ValueListenableBuilder(
          valueListenable: hpListenable,
          builder: (context, value, _) => Text(
            "${value.toInt()} / 500",
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ),
      ],
    );
  }

  // 漂亮的血條
  Widget _hpBar(ValueListenable<double> hpListenable, Color color) {
    return Container(
      width: 140,
      height: 10,
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: Colors.white24),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: ValueListenableBuilder(
          valueListenable: hpListenable,
          builder: (context, value, _) => LinearProgressIndicator(
            value: (value / 500).clamp(0.0, 1.0),
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ),
    );
  }

  // 優化後的遊戲按鈕
  Widget _gameButton(
    StickmanGame game,
    String label,
    int cost,
    Color color,
    UnitType type,
  ) {
    return ValueListenableBuilder(
      valueListenable: game.gold,
      builder: (context, currentGold, _) {
        bool canAfford = currentGold >= cost;
        return Opacity(
          opacity: canAfford ? 1.0 : 0.4,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: canAfford ? () => game.spawnAlly(type) : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  "\$$cost",
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
