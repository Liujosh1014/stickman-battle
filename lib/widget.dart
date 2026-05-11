import 'package:flutter/material.dart';
import 'model.dart';

// 控制面板：負責發出產兵指令
class ControlPanel extends StatelessWidget {
  final int gold;
  final Function(UnitType) onSpawn; // Callback function

  const ControlPanel({super.key, required this.gold, required this.onSpawn});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: Colors.blueGrey[900],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _spawnButton(UnitType.sword, "劍兵 (50)", 50, Colors.blue),
          _spawnButton(UnitType.archer, "弓箭手 (80)", 80, Colors.green),
          _spawnButton(UnitType.miner, "礦工 (40)", 40, Colors.orange),
        ],
      ),
    );
  }

  Widget _spawnButton(UnitType type, String label, int cost, Color color) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: color),
      onPressed: gold >= cost ? () => onSpawn(type) : null,
      child: Text(label, style: const TextStyle(color: Colors.white)),
    );
  }
}

// 火柴人視圖
class StickmanView extends StatelessWidget {
  final Stickman unit;
  const StickmanView({super.key, required this.unit});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    if (unit.type == UnitType.sword)
      icon = Icons.shield;
    else if (unit.type == UnitType.archer)
      icon = Icons.gps_fixed;
    else
      icon = Icons.construction;

    return Column(
      children: [
        // 血條
        Container(
          width: 30,
          height: 4,
          color: Colors.grey,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 30 * (unit.hp / unit.maxHp),
              color: Colors.red,
            ),
          ),
        ),
        Icon(
          icon,
          color: unit.side == UnitSide.ally ? Colors.blue : Colors.red,
          size: 30,
        ),
      ],
    );
  }
}
