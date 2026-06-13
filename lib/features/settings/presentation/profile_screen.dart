import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/env.dart';
import '../../../core/layout/summit_responsive.dart';
import '../../../core/discover/saved_events_provider.dart';
import '../../../core/legal/summit_legal.dart';
import '../../../core/location/location_providers.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/summit_palette.dart';
import '../../../core/theme/summit_theme.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../home/presentation/summit_shell.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SummitShell(
      currentIndex: 3,
      child: const _ProfileBody(),
    );
  }
}

void _invalidateSession(WidgetRef ref) {
  ref.invalidate(authSessionProvider);
  ref.invalidate(discoverEventsProvider);
  ref.invalidate(eventsMapMarkersProvider);
  ref.invalidate(myBookingsProvider);
}

Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
  final wasDemo = await ref.read(tokenStorageProvider).isDemoMode();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete account?'),
      content: const Text(
        'This permanently removes your Summit account and local session. '
        'This action cannot be undone.\n\n'
        'Demo accounts only clear local data.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  try {
    await ref.read(authRepositoryProvider).deleteAccount();
    _invalidateSession(ref);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(wasDemo ? 'Demo data cleared.' : 'Your account was deleted.'),
      ),
    );
    context.go('/welcome');
  } on ApiException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${e.message} Contact ${Env.supportEmail} if this persists.')),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not reach server. Email ${Env.supportEmail} to delete your account.')),
      );
    }
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.summitPalette;
    final userAsync = ref.watch(authSessionProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(context.summit.horizontalMargin, 8, context.summit.horizontalMargin, 0),
            child: Text('Profile', style: SummitText.displayFor(c).copyWith(fontSize: 28)),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(context.summit.horizontalMargin),
            child: userAsync.when(
              loading: () => _ProfileHeaderCard(c: c, name: '…', subtitle: null),
              error: (_, __) => _ProfileHeaderCard(c: c, name: 'Summit guest', subtitle: null),
              data: (user) => _ProfileHeaderCard(
                c: c,
                name: user?.name?.trim().isNotEmpty == true ? user!.name! : 'Summit guest',
                subtitle: user?.phone ?? user?.email,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _Section(
            c: c,
            title: 'Appearance',
            child: _AppearanceCard(
              c: c,
              isDark: isDark,
              onChanged: (dark) => ref.read(themeModeProvider.notifier).setThemeMode(
                    dark ? ThemeMode.dark : ThemeMode.light,
                  ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _Section(
            c: c,
            title: 'Legal & support',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  _ListRow(
                    c: c,
                    icon: Icons.privacy_tip_outlined,
                    label: 'Privacy Policy',
                    onTap: () => SummitLegal.openPrivacy(context),
                  ),
                  _ListRow(
                    c: c,
                    icon: Icons.description_outlined,
                    label: 'Terms of Service',
                    onTap: () => SummitLegal.openTerms(context),
                  ),
                  _ListRow(
                    c: c,
                    icon: Icons.help_outline,
                    label: 'Help & support',
                    onTap: () => SummitLegal.openSupport(context),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _Section(
            c: c,
            title: 'Summit',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  _ListRow(c: c, icon: Icons.confirmation_number_outlined, label: 'My bookings', onTap: () => context.go('/bookings')),
                  _ListRow(c: c, icon: Icons.explore_outlined, label: 'Discover events', onTap: () => context.go('/home')),
                  _ListRow(
                    c: c,
                    icon: Icons.favorite_border,
                    label: 'Saved events (${ref.watch(savedEventIdsProvider).length})',
                    onTap: () => context.push('/saved'),
                  ),
                  _ListRow(c: c, icon: Icons.map_outlined, label: 'Map', onTap: () => context.go('/map')),
                  _ListRow(
                    c: c,
                    icon: Icons.notifications_outlined,
                    label: 'Updates',
                    onTap: () => context.push('/notifications'),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.summit.horizontalMargin,
              24,
              context.summit.horizontalMargin,
              100,
            ),
            child: Column(
              children: [
                Text(
                  'Summit v1 · Events & bookings',
                  style: SummitText.captionFor(c),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Support: ${Env.supportEmail}',
                  style: SummitText.captionFor(c),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () async {
                    await ref.read(authRepositoryProvider).logout();
                    _invalidateSession(ref);
                    if (context.mounted) context.go('/welcome');
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: c.accent,
                    side: BorderSide(color: c.accent.withValues(alpha: 0.6)),
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Sign out'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => _confirmDeleteAccount(context, ref),
                  style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                  child: const Text('Delete account'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.c, required this.name, this.subtitle});

  final SummitPalette c;
  final String name;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: c.accentSoft,
            child: Text(initial, style: SummitText.titleFor(c).copyWith(color: c.accent, fontSize: 24)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: SummitText.titleFor(c).copyWith(fontSize: 20)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: SummitText.captionFor(c)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({required this.c, required this.isDark, required this.onChanged});

  final SummitPalette c;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Icon(isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined, color: c.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Dark mode', style: SummitText.bodyFor(c).copyWith(fontWeight: FontWeight.w600)),
                  Text(isDark ? 'On' : 'Off', style: SummitText.captionFor(c)),
                ],
              ),
            ),
            Switch.adaptive(value: isDark, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.c, required this.title, required this.child});

  final SummitPalette c;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(context.summit.horizontalMargin, 16, context.summit.horizontalMargin, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: SummitText.titleFor(c)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({required this.c, required this.icon, required this.label, required this.onTap});

  final SummitPalette c;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: c.surfaceCard,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.border))),
          child: Row(
            children: [
              Icon(icon, color: c.accent, size: 22),
              const SizedBox(width: 14),
              Expanded(child: Text(label, style: SummitText.bodyFor(c))),
              Icon(Icons.chevron_right, color: c.textMuted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
