import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingController extends GetxController {
  final _storage = GetStorage();
  var soundEnabled = true.obs;
  var vibrationEnabled = true.obs;

  @override
  void onInit() {
    super.onInit();
    soundEnabled.value = _storage.read('soundEnabled') ?? true;
    vibrationEnabled.value = _storage.read('vibrationEnabled') ?? true;
  }

  void toggleSound() {
    soundEnabled.value = !soundEnabled.value;
    _storage.write('soundEnabled', soundEnabled.value);
  }

  void toggleVibration() {
    vibrationEnabled.value = !vibrationEnabled.value;
    _storage.write('vibrationEnabled', vibrationEnabled.value);
  }

  void resetHighScore() {
    _storage.write('highScore', 0);
  }

  onBack() {
    Get.back();
  }
}
