import 'package:flutter/material.dart';

enum UnitSide { ally, enemy }

enum UnitType { sword, archer, miner }

class Stickman {
  final String id;
  final UnitSide side;
  final UnitType type;
  double positionX; // 0.0 ~ 1.0 (螢幕比例)
  int hp;
  final int maxHp;
  final int attack;
  final double range; // 攻擊距離
  final double speed;

  Stickman({
    required this.id,
    required this.side,
    required this.type,
    required this.positionX,
    this.hp = 100,
    this.maxHp = 100,
    this.attack = 10,
    this.range = 0.05,
    this.speed = 0.005,
  });
}
