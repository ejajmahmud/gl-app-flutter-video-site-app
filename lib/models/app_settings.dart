class AppSettings {
  String theme; // light, dark, auto
  String locale;
  bool danmakuEnabled;
  double danmakuOpacity;
  double danmakuFontSize;
  bool autoPlay;
  String quality; // auto, low, medium, high, super
  bool adFilterEnabled;
  bool skipIntro;
  bool skipOutro;

  AppSettings({
    this.theme = 'dark',
    this.locale = 'zh-CN',
    this.danmakuEnabled = true,
    this.danmakuOpacity = 0.8,
    this.danmakuFontSize = 16.0,
    this.autoPlay = true,
    this.quality = 'auto',
    this.adFilterEnabled = true,
    this.skipIntro = true,
    this.skipOutro = true,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    theme: json['theme'] ?? 'dark',
    locale: json['language'] ?? json['locale'] ?? 'zh-CN',
    danmakuEnabled: json['danmaku_enabled'] ?? true,
    danmakuOpacity: (json['danmaku_opacity'] ?? 80) / 100.0,
    danmakuFontSize: (json['danmaku_font_size'] ?? 16).toDouble(),
    autoPlay: json['auto_play'] ?? true,
    quality: json['playback_quality'] ?? 'auto',
    adFilterEnabled: json['ad_filter_enabled'] ?? true,
    skipIntro: json['skip_intro'] ?? true,
    skipOutro: json['skip_outro'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'theme': theme,
    'locale': locale,
    'danmaku_enabled': danmakuEnabled,
    'danmaku_opacity': (danmakuOpacity * 100).round(),
    'danmaku_font_size': danmakuFontSize.round(),
    'auto_play': autoPlay,
    'playback_quality': quality,
    'ad_filter_enabled': adFilterEnabled,
    'skip_intro': skipIntro,
    'skip_outro': skipOutro,
  };
}
