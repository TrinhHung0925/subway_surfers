import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../route.dart';

class HomeController extends GetxController {
  final _storage = GetStorage();
  var highScore = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadHighScore();
  }

  void _loadHighScore() {
    highScore.value = _storage.read('highScore') ?? 0;
  }

  void onPlay() {
    Get.toNamed(AppPage.gamePlay.routeName);
  }

  void onSettings() {
    Get.toNamed(AppPage.setting.routeName);
  }

  void refreshHighScore() {
    _loadHighScore();
  }

  onBack() {
    Get.back();
  }
}
