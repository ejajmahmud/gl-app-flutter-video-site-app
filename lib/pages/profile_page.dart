import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final user = auth.user;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          children: [
            // 用户信息
            Container(
              padding: const EdgeInsets.all(24),
              child: user != null
                  ? Column(
                      children: [
                        CircleAvatar(radius: 40, backgroundImage: user.avatar.isNotEmpty ? NetworkImage(user.avatar) : null, child: user.avatar.isEmpty ? const Icon(Icons.person, size: 40) : null),
                        const SizedBox(height: 12),
                        Text(user.nickname.isNotEmpty ? user.nickname : user.username, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text('Lv.${user.level}  |  ${user.coins} 金币', style: theme.textTheme.bodySmall),
                        if (user.isVip)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFEF4444)]),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text('VIP会员', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                      ],
                    )
                  : Column(
                      children: [
                        const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
                        const SizedBox(height: 12),
                        Text('未登录', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
                          child: const Text('登录 / 注册'),
                        ),
                      ],
                    ),
            ),
            // 功能列表
            _menuItem(Icons.history, '观看历史', () => Navigator.pushNamed(context, AppRoutes.history)),
            _menuItem(Icons.favorite_border, '我的收藏', () {}),
            _menuItem(Icons.download, '离线缓存', () {}),
            _menuItem(Icons.card_giftcard, '每日签到', () {}),
            _menuItem(Icons.emoji_events, '成就', () {}),
            _menuItem(Icons.settings, '设置', () {}),
            if (user != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton(
                  onPressed: () => auth.logout(),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('退出登录'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
