import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen>
    with TickerProviderStateMixin {
  late AnimationController _ringController;
  Map<String, dynamic>? _selectedCourse;

  final List<Map<String, dynamic>> _courses = [
    {
      'code': 'SIT 412',
      'name': 'Introduction to Artificial Intelligence',
      'lecturer': 'Rev. Fr. Epie Emmanuel',
      'students': 52,
      'semester': 'Semester 2 — 2025/2026',
      'room': 'LT-3',
      'days': 'Mon / Wed / Fri',
      'time': '08:00 – 10:00',
      'attendance': 83.0,
      'sessions': 18,
      'dept': 'SE',
      'color': AppColors.primary,
      'history': [
        {'date': 'Jun 27', 'present': 47, 'total': 52},
        {'date': 'Jun 25', 'present': 44, 'total': 52},
        {'date': 'Jun 23', 'present': 49, 'total': 52},
        {'date': 'Jun 20', 'present': 41, 'total': 52},
        {'date': 'Jun 18', 'present': 50, 'total': 52},
      ],
    },
    {
      'code': 'SIT 402',
      'name': 'Report Writing',
      'lecturer': 'Rev. Fr. Epie Emmanuel',
      'students': 45,
      'semester': 'Semester 2 — 2025/2026',
      'room': 'LT-1',
      'days': 'Tue / Thu',
      'time': '10:00 – 12:00',
      'attendance': 79.0,
      'sessions': 14,
      'dept': 'SE',
      'color': AppColors.secondary,
      'history': [
        {'date': 'Jun 26', 'present': 38, 'total': 45},
        {'date': 'Jun 24', 'present': 40, 'total': 45},
        {'date': 'Jun 22', 'present': 35, 'total': 45},
        {'date': 'Jun 19', 'present': 42, 'total': 45},
        {'date': 'Jun 17', 'present': 37, 'total': 45},
      ],
    },
    {
      'code': 'SCS 102',
      'name': 'Computer Science Foundations',
      'lecturer': 'Dr. Awah Benjamin',
      'students': 40,
      'semester': 'Semester 2 — 2025/2026',
      'room': 'Lab-2',
      'days': 'Mon / Wed',
      'time': '14:00 – 16:00',
      'attendance': 68.0,
      'sessions': 12,
      'dept': 'CS',
      'color': AppColors.warning,
      'history': [
        {'date': 'Jun 25', 'present': 29, 'total': 40},
        {'date': 'Jun 23', 'present': 27, 'total': 40},
        {'date': 'Jun 20', 'present': 31, 'total': 40},
        {'date': 'Jun 18', 'present': 25, 'total': 40},
        {'date': 'Jun 15', 'present': 30, 'total': 40},
      ],
    },
    {
      'code': 'SIT 301',
      'name': 'Data Structures & Algorithms',
      'lecturer': 'Dr. Nkengbeza David',
      'students': 48,
      'semester': 'Semester 2 — 2025/2026',
      'room': 'LT-2',
      'days': 'Tue / Thu / Sat',
      'time': '08:00 – 10:00',
      'attendance': 91.0,
      'sessions': 20,
      'dept': 'CS',
      'color': AppColors.success,
      'history': [
        {'date': 'Jun 27', 'present': 46, 'total': 48},
        {'date': 'Jun 25', 'present': 48, 'total': 48},
        {'date': 'Jun 22', 'present': 44, 'total': 48},
        {'date': 'Jun 20', 'present': 47, 'total': 48},
        {'date': 'Jun 18', 'present': 45, 'total': 48},
      ],
    },
    {
      'code': 'SIT 205',
      'name': 'Web Technologies',
      'lecturer': 'Mr. Tabi Lionel',
      'students': 35,
      'semester': 'Semester 2 — 2025/2026',
      'room': 'Lab-1',
      'days': 'Wed / Fri',
      'time': '12:00 – 14:00',
      'attendance': 62.0,
      'sessions': 10,
      'dept': 'IT',
      'color': AppColors.danger,
      'history': [
        {'date': 'Jun 26', 'present': 22, 'total': 35},
        {'date': 'Jun 24', 'present': 20, 'total': 35},
        {'date': 'Jun 21', 'present': 25, 'total': 35},
        {'date': 'Jun 19', 'present': 19, 'total': 35},
        {'date': 'Jun 16', 'present': 23, 'total': 35},
      ],
    },
    {
      'code': 'SIT 115',
      'name': 'Programming Fundamentals',
      'lecturer': 'Dr. Che Roland',
      'students': 60,
      'semester': 'Semester 2 — 2025/2026',
      'room': 'LT-4',
      'days': 'Mon / Wed / Fri',
      'time': '10:00 – 12:00',
      'attendance': 87.0,
      'sessions': 22,
      'dept': 'CS',
      'color': AppColors.secondary,
      'history': [
        {'date': 'Jun 27', 'present': 54, 'total': 60},
        {'date': 'Jun 25', 'present': 52, 'total': 60},
        {'date': 'Jun 23', 'present': 56, 'total': 60},
        {'date': 'Jun 20', 'present': 50, 'total': 60},
        {'date': 'Jun 18', 'present': 55, 'total': 60},
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: _buildGrid(),
                ),
              ],
            ),

            // Detail overlay
            if (_selectedCourse != null) ...[
              GestureDetector(
                onTap: () => setState(() => _selectedCourse = null),
                child: Container(color: Colors.black.withOpacity(0.5)),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 380,
                child: _CourseDetailDrawer(
                  course: _selectedCourse!,
                  onClose: () => setState(() => _selectedCourse = null),
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCourseDialog,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Course',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  // ── Top bar ──────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Icon(Icons.book_rounded, color: AppColors.primary, size: 22),
          const SizedBox(width: 10),
          const Text(
            'Courses',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_courses.length}',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          ),
          const Spacer(),

          // Summary stats
          _TopStat(
            label: 'Total Students',
            value: '${_courses.fold(0, (s, c) => s + (c['students'] as int))}',
            color: AppColors.secondary,
          ),
          const SizedBox(width: 16),
          _TopStat(
            label: 'Avg Attendance',
            value:
                '${(_courses.fold(0.0, (s, c) => s + (c['attendance'] as double)) / _courses.length).toStringAsFixed(0)}%',
            color: AppColors.success,
          ),
        ],
      ),
    );
  }

  // ── Grid ─────────────────────────────────────────────────────────────
  Widget _buildGrid() {
    return LayoutBuilder(builder: (context, constraints) {
      int columns = 1;
      if (constraints.maxWidth > 900)
        columns = 3;
      else if (constraints.maxWidth > 600) columns = 2;

      return GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
        ),
        itemCount: _courses.length,
        itemBuilder: (context, i) {
          return _CourseCard(
            course: _courses[i],
            ringAnim: _ringController,
            onTap: () => setState(() => _selectedCourse = _courses[i]),
          );
        },
      );
    });
  }

  void _showAddCourseDialog() {
    showDialog(
      context: context,
      builder: (_) => const _AddCourseDialog(),
    );
  }
}

// ── Course card ────────────────────────────────────────────────────────────
class _CourseCard extends StatelessWidget {
  final Map<String, dynamic> course;
  final AnimationController ringAnim;
  final VoidCallback onTap;

  const _CourseCard({
    required this.course,
    required this.ringAnim,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final attendance = course['attendance'] as double;
    final color = course['color'] as Color;
    final attColor = AppColors.attendanceColor(attendance);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row — code + ring chart
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Code + dept
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withOpacity(0.3)),
                      ),
                      child: Text(
                        course['code'] as String,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        course['dept'] as String,
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontSize: 10,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ),
                  ],
                ),

                // Ring chart
                AnimatedBuilder(
                  animation: ringAnim,
                  builder: (context, _) {
                    return SizedBox(
                      width: 56,
                      height: 56,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 56,
                            height: 56,
                            child: CircularProgressIndicator(
                              value: (attendance / 100) * ringAnim.value,
                              strokeWidth: 5,
                              backgroundColor: AppColors.border,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(attColor),
                              strokeCap: StrokeCap.round,
                            ),
                          ),
                          Text(
                            '${(attendance * ringAnim.value).toInt()}%',
                            style: TextStyle(
                              color: attColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'JetBrainsMono',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Course name
            Text(
              course['name'] as String,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 4),

            // Lecturer
            Row(
              children: [
                const Icon(Icons.person_rounded,
                    color: AppColors.textSecondary, size: 12),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    course['lecturer'] as String,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Bottom row — students + sessions
            Row(
              children: [
                _MiniInfo(
                  icon: Icons.people_rounded,
                  label: '${course['students']} students',
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 10),
                _MiniInfo(
                  icon: Icons.event_rounded,
                  label: '${course['sessions']} sessions',
                  color: AppColors.textSecondary,
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Room + time
            Row(
              children: [
                const Icon(Icons.location_on_rounded,
                    color: AppColors.textSecondary, size: 11),
                const SizedBox(width: 3),
                Text(
                  '${course['room']}  ·  ${course['time']}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Course detail drawer ───────────────────────────────────────────────────
class _CourseDetailDrawer extends StatelessWidget {
  final Map<String, dynamic> course;
  final VoidCallback onClose;

  const _CourseDetailDrawer({
    required this.course,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final attendance = course['attendance'] as double;
    final color = course['color'] as Color;
    final attColor = AppColors.attendanceColor(attendance);
    final history = course['history'] as List<Map<String, dynamic>>;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(left: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withOpacity(0.4)),
                  ),
                  child: Text(
                    course['code'] as String,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Course Details',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded,
                      color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ring + name center
                  Center(
                    child: Column(
                      children: [
                        SizedBox(
                          width: 100,
                          height: 100,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 100,
                                height: 100,
                                child: CircularProgressIndicator(
                                  value: attendance / 100,
                                  strokeWidth: 8,
                                  backgroundColor: AppColors.border,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(attColor),
                                  strokeCap: StrokeCap.round,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${attendance.toInt()}%',
                                    style: TextStyle(
                                      color: attColor,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'JetBrainsMono',
                                    ),
                                  ),
                                  const Text(
                                    'avg',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          course['name'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          course['semester'] as String,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 16),

                  // Info rows
                  _DrawerRow(
                    icon: Icons.person_rounded,
                    label: 'Lecturer',
                    value: course['lecturer'] as String,
                  ),
                  _DrawerRow(
                    icon: Icons.people_rounded,
                    label: 'Students',
                    value: '${course['students']} enrolled',
                  ),
                  _DrawerRow(
                    icon: Icons.location_on_rounded,
                    label: 'Room',
                    value: course['room'] as String,
                    mono: true,
                  ),
                  _DrawerRow(
                    icon: Icons.calendar_today_rounded,
                    label: 'Days',
                    value: course['days'] as String,
                  ),
                  _DrawerRow(
                    icon: Icons.access_time_rounded,
                    label: 'Time',
                    value: course['time'] as String,
                    mono: true,
                  ),
                  _DrawerRow(
                    icon: Icons.event_rounded,
                    label: 'Sessions',
                    value: '${course['sessions']} completed',
                  ),

                  const SizedBox(height: 16),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 16),

                  // Session history
                  const Text(
                    'Recent Sessions',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...history.map((h) {
                    final present = h['present'] as int;
                    final total = h['total'] as int;
                    final rate = present / total * 100;
                    final hColor = AppColors.attendanceColor(rate);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              h['date'] as String,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 10,
                                fontFamily: 'JetBrainsMono',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: present / total,
                                minHeight: 8,
                                backgroundColor: AppColors.border,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(hColor),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$present/$total',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontFamily: 'JetBrainsMono',
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${rate.toInt()}%',
                            style: TextStyle(
                              color: hColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'JetBrainsMono',
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 16),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 16),

                  // Action buttons
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.qr_code_rounded),
                      label: const Text('Generate QR Session'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Export Attendance'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Drawer row ─────────────────────────────────────────────────────────────
class _DrawerRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool mono;

  const _DrawerRow({
    required this.icon,
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 16),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                fontFamily: mono ? 'JetBrainsMono' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Mini info ──────────────────────────────────────────────────────────────
class _MiniInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MiniInfo({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

// ── Top stat ───────────────────────────────────────────────────────────────
class _TopStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _TopStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'JetBrainsMono',
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

// ── Add course dialog ──────────────────────────────────────────────────────
class _AddCourseDialog extends StatefulWidget {
  const _AddCourseDialog();

  @override
  State<_AddCourseDialog> createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<_AddCourseDialog> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _lecturer = TextEditingController();
  final _room = TextEditingController();
  String _dept = 'SE';
  String _semester = 'Semester 2 — 2025/2026';

  final _depts = ['CS', 'SE', 'IT', 'BA', 'LAW'];
  final _semesters = [
    'Semester 1 — 2025/2026',
    'Semester 2 — 2025/2026',
    'Semester 1 — 2026/2027',
  ];

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _lecturer.dispose();
    _room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Add New Course',
        style: TextStyle(
            color: AppColors.textPrimary, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _Field(
                      controller: _code,
                      label: 'Course Code',
                      icon: Icons.tag_rounded,
                      mono: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Dept dropdown
                  Expanded(
                    child: _DropField(
                      label: 'Department',
                      value: _dept,
                      items: _depts,
                      onChanged: (v) => setState(() => _dept = v ?? _dept),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _name,
                label: 'Course Name',
                icon: Icons.book_rounded,
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _lecturer,
                label: 'Lecturer Name',
                icon: Icons.person_rounded,
              ),
              const SizedBox(height: 12),
              _Field(
                controller: _room,
                label: 'Room / Venue',
                icon: Icons.location_on_rounded,
                mono: true,
              ),
              const SizedBox(height: 12),
              _DropField(
                label: 'Semester',
                value: _semester,
                items: _semesters,
                onChanged: (v) => setState(() => _semester = v ?? _semester),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton.icon(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Course'),
        ),
      ],
    );
  }
}

// ── Dialog field ───────────────────────────────────────────────────────────
class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool mono;

  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 13,
        fontFamily: mono ? 'JetBrainsMono' : null,
      ),
      decoration: InputDecoration(
        labelText: label,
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

// ── Dropdown field ─────────────────────────────────────────────────────────
class _DropField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              isDense: true,
              dropdownColor: AppColors.surface,
              style:
                  const TextStyle(color: AppColors.textPrimary, fontSize: 13),
              icon: const Icon(Icons.expand_more_rounded,
                  color: AppColors.textSecondary, size: 16),
              items: items
                  .map((i) => DropdownMenuItem(
                        value: i,
                        child: Text(i),
                      ))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
