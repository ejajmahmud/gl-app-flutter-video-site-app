import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/gamification_provider.dart';
import '../../widgets/task_card.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) {
      _loadDataByType();
    }
  }

  Future<void> _loadData() async {
    final provider = context.read<GamificationProvider>();
    await Future.wait([
      provider.loadTasks(type: 'daily'),
      provider.loadCheckInStatus(),
    ]);
  }

  Future<void> _loadDataByType() async {
    switch (_tabController.index) {
      case 0:
        await context.read<GamificationProvider>().loadTasks(type: 'daily');
        break;
      case 1:
        await context.read<GamificationProvider>().loadTasks(type: 'weekly');
        break;
      case 2:
        await context.read<GamificationProvider>().loadTasks(type: 'achievement');
        break;
    }
  }

  Future<void> _handleCheckIn() async {
    final provider = context.read<GamificationProvider>();
    final result = await provider.checkIn();
    if (result != null && mounted) {
      final reward = result['reward'] as int? ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('签到成功！获得 $reward 金币')),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('签到失败，请稍后再试')),
      );
    }
  }

  Future<void> _handleClaimTask(int taskId) async {
    final provider = context.read<GamificationProvider>();
    final result = await provider.claimTaskReward(taskId);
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
        title: const Text('任务中心'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '每日任务'),
            Tab(text: '每周任务'),
            Tab(text: '成就任务'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTaskList(context, 'daily'),
          _buildTaskList(context, 'weekly'),
          _buildTaskList(context, 'achievement'),
        ],
      ),
    );
  }

  Widget _buildTaskList(BuildContext context, String type) {
    return Consumer<GamificationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoadingTasks) {
          return const Center(child: CircularProgressIndicator());
        }

        final tasks = provider.tasks.where((t) => t.type == type).toList();

        if (tasks.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => provider.loadTasks(type: type),
            child: ListView(
              children: const [
                SizedBox(height: 200),
                Center(
                  child: Text(
                    '暂无任务',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadTasks(type: type),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              return TaskCard(
                task: tasks[index],
                onClaim: () => _handleClaimTask(tasks[index].id),
              );
            },
          ),
        );
      },
    );
  }
}
