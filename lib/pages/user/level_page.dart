import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/exp_provider.dart';
import '../../widgets/level_badge.dart';
import '../../widgets/coin_display.dart';
import '../../models/exp.dart';
import '../../models/currency.dart';

class LevelPage extends StatefulWidget {
  const LevelPage({super.key});

  @override
  State<LevelPage> createState() => _LevelPageState();
}

class _LevelPageState extends State<LevelPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final provider = context.read<ExpProvider>();
    await Future.wait([
      provider.loadUserLevel(),
      provider.loadLevelConfigs(),
      provider.loadUserCurrency(),
      provider.loadExpRecords(refresh: true),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的等级'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CoinDisplay(showDiamonds: true),
          ),
        ],
      ),
      body: Consumer<ExpProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingLevel && provider.userLevel == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: CustomScrollView(
              slivers: [
                // 等级概览
                SliverToBoxAdapter(
                  child: _buildLevelOverview(provider),
                ),
                // 货币概览
                SliverToBoxAdapter(
                  child: _buildCurrencyOverview(provider),
                ),
                // Tab栏
                SliverToBoxAdapter(
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabs: const [
                      Tab(text: '经验记录'),
                      Tab(text: '金币明细'),
                      Tab(text: '等级规则'),
                    ],
                  ),
                ),
                // Tab内容
                SliverFillRemaining(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildExpRecordsTab(provider),
                      _buildTransactionsTab(provider),
                      _buildLevelRulesTab(provider),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLevelOverview(ExpProvider provider) {
    final theme = Theme.of(context);
    final userLevel = provider.userLevel;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primaryContainer,
            theme.colorScheme.tertiaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          LevelBadge(
            level: userLevel?.level ?? 1,
            levelName: userLevel?.levelName ?? '',
            levelIcon: userLevel?.levelIcon ?? '',
            size: 64,
          ),
          const SizedBox(height: 16),
          if (userLevel != null)
            LevelProgressBar(userLevel: userLevel),
        ],
      ),
    );
  }

  Widget _buildCurrencyOverview(ExpProvider provider) {
    final theme = Theme.of(context);
    final currency = provider.userCurrency;

    if (currency == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildCurrencyItem(
            context,
            icon: Icons.monetization_on,
            color: Colors.amber,
            label: '金币',
            value: currency.coins,
          ),
          _buildCurrencyItem(
            context,
            icon: Icons.diamond,
            color: Colors.cyan,
            label: '钻石',
            value: currency.diamonds,
          ),
          _buildCurrencyItem(
            context,
            icon: Icons.star,
            color: theme.colorScheme.primary,
            label: '经验',
            value: provider.userLevel?.experience ?? 0,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String label,
    required int value,
  }) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 4),
        Text(
          _formatNumber(value),
          style: theme.textTheme.titleMedium?.copyWith(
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

  Widget _buildExpRecordsTab(ExpProvider provider) {
    if (provider.expRecords.isEmpty) {
      return const Center(
        child: Text('暂无经验记录', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.expRecords.length,
      itemBuilder: (context, index) {
        return _buildExpRecordItem(context, provider.expRecords[index]);
      },
    );
  }

  Widget _buildExpRecordItem(BuildContext context, ExpRecord record) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Icon(
            _getExpTypeIcon(record.type),
            size: 18,
            color: theme.colorScheme.primary,
          ),
        ),
        title: Text(
          record.description.isNotEmpty ? record.description : _getExpTypeLabel(record.type),
          style: theme.textTheme.bodyMedium,
        ),
        subtitle: Text(
          DateFormat('yyyy-MM-dd HH:mm').format(record.createdAt),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Text(
          '+${record.amount}',
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionsTab(ExpProvider provider) {
    if (provider.transactions.isEmpty) {
      return const Center(
        child: Text('暂无交易记录', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.transactions.length,
      itemBuilder: (context, index) {
        return _buildTransactionItem(context, provider.transactions[index]);
      },
    );
  }

  Widget _buildTransactionItem(BuildContext context, Transaction transaction) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: transaction.isIncome
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Icon(
            transaction.isIncome ? Icons.add_circle : Icons.remove_circle,
            size: 18,
            color: transaction.isIncome ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          transaction.description.isNotEmpty
              ? transaction.description
              : _getTransactionTypeLabel(transaction.type),
          style: theme.textTheme.bodyMedium,
        ),
        subtitle: Text(
          DateFormat('yyyy-MM-dd HH:mm').format(transaction.createdAt),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              transaction.amountDisplay,
              style: theme.textTheme.titleSmall?.copyWith(
                color: transaction.isIncome ? Colors.green : Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '余额: ${transaction.balanceAfter}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelRulesTab(ExpProvider provider) {
    if (provider.levelConfigs.isEmpty) {
      return const Center(
        child: Text('暂无等级规则', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.levelConfigs.length,
      itemBuilder: (context, index) {
        final config = provider.levelConfigs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: LevelBadge(
              level: config.level,
              levelName: config.name,
              levelIcon: config.icon,
              size: 36,
              showLabel: false,
            ),
            title: Text(
              'Lv.${config.level} ${config.name}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '需要 ${config.minExp} - ${config.maxExp} 经验',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
            trailing: config.coinReward > 0
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on, size: 14, color: Colors.amber),
                      const SizedBox(width: 2),
                      Text(
                        '+${config.coinReward}',
                        style: const TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }

  String _formatNumber(int number) {
    if (number >= 100000000) {
      return '${(number / 100000000).toStringAsFixed(1)}亿';
    }
    if (number >= 10000) {
      return '${(number / 10000).toStringAsFixed(1)}万';
    }
    return '$number';
  }

  IconData _getExpTypeIcon(String type) {
    switch (type) {
      case 'watch':
        return Icons.play_circle;
      case 'share':
        return Icons.share;
      case 'comment':
        return Icons.comment;
      case 'checkin':
        return Icons.check_circle;
      case 'invite':
        return Icons.person_add;
      case 'task':
        return Icons.assignment;
      case 'achievement':
        return Icons.emoji_events;
      case 'system':
        return Icons.settings;
      default:
        return Icons.star;
    }
  }

  String _getExpTypeLabel(String type) {
    switch (type) {
      case 'watch':
        return '观看视频';
      case 'share':
        return '分享';
      case 'comment':
        return '评论';
      case 'checkin':
        return '签到';
      case 'invite':
        return '邀请好友';
      case 'task':
        return '完成任务';
      case 'achievement':
        return '成就奖励';
      case 'system':
        return '系统奖励';
      default:
        return type;
    }
  }

  String _getTransactionTypeLabel(String type) {
    switch (type) {
      case 'watch_episode':
        return '观看视频';
      case 'gift':
        return '赠送礼物';
      case 'reward':
        return '奖励';
      case 'purchase':
        return '购买商品';
      case 'admin':
        return '管理员操作';
      case 'task':
        return '任务奖励';
      case 'achievement':
        return '成就奖励';
      case 'checkin':
        return '签到奖励';
      case 'invite':
        return '邀请奖励';
      default:
        return type;
    }
  }
}
