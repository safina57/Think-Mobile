import 'package:think/navigator/route.dart';
import 'package:think/navigator/tab_items.dart';
import 'package:think/utils/route_transition.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class NavigatorRoute {
  static const String root = '/';
}

class TabNavigator extends StatefulWidget {
  TabNavigator({Key? key, required this.navigatorKey, required this.tabItem})
      : super(key: key);
  final GlobalKey<NavigatorState> navigatorKey;
  final MyTabItem tabItem;

  @override
  State<TabNavigator> createState() => _TabNavigatorState();
}

class _TabNavigatorState extends State<TabNavigator> {
  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: widget.navigatorKey,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final routes = CRoutes.generateRoute(
            context, widget.tabItem.index,
            settings: settings);
        final routeName = settings.name ?? '/';
        final routeBuilder = routes[routeName];
        
        if (routeBuilder != null) {
          return MaterialPageRoute(
            builder: (context) => routeBuilder(context),
            settings: settings,
          );
        }
        
        // Fallback to first route if route not found
        final firstRoute = routes.values.first;
        return MaterialPageRoute(
          builder: (context) => firstRoute(context),
          settings: settings,
        );
      },
    );    
  }
}
