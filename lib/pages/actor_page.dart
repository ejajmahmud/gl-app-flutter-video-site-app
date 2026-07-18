import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/actor.dart';
import '../models/video.dart';
import '../services/api_service.dart';
import '../services/video_service.dart';
import '../utils/format_utils.dart';
import '../routes/app_routes.dart';

class ActorPage extends StatefulWidget {
  final String actorId;
  const ActorPage({super.key, required this.actorId});

  @override
  State<ActorPage> createState() => _ActorPageState();
}

class _ActorPageState extends State<ActorPage> {
  late final VideoService _videoService;
  Actor? _actor;
  List<Video> _videos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _videoService = VideoService(context.read<ApiService>());
    _loadData();
  }

  Future<void> _loadData() async {
    final results = await Future.wait([
      _videoService.getActor(widget.actorId),
      _videoService.getActorVideos(widget.actorId),
    ]);
    if (results[0].isSuccess && results[0].data != null) setState(() => _actor = results[0].data);
    if (results[1].isSuccess && results[1].data != null) setState(() => _videos = results[1].data!);
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_actor?.name ?? '演员详情')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                if (_actor != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: _actor!.avatar.isNotEmpty ? NetworkImage(_actor!.avatar) : null,
                            child: _actor!.avatar.isEmpty ? const Icon(Icons.person, size: 50) : null,
                          ),
                          const SizedBox(height: 12),
                          Text(_actor!.name, style: Theme.of(context).textTheme.titleLarge),
                          if (_actor!.description != null) ...[
                            const SizedBox(height: 8),
                            Text(_actor!.description!, textAlign: TextAlign.center),
                          ],
                          const SizedBox(height: 8),
                          Text('${_actor!.videoCount} 个视频 · ${FormatUtils.formatPlayCount(_actor!.fans)} 粉丝'),
                        ],
                      ),
                    ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final v = _videos[index];
                      return ListTile(
                        leading: ClipRRect(borderRadius: BorderRadius.circular(4), child: Image.network(v.cover, width: 120, height: 68, fit: BoxFit.cover)),
                        title: Text(v.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                        subtitle: Text(FormatUtils.formatPlayCount(v.playCount)),
                        onTap: () => Navigator.pushNamed(context, AppRoutes.play, arguments: {'videoId': v.id}),
                      );
                    },
                    childCount: _videos.length,
                  ),
                ),
              ],
            ),
    );
  }
}
