import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import 'payment_card_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppController get _controller => AppController.instance;

  Future<void> _showListManager({
    required String title,
    required List<String> items,
    required Future<void> Function(String) onAdd,
    required Future<void> Function(String) onRemove,
    String addLabel = 'Add',
  }) async {
    final textController = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (context, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ...items.map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item),
                  trailing: IconButton(
                    onPressed: () async {
                      await onRemove(item);
                      setState(() {});
                      setSheetState(() {});
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ),
              ),
              TextField(
                controller: textController,
                decoration: InputDecoration(
                  labelText: addLabel,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  await onAdd(textController.text);
                  textController.clear();
                  setState(() {});
                  setSheetState(() {});
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSimplePage(String title, String body) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          backgroundColor: AppTheme.backgroundColor(context),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              body,
              style: TextStyle(
                height: 1.6,
                color: AppTheme.secondaryTextColor(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickLanguage() async {
    final languages = ['English', 'Spanish', 'French', 'German', 'Chinese'];
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: languages
            .map(
              (lang) => ListTile(
                title: Text(lang),
                trailing: _controller.selectedLanguage == lang
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () async {
                  await _controller.updateSettings(language: lang);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  setState(() {});
                },
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _pickCurrency() async {
    final currencies = ['USD', 'EUR', 'KZT'];
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: currencies
            .map(
              (currency) => ListTile(
                title: Text(currency),
                trailing: _controller.selectedCurrency == currency
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () async {
                  await _controller.updateSettings(currency: currency);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  setState(() {});
                },
              ),
            )
            .toList(),
      ),
    );
  }

  Future<void> _rateApp() async {
    double rating = _controller.appRating;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Rate ShareHub'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Current rating: ${rating.toStringAsFixed(1)}'),
              Slider(
                value: rating,
                min: 1,
                max: 5,
                divisions: 8,
                onChanged: (value) => setDialogState(() => rating = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await _controller.updateSettings(rating: rating);
                if (!context.mounted) return;
                Navigator.pop(context);
                setState(() {});
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor(context),
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Control account preferences, notifications, appearance, privacy, and support from one place.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.secondaryTextColor(context),
                ),
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Account'),
              _SettingsTile(
                icon: Icons.person_outline_rounded,
                label: 'Edit Profile',
                onTap: () => Navigator.pushNamed(context, AppConstants.profile),
              ),
              _SettingsTile(
                icon: Icons.credit_card_outlined,
                label: 'Payment Methods',
                trailing: Text('${_controller.paymentMethods.length}'),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PaymentCardScreen(),
                    ),
                  );
                  if (!context.mounted) return;
                  setState(() {});
                },
              ),
              _SettingsTile(
                icon: Icons.location_on_outlined,
                label: 'Address Book',
                trailing: Text('${_controller.addressBook.length}'),
                onTap: () => _showListManager(
                  title: 'Address Book',
                  items: _controller.addressBook,
                  onAdd: _controller.addAddress,
                  onRemove: _controller.removeAddress,
                  addLabel: 'Add pickup address',
                ),
              ),
              _SettingsTile(
                icon: Icons.history_rounded,
                label: 'Order History',
                onTap: () => Navigator.pushNamed(context, AppConstants.rentals),
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Notifications'),
              _SettingsToggle(
                icon: Icons.notifications_outlined,
                label: 'Push Notifications',
                value: _controller.notificationsEnabled,
                onChanged: (value) => _controller.updateSettings(
                  notifications: value,
                ),
              ),
              _SettingsToggle(
                icon: Icons.email_outlined,
                label: 'Email Updates',
                value: _controller.emailUpdatesEnabled,
                onChanged: (value) => _controller.updateSettings(
                  emailUpdates: value,
                ),
              ),
              _SettingsToggle(
                icon: Icons.lock_outlined,
                label: 'Smart Locker Alerts',
                value: _controller.smartLockerAlertsEnabled,
                onChanged: (value) => _controller.updateSettings(
                  smartLockerAlerts: value,
                ),
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Privacy & Location'),
              _SettingsToggle(
                icon: Icons.gps_fixed_rounded,
                label: 'Location Services',
                subtitle: 'Used to show nearby items',
                value: _controller.locationServicesEnabled,
                onChanged: (value) => _controller.updateSettings(
                  locationServices: value,
                ),
              ),
              _SettingsTile(
                icon: Icons.shield_outlined,
                label: 'Privacy Settings',
                onTap: () => _showSimplePage(
                  'Privacy Settings',
                  'Your email stays private until a booking is confirmed. Pickup details are visible only to the renter and owner. Location services only affect nearby discovery.',
                ),
              ),
              _SettingsTile(
                icon: Icons.block_outlined,
                label: 'Blocked Users',
                trailing: Text('${_controller.blockedUsers.length}'),
                onTap: () => _showListManager(
                  title: 'Blocked Users',
                  items: _controller.blockedUsers,
                  onAdd: _controller.blockUser,
                  onRemove: _controller.unblockUser,
                  addLabel: 'Block user by name',
                ),
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Appearance'),
              _SettingsToggle(
                icon: Icons.dark_mode_outlined,
                label: 'Dark Mode',
                value: _controller.isDarkMode,
                onChanged: (value) => _controller.updateThemeMode(value),
              ),
              _SettingsTile(
                icon: Icons.language_rounded,
                label: 'Language',
                trailing: Text(_controller.selectedLanguage),
                onTap: _pickLanguage,
              ),
              _SettingsTile(
                icon: Icons.attach_money_rounded,
                label: 'Currency',
                trailing: Text(_controller.selectedCurrency),
                onTap: _pickCurrency,
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Smart Features'),
              _SettingsTile(
                icon: Icons.auto_awesome_rounded,
                label: 'Open Smart Features',
                onTap: () =>
                    Navigator.pushNamed(context, AppConstants.smartFeatures),
              ),
              const SizedBox(height: 16),
              const _SectionHeader(title: 'Support'),
              _SettingsTile(
                icon: Icons.help_outline_rounded,
                label: 'Help Center',
                onTap: () => _showSimplePage(
                  'Help Center',
                  'Browse items from Home, tap an item card to view details, message the owner, then choose your booking dates and confirm the rental.',
                ),
              ),
              _SettingsTile(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'Contact Us',
                onTap: () => Navigator.pushNamed(context, AppConstants.chat),
              ),
              _SettingsTile(
                icon: Icons.star_outline_rounded,
                label: 'Rate the App',
                trailing: Text(_controller.appRating.toStringAsFixed(1)),
                onTap: _rateApp,
              ),
              _SettingsTile(
                icon: Icons.description_outlined,
                label: 'Terms & Conditions',
                onTap: () => _showSimplePage(
                  'Terms & Conditions',
                  'Use items responsibly, return them on time, and report damage honestly. ShareHub keeps a record of bookings, messages, and locker-enabled pickups to support safe rentals.',
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () async {
                  await _controller.signOut();
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppConstants.authGate,
                    (route) => false,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded,
                          color: AppColors.error, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Sign Out',
                        style: TextStyle(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppTheme.secondaryTextColor(context),
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor(context),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.secondaryTextColor(context)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primaryTextColor(context),
                ),
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.hintColor(context),
                ),
          ],
        ),
      ),
    );
  }
}

class _SettingsToggle extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? subtitle;

  const _SettingsToggle({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.secondaryTextColor(context)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.primaryTextColor(context),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.secondaryTextColor(context),
                    ),
                  ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
