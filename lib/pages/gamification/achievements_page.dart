import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/gamification_provider.dart';
import '../../widgets/achievement_card.dart';
import '../../widgets/badge_card.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final provider = context.read<GamificationProvider>();
    await Future.wait([
      provider.loadAchievements(),
      provider.loadAchievementStats(),
      provider.loadBadges(),
    ]);
  }

  Future<void> _handleClaimAchievement(int achievementId) async {
    final provider = context.read<GamificationProvider>();
    final result = await provider.claimAchievementReward(achievementId);
    if (result != null && mounted) {
      final coins = result['coins'] as int? ?? 0;
      final exp = result['exp'] as int? ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('领取成功！获得 $coins 金币，$exp 经验'),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('领取失败')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('成就'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '成就列表'),
            Tab(text: '我的徽章'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAchievementsTab(),
          _buildBadgesTab(),
        ],
      ),
    );
  }

  Widget _buildAchievementsTab() {
    return Consumer<GamificationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoadingAchievements && provider.achievements.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadAchievements(),
          child: CustomScrollView(
            slivers: [
              // 统计概览
              SliverToBoxAdapter(
                child: _buildStatsOverview(provider),
              ),
              // 成就列表
              if (provider.achievements.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Text(
                      '暂无成就',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return AchievementCard(
                        achievement: provider.achievements[index],
                        onClaim: () =>
                            _handleClaimAchievement(provider.achievements[index].id),
                      );
                    },
                    childCount: provider.achievements.length,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsOverview(GamificationProvider provider) {
    final stats = provider.achievementStats;
    final total = stats['total'] as int? ?? 0;
    final unlocked = stats['unlocked'] as int? ?? 0;
    final claimed = stats['claimed'] as int? ?? 0;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primaryContainer,
            Theme.of(context).colorScheme.secondaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(context, '总成就', '$total', Icons.emoji_events),
          _buildStatItem(context, '已解锁', '$unlocked', Icons.lock_open),
          _buildStatItem(context, '已领取', '$claimed', Icons.check_circle),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 28, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildBadgesTab() {
    return Consumer<GamificationProvider>(
      builder: (context, provider, child) {
        if (provider.badges.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => provider.loadBadges(),
            child: ListView(
              children: const [
                SizedBox(height: 200),
                Center(
                  child: Text(
                    '暂无徽章',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadBadges(),
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.75,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: provider.badges.length,
            itemBuilder: (context, index) {
              final badge = provider.badges[index];
              return BadgeCard(
                badge: badge,
                onEquip: () async {
                  final success = await provider.equipBadge(badge.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? '装备成功' : '装备失败'),
                      ),
                    );
                  }
                },
                onUnequip: () async {
                  final success = await provider.unequipBadge(badge.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(success ? '已卸下' : '操作失败'),
                      ),
                    );
                  }
                },
              );
            },
          ),
        );
      },
    );
  }
}
