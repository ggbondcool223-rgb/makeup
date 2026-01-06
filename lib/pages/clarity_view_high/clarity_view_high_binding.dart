import 'package:get/get.dart';

import 'clarity_view_high_logic.dart';

class ClarityViewHighBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      ClarityViewHighLogic(),
      permanent: true,
    );
  }
}
