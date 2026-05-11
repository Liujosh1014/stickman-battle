import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../model.dart';
import '../stickman_game.dart';

class CastleComponent extends PositionComponent with HasGameRef<StickmanGame> {
  final UnitSide side;

  CastleComponent({
    required this.side,
    required Vector2 position,
    required Vector2 size,
  }) : super(position: position, size: size);

  @override
  void render(Canvas canvas) {
    final hpRatio =
        (side == UnitSide.ally
            ? gameRef.castleHp.value
            : gameRef.enemyCastleHp.value) /
        500;

    // 設定圖標樣式
    TextPainter textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(Icons.fort.codePoint),
      style: TextStyle(
        fontSize: size.y, // 讓圖標高度等於元件高度
        fontFamily: 'MaterialIcons',
        color: (side == UnitSide.ally ? Colors.grey[800]! : Colors.red[900]!)
            .withOpacity(0.3 + (hpRatio * 0.7)),
      ),
    );

    textPainter.layout();
    // 將圖標繪製在元件中心
    textPainter.paint(canvas, Offset.zero);
  }
}
