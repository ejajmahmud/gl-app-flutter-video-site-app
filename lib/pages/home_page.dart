import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/video.dart';
import '../services/api_service.dart';
import '../services/video_service.dart';
import '../routes/app_routes.dart';
import '../widgets/video_card.dart';
import '../widgets/category_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late final VideoService _videoService;
  late final TabController _tabController;
  List<Video> _videos = [];
  List<String> _categories = ['推荐', '热门', '最新', '电影', '电视剧', '动漫', '综艺', '纪录片'];
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _videoService = VideoService(context.read<ApiService>());
    _tabController = TabController(length: _categories.length, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging && _currentIndex != _tabController.index) {
        setState(() => _currentIndex = _tabController.index);
        _loadVideos();
      }
    });
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    setState(() => _isLoading = true);
    try {
      ApiResponse<List<Video>> result;
      switch (_currentIndex) {
        case 0:
          result = await _videoService.getVideos();
          break;
        case 1:
          result = await _videoService.getPopular();
          break;
        case 2:
          result = await _videoService.getLatest();
          break;
        default:
          result = await _videoService.getVideos(category: _categories[_currentIndex]);
      }
      if (result.isSuccess && result.data != null) {
        setState(() => _videos = result.data!);
      }
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 顶部搜索栏
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: const LinearGradient(colors: [Color(0xFF0EA5E9), Color(0xFF6366F1)]),
                    ),
                    child: const Icon(Icons.play_arrow, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppRoutes.search),
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.centerLeft,
                        child: Text('搜索视频、UP主...', style: TextStyle(color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5), fontSize: 14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // 分类标签
            CategoryBar(
              categories: _categories,
              currentIndex: _currentIndex,
              onTabChanged: (index) {
                _tabController.animateTo(index);
              },
            ),
            // 视频列表
            Expanded(
              child: _isLoading
                  ? _buildSkeleton()
                  : RefreshIndicator(
                      onRefresh: _loadVideos,
                      child: GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _videos.length,
                        itemBuilder: (context, index) => VideoCard(
                          video: _videos[index],
                          onTap: () => Navigator.pushNamed(context, AppRoutes.play, arguments: {'videoId': _videos[index].id}),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildSkeleton() {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: 0,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF0EA5E9),
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
        BottomNavigationBarItem(icon: Icon(Icons.whatshot), label: '热门'),
        BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: ''),
        BottomNavigationBarItem(icon: Icon(Icons.notifications_outlined), label: '消息'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: '我的'),
      ],
      onTap: (index) {
        switch (index) {
          case 0: break;
          case 1: Navigator.pushNamed(context, AppRoutes.rank); break;
          case 3: break;
          case 4: Navigator.pushNamed(context, AppRoutes.profile); break;
        }
      },
    );
  }
}
