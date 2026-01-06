import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import '../../utils/index.dart';
import '../../utils/user_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../db_clarity_view/data.dart';
import '../../db_clarity_view/db_clarity_view_entity.dart';
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:uuid/uuid.dart';

class ClarityViewMirrorLogic extends GetxController
    with WidgetsBindingObserver {
  CameraController? cameraController;
  final RxBool isCameraInitialized = false.obs;
  final RxBool isPaused = false.obs;
  final RxDouble contrast = 1.0.obs; // 对比度值 (0.0 - 2.0, 默认 1.0)
  final RxDouble zoomScale = 1.0.obs; // 缩放比例 (1.0 - 3.0, 默认 1.0)
  double _baseZoomScale = 1.0; // 缩放基础值（用于累积缩放）

  final RxBool showContrastIndicator = false.obs; // 控制滑动条显示/隐藏
  Timer? _hideIndicatorTimer; // 定时器

  final RxBool showZoomIndicator = false.obs; // 控制缩放指示器显示/隐藏
  Timer? _hideZoomIndicatorTimer; // 缩放指示器定时器

  final RxString weatherCondition = 'sunny'.obs; // sunny, cloudy, rainy, etc.
  final RxDouble temperature = 22.0.obs;
  final RxString weatherDescription = 'Sunny'.obs;
  final RxBool weatherDisplayEnabled = true.obs; // 天气显示开关状态

  static const int timerStateIdle = 0;
  static const int timerStateRunning = 1;
  static const int timerStatePaused = 2;
  static const int timerStateCompleted = 3;

  final RxInt timerState = timerStateIdle.obs;

  Rx<TimerPreset?> currentPreset = Rx<TimerPreset?>(null);

  final RxInt currentStepIndex = 0.obs;

  final RxInt remainingSeconds = 0.obs;

  Timer? _countdownTimer;

  DateTime? _stepStartTime;

  int? _pausedRemainingSeconds;

  final RxList<MakeupArticle> knowledgeArticles = <MakeupArticle>[].obs;
  final RxList<MakeupArticle> skillsArticles = <MakeupArticle>[].obs;
  final RxList<MakeupArticle> experienceArticles = <MakeupArticle>[].obs;

  final RxBool articlesLoaded = false.obs;

  final RxString expandedArticleId = ''.obs;

  final ClarityViewDatabase _db = ClarityViewDatabase();

  String? beforePhotoPath;

  List<String> stepPhotoPaths = [];

  DateTime? makeupSessionStartTime;

  String? currentUsageRecordId;

  AudioPlayer? _shutterSoundPlayer;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this); // 添加生命周期观察
    _shutterSoundPlayer = AudioPlayer(); // 初始化音效播放器
    _initializeApp();
  }

  @override
  void onClose() {
    _hideIndicatorTimer?.cancel(); // 取消定时器
    _hideZoomIndicatorTimer?.cancel(); // 取消缩放指示器定时器
    _stopTimer(); // 停止计时器
    _shutterSoundPlayer?.dispose(); // 释放音效播放器
    WidgetsBinding.instance.removeObserver(this); // 移除观察者
    _disposeCamera();
    super.onClose();
  }

  Future<void> _initializeApp() async {
    await _requestPermissions();
    await _initializeCamera();
    await _fetchWeather();
  }

  Future<void> _requestPermissions() async {
    try {
      List<Permission> permissions = [Permission.camera, Permission.location];

      if (kDebugMode) {
        print('📋 Requesting permissions: $permissions');
      }

      final statuses = await permissions.request();

      if (kDebugMode) {
        print('✅ Permission results:');
        statuses.forEach((permission, status) {
          print('  - $permission: $status');
        });
      }

      if (!statuses[Permission.camera]!.isGranted) {
        errorToast('Camera permission is required to use the mirror.');
        return;
      }

      if (!statuses[Permission.location]!.isGranted) {
        if (kDebugMode) {
          print('Location permission denied, weather will use default values.');
        }
      }
    } catch (e) {
      errorToast('Failed to request permissions: $e');
      if (kDebugMode) {
        print('Permission error: $e');
      }
    }
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        errorToast('No camera available');
        return;
      }

      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      cameraController = CameraController(
        frontCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await cameraController!.initialize();

      await cameraController!.setFlashMode(FlashMode.off);

      isCameraInitialized.value = true;
    } catch (e) {
      errorToast('Camera initialization failed: $e');
      if (kDebugMode) {
        print('Camera error: $e');
      }
    }
  }

  void _disposeCamera() {
    cameraController?.dispose();
    cameraController = null;
    isCameraInitialized.value = false;
  }

  Future<void> _fetchWeather() async {
    try {
      final prefs = UserPreferences();
      await prefs.init(); // 确保已初始化
      weatherDisplayEnabled.value = prefs.weatherDisplayEnabled;

      if (!prefs.weatherDisplayEnabled) {
        _setDefaultWeather();
        return;
      }

      final locationStatus = await Permission.location.status;
      if (!locationStatus.isGranted) {
        _setDefaultWeather();
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );

      _setDefaultWeather();

      if (kDebugMode) {
        print('Location: ${position.latitude}, ${position.longitude}');
      }
    } catch (e) {
      _setDefaultWeather();
      if (kDebugMode) {
        print('Weather error: $e');
      }
    }
  }

  void _setDefaultWeather() {
    final hour = DateTime.now().hour;

    if (hour >= 6 && hour < 12) {
      weatherCondition.value = 'sunny';
      temperature.value = 18.0 + (hour - 6) * 1.5; // 18°C - 27°C
      weatherDescription.value = 'Sunny';
    } else if (hour >= 12 && hour < 15) {
      weatherCondition.value = 'cloudy';
      temperature.value = 26.0;
      weatherDescription.value = 'Partly Cloudy';
    } else if (hour >= 15 && hour < 18) {
      weatherCondition.value = 'clear';
      temperature.value = 24.0;
      weatherDescription.value = 'Clear';
    } else if (hour >= 18 && hour < 21) {
      weatherCondition.value = 'cloudy';
      temperature.value = 20.0;
      weatherDescription.value = 'Cloudy';
    } else {
      weatherCondition.value = 'clear';
      temperature.value = 16.0;
      weatherDescription.value = 'Clear Night';
    }
  }

  IconData get weatherIcon {
    switch (weatherCondition.value.toLowerCase()) {
      case 'sunny':
        return Icons.wb_sunny;
      case 'clear':
        final hour = DateTime.now().hour;
        if (hour >= 6 && hour < 18) {
          return Icons.wb_sunny; // 白天晴朗
        } else {
          return Icons.nightlight_round; // 晚上晴朗
        }
      case 'cloudy':
      case 'partly cloudy':
        return Icons.cloud;
      case 'rainy':
      case 'rain':
      case 'light rain':
        return Icons.grain; // 雨滴图标
      case 'heavy rain':
        return Icons.thunderstorm;
      case 'snowy':
      case 'snow':
        return Icons.ac_unit;
      case 'thunderstorm':
      case 'storm':
        return Icons.flash_on;
      case 'foggy':
      case 'fog':
        return Icons.cloud_queue;
      case 'windy':
        return Icons.air;
      default:
        return Icons.wb_sunny;
    }
  }

  Color get weatherIconColor {
    switch (weatherCondition.value.toLowerCase()) {
      case 'sunny':
      case 'clear':
        final hour = DateTime.now().hour;
        if (hour >= 6 && hour < 18) {
          return const Color(0xFFFDE047); // 黄色 - 白天
        } else {
          return const Color(0xFFDDD6FE); // 淡紫色 - 夜晚
        }
      case 'cloudy':
      case 'partly cloudy':
        return const Color(0xFFE5E7EB); // 灰白色
      case 'rainy':
      case 'rain':
      case 'light rain':
        return const Color(0xFF93C5FD); // 浅蓝色
      case 'heavy rain':
      case 'thunderstorm':
      case 'storm':
        return const Color(0xFF60A5FA); // 蓝色
      case 'snowy':
      case 'snow':
        return const Color(0xFFFFFFFF); // 白色
      case 'foggy':
      case 'fog':
        return const Color(0xFFD1D5DB); // 浅灰色
      case 'windy':
        return const Color(0xFFF3F4F6); // 浅灰色
      default:
        return const Color(0xFFFDE047); // 默认黄色
    }
  }

  String get temperatureString {
    return '${temperature.value.toStringAsFixed(0)}°C';
  }

  void onScreenTap() {
    if (!isCameraInitialized.value) return;

    isPaused.value = !isPaused.value;

    if (isPaused.value) {
      cameraController?.pausePreview();
    } else {
      cameraController?.resumePreview();
    }
  }

  void onVerticalDragUpdate(double delta) {
    if (!isCameraInitialized.value) return;

    showContrastIndicator.value = true;

    _hideIndicatorTimer?.cancel();

    final adjustment = -delta / 500; // 调整灵敏度
    final newContrast = (contrast.value + adjustment).clamp(0.5, 2.0);
    contrast.value = newContrast;

    _hideIndicatorTimer = Timer(const Duration(seconds: 3), () {
      showContrastIndicator.value = false;
    });
  }

  Future<void> onCameraTap() async {
    if (!isCameraInitialized.value || cameraController == null) {
      errorToast('Camera not ready');
      return;
    }

    try {
      Permission photoPermission = Platform.isIOS
          ? Permission.photos
          : Permission.photos;

      PermissionStatus photoStatus = await photoPermission.status;

      if (!photoStatus.isGranted) {
        if (kDebugMode) {
          print('📸 Requesting photo permission for saving...');
        }
        photoStatus = await photoPermission.request();

        if (Platform.isAndroid && !photoStatus.isGranted) {
          photoStatus = await Permission.storage.request();
        }
      }

      if (!photoStatus.isGranted) {
        errorToast('Photos permission is required to save photos.');
        return;
      }

      final image = await cameraController!.takePicture();

      final result = await ImageGallerySaverPlus.saveFile(image.path);

      if (result['isSuccess'] == true) {
        successToast('Photo saved to gallery');
      } else {
        errorToast('Failed to save photo');
      }
    } catch (e) {
      errorToast('Failed to take photo: $e');
      if (kDebugMode) {
        print('Photo error: $e');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.paused) {
      _onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      _onAppResumed();
    }
  }

  void _onAppPaused() {
    if (timerState.value == timerStateRunning) {
      _stepStartTime = DateTime.now();
      _pausedRemainingSeconds = remainingSeconds.value;
    }
  }

  void _onAppResumed() {
    _refreshWeatherDisplaySetting();

    if (timerState.value == timerStateRunning &&
        _stepStartTime != null &&
        _pausedRemainingSeconds != null) {
      final elapsed = DateTime.now().difference(_stepStartTime!).inSeconds;
      final newRemaining = _pausedRemainingSeconds! - elapsed;

      if (newRemaining <= 0) {
        _handleMissedSteps();
      } else {
        remainingSeconds.value = newRemaining;
      }

      _stepStartTime = null;
      _pausedRemainingSeconds = null;
    }
  }

  Future<void> _refreshWeatherDisplaySetting() async {
    try {
      final prefs = UserPreferences();
      await prefs.init();
      weatherDisplayEnabled.value = prefs.weatherDisplayEnabled;
    } catch (e) {
      if (kDebugMode) {
        print('Failed to refresh weather display setting: $e');
      }
    }
  }

  void _handleMissedSteps() {
    errorToast('Timer was interrupted');
    _stopTimer();
  }


  void startTimer(TimerPreset preset) async {
    Permission photoPermission = Platform.isIOS
        ? Permission.photos
        : Permission.photos;

    PermissionStatus photoStatus = await photoPermission.status;

    if (!photoStatus.isGranted) {
      if (kDebugMode) {
        print('📸 Requesting photo permission before starting timer...');
      }
      photoStatus = await photoPermission.request();

      if (Platform.isAndroid && !photoStatus.isGranted) {
        photoStatus = await Permission.storage.request();
      }
    }

    if (!photoStatus.isGranted) {
      errorToast('Photos permission is required to save makeup photos.');
      return;
    }

    currentPreset.value = preset;
    currentStepIndex.value = 0;
    remainingSeconds.value = preset.steps[0].durationSeconds;
    timerState.value = timerStateRunning;

    _stepStartTime = DateTime.now();
    makeupSessionStartTime = DateTime.now();

    stepPhotoPaths = [];

    try {
      const uuid = Uuid();
      currentUsageRecordId = uuid.v4();

      final record = MakeupUsageRecord(
        id: currentUsageRecordId!,
        date: makeupSessionStartTime!,
        durationSeconds: 0,
        startTime: makeupSessionStartTime!,
      );

      await _db.insertUsageRecord(record);

      if (kDebugMode) {
        print('Usage record created: $currentUsageRecordId');
      }

      await _captureBeforePhoto();
    } catch (e) {
      print('Error creating usage record: $e');
      errorToast('Failed to create record');
    }

    _startCountdown();

    successToast('Timer started: ${preset.name}');
  }

  void _startCountdown() {
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds.value > 0) {
        remainingSeconds.value--;
      } else {
        _onStepCompleted();
      }
    });
  }

  void _onStepCompleted() async {
    final preset = currentPreset.value;
    if (preset == null) return;

    if (currentStepIndex.value < preset.steps.length - 1) {
      await _captureStepPhoto();
      
      currentStepIndex.value++;
      remainingSeconds.value =
          preset.steps[currentStepIndex.value].durationSeconds;
      _stepStartTime = DateTime.now();
    } else {
      _countdownTimer?.cancel();
      _countdownTimer = null;
      
      await _captureStepPhoto();
      
      await _saveMakeupComparison();

      _onTimerCompleted();
    }
  }

  void _onTimerCompleted() {
    _stopTimer();
    timerState.value = timerStateCompleted;
    successToast('Makeup Complete!');

    Future.delayed(const Duration(seconds: 3), () {
      if (timerState.value == timerStateCompleted) {
        timerState.value = timerStateIdle;
        currentPreset.value = null;
      }
    });
  }

  void pauseTimer() {
    if (timerState.value != timerStateRunning) return;

    _countdownTimer?.cancel();
    _pausedRemainingSeconds = remainingSeconds.value;
    timerState.value = timerStatePaused;
  }

  void resumeTimer() {
    if (timerState.value != timerStatePaused) return;

    timerState.value = timerStateRunning;
    _stepStartTime = DateTime.now();
    _startCountdown();
  }

  void skipCurrentStep() {
    if (timerState.value != timerStateRunning &&
        timerState.value != timerStatePaused)
      return;

    final preset = currentPreset.value;
    if (preset == null) return;

    if (currentStepIndex.value < preset.steps.length - 1) {
      currentStepIndex.value++;
      remainingSeconds.value =
          preset.steps[currentStepIndex.value].durationSeconds;
      _stepStartTime = DateTime.now();

      if (timerState.value == timerStatePaused) {
        timerState.value = timerStateRunning;
        _startCountdown();
      }
    } else {
      _onTimerCompleted();
    }
  }

  Future<void> stopTimer() async {
    if (beforePhotoPath != null && stepPhotoPaths.isNotEmpty) {
      await _saveMakeupComparison();
    } else if (beforePhotoPath != null || currentUsageRecordId != null) {
      if (currentUsageRecordId != null && makeupSessionStartTime != null) {
        try {
          final endTime = DateTime.now();
          final durationSeconds =
              endTime.difference(makeupSessionStartTime!).inSeconds;

          final record = await _db.getUsageRecordByDate(makeupSessionStartTime!);
          if (record != null) {
            final updatedRecord = MakeupUsageRecord(
              id: record.id,
              date: record.date,
              durationSeconds: durationSeconds,
              startTime: record.startTime,
              endTime: endTime,
            );
            await _db.updateUsageRecord(updatedRecord);
          }
        } catch (e) {
          if (kDebugMode) {
            print('Error updating usage record: $e');
          }
        }
      }
    }
    
    _stopTimer();
    successToast('Timer stopped');
  }

  void _stopTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    timerState.value = timerStateIdle;
    currentPreset.value = null;
    currentStepIndex.value = 0;
    remainingSeconds.value = 0;
    _stepStartTime = null;
    _pausedRemainingSeconds = null;
  }

  String get currentStepName {
    final preset = currentPreset.value;
    if (preset == null || preset.steps.isEmpty) return '';
    return preset.steps[currentStepIndex.value].name;
  }

  double get currentStepProgress {
    final preset = currentPreset.value;
    if (preset == null || preset.steps.isEmpty) return 0.0;

    final totalSeconds = preset.steps[currentStepIndex.value].durationSeconds;
    final elapsed = totalSeconds - remainingSeconds.value;
    return totalSeconds > 0 ? elapsed / totalSeconds : 0.0;
  }

  String get formattedRemainingTime {
    final minutes = remainingSeconds.value ~/ 60;
    final seconds = remainingSeconds.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }


  Future<void> onFloatingGuideTap() async {
    if (!articlesLoaded.value) {
      await _loadArticlesForGuide();
    }

  }

  Future<void> _loadArticlesForGuide() async {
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
      articlesLoaded.value = true;
    } catch (e) {
      errorToast('Failed to load articles: $e');
    }
  }

  void toggleArticleExpansion(String articleId) {
    if (expandedArticleId.value == articleId) {
      expandedArticleId.value = ''; // 收起
    } else {
      expandedArticleId.value = articleId; // 展开
    }
  }

  String getArticleSummary(MakeupArticle article) {
    final content = article.content.trim();
    if (content.length <= 200) {
      return content;
    }
    return '${content.substring(0, 200)}...';
  }

  void goToArticleDetail(MakeupArticle article) {
    Get.toNamed('/clarity_view/article_detail', arguments: article);
  }

  String getCategoryDisplayName(MakeupCategory category) {
    switch (category) {
      case MakeupCategory.knowledge:
        return 'Knowledge';
      case MakeupCategory.skills:
        return 'Skills';
      case MakeupCategory.experience:
        return 'Experience';
    }
  }

  IconData getCategoryIcon(MakeupCategory category) {
    switch (category) {
      case MakeupCategory.knowledge:
        return Icons.school;
      case MakeupCategory.skills:
        return Icons.brush;
      case MakeupCategory.experience:
        return Icons.star;
    }
  }

  void onScaleStart(ScaleStartDetails details) {
    _baseZoomScale = zoomScale.value;
  }

  void onScaleUpdate(ScaleUpdateDetails details) {
    if (!isCameraInitialized.value) return;

    showZoomIndicator.value = true;

    _hideZoomIndicatorTimer?.cancel();

    final newScale = (_baseZoomScale * details.scale).clamp(1.0, 3.0);
    zoomScale.value = newScale;

    _hideZoomIndicatorTimer = Timer(const Duration(seconds: 2), () {
      showZoomIndicator.value = false;
    });
  }

  void onScaleEnd(ScaleEndDetails details) {
    _baseZoomScale = zoomScale.value;
  }

  void resetZoom() {
    if (!isCameraInitialized.value) return;

    zoomScale.value = 1.0;
    _baseZoomScale = 1.0;
    successToast('Zoom reset');
  }


  Future<String> _getPhotoDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final photoDir = Directory('${appDir.path}/makeup_photos');

    if (!await photoDir.exists()) {
      await photoDir.create(recursive: true);
    }

    return photoDir.path;
  }

  Future<void> _playShutterSound() async {
    try {
      if (_shutterSoundPlayer != null) {
        await _shutterSoundPlayer!.play(AssetSource('sounds/shutter.mp3'));
      }
    } catch (e) {
      if (kDebugMode) {
        print('Shutter sound error: $e');
      }
    }
  }

  Future<void> _captureBeforePhoto() async {
    if (!isCameraInitialized.value || cameraController == null) {
      errorToast('Camera not ready');
      return;
    }

    try {
      final image = await cameraController!.takePicture();

      await _playShutterSound();

      beforePhotoPath = image.path;

      if (kDebugMode) {
        print('Before photo captured: ${image.path}');
      }
    } catch (e) {
      print('Error capturing before photo: $e');
      errorToast('Failed to capture before photo');
    }
  }

  Future<void> _captureStepPhoto() async {
    if (!isCameraInitialized.value || cameraController == null) {
      if (kDebugMode) {
        print('Camera not ready for step photo');
      }
      return;
    }

    try {
      final image = await cameraController!.takePicture();

      await _playShutterSound();

      stepPhotoPaths.add(image.path);

      if (kDebugMode) {
        print('Step photo captured: ${image.path} (Total: ${stepPhotoPaths.length})');
      }
    } catch (e) {
      print('Error capturing step photo: $e');
    }
  }

  Future<void> _saveMakeupComparison() async {
    if (beforePhotoPath == null ||
        stepPhotoPaths.isEmpty ||
        currentUsageRecordId == null) {
      errorToast('Photo data incomplete');
      return;
    }

    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      const uuid = Uuid();
      final comparisonId = uuid.v4();

      final photoDir = await _getPhotoDirectory();

      final beforeFile = File(beforePhotoPath!);
      final beforeTargetPath = '$photoDir/comparison_${timestamp}_before.jpg';
      await beforeFile.copy(beforeTargetPath);

      await ImageGallerySaverPlus.saveFile(beforeTargetPath);

      final List<String> stepTargetPaths = [];
      for (int i = 0; i < stepPhotoPaths.length; i++) {
        final stepFile = File(stepPhotoPaths[i]);
        final stepTargetPath =
            '$photoDir/comparison_${timestamp}_step${i + 1}.jpg';
        await stepFile.copy(stepTargetPath);
        stepTargetPaths.add(stepTargetPath);

        await ImageGallerySaverPlus.saveFile(stepTargetPath);
      }

      final afterTargetPath = stepTargetPaths.last;

      final List<String> middleStepPaths = stepTargetPaths.length > 1
          ? stepTargetPaths.sublist(0, stepTargetPaths.length - 1)
          : [];

      final comparison = MakeupComparison(
        id: comparisonId,
        beforeImagePath: beforeTargetPath,
        afterImagePath: afterTargetPath,
        createdAt: DateTime.now(),
        tags: middleStepPaths,
      );

      await _db.insertComparison(comparison);

      await _db.linkComparisonToUsageRecord(
        comparisonId,
        currentUsageRecordId!,
      );

      if (makeupSessionStartTime != null) {
        final endTime = DateTime.now();
        final durationSeconds =
            endTime.difference(makeupSessionStartTime!).inSeconds;

        final record = await _db.getUsageRecordByDate(makeupSessionStartTime!);
        if (record != null) {
          final updatedRecord = MakeupUsageRecord(
            id: record.id,
            date: record.date,
            durationSeconds: durationSeconds,
            startTime: record.startTime,
            endTime: endTime,
          );
          await _db.updateUsageRecord(updatedRecord);
        }
      }

      try {
        await beforeFile.delete();
        for (var stepPath in stepPhotoPaths) {
          await File(stepPath).delete();
        }
      } catch (e) {
        if (kDebugMode) {
          print('Temp file cleanup error: $e');
        }
      }

      beforePhotoPath = null;
      stepPhotoPaths = [];
      currentUsageRecordId = null;
      makeupSessionStartTime = null;

      final totalPhotos = stepTargetPaths.length + 1; // +1 for before photo
      successToast('$totalPhotos makeup photos saved successfully');

      if (kDebugMode) {
        print(
          'Makeup comparison saved: $comparisonId with $totalPhotos photos',
        );
      }
    } catch (e) {
      print('Error saving makeup comparison: $e');
      errorToast('Failed to save photos: $e');
    }
  }
}
