import 'package:think/bloc/all_articles_bloc/all_articles_bloc.dart';
import 'package:think/bloc/feed_bloc/feed_bloc_screen.dart';
import 'package:think/bloc/login_bloc/login_bloc.dart';
import 'package:think/bloc/register_bloc/register_bloc.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:think/repository/auth_repo.dart';
import 'package:think/ui/about_us/about_us_screen.dart';
import 'package:think/ui/add_article/add_article_screen.dart';
import 'package:think/ui/feed/global_feed.dart';
import 'package:think/ui/feed/yourfeed.dart';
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
  // Tab navigation route generation
  static generateRoute(
    BuildContext context,
    int index, {
    required RouteSettings settings,
  }) {
    Map<int, Widget> routeName = {
      0: BlocProvider(
        create: (context) => AllArticlesBloc(repo: AllArticlesImpl()),
        child: GlobalFeedScreen(),
      ),
      1: BlocProvider(
        create: (context) => FeedBloc(repo: AllArticlesImpl()),
        child: YourFeedScreen(),
      ),
      2: AddArticleScreen(),
    };

    return {'/': (context) => routeName[index]!};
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
                    (settings.arguments as Map)['screenSize'] as dynamic,
              ),
            );
          },
          settings: settings,
        );

      // Base screen after auth
      case BaseScreen.baseUrl:
        return MaterialPageRoute(
          builder: (context) => BaseScreen(),
          settings: settings,
        );

      // Splash screen
      case SplashScreen.splashUrl:
        return MaterialPageRoute(
          builder: (context) => SplashScreen(),
          settings: settings,
        );

      // Drawer menu routes - using placeholder screens
      case ProfileScreen.profileUrl:
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => ProfileScreen(),
          settings: settings,
        );

      case MyArticlesScreen.myArticlesUrl:
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => MyArticlesScreen(),
          settings: settings,
        );

      case ChangePasswordScreen.changePasswordUrl:
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => ChangePasswordScreen(),
          settings: settings,
        );

      case AboutUsScreen.aboutUsUrl:
        return MaterialPageRoute(
          builder: (context) => AboutUsScreen(),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
