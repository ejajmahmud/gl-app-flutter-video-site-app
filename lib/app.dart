import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/settings_provider.dart';
import 'routes/app_routes.dart';

class VideoSiteApp extends StatelessWidget {
  const VideoSiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>().settings;
    final isDark = settings.theme == 'dark' || (settings.theme == 'auto' && MediaQuery.of(context).platformBrightness == Brightness.dark);

    return MaterialApp(
      title: 'VideoSite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        fontFamily: 'PingFang SC',
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0EA5E9),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'PingFang SC',
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0EA5E9),
        scaffoldBackgroundColor: const Color(0xFF11111B),
        cardColor: const Color(0xFF1E1E2E),
      ),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      initialRoute: AppRoutes.splash,
    );
  }
}
