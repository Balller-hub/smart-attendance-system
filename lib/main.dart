import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

// Import your services so Provider can instantiate them
import 'services/voice_service.dart';
import 'services/firebase_service.dart';

import 'core/app_colors.dart';
import 'core/app_theme.dart';
import 'screens/voice_login_screen.dart';
import 'screens/voice_register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/lecturer_dashboard_screen.dart';
import 'screens/live_attendance_screen.dart';
import 'screens/qr_generator_screen.dart';
import 'screens/qr_scanner_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/students_screen.dart';
import 'screens/courses_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/erendel_screen.dart';
import 'screens/settings_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Wrap the entire App in MultiProvider so all screens can access the services
  runApp(
    MultiProvider(
      providers: [
        // FIX: Changed from plain Provider to ChangeNotifierProvider
        ChangeNotifierProvider<VoiceService>(
          create: (_) => VoiceService(),
        ),
        Provider<FirebaseService>(
          create: (_) => FirebaseService(),
        ),
      ],
      child: const SAMSApp(),
    ),
  );
}

class SAMSApp extends StatelessWidget {
  const SAMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAMS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      builder: (context, child) {
        return Center(
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: 1920,
              maxHeight: 1080,
            ),
            child: child!,
          ),
        );
      },
      initialRoute: '/login',
      routes: {
        '/login': (_) => const VoiceLoginScreen(),
        '/register': (_) => const VoiceRegisterScreen(),
        '/student': (_) => const AppShell(role: 'student'),
        '/lecturer': (_) => const AppShell(role: 'lecturer'),
      },
    );
  }
}

class AppShell extends StatefulWidget {
  final String role;
  const AppShell({super.key, required this.role});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  bool _sidebarExpanded = true;

  late List<bool> _activatedScreens;

  @override
  void initState() {
    super.initState();
    final totalScreens = widget.role == 'lecturer' ? 9 : 8;
    _activatedScreens = List.generate(totalScreens, (index) => index == 0);
  }

  List<_NavItem> get _navItems {
    if (widget.role == 'lecturer') {
      return const [
        _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard'),
        _NavItem(icon: Icons.wifi_tethering_rounded, label: 'Live Attendance'),
        _NavItem(icon: Icons.qr_code_rounded, label: 'QR Generator'),
        _NavItem(icon: Icons.bar_chart_rounded, label: 'Analytics'),
        _NavItem(icon: Icons.people_rounded, label: 'Students'),
        _NavItem(icon: Icons.book_rounded, label: 'Courses'),
        _NavItem(icon: Icons.download_rounded, label: 'Reports'),
        _NavItem(icon: Icons.mic_rounded, label: 'Erendel AI'),
        _NavItem(icon: Icons.settings_rounded, label: 'Settings'),
      ];
    }
    return const [
      _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard'),
      _NavItem(icon: Icons.wifi_tethering_rounded, label: 'Live Attendance'),
      _NavItem(icon: Icons.qr_code_scanner_rounded, label: 'QR Scanner'),
      _NavItem(icon: Icons.bar_chart_rounded, label: 'Analytics'),
      _NavItem(icon: Icons.book_rounded, label: 'Courses'),
      _NavItem(icon: Icons.download_rounded, label: 'Reports'),
      _NavItem(icon: Icons.mic_rounded, label: 'Erendel AI'),
      _NavItem(icon: Icons.settings_rounded, label: 'Settings'),
    ];
  }

  List<Widget> _buildLazyScreens() {
    if (widget.role == 'lecturer') {
      return [
        _lazyWrapper(0, const LecturerDashboardScreen()),
        _lazyWrapper(1, const LiveAttendanceScreen()),
        _lazyWrapper(2, const QRGeneratorScreen()),
        _lazyWrapper(3, const AnalyticsScreen()),
        _lazyWrapper(4, const StudentsScreen()),
        _lazyWrapper(5, const CoursesScreen()),
        _lazyWrapper(6, const ReportsScreen()),
        _lazyWrapper(7, const ErendelScreen()),
        _lazyWrapper(8, const SettingsScreen()),
      ];
    }
    return [
      _lazyWrapper(0, const DashboardScreen()),
      _lazyWrapper(1, const LiveAttendanceScreen()),
      _lazyWrapper(2, QRScannerScreen()),
      _lazyWrapper(3, const AnalyticsScreen()),
      _lazyWrapper(4, const CoursesScreen()),
      _lazyWrapper(5, const ReportsScreen()),
      _lazyWrapper(6, const ErendelScreen()),
      _lazyWrapper(7, const SettingsScreen()),
    ];
  }

  Widget _lazyWrapper(int index, Widget screen) {
    return _activatedScreens[index] ? screen : const SizedBox.shrink();
  }

  String get _avatarText => widget.role == 'lecturer' ? 'FE' : 'TD';
  String get _displayName =>
      widget.role == 'lecturer' ? 'Rev. Fr. Epie' : 'Tita Dinga';
  String get _displayRole => widget.role == 'lecturer' ? 'Lecturer' : 'Student';
  Color get _roleColor =>
      widget.role == 'lecturer' ? AppColors.secondary : AppColors.primary;
  String get _roleLabel =>
      widget.role == 'lecturer' ? '👨‍🏫 Lecturer Portal' : '🎓 Student Portal';

  void _handleKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.keyB &&
        HardwareKeyboard.instance.isControlPressed) {
      setState(() => _sidebarExpanded = !_sidebarExpanded);
    }
  }

  void _logout() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: _handleKey,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Row(
          children: [
            _buildSidebar(),
            const VerticalDivider(
                color: AppColors.border, width: 1, thickness: 1),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: _buildLazyScreens(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    final width = _sidebarExpanded ? 220.0 : 64.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      width: width,
      color: AppColors.surface,
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _sidebarExpanded = !_sidebarExpanded),
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: AppColors.primary.withOpacity(0.4)),
                    ),
                    child: const Icon(Icons.qr_code_rounded,
                        color: AppColors.primary, size: 18),
                  ),
                  if (_sidebarExpanded) ...[
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SAMS',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'JetBrainsMono',
                              letterSpacing: 2,
                            ),
                          ),
                          Text(
                            'Erendel AI — CUIB',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _sidebarExpanded
                          ? Icons.chevron_left_rounded
                          : Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_sidebarExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _roleColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _roleColor.withOpacity(0.3)),
                ),
                child: Text(
                  _roleLabel,
                  style: TextStyle(
                    color: _roleColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          const SizedBox(height: 4),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: ListView(
                children: _navItems.asMap().entries.map((e) {
                  return _NavTile(
                    item: e.value,
                    selected: e.key == _selectedIndex,
                    expanded: _sidebarExpanded,
                    onTap: () {
                      setState(() {
                        _selectedIndex = e.key;
                        _activatedScreens[e.key] = true;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: _roleColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: _roleColor.withOpacity(0.4)),
                  ),
                  child: Center(
                    child: Text(
                      _avatarText,
                      style: TextStyle(
                        color: _roleColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                  ),
                ),
                if (_sidebarExpanded) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          _displayRole,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Tooltip(
                    message: 'Logout',
                    child: InkWell(
                      onTap: _logout,
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.logout_rounded,
                          color: AppColors.textSecondary,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  final bool expanded;
  final VoidCallback onTap;

  const _NavTile({
    required this.item,
    required this.selected,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: expanded ? '' : item.label,
      preferBelow: false,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: const EdgeInsets.only(bottom: 3),
          padding: EdgeInsets.symmetric(
            horizontal: expanded ? 12 : 0,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withOpacity(0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withOpacity(0.35)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment:
                expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                color: selected ? AppColors.primary : AppColors.textSecondary,
                size: 20,
              ),
              if (expanded) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (selected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
