import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/rank.dart';
import '../services/api_service.dart';
import '../services/video_service.dart';
import '../utils/format_utils.dart';
import '../routes/app_routes.dart';

class RankPage extends StatefulWidget {
  const RankPage({super.key});

  @override
  State<RankPage> createState() => _RankPageState();
}

class _RankPageState extends State<RankPage> with SingleTickerProviderStateMixin {
  late final VideoService _videoService;
  late final TabController _tabController;
  final List<String> _tabs = ['日榜', '周榜', '月榜', '总榜'];
  List<RankItem> _ranks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _videoService = VideoService(context.read<ApiService>());
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) _loadRank();
    });
    _loadRank();
  }

  Future<void> _loadRank() async {
    final types = ['daily', 'weekly', 'monthly', 'overall'];
    final result = await _videoService.getRank(type: types[_tabController.index]);
    if (result.isSuccess && result.data != null) {
      setState(() => _ranks = result.data!);
    }
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('排行榜'),
        bottom: TabBar(
          controller: _tabController,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
          labelColor: const Color(0xFF0EA5E9),
          unselectedLabelColor: Colors.grey,
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _ranks.length,
              itemBuilder: (context, index) {
                final item = _ranks[index];
                return ListTile(
                  leading: SizedBox(
                    width: 40,
                    child: Center(
                      child: Text(
                        '${item.rank}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: item.rank <= 3 ? const Color(0xFF0EA5E9) : null,
                        ),
                      ),
                    ),
                  ),
                  title: Text(item.videoTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(FormatUtils.formatPlayCount(item.playCount)),
                  trailing: _changeIcon(item.change),
                  onTap: () => Navigator.pushNamed(context, AppRoutes.play, arguments: {'videoId': item.videoId}),
                );
              },
            ),
    );
  }

  Widget _changeIcon(String change) {
    if (change == 'up') return const Icon(Icons.trending_up, color: Colors.red, size: 20);
    if (change == 'down') return const Icon(Icons.trending_down, color: Colors.green, size: 20);
    return const Icon(Icons.remove, color: Colors.grey, size: 20);
  }
}
