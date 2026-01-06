import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:io';
import 'clarity_view_makeup_comparison_logic.dart';

class ClarityViewMakeupComparisonPage extends GetView<ClarityViewMakeupComparisonLogic> {
  const ClarityViewMakeupComparisonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Obx(
          () => Text(
            'Photo ${controller.currentPhotoIndex.value + 1} / ${controller.allPhotoPaths.length}',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: controller.deleteComparison,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: _buildPhotoPageView()),
          _buildPhotoIndicator(),
          _buildNoteSection(),
        ],
      ),
    );
  }

  Widget _buildPhotoPageView() {
    return Obx(
      () => PageView.builder(
        itemCount: controller.allPhotoPaths.length,
        onPageChanged: (index) {
          controller.currentPhotoIndex.value = index;
        },
        itemBuilder: (context, index) {
          return _buildSingleImage(
            controller.allPhotoPaths[index],
            controller.allPhotoLabels[index],
          );
        },
      ),
    );
  }

  Widget _buildSingleImage(String imagePath, String label) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (File(imagePath).existsSync())
          Image.file(File(imagePath), fit: BoxFit.contain)
        else
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_not_supported,
                  size: 64.sp,
                  color: Colors.grey,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Image not found',
                  style: TextStyle(color: Colors.grey, fontSize: 16.sp),
                ),
              ],
            ),
          ),
        Positioned(
          top: 16.h,
          left: 16.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: label == 'BEFORE'
                  ? Colors.black.withOpacity(0.7)
                  : const Color(0xFFFF69B4).withOpacity(0.9),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoIndicator() {
    return Obx(
      () => Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            controller.allPhotoPaths.length,
            (index) => Container(
              width: 8.w,
              height: 8.h,
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: controller.currentPhotoIndex.value == index
                    ? const Color(0xFFFF69B4)
                    : Colors.grey[600],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoteSection() {
    return Obx(() {
      final note = controller.noteController.value;
      if (note.isEmpty) {
        return Container();
      }

      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          border: Border(top: BorderSide(color: Colors.grey[800]!, width: 1)),
        ),
        child: Row(
          children: [
            Icon(Icons.note, color: const Color(0xFFFF69B4), size: 20.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                note,
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: Icon(Icons.edit, color: Colors.grey[400], size: 20.sp),
              onPressed: _showEditNoteDialog,
            ),
          ],
        ),
      );
    });
  }

  void _showEditNoteDialog() {
    final textController = TextEditingController(text: controller.noteController.value);

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Note'),
        content: TextField(
          controller: textController,
          maxLines: 3,
          maxLength: 200,
          decoration: const InputDecoration(
            hintText: 'Add your notes here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              controller.saveNote(textController.text);
              Get.back();
            },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFFF69B4),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
