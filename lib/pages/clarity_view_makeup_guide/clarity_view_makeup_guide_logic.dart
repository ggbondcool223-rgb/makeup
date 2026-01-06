import 'package:get/get.dart';
import '../../db_clarity_view/data.dart';
import '../../db_clarity_view/db_clarity_view_entity.dart';
import '../../utils/index.dart';

class ClarityViewMakeupGuideLogic extends GetxController {
  final ClarityViewDatabase _db = ClarityViewDatabase();

  final currentTabIndex = 0.obs;

  final RxList<MakeupArticle> knowledgeArticles = <MakeupArticle>[].obs;
  final RxList<MakeupArticle> skillsArticles = <MakeupArticle>[].obs;
  final RxList<MakeupArticle> experienceArticles = <MakeupArticle>[].obs;

  final RxString searchKeyword = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadArticles();
  }

  Future<void> _loadArticles() async {
    try {
      final knowledge = await _db.getArticlesByCategory(
        MakeupCategory.knowledge,
      );
      final skills = await _db.getArticlesByCategory(MakeupCategory.skills);
      final experience = await _db.getArticlesByCategory(
        MakeupCategory.experience,
      );

      knowledgeArticles.value = knowledge;
      skillsArticles.value = skills;
      experienceArticles.value = experience;
    } catch (e) {
      errorToast('Failed to load articles: $e');
    }
  }

  void switchTab(int index) {
    currentTabIndex.value = index;
    searchKeyword.value = '';
  }

  List<MakeupArticle> get currentArticles {
    List<MakeupArticle> articles;

    switch (currentTabIndex.value) {
      case 0:
        articles = knowledgeArticles;
        break;
      case 1:
        articles = skillsArticles;
        break;
      case 2:
        articles = experienceArticles;
        break;
      default:
        articles = knowledgeArticles;
    }

    if (searchKeyword.value.isNotEmpty) {
      return articles
          .where(
            (article) =>
                article.title.toLowerCase().contains(
                  searchKeyword.value.toLowerCase(),
                ) ||
                article.content.toLowerCase().contains(
                  searchKeyword.value.toLowerCase(),
                ),
          )
          .toList();
    }

    return articles;
  }

  String getArticleSummary(MakeupArticle article) {
    final content = article.content.trim();
    if (content.length <= 100) {
      return content;
    }
    return '${content.substring(0, 100)}...';
  }

  int getEstimatedReadTime(MakeupArticle article) {
    final wordCount = article.content.length;
    final minutes = (wordCount / 200).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  void searchArticles(String keyword) {
    searchKeyword.value = keyword.trim();
  }

  void goToArticleDetail(MakeupArticle article) {
    Get.toNamed('/clarity_view/article_detail', arguments: article);
  }

  Future<void> refreshArticles() async {
    await _loadArticles();
    successToast('Articles refreshed');
  }
}
