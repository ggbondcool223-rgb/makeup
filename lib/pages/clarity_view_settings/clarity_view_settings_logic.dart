import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../utils/user_preferences.dart';
import '../../utils/index.dart';
import '../clarity_view_mirror/clarity_view_mirror_logic.dart';

class ClarityViewSettingsLogic extends GetxController {
  final UserPreferences _prefs = UserPreferences();

  final RxBool weatherDisplayEnabled = true.obs;

  final RxString appVersion = '1.0.0'.obs;
  final RxString appName = 'ClarityView'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadPreferences();
    _loadAppInfo();
  }

  Future<void> _loadPreferences() async {
    try {
      await _prefs.init();
      weatherDisplayEnabled.value = _prefs.weatherDisplayEnabled;
    } catch (e) {
      errorToast('Failed to load preferences: $e');
    }
  }

  Future<void> _loadAppInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appName.value = packageInfo.appName;
      appVersion.value = packageInfo.version;
    } catch (e) {
      appName.value = 'ClarityView';
      appVersion.value = '1.0.0';
    }
  }

  Future<void> toggleWeatherDisplay(bool value) async {
    try {
      final success = await _prefs.setWeatherDisplayEnabled(value);
      if (success) {
        weatherDisplayEnabled.value = value;
        successToast(value ? 'Weather display enabled' : 'Weather display disabled');
        
        _updateMirrorWeatherDisplay(value);
      } else {
        errorToast('Failed to update weather display settings');
      }
    } catch (e) {
      errorToast('Failed to save settings: $e');
    }
  }
  
  void _updateMirrorWeatherDisplay(bool value) {
    try {
      if (Get.isRegistered<ClarityViewMirrorLogic>()) {
        final mirrorLogic = Get.find<ClarityViewMirrorLogic>();
        mirrorLogic.weatherDisplayEnabled.value = value;
      }
    } catch (e) {
    }
  }

  void goToMakeupGuide() {
    Get.toNamed('/clarity_view/makeup_guide');
  }

  void goToMakeupHistory() {
    Get.toNamed('/clarity_view/makeup_history');
  }
}
