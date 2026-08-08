import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _activeTab = 0;

  final List<_TabItem> _tabs = const [
    _TabItem(icon: Icons.person_rounded, label: 'Profile'),
    _TabItem(icon: Icons.security_rounded, label: 'Security'),
    _TabItem(icon: Icons.notifications_rounded, label: 'Notifications'),
    _TabItem(icon: Icons.storage_rounded, label: 'System'),
    _TabItem(icon: Icons.info_rounded, label: 'About'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: Row(
                children: [
                  _buildTabRail(),
                  const VerticalDivider(color: AppColors.border, width: 1),
                  Expanded(child: _buildBody()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            _tabs[_activeTab].label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabRail() {
    return Container(
      width: 200,
      color: AppColors.surface,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: _tabs.asMap().entries.map((e) {
          final selected = e.key == _activeTab;
          return GestureDetector(
            onTap: () => setState(() => _activeTab = e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withOpacity(0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected
                      ? AppColors.primary.withOpacity(0.4)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    e.value.icon,
                    color:
                        selected ? AppColors.primary : AppColors.textSecondary,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    e.value.label,
                    style: TextStyle(
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBody() {
    switch (_activeTab) {
      case 0:
        return const _ProfileTab();
      case 1:
        return const _SecurityTab();
      case 2:
        return const _NotificationsTab();
      case 3:
        return const _SystemTab();
      case 4:
        return const _AboutTab();
      default:
        return const SizedBox();
    }
  }
}

class _TabItem {
  final IconData icon;
  final String label;
  const _TabItem({required this.icon, required this.label});
}

// ═══════════════════════════════════════════════════════════════════════════
// TAB 1 — PROFILE
// ═══════════════════════════════════════════════════════════════════════════
class _ProfileTab extends StatefulWidget {
  const _ProfileTab();

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  final _name = TextEditingController(text: 'Dr. Ndikum Eric');
  final _email = TextEditingController(text: 'ndikum@cuib.edu.cm');
  final _dept = TextEditingController(text: 'Software Engineering');
  bool _saved = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _dept.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _saved = true);
    Future.delayed(const Duration(seconds: 2),
        () => mounted ? setState(() => _saved = false) : null);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Profile Information'),
          const SizedBox(height: 24),

          // Avatar
          Center(
            child: Stack(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                  child: const Center(
                    child: Text(
                      'NE',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded,
                          color: Colors.white, size: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          _SettingsField(
              controller: _name,
              label: 'Full Name',
              icon: Icons.person_rounded),
          const SizedBox(height: 16),
          _SettingsField(
              controller: _email, label: 'Email', icon: Icons.email_rounded),
          const SizedBox(height: 16),
          _SettingsField(
              controller: _dept,
              label: 'Department',
              icon: Icons.school_rounded),

          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 20),

          const _SectionTitle('Voice Profile'),
          const SizedBox(height: 12),
          _ActionCard(
            icon: Icons.mic_rounded,
            color: AppColors.primary,
            title: 'Re-register Voice',
            subtitle: 'Update your Erendel voice authentication sample',
            buttonLabel: 'Start Recording',
            onTap: () => _showSnack(context, 'Voice re-registration started'),
          ),

          const SizedBox(height: 32),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _save,
              icon: Icon(
                _saved ? Icons.check_rounded : Icons.save_rounded,
                size: 18,
              ),
              label: Text(_saved ? 'Saved!' : 'Save Changes'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _saved ? AppColors.success : AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TAB 2 — SECURITY
// ═══════════════════════════════════════════════════════════════════════════
class _SecurityTab extends StatelessWidget {
  const _SecurityTab();

  static const _sessions = [
    {
      'device': 'Windows PC — Chrome',
      'ip': '192.168.1.5',
      'time': 'Active now'
    },
    {
      'device': 'Android — SAMS App',
      'ip': '192.168.1.12',
      'time': '2 hours ago'
    },
    {'device': 'MacBook — Safari', 'ip': '41.202.114.3', 'time': '3 days ago'},
  ];

  static const _logs = [
    {
      'event': 'Failed voice login',
      'ip': '41.202.99.10',
      'time': 'Jun 20 — 02:14'
    },
    {
      'event': 'Failed voice login',
      'ip': '41.202.99.10',
      'time': 'Jun 20 — 02:12'
    },
    {
      'event': 'Unknown device attempt',
      'ip': '197.0.44.201',
      'time': 'Jun 18 — 19:05'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Device Binding'),
          const SizedBox(height: 12),
          _StatusRow(
            icon: Icons.phone_android_rounded,
            label: 'This device is bound to your account',
            color: AppColors.success,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.success.withOpacity(0.4)),
              ),
              child: const Text('Bound',
                  style: TextStyle(
                      color: AppColors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 20),
          _ActionCard(
            icon: Icons.lock_reset_rounded,
            color: AppColors.secondary,
            title: 'Change Voice Password',
            subtitle: 'Re-record your voice passphrase',
            buttonLabel: 'Update',
            onTap: () => _showSnack(context, 'Voice password update started'),
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 20),
          const _SectionTitle('Active Sessions'),
          const SizedBox(height: 12),
          ..._sessions.map((s) => _SessionRow(session: s)),
          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 20),
          const _SectionTitle('Intrusion Detection Log'),
          const SizedBox(height: 12),
          ..._logs.map((l) => _LogRow(log: l)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TAB 3 — NOTIFICATIONS
// ═══════════════════════════════════════════════════════════════════════════
class _NotificationsTab extends StatefulWidget {
  const _NotificationsTab();

  @override
  State<_NotificationsTab> createState() => _NotificationsTabState();
}

class _NotificationsTabState extends State<_NotificationsTab> {
  bool _push = true;
  bool _email = true;
  bool _atRisk = true;
  bool _session = true;
  bool _reports = false;
  double _threshold = 75;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Notification Channels'),
          const SizedBox(height: 12),
          _ToggleRow(
            icon: Icons.notifications_rounded,
            label: 'Push Notifications',
            subtitle: 'Alerts on this device',
            value: _push,
            onChanged: (v) => setState(() => _push = v),
          ),
          _ToggleRow(
            icon: Icons.email_rounded,
            label: 'Email Alerts',
            subtitle: 'Sent to ndikum@cuib.edu.cm',
            value: _email,
            onChanged: (v) => setState(() => _email = v),
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 20),
          const _SectionTitle('Alert Types'),
          const SizedBox(height: 12),
          _ToggleRow(
            icon: Icons.warning_rounded,
            label: 'At-Risk Alerts',
            subtitle: 'When students fall below threshold',
            value: _atRisk,
            onChanged: (v) => setState(() => _atRisk = v),
          ),
          _ToggleRow(
            icon: Icons.qr_code_rounded,
            label: 'Session Alerts',
            subtitle: 'QR session start and end',
            value: _session,
            onChanged: (v) => setState(() => _session = v),
          ),
          _ToggleRow(
            icon: Icons.bar_chart_rounded,
            label: 'Weekly Reports',
            subtitle: 'Summary every Monday morning',
            value: _reports,
            onChanged: (v) => setState(() => _reports = v),
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 20),
          const _SectionTitle('At-Risk Threshold'),
          const SizedBox(height: 8),
          Text(
            'Alert when attendance drops below  ${_threshold.toInt()}%',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('50%',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontFamily: 'JetBrainsMono')),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.border,
                    thumbColor: AppColors.primary,
                    overlayColor: AppColors.primary.withOpacity(0.15),
                  ),
                  child: Slider(
                    value: _threshold,
                    min: 50,
                    max: 90,
                    divisions: 8,
                    onChanged: (v) => setState(() => _threshold = v),
                  ),
                ),
              ),
              const Text('90%',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontFamily: 'JetBrainsMono')),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TAB 4 — SYSTEM
// ═══════════════════════════════════════════════════════════════════════════
class _SystemTab extends StatelessWidget {
  const _SystemTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Connectivity'),
          const SizedBox(height: 12),
          _StatusRow(
            icon: Icons.cloud_done_rounded,
            label: 'Firebase',
            color: AppColors.success,
            trailing:
                const _StatusDot(label: 'Connected', color: AppColors.success),
          ),
          const SizedBox(height: 8),
          _StatusRow(
            icon: Icons.wifi_rounded,
            label: 'Network',
            color: AppColors.success,
            trailing:
                const _StatusDot(label: 'Online', color: AppColors.success),
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 20),
          const _SectionTitle('Offline Sync'),
          const SizedBox(height: 12),
          _StatusRow(
            icon: Icons.sync_rounded,
            label: 'Unsynced Records',
            color: AppColors.warning,
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('3 pending',
                  style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 11,
                      fontFamily: 'JetBrainsMono')),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showSnack(context, 'Syncing 3 records…'),
                  icon: const Icon(Icons.sync_rounded, size: 16),
                  label: const Text('Sync Now'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(color: AppColors.secondary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showClearDialog(context),
                  icon: const Icon(Icons.delete_sweep_rounded, size: 16),
                  label: const Text('Clear Cache'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 20),
          const _SectionTitle('Storage'),
          const SizedBox(height: 12),
          _StorageBar(
              label: 'Attendance Records', used: 0.62, total: '12.4 MB'),
          const SizedBox(height: 10),
          _StorageBar(label: 'QR Session Logs', used: 0.18, total: '3.6 MB'),
          const SizedBox(height: 10),
          _StorageBar(label: 'Voice Samples', used: 0.28, total: '5.6 MB'),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Offline Cache?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'This will delete all locally cached data. '
          'Unsynced records will be lost.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnack(context, 'Cache cleared');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// TAB 5 — ABOUT
// ═══════════════════════════════════════════════════════════════════════════
class _AboutTab extends StatelessWidget {
  const _AboutTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Logo block
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: AppColors.primary.withOpacity(0.4)),
                  ),
                  child: const Center(
                    child: Icon(Icons.qr_code_rounded,
                        color: AppColors.primary, size: 40),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'SAMS',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Smart Attendance Management System',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Powered by Erendel AI — CUIB',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Info rows
          _AboutRow(label: 'Version', value: '1.0.0-beta'),
          _AboutRow(label: 'Build', value: '2024.06.20'),
          _AboutRow(label: 'Platform', value: 'Flutter 3.x — Android'),
          _AboutRow(
              label: 'Institution',
              value: 'Catholic University Institute of Buea'),
          _AboutRow(label: 'Developer', value: 'Tita Dinga Cyrile'),
          _AboutRow(label: 'Supervisor', value: 'Dr. Ndikum Eric'),
          _AboutRow(label: 'License', value: 'Academic Use Only'),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Text(
              'This system was developed as a final year project at CUIB. '
              'It integrates QR-based attendance, voice authentication via '
              'Erendel AI, GPS verification, and offline-first sync for '
              'reliable academic attendance management.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════════════

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _SettingsField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;

  const _SettingsField({
    required this.controller,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 18),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: color,
              side: BorderSide(color: color),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(buttonLabel, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        secondary: Icon(icon,
            color: value ? AppColors.primary : AppColors.textSecondary,
            size: 20),
        title: Text(label,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
        subtitle: Text(subtitle,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
        inactiveTrackColor: AppColors.border,
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Widget trailing;

  const _StatusRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 13)),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _SessionRow extends StatelessWidget {
  final Map<String, dynamic> session;
  const _SessionRow({required this.session});

  @override
  Widget build(BuildContext context) {
    final isActive = session['time'] == 'Active now';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color:
              isActive ? AppColors.success.withOpacity(0.4) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.devices_rounded,
              color: isActive ? AppColors.success : AppColors.textSecondary,
              size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session['device'] as String,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(
                  '${session['ip']}  ·  ${session['time']}',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontFamily: 'JetBrainsMono'),
                ),
              ],
            ),
          ),
          if (!isActive)
            TextButton(
              onPressed: () => _showSnack(context, 'Session revoked'),
              child: const Text('Revoke',
                  style: TextStyle(color: AppColors.danger, fontSize: 12)),
            ),
          if (isActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Current',
                  style: TextStyle(
                      color: AppColors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  final Map<String, dynamic> log;
  const _LogRow({required this.log});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.danger.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.danger.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_rounded, color: AppColors.danger, size: 16),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log['event'] as String,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(
                  '${log['ip']}  ·  ${log['time']}',
                  style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontFamily: 'JetBrainsMono'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StorageBar extends StatelessWidget {
  final String label;
  final double used;
  final String total;

  const _StorageBar({
    required this.label,
    required this.used,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final color = used > 0.7
        ? AppColors.danger
        : used > 0.4
            ? AppColors.warning
            : AppColors.success;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 12)),
            ),
            Text(total,
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontFamily: 'JetBrainsMono')),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: used,
            minHeight: 6,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _AboutRow extends StatelessWidget {
  final String label;
  final String value;
  const _AboutRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

// ── Shared snackbar helper ─────────────────────────────────────────────────
void _showSnack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );
}
