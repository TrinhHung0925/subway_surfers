import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../resource/app_colors.dart';
import 'game_play_controller.dart';

class GamePlayView extends StatefulWidget {
  GamePlayView({super.key}) {
    if (!Get.isRegistered<GamePlayController>()) {
      Get.put(GamePlayController());
    }
  }

  @override
  State<GamePlayView> createState() => _GamePlayViewState();
}

class _GamePlayViewState extends State<GamePlayView> {
  var controller = Get.find<GamePlayController>();

  // Swipe detection - improved
  Offset? _swipeStart;
  bool _swipeConsumed = false;
  static const double _swipeThreshold = 12;
  static const double _velocityThreshold = 150;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.startGame();
    });
  }

  @override
  void dispose() {
    Get.delete<GamePlayController>();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    _swipeStart = details.localPosition;
    _swipeConsumed = false;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_swipeStart == null || _swipeConsumed) return;
    Offset delta = details.localPosition - _swipeStart!;

    if (delta.distance < _swipeThreshold) return;

    _swipeConsumed = true;
    _processSwipe(delta.dx, delta.dy);
  }

  void _onPanEnd(DragEndDetails details) {
    // Velocity-based detection for quick flicks
    if (!_swipeConsumed) {
      var v = details.velocity.pixelsPerSecond;
      if (v.distance > _velocityThreshold) {
        _processSwipe(v.dx, v.dy);
      }
    }
    _swipeStart = null;
    _swipeConsumed = false;
  }

  void _processSwipe(double dx, double dy) {
    if (dx.abs() > dy.abs()) {
      if (dx > 0) {
        controller.moveRight();
      } else {
        controller.moveLeft();
      }
    } else {
      if (dy < 0) {
        controller.jump();
      } else {
        controller.slide();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Flame Game + Swipe gesture
          GestureDetector(
            onPanStart: _onPanStart,
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            child: GameWidget(game: controller.game),
          ),

          // HUD overlay
          Obx(() {
            if (controller.isGameOver.value) return const SizedBox.shrink();
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: controller.onBack,
                      child: Container(
                        width: 38.w,
                        height: 38.w,
                        decoration: BoxDecoration(
                          color: Colors.black38,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(Icons.arrow_back_ios_new, color: AppColors.white, size: 16.w),
                      ),
                    ),
                    const Spacer(),
                    _buildHudBadge(
                      icon: Icons.directions_run,
                      value: '${controller.game.score.toInt()}',
                      color: AppColors.white,
                    ),
                    SizedBox(width: 12.w),
                    _buildHudBadge(
                      icon: Icons.monetization_on,
                      value: '${controller.game.coinCount}',
                      color: AppColors.coinGold,
                    ),
                  ],
                ),
              ),
            );
          }),

          // Game Over overlay
          Obx(() {
            if (!controller.isGameOver.value) return const SizedBox.shrink();
            return _buildGameOverOverlay();
          }),
        ],
      ),
    );
  }

  Widget _buildHudBadge({required IconData icon, required String value, required Color color}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18.w),
          SizedBox(width: 6.w),
          Text(
            value,
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: Colors.black54,
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 40.w),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.bgMedium, AppColors.bgDark],
            ),
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.5), width: 2),
            boxShadow: [
              BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 30),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'GAME OVER',
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w900,
                  color: AppColors.red,
                  letterSpacing: 3,
                ),
              ),
              SizedBox(height: 24.h),
              _buildScoreRow('Score', controller.totalScore.value),
              SizedBox(height: 8.h),
              _buildScoreRow('High Score', controller.highScore.value),

              if (controller.isNewHighScore.value) ...[
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: AppColors.coinGold.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.coinGold),
                  ),
                  child: Text(
                    'NEW HIGH SCORE!',
                    style: TextStyle(
                      fontSize: 14.sp, fontWeight: FontWeight.bold, color: AppColors.coinGold,
                    ),
                  ),
                ),
              ],

              SizedBox(height: 30.h),

              GestureDetector(
                onTap: () => controller.startGame(),
                child: Container(
                  width: 180.w,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.green, Color(0xFF1ABC9C)]),
                    borderRadius: BorderRadius.circular(30.r),
                    boxShadow: [
                      BoxShadow(color: AppColors.green.withValues(alpha: 0.4), blurRadius: 15),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.replay_rounded, color: AppColors.white, size: 24.w),
                      SizedBox(width: 8.w),
                      Text(
                        'PLAY AGAIN',
                        style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              GestureDetector(
                onTap: controller.onBack,
                child: Container(
                  width: 180.w,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(30.r),
                    border: Border.all(color: AppColors.white.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.home_rounded, color: AppColors.white, size: 24.w),
                      SizedBox(width: 8.w),
                      Text(
                        'HOME',
                        style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.bold, color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreRow(String label, int value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 16.sp, color: AppColors.textGray)),
        Text(
          value.toString(),
          style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: AppColors.white),
        ),
      ],
    );
  }
}
