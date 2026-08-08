import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/app_colors.dart';

class SidebarLayout extends StatefulWidget {
  final Widget child;
  final String role; // 'student' or 'lecturer'

  const SidebarLayout({
    super.key,
    required this.child,
    this.role = 'lecturer',
  });

  @override
  State<SidebarLayout> createState() => _SidebarLayoutState();
}

class _SidebarLayoutState extends State<SidebarLayout> {
  bool _expanded = true;

  List<Map<String, dynamic>> get _items {
    if (widget.role == 'lecturer') {
      return [
        {
          'icon': Icons.dashboard_rounded,
          'label': 'Dashboard',
          'route': '/lecturer-dashboard',
        },
        {
          'icon': Icons.sensors_rounded,
          'label': 'Live Attendance',
          'route': '/lecturer/live-attendance',
        },
        {
          'icon': Icons.qr_code_rounded,
          'label': 'QR Generator',
          'route': '/lecturer/qr-generator',
        },
        {
          'icon': Icons.bar_chart_rounded,
          'label': 'Analytics',
          'route': '/lecturer/analytics',
        },
        {
          'icon': Icons.people_rounded,
          'label': 'Students',
          'route': '/lecturer/students',
        },
        {
          'icon': Icons.book_rounded,
          'label': 'Courses',
          'route': '/lecturer/courses',
        },
        {
          'icon': Icons.download_rounded,
          'label': 'Reports',
          'route': '/lecturer/reports',
        },
        {
          'icon': Icons.mic_rounded,
          'label': 'Erendel AI',
          'route': '/lecturer/erendel',
        },
        {
          'icon': Icons.settings_rounded,
          'label': 'Settings',
          'route': '/lecturer/settings',
        },
      ];
    }

    // Student items
    return [
      {
        'icon': Icons.dashboard_rounded,
        'label': 'Dashboard',
        'route': '/dashboard',
      },
      {
        'icon': Icons.sensors_rounded,
        'label': 'Live Attendance',
        'route': '/live-attendance',
      },
      {
        'icon': Icons.bar_chart_rounded,
        'label': 'Analytics',
        'route': '/analytics',
      },
      {
        'icon': Icons.book_rounded,
        'label': 'Courses',
        'route': '/courses',
      },
      {
        'icon': Icons.mic_rounded,
        'label': 'Erendel AI',
        'route': '/erendel',
      },
      {
        'icon': Icons.settings_rounded,
        'label': 'Settings',
        'route': '/settings',
      },
    ];
  }

  String get _avatarText => widget.role == 'lecturer' ? 'FE' : 'TD';

  String get _displayName =>
      widget.role == 'lecturer' ? 'Fr. Epie' : 'Tita Dinga';

  String get _displayRole => widget.role == 'lecturer' ? 'Lecturer' : 'Student';

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final sidebarW = _expanded ? 220.0 : 64.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // ── Sidebar ────────────────────────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: sidebarW,
            color: AppColors.surface,
            child: Column(
              children: [
                // Logo + toggle
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  child: Row(
                    mainAxisAlignment: _expanded
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.center,
                    children: [
                      if (_expanded)
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                    color: AppColors.primary.withOpacity(0.4)),
                              ),
                              child: const Icon(
                                Icons.qr_code_2_rounded,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'SAMS',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      IconButton(
                        onPressed: () => setState(() => _expanded = !_expanded),
                        icon: Icon(
                          _expanded
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          color: AppColors.textSecondary,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),

                // Role badge
                if (_expanded)
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: widget.role == 'lecturer'
                            ? AppColors.secondary.withOpacity(0.1)
                            : AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: widget.role == 'lecturer'
                              ? AppColors.secondary.withOpacity(0.3)
                              : AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        widget.role == 'lecturer'
                            ? '👨‍🏫 Lecturer Portal'
                            : '🎓 Student Portal',
                        style: TextStyle(
                          color: widget.role == 'lecturer'
                              ? AppColors.secondary
                              : AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                const SizedBox(height: 8),
                const Divider(color: AppColors.border, height: 1),
                const SizedBox(height: 8),

                // Nav items
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    children: _items.map((item) {
                      final route = item['route'] as String;
                      final isActive = location == route;
                      return _NavItem(
                        icon: item['icon'] as IconData,
                        label: item['label'] as String,
                        route: route,
                        isActive: isActive,
                        expanded: _expanded,
                      );
                    }).toList(),
                  ),
                ),

                // Bottom profile
                const Divider(color: AppColors.border, height: 1),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.primary.withOpacity(0.2),
                        child: Text(
                          _avatarText,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'JetBrainsMono',
                          ),
                        ),
                      ),
                      if (_expanded) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _displayName,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _displayRole,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => context.go('/login'),
                          icon: const Icon(Icons.logout_rounded,
                              color: AppColors.textSecondary, size: 18),
                          tooltip: 'Logout',
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Main content ───────────────────────────────────────
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}

// ── Nav item ───────────────────────────────────────────────────────────────
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool isActive;
  final bool expanded;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.isActive,
    required this.expanded,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: () => context.go(route),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: expanded ? 12 : 0,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary.withOpacity(0.15)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isActive
                ? Border.all(color: AppColors.primary.withOpacity(0.3))
                : Border.all(color: Colors.transparent),
          ),
          child: Row(
            mainAxisAlignment:
                expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
                size: 20,
              ),
              if (expanded) ...[
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    color:
                        isActive ? AppColors.primary : AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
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
