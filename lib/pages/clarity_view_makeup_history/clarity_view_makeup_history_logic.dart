import 'package:get/get.dart';
import 'package:clarity_view/db_clarity_view/data.dart';
import 'package:clarity_view/db_clarity_view/db_clarity_view_entity.dart';

class ClarityViewMakeupHistoryLogic extends GetxController {
  final _db = ClarityViewDatabase();

  final currentYear = DateTime.now().year.obs;
  final currentMonth = DateTime.now().month.obs;

  final selectedDay = Rx<int?>(null);

  final markedDates = <int>[].obs;

  final monthlyUsageDays = 0.obs;
  final streakDays = 0.obs;
  final totalPhotos = 0.obs;

  final selectedDayUsageRecord = Rx<MakeupUsageRecord?>(null);
  final selectedDayComparisons = <MakeupComparison>[].obs;

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadData();
  }

  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      await Future.wait([_loadMonthData(), _loadStatistics()]);

      print('=== Makeup History Debug ===');
      print('Monthly Usage Days: ${monthlyUsageDays.value}');
      print('Streak Days: ${streakDays.value}');
      print('Total Photos: ${totalPhotos.value}');
      print('Marked Dates: $markedDates');
      print('===========================');

      final today = DateTime.now();
      if (today.year == currentYear.value &&
          today.month == currentMonth.value) {
        await onDaySelected(today.day);
      }
    } catch (e) {
      print('Error loading data: $e');
      Get.snackbar(
        'Error',
        'Failed to load makeup history',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadMonthData() async {
    try {
      final records = await _db.getUsageRecordsByMonth(
        currentYear.value,
        currentMonth.value,
      );

      markedDates.clear();
      for (var record in records) {
        markedDates.add(record.date.day);
      }
    } catch (e) {
      print('Error loading month data: $e');
    }
  }

  Future<void> _loadStatistics() async {
    try {
      final monthDays = await _db.getMonthlyUsageDays(
        currentYear.value,
        currentMonth.value,
      );
      final streak = await _db.getStreakDays();
      final photos = await _db.getTotalComparisonCount();

      monthlyUsageDays.value = monthDays;
      streakDays.value = streak;
      totalPhotos.value = photos;
    } catch (e) {
      print('Error loading statistics: $e');
    }
  }

  Future<void> onPreviousMonth() async {
    if (currentMonth.value == 1) {
      currentMonth.value = 12;
      currentYear.value--;
    } else {
      currentMonth.value--;
    }

    selectedDay.value = null;
    selectedDayUsageRecord.value = null;
    selectedDayComparisons.clear();

    await _loadMonthData();
  }

  Future<void> onNextMonth() async {
    if (currentMonth.value == 12) {
      currentMonth.value = 1;
      currentYear.value++;
    } else {
      currentMonth.value++;
    }

    selectedDay.value = null;
    selectedDayUsageRecord.value = null;
    selectedDayComparisons.clear();

    await _loadMonthData();
  }

  Future<void> onDaySelected(int day) async {
    selectedDay.value = day;

    try {
      final selectedDate = DateTime(currentYear.value, currentMonth.value, day);

      final usageRecord = await _db.getUsageRecordByDate(selectedDate);
      selectedDayUsageRecord.value = usageRecord;

      final comparisons = await _db.getComparisonsByDate(selectedDate);
      selectedDayComparisons.value = comparisons;

      print('=== Selected Day Debug ===');
      print('Selected date: $selectedDate');
      print(
        'Usage record: ${usageRecord != null ? 'Found (ID: ${usageRecord.id}, ${usageRecord.durationSeconds}s)' : 'Not found'}',
      );
      print('Comparisons found: ${comparisons.length}');
      if (comparisons.isNotEmpty) {
        for (var comp in comparisons) {
          print('  - Comparison: ${comp.id}');
          print('    Before: ${comp.beforeImagePath}');
          print('    After: ${comp.afterImagePath ?? "null"}');
        }
      }
      print('=========================');
    } catch (e) {
      print('Error loading day data: $e');
      Get.snackbar(
        'Error',
        'Failed to load data for this day',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> onViewPhotoDetail(MakeupComparison comparison) async {
    final result = await Get.toNamed(
      '/clarity_view/makeup_comparison',
      arguments: comparison,
    );

    if (result == true && selectedDay.value != null) {
      await onDaySelected(selectedDay.value!);
    }
  }

  Future<void> onRefresh() async {
    await _loadData();
    Get.snackbar(
      'Success',
      'Data refreshed',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  bool isToday(int day) {
    final today = DateTime.now();
    return today.year == currentYear.value &&
        today.month == currentMonth.value &&
        today.day == day;
  }

  String get monthTitle {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[currentMonth.value - 1]} ${currentYear.value}';
  }

  int get daysInMonth {
    return DateTime(currentYear.value, currentMonth.value + 1, 0).day;
  }

  int get firstWeekdayOfMonth {
    return DateTime(currentYear.value, currentMonth.value, 1).weekday % 7;
  }

  String formatDuration(int seconds) {
    if (seconds < 60) {
      return '$seconds sec';
    } else {
      final minutes = (seconds / 60).floor();
      return '$minutes min';
    }
  }

  String formatSelectedDate() {
    if (selectedDay.value == null) return '';
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[currentMonth.value - 1]} ${selectedDay.value}';
  }
}
