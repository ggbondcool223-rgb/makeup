import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:clarity_view/db_clarity_view/db_clarity_view_entity.dart';
import 'dart:io';
import 'clarity_view_makeup_history_logic.dart';

class ClarityViewMakeupHistoryPage
    extends GetView<ClarityViewMakeupHistoryLogic> {
  const ClarityViewMakeupHistoryPage({super.key});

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
        title: const Text('Makeup History'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Icon(Icons.calendar_today, size: 24.sp),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final hasAnyData =
            controller.monthlyUsageDays.value > 0 ||
            controller.totalPhotos.value > 0;

        if (!hasAnyData) {
          return _buildEmptyState();
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              _buildStatsCards(),
              _buildCalendarSection(),
              _buildDayDetails(),
              SizedBox(height: 32.h),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatsCards() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
      child: Obx(
        () => Row(
          children: [
            Expanded(
              child: _buildStatCard(
                value: controller.monthlyUsageDays.value.toString(),
                label: 'Days This Month',
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFF69B4), Color(0xFFFF8FC7)],
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildStatCard(
                value: controller.streakDays.value.toString(),
                label: 'Days Streak',
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFAB7FD5), Color(0xFFC59FE5)],
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _buildStatCard(
                value: controller.totalPhotos.value.toString(),
                label: 'Total Photos',
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF5DADE2), Color(0xFF85C1E9)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required Gradient gradient,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(16.w),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 30.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 9.sp,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarSection() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: EdgeInsets.all(16.w),
        child: Obx(
          () => Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.chevron_left, color: Colors.grey[400]),
                    onPressed: controller.onPreviousMonth,
                  ),
                  Text(
                    controller.monthTitle,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right, color: Colors.grey[400]),
                    onPressed: controller.onNextMonth,
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _buildWeekdayHeaders(),
              SizedBox(height: 8.h),
              _buildCalendarGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeekdayHeaders() {
    final weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return Row(
      children: weekdays.map((day) {
        return Expanded(
          child: Center(
            child: Text(
              day,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarGrid() {
    final totalCells =
        ((controller.daysInMonth + controller.firstWeekdayOfMonth) / 7).ceil() *
        7;

    return GridView.builder(
      key: ValueKey('calendar_${controller.selectedDay.value}'),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
        mainAxisSpacing: 8.h,
        crossAxisSpacing: 8.w,
      ),
      itemCount: totalCells,
      itemBuilder: (context, index) {
        final day = index - controller.firstWeekdayOfMonth + 1;

        if (day <= 0 || day > controller.daysInMonth) {
          return Container();
        }

        final isMarked = controller.markedDates.contains(day);
        final isCurrent = controller.isToday(day);
        final isSelected = controller.selectedDay.value == day;

        return _buildCalendarDay(
          day: day,
          isMarked: isMarked,
          isCurrent: isCurrent,
          isSelected: isSelected,
          onTap: () => controller.onDaySelected(day),
        );
      },
    );
  }

  Widget _buildCalendarDay({
    required int day,
    required bool isMarked,
    required bool isCurrent,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: isCurrent && !isSelected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFF69B4), Color(0xFFFFB6C1)],
                )
              : null,
          color: isSelected
              ? const Color(0xFFFFD1E8)
              : (!isCurrent
                    ? (isMarked ? const Color(0xFFFFF0F5) : null)
                    : null),
          border: isSelected
              ? Border.all(color: const Color(0xFFFF1493), width: 2.5.w)
              : null,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF69B4).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                '$day',
                style: TextStyle(
                  color: isSelected
                      ? const Color(0xFFFF1493)
                      : (isCurrent ? Colors.white : Colors.grey[700]),
                  fontSize: isSelected ? 15.sp : 14.sp,
                  fontWeight: isCurrent || isMarked || isSelected
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
            if (isMarked && !isCurrent && !isSelected)
              Positioned(
                bottom: 6.h,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 6.w,
                    height: 6.h,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF69B4),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayDetails() {
    return Obx(() {
      if (controller.selectedDay.value == null) {
        return Container();
      }

      final hasData =
          controller.selectedDayUsageRecord.value != null ||
          controller.selectedDayComparisons.isNotEmpty;

      if (!hasData) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(32.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 48.sp,
                  color: Colors.grey[300],
                ),
                SizedBox(height: 16.h),
                Text(
                  'No data for this day',
                  style: TextStyle(color: Colors.grey[500], fontSize: 14.sp),
                ),
              ],
            ),
          ),
        );
      }

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today - ${controller.formatSelectedDate()}',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 12.h),
            if (controller.selectedDayUsageRecord.value != null)
              _buildUsageTimeCard(),
            if (controller.selectedDayComparisons.isNotEmpty)
              SizedBox(height: 16.h),
            if (controller.selectedDayComparisons.isNotEmpty)
              _buildPhotosCard(),
          ],
        ),
      );
    });
  }

  Widget _buildUsageTimeCard() {
    final record = controller.selectedDayUsageRecord.value!;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(20.w),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFB6C1), Color(0xFFFF69B4)],
              ),
            ),
            child: Icon(Icons.access_time, color: Colors.white, size: 20.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Usage Time',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12.sp),
                ),
                SizedBox(height: 4.h),
                Text(
                  controller.formatDuration(record.durationSeconds),
                  style: TextStyle(
                    color: Colors.grey[800],
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.show_chart, color: const Color(0xFFFF69B4), size: 24.sp),
        ],
      ),
    );
  }

  Widget _buildPhotosCard() {
    final comparisons = controller.selectedDayComparisons;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Photos (${comparisons.length})',
                style: TextStyle(
                  color: Colors.grey[800],
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'View All',
                style: TextStyle(
                  color: const Color(0xFFFF69B4),
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 0.75,
            ),
            itemCount: comparisons.length > 2 ? 2 : comparisons.length,
            itemBuilder: (context, index) {
              final comparison = comparisons[index];
              return _buildPhotoItem(comparison);
            },
          ),
          if (comparisons.isNotEmpty && comparisons.first.note != null)
            Container(
              margin: EdgeInsets.only(top: 16.h),
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Icon(Icons.note, color: const Color(0xFFFF69B4), size: 16.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      comparisons.first.note ?? '',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPhotoItem(MakeupComparison comparison) {
    return GestureDetector(
      onTap: () => controller.onViewPhotoDetail(comparison),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (File(comparison.beforeImagePath).existsSync())
              Image.file(File(comparison.beforeImagePath), fit: BoxFit.cover)
            else
              Container(
                color: Colors.grey[300],
                child: Icon(Icons.image, size: 48.sp, color: Colors.grey[400]),
              ),
            Positioned(
              top: 8.h,
              left: 8.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  'BEFORE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (comparison.afterImagePath != null)
              Positioned(
                top: 8.h,
                right: 8.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF69B4).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    'AFTER',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120.w,
              height: 120.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFFF69B4).withOpacity(0.2),
                    const Color(0xFFFFB6C1).withOpacity(0.2),
                  ],
                ),
              ),
              child: Icon(
                Icons.history,
                size: 60.sp,
                color: const Color(0xFFFF69B4),
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              'No History Yet',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'Start using the mirror with timer\nto track your makeup history',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () => Get.back(),
              icon: Icon(Icons.camera_alt, size: 20.sp),
              label: const Text('Go to Mirror'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF69B4),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25.r),
                ),
                elevation: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
