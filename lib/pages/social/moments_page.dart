import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/social_provider.dart';
import '../../widgets/moment_card.dart';

class MomentsPage extends StatefulWidget {
  const MomentsPage({super.key});

  @override
  State<MomentsPage> createState() => _MomentsPageState();
}

class _MomentsPageState extends State<MomentsPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isPublishing = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadData();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<SocialProvider>().loadMoments();
    }
  }

  Future<void> _loadData() async {
    await context.read<SocialProvider>().loadMoments(refresh: true);
  }

  Future<void> _showPublishDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('发布动态'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: '分享你的想法...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('发布'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result != null) {
      setState(() {
        _isPublishing = true;
      });
      final moment = await context.read<SocialProvider>().createMoment(content: result);
      setState(() {
        _isPublishing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(moment != null ? '发布成功' : '发布失败'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('动态广场'),
        actions: [
          if (_isPublishing)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              onPressed: _showPublishDialog,
              icon: const Icon(Icons.edit),
              tooltip: '发布动态',
            ),
        ],
      ),
      body: Consumer<SocialProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingMoments && provider.moments.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.moments.isEmpty) {
            return RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                children: const [
                  SizedBox(height: 200),
                  Center(
                    child: Text(
                      '暂无动态',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              controller: _scrollController,
              itemCount: provider.moments.length + 1,
              itemBuilder: (context, index) {
                if (index == provider.moments.length) {
                  return provider.isLoadingMoments
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : const SizedBox.shrink();
                }
                final moment = provider.moments[index];
                return MomentCard(
                  moment: moment,
                  onComment: () {
                    _showCommentSheet(context, moment.id);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _showCommentSheet(BuildContext context, int momentId) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                '评论',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
            Consumer<SocialProvider>(
              builder: (context, provider, child) {
                final comments = provider.getMomentComments(momentId);
                if (comments.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      '暂无评论',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      return ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 14,
                          backgroundImage: comment.avatar.isNotEmpty
                              ? NetworkImage(comment.avatar)
                              : null,
                          child: comment.avatar.isEmpty
                              ? Text(
                                  comment.nickname.isNotEmpty
                                      ? comment.nickname[0]
                                      : comment.username[0],
                                  style: const TextStyle(fontSize: 10),
                                )
                              : null,
                        ),
                        title: Text(
                          comment.nickname.isNotEmpty
                              ? comment.nickname
                              : comment.username,
                          style: const TextStyle(fontSize: 13),
                        ),
                        subtitle: Text(
                          comment.content,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: '写评论...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () async {
                      if (controller.text.trim().isEmpty) return;
                      final comment = await context
                          .read<SocialProvider>()
                          .createMomentComment(
                            momentId: momentId,
                            content: controller.text.trim(),
                          );
                      controller.clear();
                      if (comment != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('评论成功')),
                        );
                      }
                    },
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      controller.dispose();
    });
  }
}
