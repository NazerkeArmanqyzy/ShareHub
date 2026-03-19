import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/common_widgets.dart';
import '../widgets/item_card.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _editProfile(UserProfileData user) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          initialName: user.name,
          initialBio: user.bio,
          initialLocation: user.location,
          email: user.email,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppController.instance,
      builder: (context, _) {
        final controller = AppController.instance;
        final user = controller.sessionUser;
        if (user == null) {
          return const SizedBox.shrink();
        }
        final listings = controller.currentUserListings;
        final rentalsCount = controller.bookings
            .where((booking) => booking.renterId == user.id)
            .length;
        final profile = UserProfileData(
          name: user.name,
          email: user.email,
          avatarUrl: user.avatarUrl,
          bio: user.bio ?? '',
          location: user.location ?? '',
          rating: user.rating,
          reviewCount: user.reviewCount,
          listingsCount: listings.length,
          rentalsCount: rentalsCount,
          isVerified: user.isVerified,
        );

        return Scaffold(
          backgroundColor: AppTheme.backgroundColor(context),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  color: AppTheme.surfaceColor(context),
                  child: Column(
                    children: [
                      const SizedBox(height: 60),
                      AvatarWidget(
                        imageUrl: profile.avatarUrl,
                        name: profile.name,
                        size: 90,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            profile.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (profile.isVerified) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.info,
                              size: 18,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.email,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.secondaryTextColor(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          'Manage your public profile, listings, rental activity, and account support options.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.secondaryTextColor(context),
                          ),
                        ),
                      ),
                      if (profile.location.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 13,
                              color: AppColors.textHint,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              profile.location,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textHint,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (profile.bio.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            profile.bio,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _StatBox(
                              value: profile.rating.toStringAsFixed(1),
                              label: 'Rating',
                              icon: Icons.star_rounded,
                              color: AppColors.warning,
                            ),
                            _StatBox(
                              value: '${profile.reviewCount}',
                              label: 'Reviews',
                              icon: Icons.chat_bubble_outline_rounded,
                              color: AppColors.primary,
                            ),
                            _StatBox(
                              value: '${profile.listingsCount}',
                              label: 'Listed',
                              icon: Icons.inventory_2_outlined,
                              color: AppColors.success,
                            ),
                            _StatBox(
                              value: '${profile.rentalsCount}',
                              label: 'Rentals',
                              icon: Icons.handshake_outlined,
                              color: AppColors.info,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: SecondaryButton(
                                label: 'Edit Profile',
                                onTap: () => _editProfile(profile),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SecondaryButton(
                                label: 'List Item',
                                leading: const Icon(
                                  Icons.add_rounded,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppConstants.addItem,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: SectionHeader(
                    title: 'My Listings',
                    onSeeAll: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'You have ${listings.length} active listings.'),
                      ),
                    ),
                  ),
                ),
              ),
              listings.isEmpty
                  ? SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'No listings yet',
                          subtitle: 'List your first item to start earning!',
                          buttonLabel: 'List an Item',
                          onButtonTap: () => Navigator.pushNamed(
                              context, AppConstants.addItem),
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => ItemCard(
                            item: listings[index],
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppConstants.itemDetail,
                              arguments: listings[index],
                            ),
                          ),
                          childCount: listings.length,
                        ),
                      ),
                    ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Account',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Open settings, review conversations, or get support for your account and listings.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.secondaryTextColor(context),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ProfileMenuItem(
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        onTap: () =>
                            Navigator.pushNamed(context, AppConstants.settings),
                      ),
                      _ProfileMenuItem(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Messages',
                        onTap: () =>
                            Navigator.pushNamed(context, AppConstants.chat),
                      ),
                      _ProfileMenuItem(
                        icon: Icons.help_outline_rounded,
                        label: 'Help & Support',
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Help & Support'),
                            content: const Text(
                              'Need help? Use the Messages tab to contact item owners or email support@sharehub.app.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _ProfileMenuItem(
                        icon: Icons.logout_rounded,
                        label: 'Sign Out',
                        color: AppColors.error,
                        onTap: () async {
                          await controller.signOut();
                          if (!context.mounted) return;
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppConstants.authGate,
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 60)),
            ],
          ),
        );
      },
    );
  }
}

class UserProfileData {
  final String name;
  final String email;
  final String? avatarUrl;
  final String bio;
  final String location;
  final double rating;
  final int reviewCount;
  final int listingsCount;
  final int rentalsCount;
  final bool isVerified;

  const UserProfileData({
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.bio,
    required this.location,
    required this.rating,
    required this.reviewCount,
    required this.listingsCount,
    required this.rentalsCount,
    required this.isVerified,
  });
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatBox({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor(context),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: effectiveColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: effectiveColor,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}
