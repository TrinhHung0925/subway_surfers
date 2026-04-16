import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../game/subway_game.dart';
import '../../service/sound_service.dart';

class GamePlayController extends GetxController {
  late SubwaySurfersGame game;
  final _storage = GetStorage();

  var isGameOver = false.obs;
  var totalScore = 0.obs;
  var highScore = 0.obs;
  var isNewHighScore = false.obs;

  @override
  void onInit() {
    super.onInit();
    game = SubwaySurfersGame();
    game.onGameOverCallback = _onGameOver;
  }

  void startGame() {
    int savedHigh = _storage.read('highScore') ?? 0;
    game.startGame(savedHigh);
    isGameOver.value = false;
    isNewHighScore.value = false;
  }

  void _onGameOver() {
    isGameOver.value = true;
    totalScore.value = game.totalScore;
    highScore.value = game.highScore;
    isNewHighScore.value = game.totalScore >= game.highScore && game.totalScore > 0;
    _storage.write('highScore', game.highScore);
  }

  void moveLeft() => game.moveLeft();
  void moveRight() => game.moveRight();
  void jump() => game.jump();
  void slide() => game.slide();

  void onBack() {
    SoundService.instance.stopBgm();
    Get.back();
  }
}
