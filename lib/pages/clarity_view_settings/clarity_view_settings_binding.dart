import 'package:get/get.dart';
import 'clarity_view_settings_logic.dart';

class ClarityViewSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ClarityViewSettingsLogic());
  }
}
