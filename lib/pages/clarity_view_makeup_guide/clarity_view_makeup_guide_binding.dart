import 'package:get/get.dart';
import 'clarity_view_makeup_guide_logic.dart';

class ClarityViewMakeupGuideBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ClarityViewMakeupGuideLogic());
  }
}
