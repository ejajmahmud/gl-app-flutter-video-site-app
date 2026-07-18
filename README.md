# VideoSite Flutter App

高级视频流媒体平台 Flutter 原生应用。

## 功能特性

- 视频浏览与播放
- 智能搜索与推荐
- 分类浏览与排行榜
- 弹幕系统
- AI 伴侣
- 用户系统（登录/注册/会员）
- 离线缓存
- 暗色/亮色主题
- 多语言支持

## 技术栈

- Flutter 3.x
- Dart 3.x
- Provider 状态管理
- Dio HTTP 客户端
- go_router 路由
- cached_network_image 图片缓存
- video_player + chewie 视频播放
- shared_preferences 本地存储

## 快速开始

```bash
# 克隆项目
git clone https://github.com/mylazily/video-site-app.git

# 安装依赖
flutter pub get

# 运行
flutter run

# 构建 APK
flutter build apk --release

# 构建 iOS
flutter build ios --release
```

## 项目结构

```
lib/
├── main.dart              # 入口
├── app.dart               # App 配置
├── models/                # 数据模型
│   ├── video.dart
│   ├── user.dart
│   ├── comment.dart
│   ├── danmaku.dart
│   ├── actor.dart
│   ├── category.dart
│   ├── rank.dart
│   ├── ai_companion.dart
│   ├── api_response.dart
│   └── app_settings.dart
├── services/              # API 服务
│   ├── api_service.dart
│   ├── video_service.dart
│   └── user_service.dart
├── providers/             # 状态管理
│   ├── auth_provider.dart
│   └── settings_provider.dart
├── utils/                 # 工具类
│   └── format_utils.dart
├── routes/                # 路由
│   └── app_routes.dart
├── pages/                 # 页面
│   ├── splash_page.dart
│   ├── home_page.dart
│   ├── play_page.dart
│   ├── search_page.dart
│   ├── category_page.dart
│   ├── rank_page.dart
│   ├── profile_page.dart
│   ├── login_page.dart
│   ├── history_page.dart
│   └── actor_page.dart
└── widgets/               # 组件
    ├── video_card.dart
    └── category_bar.dart
```

## API 对接

后端 API 地址配置在 `lib/services/api_service.dart` 中：

```dart
static const String baseUrl = 'https://your-domain.com/api/v1';
```

## License

MIT
