import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/widgets/role_aware_home.dart';
import 'package:ecommerce_app_1/features/home/presentation/screens/blog_detail_screen.dart';
import 'package:ecommerce_app_1/features/home/presentation/screens/all_blogs_screen.dart';
import 'package:ecommerce_app_1/features/home/data/models/blog_model.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/login_screen.dart';

class AppRoutes {
  static const String home = '/home';
  static const String blogDetail = '/blog-detail';
  static const String allBlogs = '/all-blogs';
  static const String login = '/login';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      home: (context) => const RoleAwareHome(),
      allBlogs: (context) => const AllBlogsScreen(),
      login: (context) => const LoginScreen(),
      blogDetail: (context) {
        final blog = ModalRoute.of(context)!.settings.arguments as BlogModel;
        return BlogDetailScreen(blog: blog);
      },
    };
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const RoleAwareHome());
      case allBlogs:
        return MaterialPageRoute(builder: (_) => const AllBlogsScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case blogDetail:
        final blog = settings.arguments as BlogModel;
        return MaterialPageRoute(builder: (_) => BlogDetailScreen(blog: blog));
      default:
        return MaterialPageRoute(builder: (_) => const RoleAwareHome());
    }
  }
}
