import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'clarity_view_mirror_logic.dart';
import '../../db_clarity_view/data.dart';
import '../../db_clarity_view/db_clarity_view_entity.dart';
import '../../utils/index.dart';

class ClarityViewMirrorPage extends GetView<ClarityViewMirrorLogic> {
  const ClarityViewMirrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: controller.onScreenTap,
        onScaleStart: controller.onScaleStart,
        onScaleUpdate: (details) {
          if (details.scale == 1.0) {
            controller.onVerticalDragUpdate(details.focalPointDelta.dy);
          } else {
            controller.onScaleUpdate(details);
          }
        },
        onScaleEnd: controller.onScaleEnd,
        child: Stack(
          children: [
            _buildCameraOrBackground(),

            Container(
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05)),
            ),

            Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 52.h),
                  child: _buildTopBar(),
                ),

                const Spacer(),

                _buildBottomControls(),
              ],
            ),

            Obx(
              () =>
                  controller.timerState.value !=
                      ClarityViewMirrorLogic.timerStateIdle
                  ? _buildTimerDisplay()
                  : const SizedBox.shrink(),
            ),

            _buildTimerButton(),

            _buildFloatingGuideButton(),

            _buildContrastIndicator(),

            _buildZoomIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraOrBackground() {
    return Obx(() {
      if (controller.isCameraInitialized.value &&
          controller.cameraController != null) {
        return Transform.scale(
          scale: controller.zoomScale.value,
          child: ColorFiltered(
            colorFilter: ColorFilter.matrix(
              _getContrastMatrix(controller.contrast.value),
            ),
            child: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width:
                      controller.cameraController!.value.previewSize?.height ??
                      1,
                  height:
                      controller.cameraController!.value.previewSize?.width ??
                      1,
                  child: CameraPreview(controller.cameraController!),
                ),
              ),
            ),
          ),
        );
      } else {
        return _buildBackground();
      }
    });
  }

  List<double> _getContrastMatrix(double contrast) {
    final translate = (1 - contrast) / 2 * 255;
    return [
      contrast,
      0,
      0,
      0,
      translate,
      0,
      contrast,
      0,
      0,
      translate,
      0,
      0,
      contrast,
      0,
      translate,
      0,
      0,
      0,
      1,
      0,
    ];
  }

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/bg.jpeg'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(
            () => controller.weatherDisplayEnabled.value
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              controller.weatherIcon,
                              color: controller.weatherIconColor,
                              size: 32.sp,
                            ),
                            SizedBox(width: 4.w),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.temperatureString,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  controller.weatherDescription.value,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.sp,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          GestureDetector(
            onTap: () => Get.toNamed('/clarity_view/settings'),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24.r),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: 46.w,
                  height: 46.h,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Icon(Icons.settings, color: Colors.white, size: 26.sp),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerButton() {
    return Positioned(
      top: 110.h,
      right: 20.w,
      child: GestureDetector(
        onTap: () => _showTimerConfigDialog(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: 46.w,
              height: 46.h,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Icon(Icons.timer, color: Colors.white, size: 26.sp),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black.withOpacity(0.3), Colors.transparent],
        ),
      ),
      padding: EdgeInsets.only(bottom: 32.h, top: 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: controller.onCameraTap,
            child: Container(
              width: 70.w,
              height: 70.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(35.r),
                border: Border.all(color: const Color(0xFFFF69B4), width: 5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF69B4).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.camera_alt,
                color: const Color(0xFFFF69B4),
                size: 28.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingGuideButton() {
    return Positioned(
      top: 168.h,
      right: 20.w,
      child: GestureDetector(
        onTap: () => _showGuideBottomSheet(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: 46.w,
              height: 46.h,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Icon(Icons.menu_book, color: Colors.white, size: 24.sp),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContrastIndicator() {
    return Positioned(
      right: 12.w,
      top: 0,
      bottom: 0,
      child: Center(
        child: Obx(() {
          final contrast = controller.contrast.value;
          final percentage = ((contrast - 0.5) / 1.5); // 转换为 0-1
          final isVisible = controller.showContrastIndicator.value;

          return AnimatedOpacity(
            opacity: isVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: AnimatedScale(
              scale: isVisible ? 1.0 : 0.8,
              duration: const Duration(milliseconds: 300),
              child: Container(
                width: 4.w,
                height: 300.h,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2.r),
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    Align(
                      alignment: Alignment(0, -1 + percentage * 2),
                      child: Container(
                        width: 8.w,
                        height: 24.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildZoomIndicator() {
    return Positioned(
      left: 20.w,
      top: 0,
      bottom: 0,
      child: Center(
        child: Obx(() {
          final zoom = controller.zoomScale.value;
          final isVisible = controller.showZoomIndicator.value;

          return AnimatedOpacity(
            opacity: isVisible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: AnimatedScale(
              scale: isVisible ? 1.0 : 0.8,
              duration: const Duration(milliseconds: 300),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20.r),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.zoom_in, color: Colors.white, size: 20.sp),
                        SizedBox(width: 8.w),
                        Text(
                          '${zoom.toStringAsFixed(1)}x',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }


  Future<void> _showTimerConfigDialog() async {
    try {
      final presets = await ClarityViewDatabase().getAllTimerPresets();

      if (presets.isEmpty) {
        errorToast('No timer presets available');
        return;
      }

      showDialog(
        context: Get.context!,
        barrierDismissible: true,
        barrierColor: Colors.black.withOpacity(0.5),
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64.w,
                      height: 64.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF69B4), Color(0xFFFF1493)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF69B4).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.timer,
                        color: Colors.white,
                        size: 32.sp,
                      ),
                    ),

                    SizedBox(height: 16.h),

                    Text(
                      'Select Makeup Timer',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        letterSpacing: 0.5,
                      ),
                    ),

                    SizedBox(height: 8.h),

                    Text(
                      'Choose your makeup routine',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey[600],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    ...presets.map((preset) {
                      return Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Get.back();
                              controller.startTimer(preset);
                            },
                            borderRadius: BorderRadius.circular(16.r),
                            child: Container(
                              padding: EdgeInsets.all(16.w),
                              decoration: BoxDecoration(
                                color: _getPresetColor(
                                  preset.type,
                                ).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(
                                  color: _getPresetColor(
                                    preset.type,
                                  ).withOpacity(0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48.w,
                                    height: 48.h,
                                    decoration: BoxDecoration(
                                      color: _getPresetColor(
                                        preset.type,
                                      ).withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    child: Icon(
                                      _getPresetIcon(preset.type),
                                      color: _getPresetColor(preset.type),
                                      size: 24.sp,
                                    ),
                                  ),

                                  SizedBox(width: 16.w),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          preset.name,
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Wrap(
                                          spacing: 8.w,
                                          runSpacing: 4.h,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.access_time,
                                                  size: 13.sp,
                                                  color: Colors.grey[600],
                                                ),
                                                SizedBox(width: 3.w),
                                                Text(
                                                  '${preset.totalMinutes} min',
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.layers,
                                                  size: 13.sp,
                                                  color: Colors.grey[600],
                                                ),
                                                SizedBox(width: 3.w),
                                                Text(
                                                  '${preset.steps.length} steps',
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16.sp,
                                    color: _getPresetColor(preset.type),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),

                    SizedBox(height: 12.h),

                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Get.back(),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      errorToast('Failed to load presets: $e');
    }
  }

  Color _getPresetColor(String type) {
    switch (type) {
      case 'quick':
        return Colors.orange;
      case 'daily':
        return Colors.blue;
      case 'full':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getPresetIcon(String type) {
    switch (type) {
      case 'quick':
        return Icons.bolt; // 闪电图标表示快速
      case 'daily':
        return Icons.wb_sunny; // 太阳图标表示日常
      case 'full':
        return Icons.star; // 星星图标表示完整
      default:
        return Icons.timer;
    }
  }

  Widget _buildTimerDisplay() {
    return Positioned(
      top: 120.h,
      left: 20.w,
      right: 80.w,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Text(
                    controller.currentStepName,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                SizedBox(height: 8.h),

                Obx(
                  () => Text(
                    controller.formattedRemainingTime,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                SizedBox(height: 8.h),

                Obx(
                  () => ClipRRect(
                    borderRadius: BorderRadius.circular(4.r),
                    child: LinearProgressIndicator(
                      value: controller.currentStepProgress,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF13ec37),
                      ),
                      minHeight: 6.h,
                    ),
                  ),
                ),

                SizedBox(height: 12.h),

                Obx(
                  () => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildTimerControlButton(
                        icon:
                            controller.timerState.value ==
                                ClarityViewMirrorLogic.timerStateRunning
                            ? Icons.pause
                            : Icons.play_arrow,
                        label:
                            controller.timerState.value ==
                                ClarityViewMirrorLogic.timerStateRunning
                            ? 'Pause'
                            : 'Resume',
                        onTap: () {
                          if (controller.timerState.value ==
                              ClarityViewMirrorLogic.timerStateRunning) {
                            controller.pauseTimer();
                          } else {
                            controller.resumeTimer();
                          }
                        },
                      ),

                      _buildTimerControlButton(
                        icon: Icons.skip_next,
                        label: 'Skip',
                        onTap: controller.skipCurrentStep,
                      ),

                      _buildTimerControlButton(
                        icon: Icons.stop,
                        label: 'Stop',
                        onTap: controller.stopTimer,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimerControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16.sp),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(color: Colors.white, fontSize: 12.sp),
            ),
          ],
        ),
      ),
    );
  }


  Future<void> _showGuideBottomSheet() async {
    await controller.onFloatingGuideTap();

    if (!controller.articlesLoaded.value) {
      errorToast('Failed to load articles');
      return;
    }

    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Column(
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),

            SizedBox(height: 16.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                'Makeup Guide',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),

            SizedBox(height: 16.h),

            Expanded(
              child: Obx(
                () => ListView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  children: [
                    _buildArticleSection(
                      'Knowledge',
                      controller.knowledgeArticles,
                      MakeupCategory.knowledge,
                    ),
                    SizedBox(height: 16.h),
                    _buildArticleSection(
                      'Skills',
                      controller.skillsArticles,
                      MakeupCategory.skills,
                    ),
                    SizedBox(height: 16.h),
                    _buildArticleSection(
                      'Experience',
                      controller.experienceArticles,
                      MakeupCategory.experience,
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

  Widget _buildArticleSection(
    String title,
    List<MakeupArticle> articles,
    MakeupCategory category,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              controller.getCategoryIcon(category),
              size: 20.sp,
              color: const Color(0xFFFF69B4),
            ),
            SizedBox(width: 8.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),

        SizedBox(height: 8.h),

        ...articles.map((article) => _buildArticleItem(article)).toList(),
      ],
    );
  }

  Widget _buildArticleItem(MakeupArticle article) {
    return Obx(() {
      final isExpanded = controller.expandedArticleId.value == article.id;

      return Container(
        margin: EdgeInsets.only(bottom: 8.h),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 4.h,
              ),
              title: Text(
                article.title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              trailing: Icon(
                isExpanded ? Icons.expand_less : Icons.expand_more,
                color: Colors.grey[600],
              ),
              onTap: () => controller.toggleArticleExpansion(article.id),
            ),

            if (isExpanded)
              Padding(
                padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.getArticleSummary(article),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey[700],
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    GestureDetector(
                      onTap: () {
                        Get.back(); // 关闭抽屉
                        controller.goToArticleDetail(article);
                      },
                      child: Text(
                        'Read More →',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFFFF69B4),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }
}
