import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'clarity_view_makeup_guide_logic.dart';

class ClarityViewMakeupGuidePage extends GetView<ClarityViewMakeupGuideLogic> {
  const ClarityViewMakeupGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFFFD1DC), Color(0xFFFF69B4)],
            ),
          ),
        ),
        title: const Text('Makeup Guide'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategoryTabs(),

          Expanded(child: Obx(() => _buildArticleList())),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Obx(
        () => Row(
          children: [
            Expanded(
              child: _buildTabButton(
                'Knowledge',
                0,
                controller.currentTabIndex.value == 0,
                () => controller.switchTab(0),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _buildTabButton(
                'Skills',
                1,
                controller.currentTabIndex.value == 1,
                () => controller.switchTab(1),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _buildTabButton(
                'Experience',
                2,
                controller.currentTabIndex.value == 2,
                () => controller.switchTab(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(
    String title,
    int index,
    bool isActive,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFFF69B4) : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isActive ? const Color(0xFFFF69B4) : const Color(0xFFFFD1DC),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isActive ? Colors.white : const Color(0xFFFF69B4),
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArticleList() {
    final articles = controller.currentArticles;

    if (articles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.article_outlined,
              color: Colors.grey.shade300,
              size: 64.sp,
            ),
            SizedBox(height: 16.h),
            Text(
              controller.searchKeyword.value.isNotEmpty
                  ? 'No articles found'
                  : 'No articles available',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 16.sp),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refreshArticles,
      color: const Color(0xFFFF69B4),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        itemCount: articles.length,
        itemBuilder: (context, index) {
          final article = articles[index];
          return _buildArticleCard(article);
        },
      ),
    );
  }

  Widget _buildArticleCard(dynamic article) {
    return GestureDetector(
      onTap: () => controller.goToArticleDetail(article),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                bottomLeft: Radius.circular(16.r),
              ),
              child: Image.asset(
                article.thumbnail,
                width: 112.w,
                height: 112.h,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 112.w,
                    height: 112.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD1DC),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16.r),
                        bottomLeft: Radius.circular(16.r),
                      ),
                    ),
                    child: Icon(Icons.image, color: Colors.white, size: 48.sp),
                  );
                },
              ),
            ),

            Expanded(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: TextStyle(
                        color: Colors.grey.shade800,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      controller.getArticleSummary(article),
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 12.sp,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book,
                          color: const Color(0xFFFF69B4),
                          size: 14.sp,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '${controller.getEstimatedReadTime(article)} min read',
                          style: TextStyle(
                            color: const Color(0xFFFF69B4),
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        String searchText = '';
        return AlertDialog(
          title: const Text('Search Articles'),
          content: TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter keywords...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFFFF69B4)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(
                  color: Color(0xFFFF69B4),
                  width: 2,
                ),
              ),
            ),
            onChanged: (value) {
              searchText = value;
            },
            onSubmitted: (value) {
              controller.searchArticles(value);
              Navigator.pop(context);
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                controller.searchArticles('');
                Navigator.pop(context);
              },
              child: Text(
                'Clear',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ),
            TextButton(
              onPressed: () {
                controller.searchArticles(searchText);
                Navigator.pop(context);
              },
              child: const Text(
                'Search',
                style: TextStyle(color: Color(0xFFFF69B4)),
              ),
            ),
          ],
        );
      },
    );
  }
}
