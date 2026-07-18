import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/video.dart';
import '../services/api_service.dart';
import '../services/video_service.dart';
import '../utils/format_utils.dart';
import '../routes/app_routes.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Video> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final service = VideoService(context.read<ApiService>());
    final result = await service.getHistory();
    if (result.isSuccess && result.data != null) {
      setState(() => _history = result.data!);
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('观看历史')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
              ? const Center(child: Text('暂无观看记录'))
              : ListView.builder(
                  itemCount: _history.length,
                  itemBuilder: (context, index) {
                    final v = _history[index];
                    return ListTile(
                      leading: ClipRRect(borderRadius: BorderRadius.circular(4), child: Image.network(v.cover, width: 120, height: 68, fit: BoxFit.cover)),
                      title: Text(v.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${FormatUtils.formatPlayCount(v.playCount)}次观看 · ${FormatUtils.formatTimeAgo(v.publishTime)}'),
                      onTap: () => Navigator.pushNamed(context, AppRoutes.play, arguments: {'videoId': v.id}),
                    );
                  },
                ),
    );
  }
}
