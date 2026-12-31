import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/auth_controller.dart';
import '../../core/state/bookings_controller.dart';
import '../../core/widgets/animations.dart';
import '../../core/state/favorites_controller.dart';
import '../../core/state/nav_controller.dart';
import '../../core/state/payment_controller.dart';
import '../../core/state/profile_controller.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/user_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;

  void _openEditProfile() => Navigator.pushNamed(context, AppRoutes.editProfile);

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to log in again to see your trips and favorites.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await AuthController.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ProfileController.instance,
      builder: (context, _) => _buildContent(context, ProfileController.instance.profile),
    );
  }

  Widget _buildContent(BuildContext context, UserProfile user) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),

          // Header
          FadeSlideIn(
            child: Row(
            children: [
              GestureDetector(
                onTap: _openEditProfile,
                child: UserAvatar(profile: user, radius: 36),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _openEditProfile,
                tooltip: 'Edit profile',
                icon: const Icon(Icons.edit_outlined, color: AppColors.navy),
              ),
            ],
          ),
          ),
          const SizedBox(height: 20),

          // Stats
          FadeSlideIn(
            index: 1,
            child: ListenableBuilder(
            listenable: Listenable.merge([BookingsController.instance, FavoritesController.instance]),
            builder: (context, _) => Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  _Stat(value: '${BookingsController.instance.count}', label: 'Trips'),
                  const _StatDivider(),
                  _Stat(value: '${FavoritesController.instance.count}', label: 'Favorites'),
                  const _StatDivider(),
                  _Stat(value: '${user.reviews}', label: 'Reviews'),
                ],
              ),
            ),
          ),
          ),
          const SizedBox(height: 24),

          FadeSlideIn(
            index: 2,
            child: ListenableBuilder(
            listenable: Listenable.merge([
              BookingsController.instance,
              FavoritesController.instance,
              PaymentController.instance,
            ]),
            builder: (context, _) => _MenuGroup(title: 'Account', items: [
              _MenuItem(
                icon: Icons.person_outline_rounded,
                title: 'Edit profile',
                onTap: _openEditProfile,
              ),
              _MenuItem(
                icon: Icons.work_outline_rounded,
                title: 'My trips',
                subtitle: _countText(BookingsController.instance.count, 'booking'),
                onTap: () => Navigator.pushNamed(context, AppRoutes.myBookings),
              ),
              _MenuItem(
                icon: Icons.favorite_border_rounded,
                title: 'Favorites',
                subtitle: _countText(FavoritesController.instance.count, 'saved place'),
                onTap: () => Navigator.pushNamed(context, AppRoutes.favorites),
              ),
              _MenuItem(
                icon: Icons.credit_card_rounded,
                title: 'Payment methods',
                subtitle: PaymentController.instance.selectedDescription,
                onTap: () => Navigator.pushNamed(context, AppRoutes.paymentMethods),
              ),
            ]),
          ),
          ),
          const SizedBox(height: 20),

          FadeSlideIn(
            index: 3,
            child: _MenuGroup(title: 'Settings', items: [
            _MenuItem(
              icon: Icons.notifications_none_rounded,
              title: 'Notifications',
              trailing: Switch(
                value: _notifications,
                activeTrackColor: AppColors.primary,
                onChanged: (v) {
                  setState(() => _notifications = v);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(v ? 'Notifications turned on' : 'Notifications turned off'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                },
              ),
            ),
            _MenuItem(
              icon: Icons.help_outline_rounded,
              title: 'Help & support',
              onTap: () => Navigator.pushNamed(context, AppRoutes.help),
            ),
            _MenuItem(
              icon: Icons.shield_outlined,
              title: 'Privacy policy',
              onTap: () => Navigator.pushNamed(context, AppRoutes.privacy),
            ),
          ]),
          ),
          const SizedBox(height: 24),

          FadeSlideIn(
            index: 4,
            child: SizedBox(
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          ),
          const SizedBox(height: 16),
          const Center(
            child: Text('Easy Travel v1.0.0', style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  String _countText(int n, String noun) => n == 0 ? 'None yet' : '$n $noun${n == 1 ? '' : 's'}';
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          AnimatedCount(
            value: int.tryParse(value) ?? 0,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 32, color: Colors.white24);
}

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.title, required this.items});

  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                ListTile(
                  onTap: items[i].onTap,
                  leading: Icon(items[i].icon, color: AppColors.navy),
                  title: Text(
                    items[i].title,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.navy),
                  ),
                  subtitle: items[i].subtitle == null
                      ? null
                      : Text(
                          items[i].subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                        ),
                  trailing: items[i].trailing ??
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textGrey),
                ),
                if (i < items.length - 1) const Divider(height: 1, indent: 56),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
