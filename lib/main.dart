import 'dart:io';

import 'package:think/config/hive_store.dart';
import 'package:think/model/user_model.dart';
import 'package:think/navigator/route.dart';
// import 'package:think/navigator/tab_items.dart'; // Not needed for auth-only
import 'package:think/ui/splash/splash_screen.dart';
import 'package:think/utils/AppColors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart'; // Not needed - no global blocs
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_strategy/url_strategy.dart';

// Global navigation key for routing
final GlobalKey<NavigatorState> globalNavigationKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(UserAccessDataAdapter());
  await hiveStore.init();
  if (kIsWeb) {
    setPathUrlStrategy();
  }

  if (!kIsWeb) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: AppColors.white,
    ));

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: kIsWeb ? HydratedStorage.webStorageDirectory : await getTemporaryDirectory(),
  );
  
  // Removed LikeBloc and FollowBloc - not needed for auth-only flow
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);
  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier(ThemeMode.dark);
  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQueryData.fromView(WidgetsBinding.instance.platformDispatcher.views.single),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Think',
        theme: ThemeData(
          useMaterial3: false,
          primaryColor: AppColors.primary500,
          scaffoldBackgroundColor: AppColors.scaffold_background,
          colorScheme: ColorScheme.light(
            primary: AppColors.primary500,
            primaryContainer: AppColors.primary700,
            secondary: AppColors.primary400,
            secondaryContainer: AppColors.primary100,
            surface: AppColors.surface50,
            error: AppColors.error500,
            onPrimary: Colors.white,
            onSecondary: Colors.white,
            onSurface: AppColors.textPrimary,
            onError: Colors.white,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0,
            iconTheme: IconThemeData(color: AppColors.textPrimary),
            titleTextStyle: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontFamily: ThinkFontFamily.robotoMedium,
            ),
          ),
          cardTheme: CardThemeData(
            color: AppColors.cardBackground,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary500,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary500,
              side: const BorderSide(color: AppColors.primary500),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary500,
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.surface50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.slate200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.slate200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary500, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.error500),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            hintStyle: const TextStyle(color: AppColors.textTertiary),
          ),
          dividerTheme: const DividerThemeData(
            color: AppColors.divider,
            thickness: 1,
          ),
          chipTheme: ChipThemeData(
            backgroundColor: AppColors.slate100,
            selectedColor: AppColors.primary100,
            labelStyle: const TextStyle(color: AppColors.textSecondary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: AppColors.primary500,
            foregroundColor: Colors.white,
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Colors.white,
            selectedItemColor: AppColors.primary500,
            unselectedItemColor: AppColors.textTertiary,
          ),
          snackBarTheme: SnackBarThemeData(
            backgroundColor: AppColors.slate800,
            contentTextStyle: const TextStyle(color: Colors.white),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        ),
        navigatorObservers: [FlutterSmartDialog.observer],
        builder: FlutterSmartDialog.init(),
        initialRoute: SplashScreen.splashUrl,
        navigatorKey: globalNavigationKey,
        onGenerateRoute: CRoutes.generateGlobalRoute,
      ),
    );
  }
}

class ThinkFontFamily {
  static const robotoBlack = "Roboto Black";
  static const robotoBlackItalic = "Roboto BlackItalic";
  static const robotoBold = "Roboto Bold";
  static const robotoBoldItalic = "Roboto BoldItalic";
  static const robotoItalic = "Roboto Italic";
  static const robotoLight = "Roboto Light";
  static const robotoLightItalic = "Roboto LightItalic";
  static const robotoMedium = "Roboto Medium";
  static const robotoMediumItalic = "Roboto MediumItalic";
  static const robotoRegular = "Roboto Regular";
  static const robotoThin = "Roboto Thin";
  static const robotoThinItalic = "Roboto ThinItalic";
}

// Constant for easy access to font family (used throughout the app)
const String thinkFontFamily = ThinkFontFamily.robotoRegular;
