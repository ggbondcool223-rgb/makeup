import 'package:get/get.dart';
import 'clarity_view_mirror_logic.dart';

class ClarityViewMirrorBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ClarityViewMirrorLogic());
  }
}
