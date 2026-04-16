import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../subway_game.dart';

class CoinComponent extends PositionComponent with HasGameReference<SubwaySurfersGame> {
  final int lane;
  final double startY;
  final double coinSize;
  bool collected = false;

  CoinComponent({
    required this.lane,
    required this.startY,
    required this.coinSize,
  });

  @override
  Future<void> onLoad() async {
    size = Vector2.all(coinSize);
    position = Vector2(
      game.laneCenter(lane) - coinSize / 2,
      startY,
    );
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += game.speed * dt;

    if (position.y > game.size.y + 50 || collected) {
      removeFromParent();
    }
  }

  void collect() {
    collected = true;
  }

  @override
  void render(Canvas canvas) {
    if (collected) return;

    double r = coinSize / 2;
    double cx = r;
    double cy = r;

    // Shadow
    canvas.drawCircle(Offset(cx + 2, cy + 2), r, Paint()..color = Colors.black26);

    // Coin body
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = const Color(0xFFFFD700));

    // Inner circle
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.65,
      Paint()
        ..color = const Color(0xFFFFF176)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Dollar sign
    final textPainter = TextPainter(
      text: TextSpan(
        text: '\$',
        style: TextStyle(
          color: const Color(0xFF4A1DB5),
          fontSize: r * 1.1,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(cx - textPainter.width / 2, cy - textPainter.height / 2));
  }
}
