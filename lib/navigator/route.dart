import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:think/bloc/all_articles_bloc/all_articles_bloc.dart';
import 'package:think/bloc/feed_bloc/feed_bloc_screen.dart';
import 'package:think/bloc/login_bloc/login_bloc.dart';
import 'package:think/bloc/register_bloc/register_bloc.dart';
import 'package:think/repository/all_article_repo.dart';
import 'package:think/repository/auth_repo.dart';
import 'package:think/ui/add_article/add_article_screen.dart';
import 'package:think/ui/add_article/add_article_tab.dart';
import 'package:think/ui/article_detail/article_detail_screen.dart';
import 'package:think/ui/article_editor/article_editor_screen.dart';
import 'package:think/ui/feed/global_feed.dart';
import 'package:think/ui/feed/yourfeed.dart';
import 'package:think/ui/profile/profile_screen.dart';
import 'package:think/ui/base/base_screen.dart';
import 'package:think/ui/change_password/change_password_screen.dart';
import 'package:think/ui/login/login_screen.dart';
import 'package:think/ui/my_articles/my_articles_screen.dart';
import 'package:think/ui/register/register_screen.dart';
import 'package:think/ui/settings/settings_screen.dart';
import 'package:think/ui/splash/splash_screen.dart';
import 'package:think/utils/route_transition.dart';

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
      2: const AddArticleTab(), // Landing page with create button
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

      // Article Detail
      case ArticleDetailScreen.articleDetailUrl:
      case '/article/detail':
        final args = settings.arguments as Map<String, dynamic>?;
        final slug = args?['slug'] as String? ?? '';
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => ArticleDetailScreen(slug: slug),
          settings: settings,
        );

      // Article Editor - New
      case ArticleEditorScreen.newArticleUrl:
      case '/article/new':
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => const ArticleEditorScreen(),
          settings: settings,
        );

      // Article Editor - Edit
      case ArticleEditorScreen.editArticleUrl:
      case '/article/edit':
        final args = settings.arguments as Map<String, dynamic>?;
        final slug = args?['slug'] as String?;
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => ArticleEditorScreen(slug: slug),
          settings: settings,
        );

      // Profile
      case ProfileScreen.profileUrl:
      case '/profile':
        final args = settings.arguments as Map<String, dynamic>?;
        final username = args?['username'] as String?;
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => ProfileScreen(username: username),
          settings: settings,
        );

      // Settings
      case SettingsScreen.settingsUrl:
      case '/settings':
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => const SettingsScreen(),
          settings: settings,
        );

      // My Articles
      case MyArticlesScreen.myArticlesUrl:
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => MyArticlesScreen(),
          settings: settings,
        );

      // Change Password
      case ChangePasswordScreen.changePasswordUrl:
        return SlideRightRouteWithBuilder(
          builder: (p0, p1, p2) => ChangePasswordScreen(),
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
