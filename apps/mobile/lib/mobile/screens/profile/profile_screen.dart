import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:smart_grocery_ai/mobile/app/routes.dart';
import 'package:smart_grocery_ai/mobile/app/theme.dart';
import 'package:smart_grocery_ai/core/providers/auth_provider.dart';
import 'package:smart_grocery_ai/core/providers/preferences_provider.dart';
import 'package:smart_grocery_ai/core/services/storage_service.dart';
import 'package:smart_grocery_ai/core/utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadLocalProfile();
  }

  Future<void> _loadLocalProfile() async {
    final s = StorageService.instance;
    final auth = context.read<AuthProvider>();
    _nameCtrl.text = await s.readString(AppConstants.keyUserName) ??
        auth.user?.fullName ?? '';
    _phoneCtrl.text =
        await s.readString(AppConstants.keyUserPhone) ?? '+91 ';
    _addressCtrl.text =
        await s.readString(AppConstants.keyUserAddress) ?? 'Not set';
    _dobCtrl.text =
        await s.readString(AppConstants.keyUserDob) ?? 'Not set';
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    final s = StorageService.instance;
    await s.saveString(AppConstants.keyUserName, _nameCtrl.text.trim());
    await s.saveString(AppConstants.keyUserPhone, _phoneCtrl.text.trim());
    await s.saveString(AppConstants.keyUserAddress, _addressCtrl.text.trim());
    await s.saveString(AppConstants.keyUserDob, _dobCtrl.text.trim());
    await context
        .read<AuthProvider>()
        .updateDisplayName(_nameCtrl.text.trim());
    setState(() => _editing = false);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Gradient header ──
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF059669),
                    Color(0xFF0D9488),
                    Color(0xFF047857),
                  ],
                ),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(52)),
              ),
              padding: EdgeInsets.fromLTRB(
                  24, MediaQuery.of(context).padding.top + 16, 24, 32),
              child: Column(
                children: [
                  // Avatar
                  Stack(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withOpacity(0.4),
                              width: 3),
                        ),
                        child: Center(
                          child: Text(
                            user?.initials ?? 'U',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppTheme.primaryLight, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt,
                              size: 16, color: AppTheme.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _nameCtrl.text.isNotEmpty
                        ? _nameCtrl.text
                        : (user?.fullName ?? 'User'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 13),
                  ),
                  if (isAdmin) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.3)),
                      ),
                      child: const Text(
                        '⚡ Admin Account',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Personal info card ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Personal Info',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15)),
                          _editing
                              ? Row(children: [
                                  IconButton(
                                    onPressed: _loadLocalProfile,
                                    icon: const Icon(Icons.close,
                                        size: 20),
                                    visualDensity:
                                        VisualDensity.compact,
                                  ),
                                  ElevatedButton(
                                    onPressed: _save,
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets
                                          .symmetric(
                                          horizontal: 14,
                                          vertical: 8),
                                      minimumSize: Size.zero,
                                    ),
                                    child: const Text('Save'),
                                  ),
                                ])
                              : IconButton(
                                  onPressed: () =>
                                      setState(() => _editing = true),
                                  icon: const Icon(Icons.edit_outlined,
                                      size: 18,
                                      color: AppTheme.primary),
                                ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (_editing) ...[
                      _EditField(
                          ctrl: _nameCtrl, label: 'Full Name'),
                      _EditField(
                          ctrl: _phoneCtrl, label: 'Phone'),
                      _EditField(
                          ctrl: _addressCtrl,
                          label: 'Address',
                          maxLines: 2),
                      _EditField(
                          ctrl: _dobCtrl,
                          label: 'Date of Birth'),
                      const SizedBox(height: 8),
                    ] else ...[
                      _InfoRow(
                          icon: Icons.person_outline,
                          label: 'Name',
                          value: _nameCtrl.text.isEmpty
                              ? (user?.fullName ?? '-')
                              : _nameCtrl.text),
                      _InfoRow(
                          icon: Icons.phone_outlined,
                          label: 'Phone',
                          value: _phoneCtrl.text),
                      _InfoRow(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: user?.email ?? '-'),
                      _InfoRow(
                          icon: Icons.location_on_outlined,
                          label: 'Address',
                          value: _addressCtrl.text),
                      _InfoRow(
                          icon: Icons.cake_outlined,
                          label: 'Date of Birth',
                          value: _dobCtrl.text,
                          isLast: true),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Settings navigation list ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _SettingsSection(
                title: 'Grocery Features',
                items: [
                  _SettingsItem(
                    icon: Icons.auto_awesome,
                    iconColor: const Color(0xFF4F46E5),
                    title: 'AI Diet Planner',
                    subtitle: 'Personalised weekly bundles',
                    onTap: () => context.push(AppRoutes.aiPlanner),
                  ),
                  _SettingsItem(
                    icon: Icons.pie_chart_outline,
                    iconColor: Colors.amber,
                    title: 'AI Budget Planner',
                    subtitle: 'Spending insights & tips',
                    onTap: () => context.push(AppRoutes.budgetPlanner),
                  ),
                  _SettingsItem(
                    icon: Icons.monitor_heart_outlined,
                    iconColor: AppTheme.primary,
                    title: 'Health & Budget Settings',
                    subtitle: 'Dietary preferences & limits',
                    onTap: () =>
                        context.push(AppRoutes.settingsHealthBudget),
                  ),
                  _SettingsItem(
                    icon: Icons.receipt_long_outlined,
                    iconColor: AppTheme.warning,
                    title: 'Order History',
                    subtitle: 'View all past orders',
                    onTap: () => context.push(AppRoutes.orders),
                  ),
                  _SettingsItem(
                    icon: Icons.local_shipping_outlined,
                    iconColor: AppTheme.primary,
                    title: 'Delivery Partner Portal',
                    subtitle: 'Accept, pack & deliver orders live',
                    onTap: () => context.push(AppRoutes.deliveryPartner),
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _SettingsSection(
                title: 'Account Settings',
                items: [
                  _SettingsItem(
                    icon: Icons.location_on_outlined,
                    iconColor: AppTheme.primary,
                    title: 'Delivery Addresses',
                    onTap: () =>
                        context.push(AppRoutes.settingsAddresses),
                  ),
                  _SettingsItem(
                    icon: Icons.credit_card_outlined,
                    iconColor: const Color(0xFF0284C7),
                    title: 'Payment Methods',
                    onTap: () =>
                        context.push(AppRoutes.settingsPayments),
                  ),
                  _SettingsItem(
                    icon: Icons.notifications_outlined,
                    iconColor: AppTheme.warning,
                    title: 'Notifications',
                    onTap: () =>
                        context.push(AppRoutes.settingsNotifications),
                  ),
                  _SettingsItem(
                    icon: Icons.dark_mode_outlined,
                    iconColor: AppTheme.textSecondary,
                    title: 'Dark Mode',
                    subtitle: 'Toggle theme',
                    trailing: Consumer<PreferencesProvider>(
                      builder: (context, prefs, _) => Switch(
                        value: prefs.darkMode,
                        onChanged: (val) => prefs.setDarkMode(val),
                        activeColor: AppTheme.primary,
                      ),
                    ),
                    onTap: () {
                      final prefs = context.read<PreferencesProvider>();
                      prefs.setDarkMode(!prefs.darkMode);
                    },
                  ),
                  _SettingsItem(
                    icon: Icons.help_outline,
                    iconColor: const Color(0xFF7C3AED),
                    title: 'Help & Support',
                    onTap: () =>
                        context.push(AppRoutes.settingsHelp),
                    isLast: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Sign out
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _confirmSignOut(context),
                  icon: const Icon(Icons.logout,
                      color: AppTheme.danger),
                  label: const Text('Sign Out',
                      style: TextStyle(color: AppTheme.danger)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.danger),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
            'You will need to sign in again to access your account.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().signOut();
              if (context.mounted) context.go(AppRoutes.login);
            },
            child: const Text('Sign Out',
                style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Icon(icon, size: 18, color: AppTheme.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ]),
        ),
        if (!isLast) const Divider(height: 1, indent: 46),
      ],
    );
  }
}

class _EditField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final int maxLines;

  const _EditField({
    required this.ctrl,
    required this.label,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary)),
          const SizedBox(height: 4),
          TextFormField(
            controller: ctrl,
            maxLines: maxLines,
            decoration: const InputDecoration(isDense: true),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<_SettingsItem> items;

  const _SettingsSection(
      {required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5)),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isLast;
  final Widget? trailing;

  const _SettingsItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isLast = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          title: Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 14)),
          subtitle: subtitle != null
              ? Text(subtitle!,
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary))
              : null,
          trailing: trailing ?? const Icon(Icons.chevron_right,
              color: AppTheme.textSecondary, size: 20),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        ),
        if (!isLast) const Divider(height: 1, indent: 68),
      ],
    );
  }
}
