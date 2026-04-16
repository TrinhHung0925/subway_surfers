import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../subway_game.dart';
import 'obstacle_component.dart';
import 'coin_component.dart';

class PlayerComponent extends PositionComponent
    with CollisionCallbacks, HasGameReference<SubwaySurfersGame> {
  int currentLane = 1;
  int targetLane = 1;
  bool isJumping = false;
  bool isSliding = false;
  double _jumpTimer = 0;
  double _slideTimer = 0;
  double _runCycle = 0;

  static const double laneSwitchSpeed = 800.0;
  static const double jumpDuration = 0.5;
  static const double slideDuration = 0.5;

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  void reset() {
    currentLane = 1;
    targetLane = 1;
    isJumping = false;
    isSliding = false;
    _jumpTimer = 0;
    _slideTimer = 0;
    _runCycle = 0;
  }

  void moveLeft() {
    if (targetLane > 0) targetLane--;
  }

  void moveRight() {
    if (targetLane < 2) targetLane++;
  }

  void jump() {
    if (isJumping || isSliding) return;
    isJumping = true;
    _jumpTimer = jumpDuration;
  }

  void slide() {
    if (isJumping || isSliding) return;
    isSliding = true;
    _slideTimer = slideDuration;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final g = game;

    // Running animation cycle
    _runCycle += dt * 12;

    double pw = g.laneWidth * 0.55;
    double ph = g.laneWidth * 0.85;
    size = Vector2(pw, ph);

    // Move toward target lane
    double targetX = g.laneCenter(targetLane) - pw / 2;
    double diff = targetX - position.x;
    if (diff.abs() > 2) {
      double move = diff.sign * laneSwitchSpeed * dt;
      if (move.abs() > diff.abs()) {
        position.x = targetX;
        currentLane = targetLane;
      } else {
        position.x += move;
      }
    } else {
      position.x = targetX;
      currentLane = targetLane;
    }

    position.y = g.playerY - ph / 2;

    if (isJumping) {
      _jumpTimer -= dt;
      if (_jumpTimer <= 0) isJumping = false;
    }
    if (isSliding) {
      _slideTimer -= dt;
      if (_slideTimer <= 0) isSliding = false;
    }
  }

  @override
  void render(Canvas canvas) {
    double pw = size.x;
    double ph = size.y;

    // Jump effect
    double jumpScale = 1.0;
    double jumpOffset = 0.0;
    if (isJumping) {
      double t = _jumpTimer / jumpDuration;
      double curve = sin(t * pi);
      jumpScale = 1.0 + curve * 0.3;
      jumpOffset = -curve * 35;
    }

    canvas.save();

    if (isSliding) {
      // Slide: character lays flat
      canvas.translate(pw / 2, ph * 0.7);
      canvas.scale(1.2, 0.4);
      canvas.translate(-pw / 2, -ph * 0.3);
      _drawRunningPerson(canvas, pw, ph * 0.8);
    } else {
      canvas.translate(pw / 2, ph / 2 + jumpOffset);
      canvas.scale(jumpScale);
      canvas.translate(-pw / 2, -ph / 2);

      // Shadow on ground
      if (isJumping) {
        double shadowAlpha = (_jumpTimer / jumpDuration);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(pw / 2, ph + 8 - jumpOffset / jumpScale),
            width: pw * 0.7,
            height: 10,
          ),
          Paint()..color = Colors.black.withValues(alpha: 0.3 * shadowAlpha),
        );
      }

      _drawRunningPerson(canvas, pw, ph);
    }

    canvas.restore();
  }

  void _drawRunningPerson(Canvas canvas, double w, double h) {
    double cx = w / 2;
    double legSwing = sin(_runCycle) * 0.4;
    double armSwing = sin(_runCycle + pi) * 0.35;

    // --- Proportions ---
    double headR = w * 0.22;
    double headY = headR + 2;
    double neckY = headY + headR + 2;
    double shoulderY = neckY + 4;
    double torsoH = h * 0.3;
    double waistY = shoulderY + torsoH;
    double legLen = h * 0.32;
    double armLen = h * 0.25;
    double shoeH = 6;

    // --- Shadow ---
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h - 2), width: w * 0.6, height: 8),
      Paint()..color = Colors.black26,
    );

    // --- Legs ---
    double leftLegAngle = legSwing;
    double rightLegAngle = -legSwing;

    // Left leg
    _drawLimb(canvas, cx - 6, waistY, leftLegAngle, legLen,
        const Color(0xFF1565C0), 7, shoeH);
    // Right leg
    _drawLimb(canvas, cx + 6, waistY, rightLegAngle, legLen,
        const Color(0xFF1565C0), 7, shoeH);

    // --- Torso (hoodie) ---
    final torsoPath = Path()
      ..moveTo(cx - w * 0.28, shoulderY)
      ..lineTo(cx + w * 0.28, shoulderY)
      ..lineTo(cx + w * 0.22, waistY)
      ..lineTo(cx - w * 0.22, waistY)
      ..close();
    canvas.drawPath(torsoPath, Paint()..color = const Color(0xFF00BCD4));

    // Hoodie stripe
    canvas.drawRect(
      Rect.fromLTWH(cx - 3, shoulderY + 4, 6, torsoH - 8),
      Paint()..color = const Color(0xFF0097A7),
    );

    // --- Arms ---
    // Left arm
    _drawArm(canvas, cx - w * 0.28, shoulderY + 4, armSwing, armLen, const Color(0xFF00BCD4));
    // Right arm
    _drawArm(canvas, cx + w * 0.28, shoulderY + 4, -armSwing, armLen, const Color(0xFF00BCD4));

    // --- Head ---
    // Hair back
    canvas.drawCircle(Offset(cx, headY), headR + 2, Paint()..color = const Color(0xFF4E342E));

    // Face
    canvas.drawCircle(Offset(cx, headY + 1), headR, Paint()..color = const Color(0xFFFFCC80));

    // Hair front (cap style)
    final hairPath = Path()
      ..moveTo(cx - headR - 1, headY - 2)
      ..quadraticBezierTo(cx, headY - headR - 6, cx + headR + 3, headY - 3)
      ..lineTo(cx + headR + 3, headY + 2)
      ..lineTo(cx - headR - 1, headY + 2)
      ..close();
    canvas.drawPath(hairPath, Paint()..color = const Color(0xFF4E342E));

    // Cap brim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - headR * 0.4, headY - 3, headR * 1.6, 5),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFE53935),
    );

    // Eyes
    canvas.drawCircle(Offset(cx - headR * 0.3, headY + 2), 2, Paint()..color = Colors.black);
    canvas.drawCircle(Offset(cx + headR * 0.3, headY + 2), 2, Paint()..color = Colors.black);
    // Eye shine
    canvas.drawCircle(Offset(cx - headR * 0.3 + 0.7, headY + 1.2), 0.8, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(cx + headR * 0.3 + 0.7, headY + 1.2), 0.8, Paint()..color = Colors.white);

    // Mouth
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, headY + headR * 0.35), width: headR * 0.5, height: headR * 0.35),
      0.1, pi * 0.8, false,
      Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1.2,
    );
  }

  void _drawLimb(Canvas canvas, double x, double topY, double angle, double length,
      Color color, double width, double shoeH) {
    canvas.save();
    canvas.translate(x, topY);
    canvas.rotate(angle);

    // Leg
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-width / 2, 0, width, length),
        Radius.circular(width / 2),
      ),
      Paint()..color = color,
    );

    // Shoe
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-width / 2 - 2, length - shoeH, width + 6, shoeH + 2),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFE53935),
    );

    canvas.restore();
  }

  void _drawArm(Canvas canvas, double x, double topY, double angle, double length, Color color) {
    canvas.save();
    canvas.translate(x, topY);
    canvas.rotate(angle);

    // Arm
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-2.5, 0, 5, length),
        const Radius.circular(2.5),
      ),
      Paint()..color = color,
    );

    // Hand
    canvas.drawCircle(Offset(0, length), 4, Paint()..color = const Color(0xFFFFCC80));

    canvas.restore();
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is CoinComponent && !other.collected) {
      other.collect();
      game.collectCoin();
    } else if (other is ObstacleComponent) {
      if (isJumping) return;
      if (isSliding && other.type == ObstacleType.barrier) return;
      game.gameOver();
    }
  }
}
