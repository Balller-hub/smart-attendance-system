import 'package:flutter/material.dart';
import 'dart:async';
import 'package:go_router/go_router.dart';
import '../core/app_colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  Timer? _clockTimer;
  Timer? _feedTimer;
  DateTime _now = DateTime.now();

  late AnimationController _counterController;
  late Animation<double> _counterAnim;

  final List<Map<String, dynamic>> _liveFeed = [];

  final List<Map<String, dynamic>> _feedPool = [
    {
      'name': 'Tita Dinga',
      'mat': '22SI-005265',
      'course': 'SIT 412',
      'avatar': 'TD'
    },
    {
      'name': 'Ambe Kingsly',
      'mat': '22SI-001234',
      'course': 'SIT 402',
      'avatar': 'AK'
    },
    {
      'name': 'Fon Nkemdirim',
      'mat': '21CS-009876',
      'course': 'SCS 102',
      'avatar': 'FN'
    },
    {
      'name': 'Njume Precious',
      'mat': '22BA-003344',
      'course': 'SIT 412',
      'avatar': 'NP'
    },
    {
      'name': 'Che Roland',
      'mat': '21SE-007788',
      'course': 'SIT 402',
      'avatar': 'CR'
    },
    {
      'name': 'Bih Vanessa',
      'mat': '22IT-005566',
      'course': 'SCS 102',
      'avatar': 'BV'
    },
    {
      'name': 'Nfor Emmanuel',
      'mat': '21CS-002211',
      'course': 'SIT 412',
      'avatar': 'NE'
    },
  ];

  int _feedIndex = 0;

  final List<Map<String, dynamic>> _sessions = [
    {
      'code': 'SIT 412',
      'name': 'Introduction to AI',
      'room': 'LT-3',
      'time': '08:00 – 10:00',
      'present': 47,
      'total': 52,
      'live': true,
    },
    {
      'code': 'SIT 402',
      'name': 'Report Writing',
      'room': 'LT-1',
      'time': '10:00 – 12:00',
      'present': 38,
      'total': 45,
      'live': false,
    },
    {
      'code': 'SCS 102',
      'name': 'Computer Science Foundations',
      'room': 'Lab-2',
      'time': '14:00 – 16:00',
      'present': 29,
      'total': 40,
      'live': false,
    },
  ];

  final List<double> _weeklyData = [72, 85, 78, 91, 68, 88, 76, 83];
  final List<String> _weekLabels = [
    'Wk1',
    'Wk2',
    'Wk3',
    'Wk4',
    'Wk5',
    'Wk6',
    'Wk7',
    'Wk8'
  ];

  @override
  void initState() {
    super.initState();

    _counterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _counterAnim = CurvedAnimation(
      parent: _counterController,
      curve: Curves.easeOut,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _counterController.forward();

      _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _now = DateTime.now());
      });

      _feedTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        if (!mounted) return;
        final entry =
            Map<String, dynamic>.from(_feedPool[_feedIndex % _feedPool.length]);
        entry['time'] = _timeStr(DateTime.now());
        setState(() => _liveFeed.insert(0, entry));
        _feedIndex++;
        if (_liveFeed.length > 10) _liveFeed.removeLast();
      });
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _feedTimer?.cancel();
    _counterController.dispose();
    super.dispose();
  }

  String _timeStr(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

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
                    _buildStatCards(),
                    const SizedBox(height: 24),
                    LayoutBuilder(builder: (context, constraints) {
                      final wide = constraints.maxWidth > 700;
                      if (wide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildSessionsList()),
                            const SizedBox(width: 20),
                            SizedBox(width: 320, child: _buildLiveFeed()),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          _buildSessionsList(),
                          const SizedBox(height: 20),
                          _buildLiveFeed(),
                        ],
                      );
                    }),
                    const SizedBox(height: 24),
                    _buildWeeklyChart(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // UPDATED: Floating Action Button now explicitly points to your scanner path
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/qr-scanner'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
        label: const Text('Scan QR',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting()}, Rev. Fr. Epie 👋',
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(_dateStr(_now),
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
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
                  fontFamily: 'JetBrainsMono'),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => context.go(
                '/qr-scanner'), // UPDATED: Easy top-bar shortcut directly into scanning interface
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.primary.withOpacity(0.5), width: 1.5),
              ),
              child: const Icon(Icons.qr_code_scanner_rounded,
                  color: AppColors.primary, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCards() {
    final stats = [
      {
        'label': 'Total Students',
        'value': 248,
        'icon': Icons.people_rounded,
        'color': AppColors.secondary,
        'sub': '+12 this semester'
      },
      {
        'label': 'Active Sessions',
        'value': 3,
        'icon': Icons.qr_code_rounded,
        'color': AppColors.primary,
        'sub': 'Today'
      },
      {
        'label': 'Attendance Rate',
        'value': 83,
        'icon': Icons.percent_rounded,
        'color': AppColors.success,
        'sub': 'Overall average',
        'suffix': '%'
      },
      {
        'label': 'At-Risk Students',
        'value': 14,
        'icon': Icons.warning_rounded,
        'color': AppColors.danger,
        'sub': 'Below 75%'
      },
    ];

    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth > 600) {
        return Row(
          children: stats
              .map((s) => Expanded(
                  child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _StatCard(stat: s, anim: _counterAnim))))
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

  Widget _buildSessionsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Today\'s Sessions',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => context.go('/live-attendance'),
              child: const Text('View All →',
                  style: TextStyle(color: AppColors.primary, fontSize: 13)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._sessions.map((s) => _SessionCard(session: s)),
      ],
    );
  }

  Widget _buildLiveFeed() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Live Attendance Feed',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                    color: AppColors.success, shape: BoxShape.circle)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 360,
          decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border)),
          child: _liveFeed.isEmpty
              ? const Center(
                  child: Text('Waiting for scans...',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _liveFeed.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: AppColors.border, height: 1),
                  itemBuilder: (context, i) =>
                      _FeedEntry(entry: _liveFeed[i], isNew: i == 0),
                ),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Weekly Attendance Rate',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              Row(
                children: [
                  _LegendDot(color: AppColors.success, label: '≥80%'),
                  SizedBox(width: 12),
                  _LegendDot(color: AppColors.primary, label: '70–79%'),
                  SizedBox(width: 12),
                  _LegendDot(color: AppColors.danger, label: '<70%'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: AnimatedBuilder(
              animation: _counterAnim,
              builder: (context, _) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(_weeklyData.length, (i) {
                    final val = _weeklyData[i];
                    final animVal = val * _counterAnim.value;
                    final color = val >= 80
                        ? AppColors.success
                        : val >= 70
                            ? AppColors.primary
                            : AppColors.danger;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('${animVal.toInt()}%',
                                style: TextStyle(
                                    color: color,
                                    fontSize: 10,
                                    fontFamily: 'JetBrainsMono',
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 800),
                              height: (animVal / 100) * 140,
                              decoration: BoxDecoration(
                                  color: color.withOpacity(0.85),
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6))),
                            ),
                            const SizedBox(height: 6),
                            Text(_weekLabels[i],
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,
                                    fontFamily: 'JetBrainsMono')),
                          ],
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final Map<String, dynamic> stat;
  final Animation<double> anim;
  const _StatCard({required this.stat, required this.anim});

  @override
  Widget build(BuildContext context) {
    final color = stat['color'] as Color;
    final value = stat['value'] as int;
    final suffix = stat['suffix'] as String? ?? '';

    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) {
        final displayed = (value * anim.value).toInt();
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10)),
                    child:
                        Icon(stat['icon'] as IconData, color: color, size: 20),
                  ),
                  Icon(Icons.trending_up_rounded,
                      color: color.withOpacity(0.5), size: 16),
                ],
              ),
              const SizedBox(height: 12),
              Text('$displayed$suffix',
                  style: TextStyle(
                      color: color,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'JetBrainsMono')),
              const SizedBox(height: 4),
              Text(stat['label'] as String,
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(stat['sub'] as String,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        );
      },
    );
  }
}

class _SessionCard extends StatelessWidget {
  final Map<String, dynamic> session;
  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final present = session['present'] as int;
    final total = session['total'] as int;
    final rate = present / total;
    final isLive = session['live'] as bool;

    // UPDATED: Entire card wraps in an ink response listener to jump straight to the tracking panel
    return InkWell(
      onTap: () => context.go('/qr-scanner'),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: isLive
                    ? AppColors.success.withOpacity(0.4)
                    : AppColors.border)),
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
                          Text(session['code'] as String,
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'JetBrainsMono')),
                          if (isLive) ...[
                            const SizedBox(width: 8),
                            _LiveBadge()
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(session['name'] as String,
                          style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(session['room'] as String,
                        style: const TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12,
                            fontFamily: 'JetBrainsMono')),
                    Text(session['time'] as String,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11)),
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
                          AppColors.attendanceColor(rate * 100)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('$present / $total',
                    style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontFamily: 'JetBrainsMono')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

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
            border: Border.all(color: AppColors.success.withOpacity(0.5))),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                    color: AppColors.success, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            const Text('LIVE',
                style: TextStyle(
                    color: AppColors.success,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}

class _FeedEntry extends StatefulWidget {
  final Map<String, dynamic> entry;
  final bool isNew;
  const _FeedEntry({required this.entry, required this.isNew});

  @override
  State<_FeedEntry> createState() => _FeedEntryState();
}

class _FeedEntryState extends State<_FeedEntry>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _slide = Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeIn));

    if (widget.isNew) {
      _c.forward();
    } else {
      _c.value = 1.0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: AppColors.primary.withOpacity(0.3))),
                child: Center(
                    child: Text(widget.entry['avatar'] as String,
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'JetBrainsMono'))),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.entry['name'] as String,
                        style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                    Text(widget.entry['mat'] as String,
                        style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontFamily: 'JetBrainsMono')),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(widget.entry['course'] as String,
                      style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 11,
                          fontFamily: 'JetBrainsMono')),
                  Text(widget.entry['time'] as String,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 11)),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.success, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
      ],
    );
  }
}
