import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';

class SettingsProvider extends ChangeNotifier {
  AppSettings _settings = AppSettings();

  AppSettings get settings => _settings;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('theme') ?? 'dark';
    final locale = prefs.getString('locale') ?? 'zh-CN';
    final danmakuEnabled = prefs.getBool('danmaku_enabled') ?? true;
    final danmakuOpacity = prefs.getDouble('danmaku_opacity') ?? 0.8;
    final danmakuFontSize = prefs.getDouble('danmaku_font_size') ?? 16.0;
    final autoPlay = prefs.getBool('auto_play') ?? true;
    final quality = prefs.getString('quality') ?? 'auto';
    final adFilterEnabled = prefs.getBool('ad_filter_enabled') ?? true;
    final skipIntro = prefs.getBool('skip_intro') ?? true;
    final skipOutro = prefs.getBool('skip_outro') ?? true;

    _settings = AppSettings(
      theme: theme,
      locale: locale,
      danmakuEnabled: danmakuEnabled,
      danmakuOpacity: danmakuOpacity,
      danmakuFontSize: danmakuFontSize,
      autoPlay: autoPlay,
      quality: quality,
      adFilterEnabled: adFilterEnabled,
      skipIntro: skipIntro,
      skipOutro: skipOutro,
    );
    notifyListeners();
  }

  Future<void> setTheme(String theme) async {
    _settings.theme = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);
    notifyListeners();
  }

  Future<void> setLocale(String locale) async {
    _settings.locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', locale);
    notifyListeners();
  }

  Future<void> setDanmakuEnabled(bool enabled) async {
    _settings.danmakuEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('danmaku_enabled', enabled);
    notifyListeners();
  }

  Future<void> setDanmakuOpacity(double opacity) async {
    _settings.danmakuOpacity = opacity;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('danmaku_opacity', opacity);
    notifyListeners();
  }

  Future<void> setAutoPlay(bool autoPlay) async {
    _settings.autoPlay = autoPlay;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_play', autoPlay);
    notifyListeners();
  }

  Future<void> setQuality(String quality) async {
    _settings.quality = quality;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quality', quality);
    notifyListeners();
  }

  Future<void> setDanmakuFontSize(double fontSize) async {
    _settings.danmakuFontSize = fontSize;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('danmaku_font_size', fontSize);
    notifyListeners();
  }

  Future<void> setAdFilterEnabled(bool enabled) async {
    _settings.adFilterEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ad_filter_enabled', enabled);
    notifyListeners();
  }

  Future<void> setSkipIntro(bool skip) async {
    _settings.skipIntro = skip;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('skip_intro', skip);
    notifyListeners();
  }

  Future<void> setSkipOutro(bool skip) async {
    _settings.skipOutro = skip;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('skip_outro', skip);
    notifyListeners();
  }
}
