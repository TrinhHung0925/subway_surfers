import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../subway_game.dart';

enum ObstacleType { train, barrier }

class ObstacleComponent extends PositionComponent with HasGameReference<SubwaySurfersGame> {
  final int lane;
  final ObstacleType type;
  final int colorIndex;
  final Vector2 obstacleSize;

  static const List<Color> _bodyColors = [
    Color(0xFFD32F2F), // Red metro
    Color(0xFF1976D2), // Blue metro
    Color(0xFF388E3C), // Green metro
    Color(0xFFF57F17), // Yellow metro
  ];

  static const List<Color> _stripeColors = [
    Color(0xFFEF5350),
    Color(0xFF42A5F5),
    Color(0xFF66BB6A),
    Color(0xFFFFEE58),
  ];

  ObstacleComponent({
    required this.lane,
    required this.type,
    required this.colorIndex,
    required this.obstacleSize,
  });

  @override
  Future<void> onLoad() async {
    size = obstacleSize;
    position = Vector2(
      game.laneCenter(lane) - obstacleSize.x / 2,
      -obstacleSize.y - 50,
    );
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += game.speed * dt;
    if (position.y > game.size.y + 200) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    double w = size.x;
    double h = size.y;

    if (type == ObstacleType.train) {
      _renderTrain(canvas, w, h);
    } else {
      _renderBarrier(canvas, w, h);
    }
  }

  void _renderTrain(Canvas canvas, double w, double h) {
    Color bodyColor = _bodyColors[colorIndex % _bodyColors.length];
    Color stripeColor = _stripeColors[colorIndex % _stripeColors.length];

    // Shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(4, 4, w, h), const Radius.circular(6)),
      Paint()..color = Colors.black26,
    );

    // Main body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      const Radius.circular(6),
    );
    canvas.drawRRect(bodyRect, Paint()..color = bodyColor);

    // Front (top) - darker rounded section
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, 0, w, h * 0.15),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      ),
      Paint()..color = bodyColor.withValues(alpha: 0.7),
    );

    // Headlights
    double hlR = w * 0.06;
    double hlY = h * 0.06;
    canvas.drawCircle(Offset(w * 0.25, hlY), hlR, Paint()..color = const Color(0xFFFFF9C4));
    canvas.drawCircle(Offset(w * 0.75, hlY), hlR, Paint()..color = const Color(0xFFFFF9C4));
    // Headlight glow
    canvas.drawCircle(
      Offset(w * 0.25, hlY), hlR * 2,
      Paint()..color = const Color(0xFFFFF9C4).withValues(alpha: 0.2),
    );
    canvas.drawCircle(
      Offset(w * 0.75, hlY), hlR * 2,
      Paint()..color = const Color(0xFFFFF9C4).withValues(alpha: 0.2),
    );

    // Color stripe along the side
    double stripeY = h * 0.35;
    double stripeH = h * 0.08;
    canvas.drawRect(
      Rect.fromLTWH(0, stripeY, w, stripeH),
      Paint()..color = stripeColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, stripeY + stripeH, w, 2),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );

    // Windows
    double winStartY = h * 0.16;
    double winH = h * 0.13;
    double winW = w * 0.2;
    double gap = (w - winW * 3) / 4;
    for (int col = 0; col < 3; col++) {
      double winX = gap + col * (winW + gap);
      // Window frame
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(winX - 1, winStartY - 1, winW + 2, winH + 2),
          const Radius.circular(3),
        ),
        Paint()..color = Colors.black38,
      );
      // Window glass
      final windowRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(winX, winStartY, winW, winH),
        const Radius.circular(2),
      );
      canvas.drawRRect(windowRect, Paint()..color = const Color(0xFFBBDEFB));
      // Window reflection
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(winX + 2, winStartY + 1, winW * 0.3, winH * 0.4),
          const Radius.circular(1),
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.4),
      );
    }

    // Second row of windows (if train is tall enough)
    if (h > 120) {
      double win2Y = h * 0.5;
      for (int col = 0; col < 3; col++) {
        double winX = gap + col * (winW + gap);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(winX - 1, win2Y - 1, winW + 2, winH + 2),
            const Radius.circular(3),
          ),
          Paint()..color = Colors.black38,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(winX, win2Y, winW, winH),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFFBBDEFB),
        );
      }
    }

    // Wheels
    double wheelR = w * 0.07;
    double wheelY = h - wheelR - 2;
    canvas.drawCircle(Offset(w * 0.2, wheelY), wheelR, Paint()..color = const Color(0xFF424242));
    canvas.drawCircle(Offset(w * 0.5, wheelY), wheelR, Paint()..color = const Color(0xFF424242));
    canvas.drawCircle(Offset(w * 0.8, wheelY), wheelR, Paint()..color = const Color(0xFF424242));
    // Wheel axle
    canvas.drawLine(
      Offset(w * 0.15, wheelY), Offset(w * 0.85, wheelY),
      Paint()..color = const Color(0xFF616161)..strokeWidth = 2,
    );

    // Bottom rail
    canvas.drawRect(
      Rect.fromLTWH(-2, h - 2, w + 4, 3),
      Paint()..color = const Color(0xFF757575),
    );

    // Door outline (center)
    double doorW = w * 0.22;
    double doorH = h * 0.25;
    double doorX = (w - doorW) / 2;
    double doorY = h * 0.48;
    if (h <= 120) doorY = h * 0.38;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(doorX, doorY, doorW, doorH),
        const Radius.circular(2),
      ),
      Paint()
        ..color = Colors.black26
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Door line
    canvas.drawLine(
      Offset(doorX + doorW / 2, doorY + 2),
      Offset(doorX + doorW / 2, doorY + doorH - 2),
      Paint()..color = Colors.black26..strokeWidth = 1,
    );
  }

  void _renderBarrier(Canvas canvas, double w, double h) {
    // Shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(3, 3, w, h), const Radius.circular(4)),
      Paint()..color = Colors.black26,
    );

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(4)),
      Paint()..color = const Color(0xFFFF6D00),
    );

    // Warning stripes
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(4)));
    final stripePaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    for (double x = -h; x < w + h; x += 18) {
      canvas.drawLine(Offset(x, h), Offset(x + h, 0), stripePaint);
    }
    canvas.restore();

    // Reflectors
    double refR = 4;
    canvas.drawCircle(Offset(8, h / 2), refR, Paint()..color = const Color(0xFFFFEB3B));
    canvas.drawCircle(Offset(w - 8, h / 2), refR, Paint()..color = const Color(0xFFFFEB3B));

    // Metal posts
    canvas.drawRect(Rect.fromLTWH(-3, h * 0.2, 4, h * 0.8), Paint()..color = const Color(0xFF9E9E9E));
    canvas.drawRect(Rect.fromLTWH(w - 1, h * 0.2, 4, h * 0.8), Paint()..color = const Color(0xFF9E9E9E));
  }
}
