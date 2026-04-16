import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../subway_game.dart';

class RoadComponent extends Component with HasGameReference<SubwaySurfersGame> {
  @override
  void render(Canvas canvas) {
    final g = game;
    final screenW = g.size.x;
    final screenH = g.size.y;
    final trackLeft = g.trackLeft;
    final trackRight = g.trackRight;
    final laneWidth = g.laneWidth;

    // Background gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
      ).createShader(Rect.fromLTWH(0, 0, screenW, screenH));
    canvas.drawRect(Rect.fromLTWH(0, 0, screenW, screenH), bgPaint);

    // Track background
    canvas.drawRect(
      Rect.fromLTRB(trackLeft, 0, trackRight, screenH),
      Paint()..color = const Color(0xFF3D3D5C),
    );

    // Gravel sides
    final gravelPaint = Paint()..color = const Color(0xFF4A4A4A);
    canvas.drawRect(Rect.fromLTRB(trackLeft - 8, 0, trackLeft, screenH), gravelPaint);
    canvas.drawRect(Rect.fromLTRB(trackRight, 0, trackRight + 8, screenH), gravelPaint);

    // Railroad ties
    final tiePaint = Paint()
      ..color = const Color(0xFF6B4F3A)
      ..strokeWidth = 4;
    double tieSpacing = 40.0;
    double startY = -tieSpacing + g.roadOffset;
    for (double y = startY; y < screenH + tieSpacing; y += tieSpacing) {
      canvas.drawLine(Offset(trackLeft - 4, y), Offset(trackRight + 4, y), tiePaint);
    }

    // Lane dividers (dashed)
    final linePaint = Paint()
      ..color = const Color(0xFF5C5C7A).withValues(alpha: 0.5)
      ..strokeWidth = 2;
    for (int i = 1; i < 3; i++) {
      double x = trackLeft + laneWidth * i;
      double dashLen = 20;
      double gapLen = 15;
      double offset = g.roadOffset % (dashLen + gapLen);
      for (double y = -dashLen + offset; y < screenH; y += dashLen + gapLen) {
        canvas.drawLine(Offset(x, y), Offset(x, y + dashLen), linePaint);
      }
    }

    // Rail lines
    final railPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(trackLeft, 0), Offset(trackLeft, screenH), railPaint);
    canvas.drawLine(Offset(trackRight, 0), Offset(trackRight, screenH), railPaint);
  }
}
