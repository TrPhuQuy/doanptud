import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _SectionHeader(label: 'Giao diện'),
          _SettingsCard(isDark: isDark, children: [
            _SettingsTile(
              icon: Icons.palette_outlined,
              label: 'Chế độ giao diện',
              trailing: DropdownButton<String>(
                value: themeMode,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 'system', child: Text('Hệ thống')),
                  DropdownMenuItem(value: 'light', child: Text('Sáng')),
                  DropdownMenuItem(value: 'dark', child: Text('Tối')),
                ],
                onChanged: (v) => ref.read(themeModeProvider.notifier).setMode(v!),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          const _SectionHeader(label: 'Tiền tệ'),
          _SettingsCard(isDark: isDark, children: [
            _SettingsTile(
              icon: Icons.attach_money_rounded,
              label: 'Đơn vị tiền tệ',
              trailing: DropdownButton<String>(
                value: ref.read(storageServiceProvider).currency,
                underline: const SizedBox.shrink(),
                items: kCurrencies.entries.map((e) =>
                  DropdownMenuItem(value: e.key, child: Text('${e.key} (${e.value})'))).toList(),
                onChanged: (v) async {
                  await ref.read(storageServiceProvider).setCurrency(v!);
                },
              ),
            ),
          ]),
          const SizedBox(height: 16),
          const _SectionHeader(label: 'Tài khoản'),
          _SettingsCard(isDark: isDark, children: [
            _SettingsTile(
              icon: Icons.person_outline,
              label: 'Hồ sơ cá nhân',
              onTap: () => context.go('/profile'),
              trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            ),
            const Divider(height: 1, indent: 52),
            _SettingsTile(
              icon: Icons.category_outlined,
              label: 'Quản lý danh mục',
              onTap: () => context.go('/categories'),
              trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            ),
          ]),
          const SizedBox(height: 16),
          const _SectionHeader(label: 'Thông tin ứng dụng'),
          _SettingsCard(isDark: isDark, children: const [
            _SettingsTile(
              icon: Icons.info_outline_rounded,
              label: 'Phiên bản',
              trailing: Text('1.0.0', style: TextStyle(color: Colors.grey)),
            ),
            Divider(height: 1, indent: 52),
            _SettingsTile(
              icon: Icons.code_rounded,
              label: 'Xây dựng với Flutter & .NET 8',
              trailing: SizedBox.shrink(),
            ),
          ]),
          const SizedBox(height: 16),
          _SettingsCard(isDark: isDark, children: [
            _SettingsTile(
              icon: Icons.logout_rounded,
              label: 'Đăng xuất',
              labelColor: AppTheme.expense,
              iconColor: AppTheme.expense,
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Đăng xuất'),
                    content: const Text('Bạn có chắc muốn đăng xuất không?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Đăng xuất', style: TextStyle(color: AppTheme.expense)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(authStateProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                }
              },
            ),
          ]),
          const SizedBox(height: 40),
          Center(
            child: Text(
              'Expense Manager v1.0.0\nBuilt with ❤️ using Flutter & .NET 8',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade400, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label.toUpperCase(),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
              color: Colors.grey.shade500, letterSpacing: 1)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final bool isDark;
  final List<Widget> children;
  const _SettingsCard({required this.isDark, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)],
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? labelColor;
  final Color? iconColor;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
    this.labelColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, size: 20, color: iconColor ?? AppTheme.primary),
      title: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: labelColor)),
      trailing: trailing,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
