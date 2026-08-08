import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCourse = 'All Courses';
  String _selectedDept = 'All Departments';
  Map<String, dynamic>? _selectedStudent;

  final List<String> _courses = [
    'All Courses',
    'SIT 412',
    'SIT 402',
    'SCS 102',
    'SIT 301',
    'SIT 205'
  ];

  final List<String> _departments = [
    'All Departments',
    'CS',
    'SE',
    'IT',
    'BA',
    'LAW'
  ];

  final List<Map<String, dynamic>> _students = [
    {
      'name': 'Tita Dinga Cyrile',
      'mat': '22SI-005265',
      'dept': 'SE',
      'courses': 4,
      'attendance': 88.0,
      'status': 'Active',
      'voice': true,
      'device': true,
      'email': 'dinga@cuib.edu.cm',
      'history': [
        {'date': 'Jun 20', 'course': 'SIT 412', 'status': 'Present'},
        {'date': 'Jun 18', 'course': 'SIT 402', 'status': 'Present'},
        {'date': 'Jun 15', 'course': 'SIT 412', 'status': 'Absent'},
        {'date': 'Jun 13', 'course': 'SCS 102', 'status': 'Present'},
        {'date': 'Jun 10', 'course': 'SIT 412', 'status': 'Present'},
      ],
      'courseAttendance': [
        {'code': 'SIT 412', 'rate': 91.0},
        {'code': 'SIT 402', 'rate': 85.0},
        {'code': 'SCS 102', 'rate': 88.0},
        {'code': 'SIT 301', 'rate': 78.0},
      ],
    },
    {
      'name': 'Ambe Kingsly',
      'mat': '22SI-001234',
      'dept': 'CS',
      'courses': 3,
      'attendance': 82.0,
      'status': 'Active',
      'voice': true,
      'device': true,
      'email': 'ambe@cuib.edu.cm',
      'history': [
        {'date': 'Jun 20', 'course': 'SIT 412', 'status': 'Present'},
        {'date': 'Jun 18', 'course': 'SIT 402', 'status': 'Absent'},
        {'date': 'Jun 15', 'course': 'SCS 102', 'status': 'Present'},
      ],
      'courseAttendance': [
        {'code': 'SIT 412', 'rate': 85.0},
        {'code': 'SIT 402', 'rate': 78.0},
        {'code': 'SCS 102', 'rate': 83.0},
      ],
    },
    {
      'name': 'Bih Vanessa',
      'mat': '22IT-005566',
      'dept': 'IT',
      'courses': 3,
      'attendance': 52.0,
      'status': 'Active',
      'voice': true,
      'device': false,
      'email': 'bih@cuib.edu.cm',
      'history': [
        {'date': 'Jun 20', 'course': 'SIT 412', 'status': 'Absent'},
        {'date': 'Jun 18', 'course': 'SIT 402', 'status': 'Absent'},
        {'date': 'Jun 15', 'course': 'SCS 102', 'status': 'Present'},
      ],
      'courseAttendance': [
        {'code': 'SIT 412', 'rate': 48.0},
        {'code': 'SIT 402', 'rate': 55.0},
        {'code': 'SCS 102', 'rate': 53.0},
      ],
    },
    {
      'name': 'Tabi Collins',
      'mat': '21BA-004433',
      'dept': 'BA',
      'courses': 2,
      'attendance': 58.0,
      'status': 'Active',
      'voice': false,
      'device': true,
      'email': 'tabi@cuib.edu.cm',
      'history': [
        {'date': 'Jun 20', 'course': 'SIT 402', 'status': 'Absent'},
        {'date': 'Jun 18', 'course': 'SCS 102', 'status': 'Present'},
      ],
      'courseAttendance': [
        {'code': 'SIT 402', 'rate': 60.0},
        {'code': 'SCS 102', 'rate': 56.0},
      ],
    },
    {
      'name': 'Njume Precious',
      'mat': '22BA-003344',
      'dept': 'BA',
      'courses': 3,
      'attendance': 91.0,
      'status': 'Active',
      'voice': true,
      'device': true,
      'email': 'njume@cuib.edu.cm',
      'history': [
        {'date': 'Jun 20', 'course': 'SIT 412', 'status': 'Present'},
        {'date': 'Jun 18', 'course': 'SIT 402', 'status': 'Present'},
        {'date': 'Jun 15', 'course': 'SCS 102', 'status': 'Present'},
      ],
      'courseAttendance': [
        {'code': 'SIT 412', 'rate': 93.0},
        {'code': 'SIT 402', 'rate': 90.0},
        {'code': 'SCS 102', 'rate': 90.0},
      ],
    },
    {
      'name': 'Fobi Sandra',
      'mat': '22SI-009988',
      'dept': 'SE',
      'courses': 4,
      'attendance': 61.0,
      'status': 'Active',
      'voice': true,
      'device': true,
      'email': 'fobi@cuib.edu.cm',
      'history': [
        {'date': 'Jun 20', 'course': 'SIT 412', 'status': 'Absent'},
        {'date': 'Jun 18', 'course': 'SIT 402', 'status': 'Present'},
        {'date': 'Jun 15', 'course': 'SCS 102', 'status': 'Absent'},
      ],
      'courseAttendance': [
        {'code': 'SIT 412', 'rate': 58.0},
        {'code': 'SIT 402', 'rate': 65.0},
        {'code': 'SCS 102', 'rate': 60.0},
        {'code': 'SIT 301', 'rate': 61.0},
      ],
    },
    {
      'name': 'Nfor Emmanuel',
      'mat': '21CS-002211',
      'dept': 'CS',
      'courses': 3,
      'attendance': 79.0,
      'status': 'Inactive',
      'voice': false,
      'device': false,
      'email': 'nfor@cuib.edu.cm',
      'history': [
        {'date': 'Jun 15', 'course': 'SIT 412', 'status': 'Present'},
        {'date': 'Jun 13', 'course': 'SIT 402', 'status': 'Absent'},
      ],
      'courseAttendance': [
        {'code': 'SIT 412', 'rate': 80.0},
        {'code': 'SIT 402', 'rate': 75.0},
        {'code': 'SCS 102', 'rate': 82.0},
      ],
    },
    {
      'name': 'Akum Grace',
      'mat': '22SE-008890',
      'dept': 'SE',
      'courses': 4,
      'attendance': 95.0,
      'status': 'Active',
      'voice': true,
      'device': true,
      'email': 'akum@cuib.edu.cm',
      'history': [
        {'date': 'Jun 20', 'course': 'SIT 412', 'status': 'Present'},
        {'date': 'Jun 18', 'course': 'SIT 402', 'status': 'Present'},
        {'date': 'Jun 15', 'course': 'SCS 102', 'status': 'Present'},
      ],
      'courseAttendance': [
        {'code': 'SIT 412', 'rate': 96.0},
        {'code': 'SIT 402', 'rate': 94.0},
        {'code': 'SCS 102', 'rate': 95.0},
        {'code': 'SIT 301', 'rate': 95.0},
      ],
    },
  ];

  List<Map<String, dynamic>> get _filtered {
    return _students.where((s) {
      final matchSearch = _searchQuery.isEmpty ||
          (s['name'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          (s['mat'] as String)
              .toLowerCase()
              .contains(_searchQuery.toLowerCase());
      final matchDept =
          _selectedDept == 'All Departments' || s['dept'] == _selectedDept;
      return matchSearch && matchDept;
    }).toList();
  }

  void _openDrawer(Map<String, dynamic> student) {
    setState(() => _selectedStudent = student);
  }

  void _closeDrawer() {
    setState(() => _selectedStudent = null);
  }

  void _showDeleteDialog(Map<String, dynamic> student) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Student?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Remove ${student['name']} from the system?\nThis cannot be undone.',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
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
                  child: _buildTable(),
                ),
              ],
            ),

            // Drawer overlay
            if (_selectedStudent != null) ...[
              // Dim background
              GestureDetector(
                onTap: _closeDrawer,
                child: Container(
                  color: Colors.black.withOpacity(0.5),
                ),
              ),
              // Drawer
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 360,
                child: _StudentDrawer(
                  student: _selectedStudent!,
                  onClose: _closeDrawer,
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddStudentDialog,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text('Add Student',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  // ── Top bar ────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Students',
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
                  '${_filtered.length}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Search
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search by name or matricule...',
                    hintStyle: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: AppColors.textSecondary, size: 18),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: AppColors.textSecondary, size: 16),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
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
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Department filter
              _FilterDropdown(
                value: _selectedDept,
                items: _departments,
                icon: Icons.school_rounded,
                onChanged: (v) =>
                    setState(() => _selectedDept = v ?? _selectedDept),
              ),
              const SizedBox(width: 12),

              // Course filter
              _FilterDropdown(
                value: _selectedCourse,
                items: _courses,
                icon: Icons.book_rounded,
                onChanged: (v) =>
                    setState(() => _selectedCourse = v ?? _selectedCourse),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Table ──────────────────────────────────────────────────────────
  Widget _buildTable() {
    final students = _filtered;

    return Column(
      children: [
        // Table header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: const [
              SizedBox(width: 44),
              SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: _HeaderCell('Student'),
              ),
              Expanded(
                flex: 2,
                child: _HeaderCell('Matricule'),
              ),
              Expanded(
                child: _HeaderCell('Dept'),
              ),
              Expanded(
                child: _HeaderCell('Courses'),
              ),
              Expanded(
                flex: 2,
                child: _HeaderCell('Attendance'),
              ),
              Expanded(
                child: _HeaderCell('Status'),
              ),
              SizedBox(width: 100, child: _HeaderCell('Actions')),
            ],
          ),
        ),

        // Rows
        Expanded(
          child: students.isEmpty
              ? const Center(
                  child: Text(
                    'No students found',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  itemCount: students.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: AppColors.border, height: 1),
                  itemBuilder: (context, i) {
                    final s = students[i];
                    return _StudentRow(
                      student: s,
                      onTap: () => _openDrawer(s),
                      onDelete: () => _showDeleteDialog(s),
                      onEdit: () => _openDrawer(s),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddStudentDialog() {
    showDialog(
      context: context,
      builder: (_) => const _AddStudentDialog(),
    );
  }
}

// ── Header cell ────────────────────────────────────────────────────────────
class _HeaderCell extends StatelessWidget {
  final String text;
  const _HeaderCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        fontFamily: 'JetBrainsMono',
      ),
    );
  }
}

// ── Student row ────────────────────────────────────────────────────────────
class _StudentRow extends StatelessWidget {
  final Map<String, dynamic> student;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _StudentRow({
    required this.student,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final name = student['name'] as String;
    final mat = student['mat'] as String;
    final dept = student['dept'] as String;
    final courses = student['courses'] as int;
    final attendance = student['attendance'] as double;
    final status = student['status'] as String;
    final initials = name.split(' ').map((w) => w[0]).take(2).join();
    final attColor = AppColors.attendanceColor(attendance);
    final isActive = status == 'Active';

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Name
            Expanded(
              flex: 3,
              child: Text(
                name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // Matricule
            Expanded(
              flex: 2,
              child: Text(
                mat,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ),

            // Dept
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  dept,
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontSize: 11,
                    fontFamily: 'JetBrainsMono',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            // Courses
            Expanded(
              child: Text(
                '$courses',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontFamily: 'JetBrainsMono',
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Attendance
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${attendance.toInt()}%',
                          style: TextStyle(
                            color: attColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'JetBrainsMono',
                          ),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: attendance / 100,
                            minHeight: 4,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(attColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Status
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.success.withOpacity(0.1)
                      : AppColors.border,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? AppColors.success.withOpacity(0.4)
                        : AppColors.textSecondary.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color:
                        isActive ? AppColors.success : AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            // Actions
            SizedBox(
              width: 100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ActionIcon(
                    icon: Icons.visibility_rounded,
                    color: AppColors.secondary,
                    tooltip: 'View',
                    onTap: onTap,
                  ),
                  _ActionIcon(
                    icon: Icons.edit_rounded,
                    color: AppColors.primary,
                    tooltip: 'Edit',
                    onTap: onEdit,
                  ),
                  _ActionIcon(
                    icon: Icons.delete_rounded,
                    color: AppColors.danger,
                    tooltip: 'Delete',
                    onTap: onDelete,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Action icon ────────────────────────────────────────────────────────────
class _ActionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _ActionIcon({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }
}

// ── Filter dropdown ────────────────────────────────────────────────────────
class _FilterDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final IconData icon;
  final ValueChanged<String?> onChanged;

  const _FilterDropdown({
    required this.value,
    required this.items,
    required this.icon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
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
          isDense: true,
          dropdownColor: AppColors.surface,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          icon: const Icon(Icons.expand_more_rounded,
              color: AppColors.textSecondary, size: 16),
          items: items
              .map((i) => DropdownMenuItem(
                    value: i,
                    child: Row(
                      children: [
                        Icon(icon, color: AppColors.textSecondary, size: 14),
                        const SizedBox(width: 6),
                        Text(i),
                      ],
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ── Student drawer ─────────────────────────────────────────────────────────
class _StudentDrawer extends StatelessWidget {
  final Map<String, dynamic> student;
  final VoidCallback onClose;

  const _StudentDrawer({required this.student, required this.onClose});

  @override
  Widget build(BuildContext context) {
    final name = student['name'] as String;
    final mat = student['mat'] as String;
    final dept = student['dept'] as String;
    final attendance = student['attendance'] as double;
    final status = student['status'] as String;
    final voiceReg = student['voice'] as bool;
    final deviceBound = student['device'] as bool;
    final email = student['email'] as String;
    final history = student['history'] as List<Map<String, dynamic>>;
    final courseAtt = student['courseAttendance'] as List<Map<String, dynamic>>;
    final initials = name.split(' ').map((w) => w[0]).take(2).join();
    final attColor = AppColors.attendanceColor(attendance);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(left: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          // Drawer header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                const Text(
                  'Student Profile',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded,
                      color: AppColors.textSecondary),
                ),
              ],
            ),
          ),

          // Drawer content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar + name
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColors.primary, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              initials,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'JetBrainsMono',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mat,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontFamily: 'JetBrainsMono',
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Attendance badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: attColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border:
                                Border.all(color: attColor.withOpacity(0.4)),
                          ),
                          child: Text(
                            '${attendance.toInt()}% Overall',
                            style: TextStyle(
                              color: attColor,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'JetBrainsMono',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 16),

                  // Info rows
                  _DrawerInfoRow(
                      icon: Icons.school_rounded,
                      label: 'Department',
                      value: dept),
                  _DrawerInfoRow(
                      icon: Icons.email_rounded, label: 'Email', value: email),
                  _DrawerInfoRow(
                      icon: Icons.circle_rounded,
                      label: 'Status',
                      value: status,
                      valueColor: status == 'Active'
                          ? AppColors.success
                          : AppColors.textSecondary),

                  const SizedBox(height: 8),

                  // Device + voice status
                  Row(
                    children: [
                      Expanded(
                        child: _StatusChip(
                          label: 'Device Bound',
                          active: deviceBound,
                          icon: Icons.phone_android_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatusChip(
                          label: 'Voice Registered',
                          active: voiceReg,
                          icon: Icons.mic_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 16),

                  // Course attendance
                  const Text(
                    'Course Attendance',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...courseAtt.map((c) {
                    final rate = c['rate'] as double;
                    final color = AppColors.attendanceColor(rate);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 70,
                            child: Text(
                              c['code'] as String,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono',
                              ),
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: rate / 100,
                                minHeight: 6,
                                backgroundColor: AppColors.border,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(color),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${rate.toInt()}%',
                            style: TextStyle(
                              color: color,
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

                  // Attendance history
                  const Text(
                    'Attendance History',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...history.map((h) {
                    final isPresent = h['status'] == 'Present';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Icon(
                            isPresent
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: isPresent
                                ? AppColors.success
                                : AppColors.danger,
                            size: 16,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            h['date'] as String,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                              fontFamily: 'JetBrainsMono',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              h['course'] as String,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isPresent
                                  ? AppColors.success.withOpacity(0.1)
                                  : AppColors.danger.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              h['status'] as String,
                              style: TextStyle(
                                color: isPresent
                                    ? AppColors.success
                                    : AppColors.danger,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Drawer info row ────────────────────────────────────────────────────────
class _DrawerInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DrawerInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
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
            width: 100,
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
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status chip ────────────────────────────────────────────────────────────
class _StatusChip extends StatelessWidget {
  final String label;
  final bool active;
  final IconData icon;

  const _StatusChip({
    required this.label,
    required this.active,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.success : AppColors.danger;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Icon(
            active ? Icons.check_rounded : Icons.close_rounded,
            color: color,
            size: 14,
          ),
        ],
      ),
    );
  }
}

// ── Add student dialog ─────────────────────────────────────────────────────
class _AddStudentDialog extends StatefulWidget {
  const _AddStudentDialog();

  @override
  State<_AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<_AddStudentDialog> {
  final _name = TextEditingController();
  final _mat = TextEditingController();
  final _email = TextEditingController();
  String _dept = 'SE';

  final _depts = ['CS', 'SE', 'IT', 'BA', 'LAW'];

  @override
  void dispose() {
    _name.dispose();
    _mat.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Add New Student',
          style: TextStyle(
              color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DialogField(
                controller: _name,
                label: 'Full Name',
                icon: Icons.person_rounded),
            const SizedBox(height: 12),
            _DialogField(
                controller: _mat,
                label: 'Matricule Number',
                icon: Icons.badge_rounded,
                mono: true),
            const SizedBox(height: 12),
            _DialogField(
                controller: _email, label: 'Email', icon: Icons.email_rounded),
            const SizedBox(height: 12),
            // Dept dropdown
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _dept,
                  isExpanded: true,
                  dropdownColor: AppColors.surface,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 13),
                  items: _depts
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(d),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _dept = v ?? _dept),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Add Student'),
        ),
      ],
    );
  }
}

class _DialogField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool mono;

  const _DialogField({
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
