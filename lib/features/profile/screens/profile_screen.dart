import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/profile_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../prayer/providers/prayer_provider.dart';
import '../../../core/theme/app_colors.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final authUser = ref.watch(authStateProvider).value;
    final themeMode = ref.watch(themeModeProvider);
    final calcMethod = ref.watch(calculationMethodProvider);
    final notifEnabled = ref.watch(notificationsEnabledProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      // Avatar
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: AppColors.gold.withOpacity(0.3),
                        backgroundImage: authUser?.photoURL != null
                            ? NetworkImage(authUser!.photoURL!)
                            : null,
                        child: authUser?.photoURL == null
                            ? Text(
                                (authUser?.displayName?.isNotEmpty == true
                                        ? authUser!.displayName![0]
                                        : 'U')
                                    .toUpperCase(),
                                style: GoogleFonts.poppins(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        authUser?.displayName ?? 'User',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        authUser?.email ?? '',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats row
                  Row(
                    children: [
                      _StatCard(
                        icon: '🔥',
                        label: 'Prayer Streak',
                        value: userAsync.when(
                          data: (u) => '${u?.prayerStreak ?? 0}',
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        subtitle: 'days',
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 12),
                      _StatCard(
                        icon: '📿',
                        label: 'Total Tasbih',
                        value: '∞',
                        subtitle: 'ongoing',
                        color: AppColors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _SectionHeader('Appearance'),
                  const SizedBox(height: 12),
                  _SettingsCard(children: [
                    _SettingsTile(
                      icon: Icons.palette_outlined,
                      iconColor: AppColors.primary,
                      title: 'Theme',
                      trailing: DropdownButtonHideUnderline(
                        child: DropdownButton<AppThemeMode>(
                          value: themeMode,
                          isDense: true,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                          ),
                          dropdownColor: isDark
                              ? AppColors.darkCard
                              : AppColors.surface,
                          items: const [
                            DropdownMenuItem(
                                value: AppThemeMode.system,
                                child: Text('System')),
                            DropdownMenuItem(
                                value: AppThemeMode.light,
                                child: Text('Light')),
                            DropdownMenuItem(
                                value: AppThemeMode.dark,
                                child: Text('Dark')),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              ref
                                  .read(themeModeProvider.notifier)
                                  .setThemeMode(v);
                            }
                          },
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _SectionHeader('Prayer Settings'),
                  const SizedBox(height: 12),
                  _SettingsCard(children: [
                    _SettingsTile(
                      icon: Icons.notifications_outlined,
                      iconColor: AppColors.gold,
                      title: 'Prayer Notifications',
                      trailing: Switch(
                        value: notifEnabled,
                        onChanged: (_) => ref
                            .read(notificationsEnabledProvider.notifier)
                            .toggle(),
                        activeColor: AppColors.primary,
                      ),
                    ),
                    const Divider(height: 1, indent: 52),
                    _SettingsTile(
                      icon: Icons.calculate_outlined,
                      iconColor: AppColors.green,
                      title: 'Calculation Method',
                      subtitle: calculationMethods[calcMethod],
                      onTap: () => _showMethodPicker(context, ref, calcMethod),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  _SectionHeader('About'),
                  const SizedBox(height: 12),
                  _SettingsCard(children: [
                    _SettingsTile(
                      icon: Icons.info_outlined,
                      iconColor: AppColors.info,
                      title: 'Version',
                      trailing: Text(
                        '1.0.0',
                        style: GoogleFonts.poppins(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ),
                    const Divider(height: 1, indent: 52),
                    _SettingsTile(
                      icon: Icons.privacy_tip_outlined,
                      iconColor: AppColors.primary,
                      title: 'Privacy Policy',
                      onTap: () {},
                    ),
                  ]),
                  const SizedBox(height: 20),
                  // Logout
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmLogout(context, ref),
                      icon: const Icon(Icons.logout_rounded,
                          color: AppColors.error),
                      label: const Text('Logout',
                          style: TextStyle(color: AppColors.error)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error),
                        foregroundColor: AppColors.error,
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMethodPicker(BuildContext context, WidgetRef ref, int current) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 20),
            Text('Calculation Method',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ...calculationMethods.entries.map(
              (e) => ListTile(
                title: Text(e.value,
                    style: GoogleFonts.poppins(fontSize: 14)),
                trailing: current == e.key
                    ? const Icon(Icons.check_circle_rounded,
                        color: AppColors.primary)
                    : null,
                onTap: () {
                  ref
                      .read(calculationMethodProvider.notifier)
                      .setMethod(e.key);
                  Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(authControllerProvider.notifier).signOut();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isDark ? AppColors.darkDivider : AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: color,
                    height: 1,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecondary,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppColors.darkDivider : AppColors.divider),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppColors.textSecondary),
            )
          : null,
      trailing: trailing ??
          (onTap != null
              ? const Icon(Icons.chevron_right,
                  color: AppColors.textSecondary)
              : null),
      onTap: onTap,
    );
  }
}
