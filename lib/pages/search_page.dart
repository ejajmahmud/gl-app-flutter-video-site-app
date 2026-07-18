import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/video.dart';
import '../services/api_service.dart';
import '../services/video_service.dart';
import '../utils/format_utils.dart';
import '../routes/app_routes.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final VideoService _videoService;
  final _controller = TextEditingController();
  List<Video> _results = [];
  List<String> _hotSearch = [];
  List<String> _history = [];
  bool _isLoading = false;
  bool _isSearched = false;

  @override
  void initState() {
    super.initState();
    _videoService = VideoService(context.read<ApiService>());
    _loadHotSearch();
  }

  Future<void> _loadHotSearch() async {
    final result = await _videoService.getHotSearch();
    if (result.isSuccess && result.data != null) {
      setState(() => _hotSearch = result.data!);
    }
  }

  Future<void> _search(String keyword) async {
    if (keyword.trim().isEmpty) return;
    setState(() { _isLoading = true; _isSearched = true; });
    final result = await _videoService.search(keyword);
    if (result.isSuccess && result.data != null) {
      setState(() => _results = result.data!);
    }
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '搜索视频...',
            border: InputBorder.none,
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: _search,
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () => _search(_controller.text)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isSearched
              ? _results.isEmpty
                  ? const Center(child: Text('没有找到相关视频'))
                  : ListView.builder(
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final v = _results[index];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.network(v.cover, width: 120, height: 68, fit: BoxFit.cover),
                          ),
                          title: Text(v.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text('${FormatUtils.formatPlayCount(v.playCount)}次观看'),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.play, arguments: {'videoId': v.id}),
                        );
                      },
                    )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_hotSearch.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('热门搜索', style: theme.textTheme.titleMedium),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _hotSearch.map((h) => ActionChip(
                            label: Text(h),
                            onPressed: () { _controller.text = h; _search(h); },
                          )).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }
}
