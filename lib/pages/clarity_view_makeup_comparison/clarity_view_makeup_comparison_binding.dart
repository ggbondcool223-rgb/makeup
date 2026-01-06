import 'package:get/get.dart';
import 'clarity_view_makeup_comparison_logic.dart';

class ClarityViewMakeupComparisonBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ClarityViewMakeupComparisonLogic());
  }
}
