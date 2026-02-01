import 'package:flutter/material.dart';

// Custom page route with slide transition from right
class SlideRightRouteWithBuilder<T> extends PageRouteBuilder<T> {
  final Widget Function(BuildContext, Animation<double>, Animation<double>) builder;
  
  SlideRightRouteWithBuilder({
    required this.builder,
    RouteSettings? settings,
  }) : super(
          settings: settings,
          pageBuilder: builder,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;

            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        );
}

// Simple fade transition route
class FadeRouteBuilder<T> extends PageRouteBuilder<T> {
  final Widget child;
  
  FadeRouteBuilder({
    required this.child,
    RouteSettings? settings,
  }) : super(
          settings: settings,
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        );
}
