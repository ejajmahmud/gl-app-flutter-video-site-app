import 'package:flutter/material.dart';
import '../pages/splash_page.dart';
import '../pages/home_page.dart';
import '../pages/play_page.dart';
import '../pages/search_page.dart';
import '../pages/category_page.dart';
import '../pages/rank_page.dart';
import '../pages/profile_page.dart';
import '../pages/login_page.dart';
import '../pages/history_page.dart';
import '../pages/actor_page.dart';

class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String play = '/play';
  static const String search = '/search';
  static const String category = '/category';
  static const String rank = '/rank';
  static const String profile = '/profile';
  static const String login = '/login';
  static const String history = '/history';
  static const String actor = '/actor';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case play:
        final args = settings.arguments is Map<String, dynamic>
            ? settings.arguments as Map<String, dynamic>
            : <String, dynamic>{};
        return MaterialPageRoute(builder: (_) => PlayPage(videoId: args['videoId'] ?? ''));
      case search:
        return MaterialPageRoute(builder: (_) => const SearchPage());
      case category:
        return MaterialPageRoute(builder: (_) => const CategoryPage());
      case rank:
        return MaterialPageRoute(builder: (_) => const RankPage());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfilePage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case history:
        return MaterialPageRoute(builder: (_) => const HistoryPage());
      case actor:
        final args = settings.arguments is Map<String, dynamic>
            ? settings.arguments as Map<String, dynamic>
            : <String, dynamic>{};
        return MaterialPageRoute(builder: (_) => ActorPage(actorId: args['actorId'] ?? ''));
      default:
        return MaterialPageRoute(builder: (_) => const HomePage());
    }
  }
}
