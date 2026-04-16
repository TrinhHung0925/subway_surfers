import 'dart:math';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../service/sound_service.dart';
import 'components/road_component.dart';
import 'components/player_component.dart';
import 'components/obstacle_component.dart';
import 'components/coin_component.dart';

class SubwaySurfersGame extends FlameGame with HasCollisionDetection {
  late PlayerComponent player;
  late RoadComponent road;
  final Random rng = Random();
  final SoundService _sound = SoundService.instance;

  // Game state
  double speed = 350.0;
  double score = 0;
  int coinCount = 0;
  int highScore = 0;
  bool isGameOver = false;
  bool isStarted = false;
  double elapsed = 0;
  double roadOffset = 0;

  double _obstacleTimer = 1.5;
  double _coinTimer = 0.5;

  static const double baseSpeed = 350.0;
  static const double maxSpeed = 900.0;
  static const double speedIncrement = 8.0;

  VoidCallback? onGameOverCallback;

  double get trackLeft => 0.0;
  double get trackRight => size.x;
  double get trackWidth => trackRight - trackLeft;
  double get laneWidth => trackWidth / 3;
  double get playerY => size.y * 0.75;

  double laneCenter(int lane) => trackLeft + laneWidth * (lane + 0.5);

  @override
  Color backgroundColor() => const Color(0xFF1A1A2E);

  @override
  Future<void> onLoad() async {
    road = RoadComponent();
    add(road);
    player = PlayerComponent();
    add(player);
  }

  void startGame(int savedHighScore) {
    highScore = savedHighScore;
    speed = baseSpeed;
    score = 0;
    coinCount = 0;
    elapsed = 0;
    roadOffset = 0;
    isGameOver = false;
    isStarted = true;
    _obstacleTimer = 1.5;
    _coinTimer = 0.5;

    children.whereType<ObstacleComponent>().toList().forEach((o) => o.removeFromParent());
    children.whereType<CoinComponent>().toList().forEach((c) => c.removeFromParent());

    player.reset();
    _sound.startBgm();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!isStarted || isGameOver) return;

    elapsed += dt;
    speed = min(maxSpeed, baseSpeed + elapsed * speedIncrement);
    score += speed * dt * 0.01;
    roadOffset = (roadOffset + speed * dt) % 40.0;

    _obstacleTimer -= dt;
    if (_obstacleTimer <= 0) {
      _spawnObstacle();
      double interval = max(0.6, 1.5 - elapsed * 0.01);
      _obstacleTimer = interval * (0.7 + rng.nextDouble() * 0.6);
    }

    _coinTimer -= dt;
    if (_coinTimer <= 0) {
      _spawnCoins();
      _coinTimer = 0.6 * (0.5 + rng.nextDouble() * 1.0);
    }
  }

  void _spawnObstacle() {
    int lane = rng.nextInt(3);
    ObstacleType type = rng.nextBool() ? ObstacleType.train : ObstacleType.barrier;
    int colorIdx = rng.nextInt(4);
    double w = laneWidth * 0.78;
    double h = type == ObstacleType.train ? laneWidth * 2.0 : laneWidth * 0.55;

    add(ObstacleComponent(
      lane: lane,
      type: type,
      colorIndex: colorIdx,
      obstacleSize: Vector2(w, h),
    ));

    if (rng.nextDouble() < 0.3 && elapsed > 10) {
      int lane2 = (lane + 1 + rng.nextInt(2)) % 3;
      ObstacleType type2 = rng.nextBool() ? ObstacleType.train : ObstacleType.barrier;
      double h2 = type2 == ObstacleType.train ? laneWidth * 2.0 : laneWidth * 0.55;
      add(ObstacleComponent(
        lane: lane2,
        type: type2,
        colorIndex: rng.nextInt(4),
        obstacleSize: Vector2(w, h2),
      ));
    }
  }

  void _spawnCoins() {
    int lane = rng.nextInt(3);
    int count = 2 + rng.nextInt(3);
    double coinSize = laneWidth * 0.28;
    for (int i = 0; i < count; i++) {
      add(CoinComponent(
        lane: lane,
        startY: -50.0 - i * 45.0,
        coinSize: coinSize,
      ));
    }
  }

  void collectCoin() {
    coinCount += 10;
    _sound.playCoinSound();
    _sound.vibrateCoin();
  }

  void gameOver() {
    if (isGameOver) return;
    isGameOver = true;
    isStarted = false;
    int total = totalScore;
    if (total > highScore) {
      highScore = total;
    }
    _sound.stopBgm();
    _sound.playCrashSound();
    _sound.vibrateCrash();
    onGameOverCallback?.call();
  }

  int get totalScore => score.toInt() + coinCount;

  void moveLeft() {
    if (!isStarted || isGameOver) return;
    player.moveLeft();
    _sound.vibrateCoin(); // light feedback on swipe
  }

  void moveRight() {
    if (!isStarted || isGameOver) return;
    player.moveRight();
    _sound.vibrateCoin();
  }

  void jump() {
    if (!isStarted || isGameOver) return;
    player.jump();
  }

  void slide() {
    if (!isStarted || isGameOver) return;
    player.slide();
  }
}
