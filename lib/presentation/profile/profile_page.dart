import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/di/providers.dart';
import '../state_providers.dart';
import '../widgets/common.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _toggleHideBalance(WidgetRef ref, bool current) async {
    await ref
        .read(appSettingsRepositoryProvider)
        .set('hide_balance', (!current).toString());
    ref.invalidate(hideBalanceProvider);
  }

  Future<void> _toggleBiometric(
    BuildContext context,
    WidgetRef ref, {
    required bool current,
    required bool pinEnabled,
  }) async {
    if (!current) {
      if (!pinEnabled) {
        await showMessageDialog(
          context,
          title: 'PIN required',
          message: 'Set an app PIN before enabling biometric unlock.',
        );
        return;
      }
      var supported = false;
      try {
        final auth = LocalAuthentication();
        supported = await auth.canCheckBiometrics;
        supported = supported || await auth.isDeviceSupported();
      } catch (_) {
        supported = false;
      }
      if (!supported) {
        if (!context.mounted) return;
        await showMessageDialog(
          context,
          title: 'Not available',
          message: 'Biometric authentication is not supported on this device.',
        );
        return;
      }
    }
    await ref
        .read(appSettingsRepositoryProvider)
        .set('biometric_enabled', (!current).toString());
    ref.invalidate(securitySettingsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(securitySettingsProvider).value;
    final hidden = ref.watch(hideBalanceProvider).value ?? false;
    final pinEnabled = settings?.pinEnabled ?? false;
    final biometricEnabled = settings?.biometricEnabled ?? false;

    return FScaffold(
      header: FHeader(
        title: const Text(
          'Profile',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            'Security & Settings',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          FCard(
            child: Column(
              children: [
                _ActionRow(
                  icon: Icons.visibility_off,
                  title: 'Hide balance',
                  subtitle: hidden
                      ? 'Balances are hidden'
                      : 'Balances are shown',
                  trailing: _SmallButton(
                    label: hidden ? 'Show' : 'Hide',
                    onPress: () => _toggleHideBalance(ref, hidden),
                  ),
                  onTap: () => _toggleHideBalance(ref, hidden),
                ),
                const Divider(height: 1),
                _ActionRow(
                  icon: Icons.pin,
                  title: 'App PIN',
                  subtitle: pinEnabled ? 'PIN protection is on' : 'PIN not set',
                  trailing: _SmallButton(
                    label: pinEnabled ? 'Change' : 'Set PIN',
                    onPress: () => context.push('/profile/pin'),
                  ),
                  onTap: () => context.push('/profile/pin'),
                ),
                const Divider(height: 1),
                _ActionRow(
                  icon: Icons.fingerprint,
                  title: 'Biometric unlock',
                  subtitle: biometricEnabled ? 'Enabled' : 'Disabled',
                  trailing: _SmallButton(
                    label: biometricEnabled ? 'On' : 'Off',
                    onPress: () => _toggleBiometric(
                      context,
                      ref,
                      current: biometricEnabled,
                      pinEnabled: pinEnabled,
                    ),
                  ),
                  onTap: () => _toggleBiometric(
                    context,
                    ref,
                    current: biometricEnabled,
                    pinEnabled: pinEnabled,
                  ),
                ),
                if (pinEnabled) ...[
                  const Divider(height: 1),
                  _ActionRow(
                    icon: Icons.lock,
                    title: 'Lock app now',
                    subtitle: 'Go to the lock screen',
                    onTap: () => context.go('/lock'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Manage',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          FCard(
            child: Column(
              children: [
                _ActionRow(
                  icon: Icons.account_balance_wallet,
                  title: 'Accounts',
                  onTap: () => context.push('/accounts'),
                ),
                const Divider(height: 1),
                _ActionRow(
                  icon: Icons.category,
                  title: 'Categories',
                  onTap: () => context.push('/categories'),
                ),
                const Divider(height: 1),
                _ActionRow(
                  icon: Icons.savings,
                  title: 'Budgets',
                  onTap: () => context.push('/budgets'),
                ),
                const Divider(height: 1),
                _ActionRow(
                  icon: Icons.bar_chart,
                  title: 'Reports & Analytics',
                  onTap: () => context.push('/reports'),
                ),
                const Divider(height: 1),
                _ActionRow(
                  icon: Icons.notifications_active_outlined,
                  title: 'Automatic Tracking',
                  onTap: () => context.push('/tracking'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Information',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const FCard(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoBlock(
                    title: 'Local storage',
                    body: 'On Android, your local database is encrypted and its key is protected by Android Keystore.',
                  ),
                  SizedBox(height: 12),
                  _InfoBlock(
                    title: 'Notification access',
                    body:
                        'Used for automatic transaction tracking from bank and e-wallet notifications. '
                        'Notification permission management is available from Android settings.',
                  ),
                  SizedBox(height: 12),
                  _InfoBlock(
                    title: 'Cloud Sync',
                    body: AppConfig.enableSync
                        ? 'Cloud sync is enabled by build configuration; sign-in and sync will be available in a later phase.'
                        : 'Cloud sync is optional and disabled in this build. The app works fully offline.',
                  ),
                  SizedBox(height: 12),
                  _InfoBlock(
                    title: 'Application preferences',
                    body: 'Use hide balance and security options above.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'CAWIS · Personal Finance Tracker',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (subtitle != null)
                    Text(subtitle!, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            ?trailing,
            if (onTap != null) ...[
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right, size: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.label, required this.onPress});

  final String label;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    return FButton(
      variant: .outline,
      size: .sm,
      onPress: onPress,
      child: Text(label),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(body, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
