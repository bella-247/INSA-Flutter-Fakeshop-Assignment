import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/features/auth/presentation/providers/auth_provider.dart';
import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import './widgets/profile_header_card_widget.dart';
import './widgets/profile_settings_card_widget.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _notificationsEnabled = true;

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) context.go(AppRoutes.loginScreen);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = ref.watch(themeModeProvider) == ThemeMode.dark;
    final authState = ref.watch(authProvider);
    final username = (authState.username != null && authState.username!.isNotEmpty)
        ? authState.username!
        : 'Guest';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text('Profile', style: theme.textTheme.headlineMedium),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Avatar + name card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ProfileHeaderCardWidget(username: username),
              ),

              const SizedBox(height: 24),

              // Account section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Account',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ProfileSettingsCardWidget(
                children: [
                  ProfileSettingsTileWidget(
                    icon: Icons.person_outline_rounded,
                    label: 'Edit Profile',
                    onTap: () {},
                  ),
                  const ProfileSettingsDividerWidget(),
                  ProfileSettingsTileWidget(
                    icon: Icons.location_on_outlined,
                    label: 'Saved Addresses',
                    onTap: () {},
                  ),
                  const ProfileSettingsDividerWidget(),
                  ProfileSettingsTileWidget(
                    icon: Icons.payment_outlined,
                    label: 'Payment Methods',
                    onTap: () {},
                  ),
                  const ProfileSettingsDividerWidget(),
                  ProfileSettingsTileWidget(
                    icon: Icons.receipt_long_outlined,
                    label: 'Order History',
                    onTap: () => context.push(AppRoutes.orderHistoryScreen),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Preferences section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Preferences',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ProfileSettingsCardWidget(
                children: [
                  ProfileSettingsSwitchTileWidget(
                    icon: Icons.notifications_outlined,
                    label: 'Push Notifications',
                    value: _notificationsEnabled,
                    onChanged: (v) => setState(() => _notificationsEnabled = v),
                  ),
                  const ProfileSettingsDividerWidget(),
                  ProfileSettingsSwitchTileWidget(
                    icon: Icons.dark_mode_outlined,
                    label: 'Dark Mode',
                    value: isDarkMode,
                    onChanged: (_) =>
                        ref.read(themeModeProvider.notifier).toggleTheme(),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Support section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Support',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ProfileSettingsCardWidget(
                children: [
                  ProfileSettingsTileWidget(
                    icon: Icons.help_outline_rounded,
                    label: 'Help & FAQ',
                    onTap: () {},
                  ),
                  const ProfileSettingsDividerWidget(),
                  ProfileSettingsTileWidget(
                    icon: Icons.privacy_tip_outlined,
                    label: 'Privacy Policy',
                    onTap: () {},
                  ),
                  const ProfileSettingsDividerWidget(),
                  ProfileSettingsTileWidget(
                    icon: Icons.info_outline_rounded,
                    label: 'About FakeShop',
                    onTap: () {},
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Sign out
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 18,
                      color: AppTheme.error,
                    ),
                    label: const Text(
                      'Sign Out',
                      style: TextStyle(
                        color: AppTheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppTheme.error, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
