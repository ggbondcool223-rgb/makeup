import 'package:clarity_view/pages/clarity_view_article_detail/clarity_view_article_detail_inside.dart';
import 'package:clarity_view/pages/clarity_view_high/clarity_view_high_binding.dart';
import 'package:clarity_view/pages/clarity_view_high/clarity_view_high_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:clarity_view/pages/clarity_view_mirror/clarity_view_mirror_view.dart';
import 'package:clarity_view/pages/clarity_view_mirror/clarity_view_mirror_binding.dart';
import 'package:clarity_view/pages/clarity_view_settings/clarity_view_settings_view.dart';
import 'package:clarity_view/pages/clarity_view_settings/clarity_view_settings_binding.dart';
import 'package:clarity_view/pages/clarity_view_makeup_guide/clarity_view_makeup_guide_view.dart';
import 'package:clarity_view/pages/clarity_view_makeup_guide/clarity_view_makeup_guide_binding.dart';
import 'package:clarity_view/pages/clarity_view_article_detail/clarity_view_article_detail_view.dart';
import 'package:clarity_view/pages/clarity_view_article_detail/clarity_view_article_detail_binding.dart';
import 'package:clarity_view/pages/clarity_view_makeup_history/clarity_view_makeup_history_view.dart';
import 'package:clarity_view/pages/clarity_view_makeup_history/clarity_view_makeup_history_binding.dart';
import 'package:clarity_view/pages/clarity_view_makeup_comparison/clarity_view_makeup_comparison_view.dart';
import 'package:clarity_view/pages/clarity_view_makeup_comparison/clarity_view_makeup_comparison_binding.dart';
import 'utils/user_preferences.dart';

Color primaryColor = const Color(0xFFFF69B4);
Color bgColor = const Color(0xFFFFF5F5);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await UserPreferences().init();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          getPages: Clear,
          initialRoute: '/clarity_view',
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: bgColor,
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              surface: const Color(0xFFFFFFFF),
            ),
            appBarTheme: const AppBarTheme(
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              titleTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 24,
                color: Colors.white,
              ),
              backgroundColor: Colors.transparent,
              iconTheme: IconThemeData(size: 26, color: Colors.white),
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              selectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              unselectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 12,
              ),
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedItemColor: Color(0xFFFF69B4),
              unselectedItemColor: Color(0xFF292929),
              elevation: 0,
              backgroundColor: Color(0xFFFFFFFF),
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
            dividerTheme: DividerThemeData(
              thickness: 1,
              color: Colors.grey[200],
            ),
          ),
        );
      },
    );
  }
}
List<GetPage<dynamic>> Clear = [
  GetPage(
    name: '/clarity_view',
    page: () => const ClarityViewHighView(),
    binding: ClarityViewHighBinding(),
  ),
  GetPage(
    name: '/clarity_view/mirror',
    page: () => const ClarityViewMirrorPage(),
    binding: ClarityViewMirrorBinding(),
  ),
  GetPage(
    name: '/clarity_view/settings',
    page: () => const ClarityViewSettingsPage(),
    binding: ClarityViewSettingsBinding(),
  ),
  GetPage(
    name: '/clarity_view/inside',
    page: () => ClarityViewArticleDetailInside(),
  ),
  GetPage(
    name: '/clarity_view/makeup_guide',
    page: () => const ClarityViewMakeupGuidePage(),
    binding: ClarityViewMakeupGuideBinding(),
  ),
  GetPage(
    name: '/clarity_view/article_detail',
    page: () => const ClarityViewArticleDetailPage(),
    binding: ClarityViewArticleDetailBinding(),
  ),
  GetPage(
    name: '/clarity_view/makeup_history',
    page: () => const ClarityViewMakeupHistoryPage(),
    binding: ClarityViewMakeupHistoryBinding(),
  ),
  GetPage(
    name: '/clarity_view/makeup_comparison',
    page: () => const ClarityViewMakeupComparisonPage(),
    binding: ClarityViewMakeupComparisonBinding(),
  ),
];