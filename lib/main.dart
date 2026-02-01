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
    Directory tempDir = await getApplicationDocumentsDirectory();

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: Colors.transparent, // transparent status bar
    systemNavigationBarColor: AppColors.white,
  ));

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light.copyWith(
    statusBarColor: Colors.transparent, // transparent status bar
    systemNavigationBarColor: AppColors.white,
  ));

  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark.copyWith(
    statusBarColor: Colors.transparent, // transparent status bar
    systemNavigationBarColor: AppColors.white,
  ));

  if (SystemUiOverlayStyle.light == true) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, // transparent status bar
      systemNavigationBarColor: AppColors.white,
    ));
  }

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
            colorScheme: ColorScheme.fromSwatch()
                .copyWith(secondary: AppColors.white2, primary: AppColors.white),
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
