import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'clarity_view_article_detail_logic.dart';

class ClarityViewArticleDetailPage
    extends GetView<ClarityViewArticleDetailLogic> {
  const ClarityViewArticleDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
        title: Obx(() => Text(controller.categoryName)),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: controller.shareArticle,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.currentArticle.value == null) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFFFF69B4)),
          );
        }

        return Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeaderImage(),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 24.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTitleAndMeta(),
                        SizedBox(height: 24.h),
                        _buildArticleBody(),
                        SizedBox(height: 100.h), // Space for bottom bar
                      ],
                    ),
                  ),
                ],
              ),
            ),

            _buildBottomActionBar(),
          ],
        );
      }),
    );
  }

  Widget _buildHeaderImage() {
    return Obx(() {
      final article = controller.currentArticle.value;

      return SizedBox(
        height: 256.h,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (article?.thumbnail != null)
              Image.asset(
                article!.thumbnail,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFFFD1DC),
                    child: Icon(
                      Icons.image,
                      size: 64.sp,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  );
                },
              )
            else
              Container(
                color: const Color(0xFFFFD1DC),
                child: Icon(
                  Icons.image,
                  size: 64.sp,
                  color: Colors.white.withOpacity(0.5),
                ),
              ),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.5)],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTitleAndMeta() {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.currentArticle.value?.title ?? '',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade900,
              height: 1.3,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Icon(Icons.schedule, color: const Color(0xFFFF69B4), size: 16.sp),
              SizedBox(width: 4.w),
              Text(
                '${controller.estimatedReadTime} min read',
                style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade500),
              ),
              SizedBox(width: 16.w),
              Icon(
                Icons.bookmark_border,
                color: const Color(0xFFFF69B4),
                size: 16.sp,
              ),
              SizedBox(width: 4.w),
              Text(
                controller.categoryName,
                style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildArticleBody() {
    return Obx(
      () => Text(
        controller.currentArticle.value?.content ?? '',
        style: TextStyle(
          fontSize: 16.sp,
          color: Colors.grey.shade700,
          height: 1.7,
        ),
      ),
    );
  }

  Widget _buildBottomActionBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Obx(
              () => GestureDetector(
                onTap: controller.toggleSave,
                child: Row(
                  children: [
                    Icon(
                      controller.isSaved.value
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: const Color(0xFFFF69B4),
                      size: 28.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      controller.isSaved.value ? 'Saved' : 'Save',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFFFF69B4),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            GestureDetector(
              onTap: controller.goToNextArticle,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFFFF69B4), Color(0xFFFFB6C1)],
                  ),
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF69B4).withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'Read Next Article',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
