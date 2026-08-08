import 'package:flutter/material.dart';
import 'dart:async';
import 'package:go_router/go_router.dart';
import '../core/app_colors.dart';

class LecturerDashboardScreen extends StatefulWidget {
  const LecturerDashboardScreen({super.key});

  @override
  State<LecturerDashboardScreen> createState() =>
      _LecturerDashboardScreenState();
}

class _LecturerDashboardScreenState extends State<LecturerDashboardScreen>
    with TickerProviderStateMixin {
  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  late AnimationController _counterController;
  late Animation<double> _counterAnim;

  // Courses this lecturer teaches
  final List<Map<String, dynamic>> _myCourses = [
    {
      'code': 'SIT 412',
      'name': 'Introduction to AI',
      'room': 'LT-3',
      'time': '08:00 – 10:00',
      'students': 52,
      'present': 47,
      'live': true,
      'days': 'Mon / Wed / Fri',
    },
    {
      'code': 'SIT 402',
      'name': 'Report Writing',
      'room': 'LT-1',
      'time': '10:00 – 12:00',
      'students': 45,
      'present': 38,
      'live': false,
      'days': 'Tue / Thu',
    },
    {
      'code': 'SCS 102',
      'name': 'CS Foundations',
      'room': 'Lab-2',
      'time': '14:00 – 16:00',
      'students': 40,
      'present': 29,
      'live': false,
      'days': 'Mon / Wed',
    },
  ];

  // Recent sessions
  final List<Map<String, dynamic>> _recentSessions = [
    {
      'code': 'SIT 412',
      'date': 'Jun 27, 2026',
      'present': 47,
      'total': 52,
      'rate': 90.0,
    },
    {
      'code': 'SIT 402',
      'date': 'Jun 26, 2026',
      'present': 38,
      'total': 45,
      'rate': 84.0,
    },
    {
      'code': 'SCS 102',
      'date': 'Jun 25, 2026',
      'present': 29,
      'total': 40,
      'rate': 72.0,
    },
    {
      'code': 'SIT 412',
      'date': 'Jun 24, 2026',
      'present': 44,
      'total': 52,
      'rate': 85.0,
    },
    {
      'code': 'SIT 402',
      'date': 'Jun 23, 2026',
      'present': 40,
      'total': 45,
      'rate': 89.0,
    },
  ];

  // Quick actions
  final List<Map<String, dynamic>> _quickActions = [
    {
      'label': 'Generate QR',
      'icon': Icons.qr_code_rounded,
      'color': AppColors.primary,
      'route': '/qr-generator',
    },
    {
      'label': 'Live Attendance',
      'icon': Icons.sensors_rounded,
      'color': AppColors.success,
      'route': '/live-attendance',
    },
    {
      'label': 'Analytics',
      'icon': Icons.bar_chart_rounded,
      'color': AppColors.secondary,
      'route': '/analytics',
    },
    {
      'label': 'Reports',
      'icon': Icons.download_rounded,
      'color': AppColors.warning,
      'route': '/reports',
    },
  ];

  @override
  void initState() {
    super.initState();

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });

    _counterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _counterAnim = CurvedAnimation(
      parent: _counterController,
      curve: Curves.easeOut,
    );
    _counterController.forward();
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _counterController.dispose();
    super.dispose();
  }

  String _timeStr(DateTime dt) => '${dt.hour.toString().padLeft(2, '0')}:'
      '${dt.minute.toString().padLeft(2, '0')}';

  String _dateStr(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _greeting() {
    final h = _now.hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  int get _totalStudents =>
      _myCourses.fold(0, (sum, c) => sum + (c['students'] as int));

  double get _overallRate {
    final total = _myCourses.fold(0, (sum, c) => sum + (c['students'] as int));
    final present = _myCourses.fold(0, (sum, c) => sum + (c['present'] as int));
    return total > 0 ? present / total * 100 : 0;
  }

  int get _atRiskCount => 6;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stat cards
                    _buildStatCards(),
                    const SizedBox(height: 24),

                    // Quick actions
                    _buildQuickActions(),
                    const SizedBox(height: 24),

                    // My courses + recent sessions
                    LayoutBuilder(builder: (context, constraints) {
                      final wide = constraints.maxWidth > 700;
                      if (wide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildMyCourses()),
                            const SizedBox(width: 20),
                            SizedBox(
                              width: 300,
                              child: _buildRecentSessions(),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          _buildMyCourses(),
                          const SizedBox(height: 20),
                          _buildRecentSessions(),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _ErendelFAB(),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // Lecturer badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.secondary.withOpacity(0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.person_rounded,
                    color: AppColors.secondary, size: 12),
                SizedBox(width: 4),
                Text(
                  'LECTURER',
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting()}, Rev. Fr. Epie 👋',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _dateStr(_now),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Live clock
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              _timeStr(_now),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Erendel mic
          GestureDetector(
            onTap: () => context.go('/erendel'),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.5), width: 1.5),
              ),
              child: const Icon(Icons.mic_rounded,
                  color: AppColors.primary, size: 20),
            ),
          ),

          const SizedBox(width: 8),

          // Logout
          IconButton(
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.logout_rounded,
                color: AppColors.textSecondary, size: 20),
            tooltip: 'Logout',
          ),
        ],
      ),
    );
  }

  // ── Stat cards ───────────────────────────────────────────────────────
  Widget _buildStatCards() {
    final stats = [
      {
        'label': 'My Courses',
        'value': _myCourses.length,
        'icon': Icons.book_rounded,
        'color': AppColors.primary,
        'sub': 'This semester',
        'suffix': '',
      },
      {
        'label': 'Total Students',
        'value': _totalStudents,
        'icon': Icons.people_rounded,
        'color': AppColors.secondary,
        'sub': 'Across all courses',
        'suffix': '',
      },
      {
        'label': 'Overall Rate',
        'value': _overallRate.toInt(),
        'icon': Icons.percent_rounded,
        'color': AppColors.attendanceColor(_overallRate),
        'sub': 'Average attendance',
        'suffix': '%',
      },
      {
        'label': 'At-Risk',
        'value': _atRiskCount,
        'icon': Icons.warning_rounded,
        'color': AppColors.danger,
        'sub': 'Need attention',
        'suffix': '',
      },
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth > 600;
      if (wide) {
        return Row(
          children: stats
              .map((s) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _StatCard(stat: s, anim: _counterAnim),
                    ),
                  ))
              .toList(),
        );
      }
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.4,
        children:
            stats.map((s) => _StatCard(stat: s, anim: _counterAnim)).toList(),
      );
    });
  }

  // ── Quick actions ────────────────────────────────────────────────────
  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: _quickActions.map((a) {
            final color = a['color'] as Color;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  onTap: () => context.go(a['route'] as String),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Icon(a['icon'] as IconData, color: color, size: 26),
                        const SizedBox(height: 8),
                        Text(
                          a['label'] as String,
                          style: TextStyle(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── My courses ───────────────────────────────────────────────────────
  Widget _buildMyCourses() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Courses Today',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/courses'),
              child: const Text('All Courses →',
                  style: TextStyle(color: AppColors.primary, fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._myCourses.map((c) => _CourseCard(
              course: c,
              onGenerateQR: () => context.go('/qr-generator'),
              onViewAttendance: () => context.go('/live-attendance'),
            )),
      ],
    );
  }

  // ── Recent sessions ──────────────────────────────────────────────────
  Widget _buildRecentSessions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Sessions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _recentSessions.length,
            separatorBuilder: (_, __) =>
                const Divider(color: AppColors.border, height: 1),
            itemBuilder: (context, i) {
              final s = _recentSessions[i];
              final rate = s['rate'] as double;
              final color = AppColors.attendanceColor(rate);
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        s['code'] as String,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontFamily: 'JetBrainsMono',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s['date'] as String,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      '${s['present']}/${s['total']}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${rate.toInt()}%',
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Course card ────────────────────────────────────────────────────────────
class _CourseCard extends StatelessWidget {
  final Map<String, dynamic> course;
  final VoidCallback onGenerateQR;
  final VoidCallback onViewAttendance;

  const _CourseCard({
    required this.course,
    required this.onGenerateQR,
    required this.onViewAttendance,
  });

  @override
  Widget build(BuildContext context) {
    final present = course['present'] as int;
    final total = course['students'] as int;
    final rate = present / total;
    final isLive = course['live'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isLive ? AppColors.success.withOpacity(0.4) : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          course['code'] as String,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'JetBrainsMono',
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (isLive) _LiveBadge(),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      course['name'] as String,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: AppColors.textSecondary, size: 12),
                        const SizedBox(width: 2),
                        Text(
                          '${course['room']}  ·  ${course['time']}',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Action buttons
              Column(
                children: [
                  _SmallButton(
                    label: 'QR',
                    icon: Icons.qr_code_rounded,
                    color: AppColors.primary,
                    onTap: onGenerateQR,
                  ),
                  const SizedBox(height: 6),
                  _SmallButton(
                    label: 'View',
                    icon: Icons.visibility_rounded,
                    color: AppColors.secondary,
                    onTap: onViewAttendance,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: rate,
                    minHeight: 6,
                    backgroundColor: AppColors.border,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.attendanceColor(rate * 100),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$present / $total',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Small button ───────────────────────────────────────────────────────────
class _SmallButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SmallButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 13),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stat card ──────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final Map<String, dynamic> stat;
  final Animation<double> anim;
  const _StatCard({required this.stat, required this.anim});

  @override
  Widget build(BuildContext context) {
    final color = stat['color'] as Color;
    final value = stat['value'] as int;
    final suffix = stat['suffix'] as String;

    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) {
        final displayed = (value * anim.value).toInt();
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(stat['icon'] as IconData, color: color, size: 20),
              ),
              const SizedBox(height: 12),
              Text(
                '$displayed$suffix',
                style: TextStyle(
                  color: color,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stat['label'] as String,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                stat['sub'] as String,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Live badge ─────────────────────────────────────────────────────────────
class _LiveBadge extends StatefulWidget {
  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _a;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _a = Tween<double>(begin: 0.5, end: 1.0).animate(_c);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _a,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.success.withOpacity(0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              'LIVE',
              style: TextStyle(
                color: AppColors.success,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Erendel FAB ────────────────────────────────────────────────────────────
class _ErendelFAB extends StatefulWidget {
  @override
  State<_ErendelFAB> createState() => _ErendelFABState();
}

class _ErendelFABState extends State<_ErendelFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {},
      backgroundColor: AppColors.primary,
      child: const Icon(Icons.mic_rounded, color: Colors.white),
    );
  }
}
