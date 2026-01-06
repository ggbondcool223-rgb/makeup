import 'package:get/get.dart';
import 'clarity_view_article_detail_logic.dart';

class ClarityViewArticleDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ClarityViewArticleDetailLogic());
  }
}
