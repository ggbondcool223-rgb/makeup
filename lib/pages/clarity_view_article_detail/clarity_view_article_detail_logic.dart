import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../db_clarity_view/data.dart';
import '../../db_clarity_view/db_clarity_view_entity.dart';
import '../../utils/index.dart';

class ClarityViewArticleDetailLogic extends GetxController {
  final ClarityViewDatabase _db = ClarityViewDatabase();

  Rx<MakeupArticle?> currentArticle = Rx<MakeupArticle?>(null);

  Rx<MakeupArticle?> nextArticle = Rx<MakeupArticle?>(null);

  final RxBool isSaved = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadArticle();
  }

  void _loadArticle() {
    try {
      final article = Get.arguments as MakeupArticle?;
      
      if (article != null) {
        currentArticle.value = article;
        _loadNextArticle(article);
      } else {
        errorToast('Article not found');
        Get.back();
      }
    } catch (e) {
      errorToast('Failed to load article: $e');
      Get.back();
    }
  }

  Future<void> _loadNextArticle(MakeupArticle current) async {
    try {
      final articles = await _db.getArticlesByCategory(current.category);
      
      if (articles.isEmpty) return;

      final currentIndex = articles.indexWhere((a) => a.id == current.id);
      
      if (currentIndex >= 0 && currentIndex < articles.length - 1) {
        nextArticle.value = articles[currentIndex + 1];
      } else if (articles.isNotEmpty) {
        nextArticle.value = articles[0];
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to load next article: $e');
      }
    }
  }

  int get estimatedReadTime {
    if (currentArticle.value == null) return 0;
    final wordCount = currentArticle.value!.content.length;
    final minutes = (wordCount / 200).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  String get categoryName {
    if (currentArticle.value == null) return '';
    
    switch (currentArticle.value!.category) {
      case MakeupCategory.knowledge:
        return 'Knowledge';
      case MakeupCategory.skills:
        return 'Skills';
      case MakeupCategory.experience:
        return 'Experience';
    }
  }

  void toggleSave() {
    isSaved.value = !isSaved.value;
    successToast(isSaved.value ? 'Article saved' : 'Article unsaved');
  }

  Future<void> shareArticle() async {
    try {
      if (currentArticle.value == null) return;
      
      await Share.share(
        'Check out this article: ${currentArticle.value!.title}\n\n'
        '${currentArticle.value!.content.substring(0, 100)}...\n\n'
        'Shared from ClarityView App',
        subject: currentArticle.value!.title,
      );
    } catch (e) {
      errorToast('Failed to share article: $e');
    }
  }

  void goToNextArticle() {
    if (nextArticle.value != null) {
      currentArticle.value = nextArticle.value;
      _loadNextArticle(nextArticle.value!);
      isSaved.value = false;
    } else {
      errorToast('No next article available');
    }
  }
}
