import 'package:get/get.dart';
import 'clarity_view_makeup_history_logic.dart';

class ClarityViewMakeupHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ClarityViewMakeupHistoryLogic());
  }
}
