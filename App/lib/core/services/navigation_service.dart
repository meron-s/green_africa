import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/routes/app_routes.dart';

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  
  late GlobalKey<NavigatorState> navigatorKey;

  NavigationService._internal() {
    navigatorKey = GlobalKey<NavigatorState>();
  }

  factory NavigationService() {
    return _instance;
  }

  Future<dynamic> navigateTo(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamed(routeName, arguments: arguments);
  }

  Future<dynamic> navigateAndReplace(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushReplacementNamed(routeName, arguments: arguments);
  }

  Future<dynamic> navigateAndRemoveUntil(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  void goBack() {
    if (navigatorKey.currentState!.canPop()) {
      navigatorKey.currentState!.pop();
    }
  }

  void goHome() {
    navigateTo(AppRoutes.home);
  }

  void goToAllBlogs() {
    navigateTo(AppRoutes.allBlogs);
  }

  void goToBlogDetail(dynamic blog) {
    navigateTo(AppRoutes.blogDetail, arguments: blog);
  }

  BuildContext? get currentContext => navigatorKey.currentContext;
}
