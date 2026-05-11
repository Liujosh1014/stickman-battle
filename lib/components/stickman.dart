import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../model.dart';
import '../stickman_game.dart';
import 'arrowComponent.dart';

class StickmanComponent extends PositionComponent
    with CollisionCallbacks, HasGameRef<StickmanGame> {
  final UnitSide side;
  final UnitType type;
  double hp = 100;
  bool isFighting = false;
  double speed = 60.0; // 基礎移動速度

  StickmanComponent({required this.side, required this.type})
    : super(size: Vector2(30, 40));

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  double _shootTimer = 0;

  bool hasGold = false; // 是否帶著金子
  double _miningTimer = 0; // 挖礦計時器，確保挖礦需要一段時間

  @override
  void update(double dt) {
    super.update(dt);

    // --- 1. 礦工專屬邏輯 ---
    if (type == UnitType.miner && side == UnitSide.ally) {
      const double mineLocation = 250.0; // 礦區位置
      const double castleLocation = 70.0; // 城堡交貨位置

      if (!hasGold) {
        // 狀態 A：前往礦區
        if (x < mineLocation) {
          isFighting = false;
          x += speed * dt; // 向右走
        } else {
          // 到達礦區，開始挖礦
          isFighting = true;
          _miningTimer += dt;
          if (_miningTimer >= 2.0) {
            // 挖礦需要 2 秒
            hasGold = true;
            _miningTimer = 0;
            isFighting = false;
          }
        }
      } else {
        // 狀態 B：運送回城堡
        if (x > castleLocation) {
          x -= speed * dt; // 向左走
        } else {
          // 回到城堡，交貨加錢
          gameRef.gold.value += 15; // 每一趟的收益
          hasGold = false;
          // 這裡可以加一個簡單的特效或音效
        }
      }
      if (hp <= 0) removeFromParent();
      return; // 礦工邏輯結束，不執行下方的通用戰鬥移動
    }

    // --- 2. 弓箭手專屬邏輯 ---
    if (type == UnitType.archer) {
      bool enemyInRange = _checkEnemyInRange();
      bool enemyCastleInRange = _checkEnemyCastleInRange();

      if (enemyInRange || enemyCastleInRange) {
        isFighting = true;
        _shootTimer += dt;
        if (_shootTimer >= 1.5) {
          _fireArrow();
          _shootTimer = 0;
        }
      } else {
        isFighting = false;
      }
    }

    // --- 3. 通用移動與城堡碰撞邏輯 ---
    if (!isFighting) {
      x += (side == UnitSide.ally ? speed : -speed) * dt;
    }

    // 敵人攻擊玩家城堡 (左側)
    if (side == UnitSide.enemy && x <= 60) {
      gameRef.castleHp.value -= 0.5;
      isFighting = true;
    }

    // 玩家攻擊敵方城堡 (右側)
    if (side == UnitSide.ally && x >= gameRef.size.x - 90) {
      gameRef.enemyCastleHp.value -= 0.5;
      isFighting = true;
    }

    if (hp <= 0) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    // 定義畫筆 (身體)
    final bodyPaint = Paint()
      ..color = (side == UnitSide.ally ? Colors.blue : Colors.red)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    // 定義畫筆 (武器金屬色)
    final weaponPaint = Paint()
      ..color = Colors.blueGrey[300]!
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // --- 1. 繪製血條 (HP Bar) ---
    final hpBarWidth = size.x;
    final hpBarHeight = 4.0;
    final hpRatio = (hp / 100).clamp(0.0, 1.0);
    final hpBarTop = -12.0;

    canvas.drawRect(
      Rect.fromLTWH(0, hpBarTop, hpBarWidth, hpBarHeight),
      Paint()..color = Colors.black54,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, hpBarTop, hpBarWidth * hpRatio, hpBarHeight),
      Paint()..color = Colors.green,
    );

    // --- 2. 繪製火柴人基礎姿勢 ---
    final centerX = size.x / 2;
    final tilt = isFighting ? (side == UnitSide.ally ? 2.0 : -2.0) : 0.0;
    final bodyX = centerX + tilt;

    // 畫頭
    canvas.drawCircle(
      Offset(bodyX, 10),
      6,
      bodyPaint..style = PaintingStyle.fill,
    );

    // 畫身體
    canvas.drawLine(Offset(bodyX, 16), Offset(centerX, 30), bodyPaint);

    // 礦工金塊提示
    if (type == UnitType.miner && hasGold) {
      canvas.drawCircle(
        Offset(centerX, 5),
        4,
        Paint()..color = Colors.yellowAccent,
      );
    }

    // --- 3. 畫手與武器 (分支處理) ---
    final shoulderY = 22.0;
    final isAlly = side == UnitSide.ally;

    if (type == UnitType.archer) {
      // 🏹 弓兵邏輯
      final handEnd = isFighting
          ? Offset(isAlly ? size.x : 0, shoulderY) // 射擊時手伸直
          : Offset(centerX + (isAlly ? -8 : 8), shoulderY + 8); // 待機手放下

      // 畫手
      canvas.drawLine(Offset(bodyX, shoulderY), handEnd, bodyPaint);

      // 畫弓身 (圓弧)
      final bowRadius = 12.0;
      final bowRect = Rect.fromCircle(center: handEnd, radius: bowRadius);
      double startAngle = isAlly ? -1.57 : 1.57; // -pi/2 或 pi/2
      canvas.drawArc(
        bowRect,
        startAngle,
        3.14,
        false,
        weaponPaint..strokeWidth = 3,
      );

      // 畫弓弦 (直線)
      canvas.drawLine(
        Offset(handEnd.dx, handEnd.dy - bowRadius),
        Offset(handEnd.dx, handEnd.dy + bowRadius),
        weaponPaint..strokeWidth = 1,
      );
    } else if (type == UnitType.sword) {
      // ⚔️ 劍兵邏輯
      double walkAnim = isFighting ? 0 : sin(gameRef.timeCounter * 10) * 5;
      final swordHandPos = isFighting
          ? Offset(isAlly ? size.x + 5 : -5, shoulderY) // 攻擊時平舉
          : Offset(
              centerX + (isAlly ? 8 : -8),
              shoulderY + 8 + walkAnim,
            ); // 待機時擺動

      // 畫手
      canvas.drawLine(Offset(bodyX, shoulderY), swordHandPos, bodyPaint);

      // 畫劍
      final swordLen = 18.0;
      final swordAngle = isFighting ? 0.0 : 0.8; // 攻擊水平，待機傾斜
      final swordTip = Offset(
        swordHandPos.dx + cos(swordAngle) * swordLen * (isAlly ? 1 : -1),
        swordHandPos.dy + sin(swordAngle) * swordLen,
      );
      canvas.drawLine(
        swordHandPos,
        swordTip,
        weaponPaint..strokeWidth = 3,
      ); // 劍刃
      canvas.drawLine(
        // 護手
        Offset(swordHandPos.dx, swordHandPos.dy - 4),
        Offset(swordHandPos.dx, swordHandPos.dy + 4),
        weaponPaint..strokeWidth = 2,
      );
    } else if (type == UnitType.miner && isFighting) {
      // ⛏️ 礦工挖礦動作
      double swing = sin(gameRef.timeCounter * 10) * 8;
      canvas.drawLine(
        Offset(bodyX, shoulderY),
        Offset(centerX + 15, 30 + swing),
        bodyPaint,
      );
    } else {
      // 一般行走/待機手部 (無武器)
      double walkAnim = isFighting ? 0 : sin(gameRef.timeCounter * 10) * 5;
      canvas.drawLine(
        Offset(bodyX, shoulderY),
        Offset(0, 25 + walkAnim),
        bodyPaint,
      );
      canvas.drawLine(
        Offset(bodyX, shoulderY),
        Offset(size.x, 25 - walkAnim),
        bodyPaint,
      );
    }

    // --- 4. 畫腳 ---
    double legSpread = isFighting ? 15 : 10;
    canvas.drawLine(
      Offset(centerX, 30),
      Offset(centerX - legSpread, size.y),
      bodyPaint,
    );
    canvas.drawLine(
      Offset(centerX, 30),
      Offset(centerX + legSpread, size.y),
      bodyPaint,
    );
  }

  @override
  void onCollision(Set<Vector2> points, PositionComponent other) {
    super.onCollision(points, other);
    if (other is StickmanComponent && other.side != side) {
      isFighting = true;
      other.hp -= 0.5; // 每影格造成傷害
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);
    // 只有在沒碰到城堡且沒敵人在射程內時才恢復走路
    isFighting = false;
  }

  void _fireArrow() {
    gameRef.add(
      ArrowComponent(
        side: side,
        position: position + Vector2(side == UnitSide.ally ? 30 : 0, 15),
      ),
    );
  }

  bool _checkEnemyInRange() {
    const detectionRange = 250.0;
    return gameRef.children.whereType<StickmanComponent>().any(
      (other) => other.side != side && (other.x - x).abs() < detectionRange,
    );
  }

  bool _checkEnemyCastleInRange() {
    const detectionRange = 250.0;
    if (side == UnitSide.ally) {
      return (gameRef.size.x - 60 - x).abs() < detectionRange;
    } else {
      return (x - 60).abs() < detectionRange;
    }
  }
}
