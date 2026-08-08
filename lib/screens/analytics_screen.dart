import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with TickerProviderStateMixin {
  String _selectedCourse = 'SIT 412';
  String _selectedRange = 'Last 8 Weeks';
  late AnimationController _barController;
  late Animation<double> _barAnim;

  final List<String> _courses = [
    'SIT 412',
    'SIT 402',
    'SCS 102',
    'SIT 301',
    'SIT 205'
  ];

  final List<String> _ranges = [
    'Last 4 Weeks',
    'Last 8 Weeks',
    'This Semester',
    'Last Semester'
  ];

  // Weekly data per course
  final Map<String, List<double>> _courseData = {
    'SIT 412': [72, 85, 78, 91, 68, 88, 76, 83],
    'SIT 402': [80, 75, 88, 70, 92, 65, 79, 84],
    'SCS 102': [65, 70, 60, 75, 80, 68, 72, 77],
    'SIT 301': [88, 91, 85, 90, 87, 93, 89, 92],
    'SIT 205': [55, 62, 58, 67, 70, 60, 64, 69],
  };

  final List<Map<String, dynamic>> _atRiskStudents = [
    {'name': 'Bih Vanessa', 'mat': '22IT-005566', 'rate': 52.0, 'dept': 'IT'},
    {'name': 'Tabi Collins', 'mat': '21BA-004433', 'rate': 58.0, 'dept': 'BA'},
    {'name': 'Fobi Sandra', 'mat': '22SI-009988', 'rate': 61.0, 'dept': 'SE'},
    {'name': 'Ndong Eric', 'mat': '21CS-007723', 'rate': 63.0, 'dept': 'CS'},
    {'name': 'Awah Blaise', 'mat': '22SE-003312', 'rate': 67.0, 'dept': 'SE'},
    {'name': 'Mbi Clovis', 'mat': '21IT-008844', 'rate': 70.0, 'dept': 'IT'},
  ];

  @override
  void initState() {
    super.initState();
    _barController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _barAnim = CurvedAnimation(
      parent: _barController,
      curve: Curves.easeOut,
    );
    _barController.forward();
  }

  @override
  void dispose() {
    _barController.dispose();
    super.dispose();
  }

  void _changeCourse(String course) {
    setState(() => _selectedCourse = course);
    _barController.reset();
    _barController.forward();
  }

  List<double> get _currentData => _courseData[_selectedCourse]!;

  double get _avgAttendance {
    final data = _currentData;
    return data.reduce((a, b) => a + b) / data.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatCards(),
                    const SizedBox(height: 24),
                    _buildBarChart(),
                    const SizedBox(height: 24),
                    _buildAtRiskSection(),
                    const SizedBox(height: 24),
                    _buildExportButton(),
                    const SizedBox(height: 40),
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

  // ── Top bar ─────────────────────────────────────────────────────────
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
            'Analytics',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.bar_chart_rounded,
              color: AppColors.primary, size: 20),
          const Spacer(),

          // Course selector
          _buildDropdown(
            value: _selectedCourse,
            items: _courses,
            onChanged: (v) => _changeCourse(v!),
            icon: Icons.book_rounded,
          ),
          const SizedBox(width: 12),

          // Date range selector
          _buildDropdown(
            value: _selectedRange,
            items: _ranges,
            onChanged: (v) => setState(() => _selectedRange = v!),
            icon: Icons.calendar_today_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: items
              .map((i) => DropdownMenuItem(
                    value: i,
                    child: Row(
                      children: [
                        Icon(icon, color: AppColors.textSecondary, size: 14),
                        const SizedBox(width: 6),
                        Text(i,
                            style: const TextStyle(
                                color: AppColors.textPrimary, fontSize: 13)),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
          dropdownColor: AppColors.surface,
          iconEnabledColor: AppColors.textSecondary,
          isDense: true,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
        ),
      ),
    );
  }

  // ── Stat cards ───────────────────────────────────────────────────────
  Widget _buildStatCards() {
    final avg = _avgAttendance;
    final atRisk = _atRiskStudents.length;

    final stats = [
      {
        'label': 'Average Attendance',
        'value': '${avg.toStringAsFixed(1)}%',
        'icon': Icons.percent_rounded,
        'color': AppColors.attendanceColor(avg),
        'sub': _selectedCourse,
      },
      {
        'label': 'Total Students',
        'value': '52',
        'icon': Icons.people_rounded,
        'color': AppColors.secondary,
        'sub': 'Enrolled',
      },
      {
        'label': 'At-Risk Count',
        'value': '$atRisk',
        'icon': Icons.warning_rounded,
        'color': AppColors.danger,
        'sub': 'Below 75%',
      },
    ];

    return Row(
      children: stats.map((s) {
        final color = s['color'] as Color;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(s['icon'] as IconData, color: color, size: 18),
                ),
                const SizedBox(height: 12),
                Text(
                  s['value'] as String,
                  style: TextStyle(
                    color: color,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s['label'] as String,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  s['sub'] as String,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Bar chart ────────────────────────────────────────────────────────
  Widget _buildBarChart() {
    final data = _currentData;
    final labels = ['Wk1', 'Wk2', 'Wk3', 'Wk4', 'Wk5', 'Wk6', 'Wk7', 'Wk8'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Attendance — $_selectedCourse',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _selectedRange,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              // Legend
              Row(
                children: [
                  _LegendDot(color: AppColors.success, label: '≥80%'),
                  const SizedBox(width: 10),
                  _LegendDot(color: AppColors.primary, label: '70–79%'),
                  const SizedBox(width: 10),
                  _LegendDot(color: AppColors.danger, label: '<70%'),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Y-axis labels + bars
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Y labels
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: ['100%', '75%', '50%', '25%', '0%']
                    .map((l) => SizedBox(
                          height: 44,
                          child: Text(
                            l,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                              fontFamily: 'JetBrainsMono',
                            ),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(width: 8),

              // Bars
              Expanded(
                child: SizedBox(
                  height: 220,
                  child: AnimatedBuilder(
                    animation: _barAnim,
                    builder: (context, _) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(data.length, (i) {
                          final val = data[i];
                          final animVal = val * _barAnim.value;
                          final color = val >= 80
                              ? AppColors.success
                              : val >= 70
                                  ? AppColors.primary
                                  : AppColors.danger;

                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    '${animVal.toInt()}%',
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 9,
                                      fontFamily: 'JetBrainsMono',
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    height: (animVal / 100) * 180,
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.85),
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(6),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: color.withOpacity(0.25),
                                          blurRadius: 8,
                                          offset: const Offset(0, -2),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    labels[i],
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 10,
                                      fontFamily: 'JetBrainsMono',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),

          // Horizontal grid lines
          const SizedBox(height: 8),
          Container(height: 1, color: AppColors.border),
        ],
      ),
    );
  }

  // ── At-risk section ──────────────────────────────────────────────────
  Widget _buildAtRiskSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.warning_rounded,
                color: AppColors.danger, size: 18),
            const SizedBox(width: 8),
            const Text(
              'At-Risk Students',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.danger.withOpacity(0.4)),
              ),
              child: Text(
                '${_atRiskStudents.length}',
                style: const TextStyle(
                  color: AppColors.danger,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Students with attendance below 75% — immediate action required',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 16),
        ..._atRiskStudents.map((s) => _AtRiskCard(student: s)).toList(),
      ],
    );
  }

  // ── Export button ────────────────────────────────────────────────────
  Widget _buildExportButton() {
    return _ExportButton();
  }
}

// ── At-risk card ──────────────────────────────────────────────────────────
class _AtRiskCard extends StatelessWidget {
  final Map<String, dynamic> student;
  const _AtRiskCard({required this.student});

  @override
  Widget build(BuildContext context) {
    final rate = student['rate'] as double;
    final name = student['name'] as String;
    final mat = student['mat'] as String;
    final dept = student['dept'] as String;
    final initials = name.split(' ').map((w) => w[0]).take(2).join();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.danger.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.danger.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.danger.withOpacity(0.4)),
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: AppColors.danger,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Name + mat + dept
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      mat,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        dept,
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 10,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Progress bar
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: rate / 100,
                          minHeight: 5,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.danger),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${rate.toInt()}%',
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Alert button
          ElevatedButton.icon(
            onPressed: () => _showAlertSent(context, name),
            icon: const Icon(Icons.notifications_active_rounded, size: 14),
            label: const Text('Alert', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary.withOpacity(0.15),
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAlertSent(BuildContext context, String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppColors.primary),
        ),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Text(
              'Alert sent to $name',
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ── Export button ─────────────────────────────────────────────────────────
class _ExportButton extends StatefulWidget {
  @override
  State<_ExportButton> createState() => _ExportButtonState();
}

class _ExportButtonState extends State<_ExportButton> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: () => setState(() => _open = !_open),
          icon: const Icon(Icons.download_rounded),
          label: const Text(
            'Export Report',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_open ? 12 : 12),
            ),
          ),
        ),
        if (_open) ...[
          const SizedBox(height: 8),
          _ExportOption(
            icon: Icons.picture_as_pdf_rounded,
            label: 'Export as PDF',
            color: AppColors.danger,
            onTap: () {
              setState(() => _open = false);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Generating PDF report...'),
                  backgroundColor: AppColors.surface,
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          _ExportOption(
            icon: Icons.table_chart_rounded,
            label: 'Export as Excel',
            color: AppColors.success,
            onTap: () {
              setState(() => _open = false);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Generating Excel report...'),
                  backgroundColor: AppColors.surface,
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _ExportOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ExportOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded, color: color, size: 14),
          ],
        ),
      ),
    );
  }
}

// ── Legend dot ─────────────────────────────────────────────────────────────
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
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
      ],
    );
  }
}

// ── Floating Erendel FAB ───────────────────────────────────────────────────
class _ErendelFAB extends StatefulWidget {
  @override
  State<_ErendelFAB> createState() => _ErendelFABState();
}

class _ErendelFABState extends State<_ErendelFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.5, end: 1.0)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glow,
      builder: (context, _) => FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.mic_rounded, color: Colors.white),
      ),
    );
  }
}
