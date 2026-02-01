import 'package:think/bloc/login_bloc/login_bloc.dart';
import 'package:think/bloc/register_bloc/register_bloc.dart';
import 'package:think/repository/auth_repo.dart';
import 'package:think/ui/about_us/about_us_screen.dart';
import 'package:think/ui/profile/profile_screen.dart';
import 'package:think/ui/base/base_screen.dart';
import 'package:think/ui/change_password/change_password_screen.dart';
import 'package:think/ui/login/login_screen.dart';
import 'package:think/ui/my_articles/my_articles_screen.dart';
import 'package:think/ui/register/register_screen.dart';
import 'package:think/ui/splash/splash_screen.dart';
import 'package:think/utils/route_transition.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CRoutes {
  // Placeholder screen widget for unimplemented features
  static Widget _buildPlaceholderScreen(String title) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 80),
            SizedBox(height: 20),
            Text(
              title,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('This feature is coming soon!'),
          ],
        ),
      ),
    );
  }

  // Tab navigation route generation
  static generateRoute(BuildContext context, int index,
      {required RouteSettings settings}) {
    Map<int, Widget> routeName = {
      0: _buildPlaceholderScreen('Global Feed'),
      1: _buildPlaceholderScreen('Your Feed'),
      2: _buildPlaceholderScreen('Add Article'),
    };

    return {
      '/global': (context) => routeName[index]!,
      '/yourfeed': (context) => routeName[index]!,
      '/addarticle': (context) => routeName[index]!,
    };
  }

  static Route<dynamic> generateGlobalRoute(RouteSettings settings) {
    switch (settings.name) {
      // Auth routes - ACTIVE
      case LoginScreen.loginUrl:
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) => LoginBloc(repo: AuthRepoImpl()),
                ),
                BlocProvider(
                  create: (context) => RegisterBloc(repo: AuthRepoImpl()),
                ),
              ],
              child: LoginScreen(),
            );
          },
          settings: settings,
        );
      case RegisterScreen.registerUrl:
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (context) => LoginBloc(repo: AuthRepoImpl()),
                ),
                BlocProvider(
                  create: (context) => RegisterBloc(repo: AuthRepoImpl()),
                ),
              ],
              child: RegisterScreen(
                  screenSize:
                      (settings.arguments as Map)['screenSize'] as dynamic),
            );
          },
          settings: settings,
        );
      
      // Base screen after auth
      case BaseScreen.baseUrl:
        return MaterialPageRoute(
            builder: (context) => BaseScreen(), settings: settings);
      
      // Splash screen
      case SplashScreen.splashUrl:
        return MaterialPageRoute(
            builder: (context) => SplashScreen(), settings: settings);

      // Drawer menu routes - using placeholder screens
      case ProfileScreen.profileUrl:
        return SlideRightRouteWithBuilder(
            builder: (p0, p1, p2) => ProfileScreen(),
            settings: settings);
      
      case MyArticlesScreen.myArticlesUrl:
        return SlideRightRouteWithBuilder(
            builder: (p0, p1, p2) => MyArticlesScreen(),
            settings: settings);
      
      case ChangePasswordScreen.changePasswordUrl:
        return SlideRightRouteWithBuilder(
            builder: (p0, p1, p2) => ChangePasswordScreen(),
            settings: settings);
      
      case AboutUsScreen.aboutUsUrl:
        return MaterialPageRoute(
            builder: (context) => AboutUsScreen(), settings: settings);

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
