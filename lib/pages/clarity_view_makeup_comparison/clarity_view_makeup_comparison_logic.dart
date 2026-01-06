import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:clarity_view/db_clarity_view/db_clarity_view_entity.dart';
import 'package:clarity_view/db_clarity_view/data.dart';
import 'package:clarity_view/utils/index.dart';

class ClarityViewMakeupComparisonLogic extends GetxController {
  final _db = ClarityViewDatabase();

  late MakeupComparison comparison;

  final allPhotoPaths = <String>[].obs;

  final allPhotoLabels = <String>[].obs;

  final currentPhotoIndex = 0.obs;

  final noteController = RxString('');

  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments is MakeupComparison) {
      comparison = Get.arguments as MakeupComparison;
      noteController.value = comparison.note ?? '';

      _parseAllPhotos();
    }
  }

  void _parseAllPhotos() {
    allPhotoPaths.clear();
    allPhotoLabels.clear();

    allPhotoPaths.add(comparison.beforeImagePath);
    allPhotoLabels.add('BEFORE');

    if (comparison.tags != null && comparison.tags!.isNotEmpty) {
      for (int i = 0; i < comparison.tags!.length; i++) {
        allPhotoPaths.add(comparison.tags![i]);
        allPhotoLabels.add('STEP ${i + 1}');
      }
    }

    if (comparison.afterImagePath != null) {
      allPhotoPaths.add(comparison.afterImagePath!);
      final stepCount = (comparison.tags?.length ?? 0) + 1;
      allPhotoLabels.add('STEP $stepCount (FINAL)');
    }
  }

  Future<void> saveNote(String note) async {
    try {
      final updatedComparison = MakeupComparison(
        id: comparison.id,
        beforeImagePath: comparison.beforeImagePath,
        afterImagePath: comparison.afterImagePath,
        thumbnailPath: comparison.thumbnailPath,
        createdAt: comparison.createdAt,
        note: note.isEmpty ? null : note,
        tags: comparison.tags,
      );

      await _db.updateComparison(updatedComparison);
      comparison = updatedComparison;
      noteController.value = note;

      successToast('Note saved successfully');
    } catch (e) {
      print('Error saving note: $e');
      errorToast('Failed to save note');
    }
  }

  Future<void> deleteComparison() async {
    try {
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Delete Photo'),
          content: const Text(
            'Are you sure you want to delete this comparison?',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFFF1493),
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await _db.deleteComparison(comparison.id);
        successToast('Photo deleted successfully');
        Get.back(result: true);
      }
    } catch (e) {
      print('Error deleting comparison: $e');
      errorToast('Failed to delete photo');
    }
  }

  @override
  void onClose() {
    super.onClose();
  }
}
