import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../model.dart';
import '../stickman_game.dart';
import 'stickman.dart';
import 'castleComponent.dart';

class ArrowComponent extends PositionComponent with HasGameRef<StickmanGame> {
  final UnitSide side;
  final double damage = 20;

  ArrowComponent({required this.side, required Vector2 position})
    : super(position: position, size: Vector2(15, 2));

  void update(double dt) {
    super.update(dt);
    // 1. 箭矢飛行速度
    x += (side == UnitSide.ally ? 300 : -300) * dt;

    // 2. 碰撞偵測：火柴人單位
    for (var other in gameRef.children.whereType<StickmanComponent>()) {
      if (other.side != side && other.toRect().contains(position.toOffset())) {
        other.hp -= damage;
        removeFromParent();
        return; // 命中後結束本次 update，避免重複計算
      }
    }

    // 3. 碰撞偵測：城堡 (新增部分)
    for (var castle in gameRef.children.whereType<CastleComponent>()) {
      // 只有碰到「敵方」城堡才會觸發
      if (castle.side != side &&
          castle.toRect().contains(position.toOffset())) {
        // 根據陣營扣除對應城堡的 ValueNotifier 血量
        if (castle.side == UnitSide.ally) {
          gameRef.castleHp.value -= damage;
        } else {
          gameRef.enemyCastleHp.value -= damage;
        }

        removeFromParent(); // 箭矢碰到城堡消失
        return;
      }
    }

    // 4. 超出螢幕消失
    if (x < 0 || x > gameRef.size.x) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    canvas.drawLine(
      Offset.zero,
      Offset(size.x, 0),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2,
    );
  }
}
