import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/social.dart';
import '../../providers/social_provider.dart';
import '../../widgets/follow_button.dart';

class FollowingPage extends StatefulWidget {
  final int userId;

  const FollowingPage({
    super.key,
    required this.userId,
  });

  @override
  State<FollowingPage> createState() => _FollowingPageState();
}

class _FollowingPageState extends State<FollowingPage> {
  final ScrollController _scrollController = ScrollController();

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
      context.read<SocialProvider>().loadFollowing();
    }
  }

  Future<void> _loadData() async {
    await context.read<SocialProvider>().loadFollowing(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('关注'),
      ),
      body: Consumer<SocialProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingFollowing && provider.following.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.following.isEmpty) {
            return RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                children: const [
                  SizedBox(height: 200),
                  Center(
                    child: Text(
                      '暂无关注',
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
              itemCount: provider.following.length + 1,
              itemBuilder: (context, index) {
                if (index == provider.following.length) {
                  return provider.isLoadingFollowing
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : const SizedBox.shrink();
                }
                return _buildUserItem(context, provider.following[index], provider);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserItem(BuildContext context, FollowUser user, SocialProvider provider) {
    final theme = Theme.of(context);

    return ListTile(
      leading: CircleAvatar(
        radius: 22,
        backgroundImage: user.avatar.isNotEmpty ? NetworkImage(user.avatar) : null,
        child: user.avatar.isEmpty
            ? Text(
                user.nickname.isNotEmpty ? user.nickname[0] : user.username[0],
                style: const TextStyle(fontSize: 18),
              )
            : null,
      ),
      title: Row(
        children: [
          Text(
            user.nickname.isNotEmpty ? user.nickname : user.username,
            style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (user.isMutual) ...[
            const SizedBox(width: 6),
            Icon(
              Icons.swap_horiz,
              size: 14,
              color: theme.colorScheme.primary,
            ),
          ],
        ],
      ),
      subtitle: Text(
        user.bio.isNotEmpty ? user.bio : 'Lv.${user.level}',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: SizedBox(
        width: 80,
        child: FollowButton(
          isFollowed: user.isFollowed,
          onFollow: () async {
            final success = await provider.followUser(user.id);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? '关注成功' : '关注失败'),
                ),
              );
            }
          },
          onUnfollow: () async {
            final success = await provider.unfollowUser(user.id);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? '已取消关注' : '操作失败'),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}
