import 'dart:async' as async;
import 'dart:math';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'model.dart';
import 'components/stickman.dart';
import 'components/castleComponent.dart';

class StickmanGame extends FlameGame with HasCollisionDetection {
  final gold = ValueNotifier<int>(100);
  final timeLeft = ValueNotifier<int>(150);
  final castleHp = ValueNotifier<double>(500.0);
  final enemyCastleHp = ValueNotifier<double>(500.0); // 新增敵方城堡血量
  final isGameOver = ValueNotifier<bool>(false);
  final winnerText = ValueNotifier<String>('');
  SpriteComponent? _background;
  async.Timer? _statusTimer;

  double _enemySpawnTimer = 0;
  double _enemySpawnInterval = 3.0;
  static const double _enemySpawnIntervalDecayPerSecond = 0.02;
  static const double _minEnemySpawnInterval = 1.5;

  @override
  Future<void> onLoad() async {
    final bgSprite = await loadSprite('background.png');
    _background = SpriteComponent(
      sprite: bgSprite,
      position: Vector2.zero(),
      size: size,
      priority: -100,
    );
    add(_background!);

    // 加入玩家城堡 (Ally)
    add(
      CastleComponent(
        side: UnitSide.ally,
        position: Vector2(0, size.y - 150),
        size: Vector2(60, 150),
      ),
    );

    // 加入敵方城堡 (Enemy)
    add(
      CastleComponent(
        side: UnitSide.enemy,
        position: Vector2(size.x - 120, size.y - 150),
        size: Vector2(60, 150),
      ),
    );

    _statusTimer ??= async.Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isGameOver.value) {
        timer.cancel();
        return;
      }

      if (timeLeft.value > 0) {
        timeLeft.value--;
        if (timeLeft.value == 0) {
          _handleTimeUp();
          return;
        }
      }

      gold.value += 12;
    });
  }

  @override
  void onGameResize(Vector2 canvasSize) {
    super.onGameResize(canvasSize);
    _background?.size = canvasSize;
  }

  double timeCounter = 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (isGameOver.value) return;

    timeCounter += dt;

    _enemySpawnTimer += dt;
    _enemySpawnInterval = max(
      _minEnemySpawnInterval,
      _enemySpawnInterval - _enemySpawnIntervalDecayPerSecond * dt,
    );

    while (_enemySpawnTimer >= _enemySpawnInterval) {
      spawnEnemy();
      _enemySpawnTimer -= _enemySpawnInterval;
    }

    // 勝負判定：任一城堡歸零，另一方獲勝
    if (castleHp.value <= 0 || enemyCastleHp.value <= 0) {
      final allyHpZero = castleHp.value <= 0;
      final enemyHpZero = enemyCastleHp.value <= 0;

      if (allyHpZero && enemyHpZero) {
        _handleGameOver(false);
      } else {
        _handleGameOver(enemyHpZero);
      }
    }
  }

  void _handleTimeUp() {
    // 時間到後比較城堡血量；若同血量則敵方獲勝
    if (castleHp.value > enemyCastleHp.value) {
      _handleGameOver(true);
    } else {
      _handleGameOver(false);
    }
  }

  void _handleGameOver(bool allyVictory) {
    if (isGameOver.value) return;

    winnerText.value = allyVictory ? '我方獲勝' : '敵方獲勝';
    isGameOver.value = true;
    _statusTimer?.cancel();
    _statusTimer = null;
    pauseEngine();
  }

  @override
  void onRemove() {
    _statusTimer?.cancel();
    _statusTimer = null;
    super.onRemove();
  }

  void spawnAlly(UnitType type) {
    int cost = 0;
    if (type == UnitType.miner) {
      cost = 40;
    } else if (type == UnitType.sword) {
      cost = 50;
    } else {
      cost = 80;
    }
    if (gold.value >= cost) {
      gold.value -= cost;
      add(
        StickmanComponent(side: UnitSide.ally, type: type)
          ..position = Vector2(60, size.y - 50),
      ); // 出生在城堡門口
    }
  }

  void spawnEnemy() {
    add(
      StickmanComponent(side: UnitSide.enemy, type: UnitType.sword)
        ..position = Vector2(size.x - 50, size.y - 60),
    );
  }
}
