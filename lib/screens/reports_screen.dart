import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedCourse = 'All Courses';
  String _selectedStudent = 'All Students';
  String _reportType = 'Attendance Summary';
  DateTimeRange? _dateRange;
  bool _reportGenerated = false;

  final List<String> _courses = [
    'All Courses',
    'SIT 412',
    'SIT 402',
    'SCS 102',
    'SIT 301',
    'SIT 205'
  ];

  final List<String> _students = [
    'All Students',
    'Tita Dinga Cyrile',
    'Ambe Kingsly',
    'Bih Vanessa',
    'Tabi Collins',
    'Njume Precious',
    'Fobi Sandra',
    'Nfor Emmanuel',
    'Akum Grace',
  ];

  final List<String> _reportTypes = [
    'Attendance Summary',
    'Session History',
    'At-Risk Report',
    'Export All',
  ];

  // ── Sample report data ────────────────────────────────────────────
  final List<Map<String, dynamic>> _summaryRows = [
    {
      'name': 'Tita Dinga Cyrile',
      'mat': '22SI-005265',
      'dept': 'SE',
      'sessions': 18,
      'present': 16,
      'rate': 88.0
    },
    {
      'name': 'Ambe Kingsly',
      'mat': '22SI-001234',
      'dept': 'CS',
      'sessions': 14,
      'present': 11,
      'rate': 82.0
    },
    {
      'name': 'Bih Vanessa',
      'mat': '22IT-005566',
      'dept': 'IT',
      'sessions': 14,
      'present': 7,
      'rate': 52.0
    },
    {
      'name': 'Tabi Collins',
      'mat': '21BA-004433',
      'dept': 'BA',
      'sessions': 10,
      'present': 6,
      'rate': 58.0
    },
    {
      'name': 'Njume Precious',
      'mat': '22BA-003344',
      'dept': 'BA',
      'sessions': 14,
      'present': 13,
      'rate': 91.0
    },
    {
      'name': 'Fobi Sandra',
      'mat': '22SI-009988',
      'dept': 'SE',
      'sessions': 18,
      'present': 11,
      'rate': 61.0
    },
    {
      'name': 'Nfor Emmanuel',
      'mat': '21CS-002211',
      'dept': 'CS',
      'sessions': 14,
      'present': 11,
      'rate': 79.0
    },
    {
      'name': 'Akum Grace',
      'mat': '22SE-008890',
      'dept': 'SE',
      'sessions': 18,
      'present': 17,
      'rate': 95.0
    },
  ];

  final List<Map<String, dynamic>> _sessionRows = [
    {
      'date': 'Jun 20',
      'course': 'SIT 412',
      'room': 'Lab 3',
      'present': 47,
      'total': 52,
      'rate': 90.4
    },
    {
      'date': 'Jun 19',
      'course': 'SIT 402',
      'room': 'Room 201',
      'present': 40,
      'total': 48,
      'rate': 83.3
    },
    {
      'date': 'Jun 18',
      'course': 'SCS 102',
      'room': 'Amphitheatre',
      'present': 115,
      'total': 120,
      'rate': 95.8
    },
    {
      'date': 'Jun 17',
      'course': 'SCS 102',
      'room': 'Amphitheatre',
      'present': 108,
      'total': 120,
      'rate': 90.0
    },
    {
      'date': 'Jun 15',
      'course': 'SIT 412',
      'room': 'Lab 3',
      'present': 44,
      'total': 52,
      'rate': 84.6
    },
    {
      'date': 'Jun 13',
      'course': 'SCS 102',
      'room': 'Amphitheatre',
      'present': 111,
      'total': 120,
      'rate': 92.5
    },
    {
      'date': 'Jun 12',
      'course': 'SIT 402',
      'room': 'Room 201',
      'present': 35,
      'total': 48,
      'rate': 72.9
    },
    {
      'date': 'Jun 10',
      'course': 'SIT 412',
      'room': 'Lab 3',
      'present': 51,
      'total': 52,
      'rate': 98.1
    },
  ];

  final List<Map<String, dynamic>> _atRiskRows = [
    {
      'name': 'Bih Vanessa',
      'mat': '22IT-005566',
      'dept': 'IT',
      'rate': 52.0,
      'missed': 7
    },
    {
      'name': 'Tabi Collins',
      'mat': '21BA-004433',
      'dept': 'BA',
      'rate': 58.0,
      'missed': 4
    },
    {
      'name': 'Fobi Sandra',
      'mat': '22SI-009988',
      'dept': 'SE',
      'rate': 61.0,
      'missed': 7
    },
  ];

  String get _dateRangeLabel {
    if (_dateRange == null) return 'Select date range';
    final s = _dateRange!.start;
    final e = _dateRange!.end;
    return '${s.day}/${s.month}/${s.year}  →  ${e.day}/${e.month}/${e.year}';
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateRange = picked);
  }

  void _generate() => setState(() => _reportGenerated = true);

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left filter panel
                  _buildFilterPanel(),
                  const VerticalDivider(color: AppColors.border, width: 1),
                  // Right preview panel
                  Expanded(child: _buildPreview()),
                ],
              ),
            ),
          ],
        ),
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
      child: const Row(
        children: [
          Text(
            'Reports',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ── Filter panel ───────────────────────────────────────────────────
  Widget _buildFilterPanel() {
    return Container(
      width: 280,
      color: AppColors.surface,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Report Filters',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          _FilterLabel('Course'),
          _DropdownField(
            value: _selectedCourse,
            items: _courses,
            icon: Icons.book_rounded,
            onChanged: (v) => setState(() => _selectedCourse = v!),
          ),
          const SizedBox(height: 16),

          _FilterLabel('Student'),
          _DropdownField(
            value: _selectedStudent,
            items: _students,
            icon: Icons.person_rounded,
            onChanged: (v) => setState(() => _selectedStudent = v!),
          ),
          const SizedBox(height: 16),

          _FilterLabel('Report Type'),
          ..._reportTypes.map((t) => _ReportTypeOption(
                label: t,
                selected: _reportType == t,
                onTap: () => setState(() {
                  _reportType = t;
                  _reportGenerated = false;
                }),
              )),
          const SizedBox(height: 16),

          _FilterLabel('Date Range'),
          GestureDetector(
            onTap: _pickDateRange,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.date_range_rounded,
                      color: AppColors.textSecondary, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _dateRangeLabel,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // Generate button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _generate,
              icon: const Icon(Icons.bar_chart_rounded, size: 18),
              label: const Text('Generate Report'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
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

  // ── Preview panel ──────────────────────────────────────────────────
  Widget _buildPreview() {
    if (!_reportGenerated) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.insert_chart_outlined_rounded,
                color: AppColors.border, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Select filters and generate a report',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Export toolbar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Text(
                _reportType,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              _ExportButton(
                icon: Icons.picture_as_pdf_rounded,
                label: 'PDF',
                onTap: () => _showExportSnack('PDF'),
              ),
              const SizedBox(width: 8),
              _ExportButton(
                icon: Icons.table_chart_rounded,
                label: 'Excel',
                onTap: () => _showExportSnack('Excel'),
              ),
            ],
          ),
        ),

        // Report content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: _buildReportCard(),
          ),
        ),
      ],
    );
  }

  void _showExportSnack(String format) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exporting $_reportType as $format...'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Report card ────────────────────────────────────────────────────
  Widget _buildReportCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Report header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CUIB — Smart Attendance System',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _reportType,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Course: $_selectedCourse   ·   Student: $_selectedStudent',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  'Generated\n${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontFamily: 'JetBrainsMono',
                  ),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),

          // Table body
          Padding(
            padding: const EdgeInsets.all(20),
            child: _buildTable(),
          ),
        ],
      ),
    );
  }

  Widget _buildTable() {
    switch (_reportType) {
      case 'Attendance Summary':
        return _SummaryTable(rows: _summaryRows);
      case 'Session History':
        return _SessionTable(rows: _sessionRows);
      case 'At-Risk Report':
        return _AtRiskTable(rows: _atRiskRows);
      default:
        return _SummaryTable(rows: _summaryRows);
    }
  }
}

// ── Filter label ───────────────────────────────────────────────────────────
class _FilterLabel extends StatelessWidget {
  final String text;
  const _FilterLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

// ── Dropdown field ─────────────────────────────────────────────────────────
class _DropdownField extends StatelessWidget {
  final String value;
  final List<String> items;
  final IconData icon;
  final ValueChanged<String?> onChanged;

  const _DropdownField({
    required this.value,
    required this.items,
    required this.icon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(i, overflow: TextOverflow.ellipsis),
                        ),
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

// ── Report type option ─────────────────────────────────────────────────────
class _ReportTypeOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ReportTypeOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _iconForType(label),
              color: selected ? AppColors.primary : AppColors.textSecondary,
              size: 16,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppColors.primary : AppColors.textPrimary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconForType(String t) {
    switch (t) {
      case 'Attendance Summary':
        return Icons.summarize_rounded;
      case 'Session History':
        return Icons.history_rounded;
      case 'At-Risk Report':
        return Icons.warning_rounded;
      default:
        return Icons.download_rounded;
    }
  }
}

// ── Export button ──────────────────────────────────────────────────────────
class _ExportButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ExportButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 15),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

// ── Attendance Summary table ───────────────────────────────────────────────
class _SummaryTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;
  const _SummaryTable({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        _TableHeader(cols: const [
          'Student',
          'Matricule',
          'Dept',
          'Sessions',
          'Present',
          'Rate'
        ]),
        const Divider(color: AppColors.border),
        ...rows.map((r) {
          final rate = r['rate'] as double;
          final color = AppColors.attendanceColor(rate);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                        flex: 3,
                        child: Text(r['name'] as String,
                            style: const TextStyle(
                                color: AppColors.textPrimary, fontSize: 13))),
                    Expanded(
                        flex: 2,
                        child: Text(r['mat'] as String,
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'))),
                    Expanded(
                        child: Text(r['dept'] as String,
                            style: const TextStyle(
                                color: AppColors.secondary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'))),
                    Expanded(
                        child: Text('${r['sessions']}',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'),
                            textAlign: TextAlign.center)),
                    Expanded(
                        child: Text('${r['present']}',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'),
                            textAlign: TextAlign.center)),
                    Expanded(
                        child: Text('${rate.toInt()}%',
                            style: TextStyle(
                                color: color,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'JetBrainsMono'),
                            textAlign: TextAlign.center)),
                  ],
                ),
              ),
              const Divider(color: AppColors.border, height: 1),
            ],
          );
        }).toList(),
      ],
    );
  }
}

// ── Session History table ──────────────────────────────────────────────────
class _SessionTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;
  const _SessionTable({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TableHeader(
            cols: const ['Date', 'Course', 'Room', 'Present', 'Total', 'Rate']),
        const Divider(color: AppColors.border),
        ...rows.map((r) {
          final rate = r['rate'] as double;
          final color = AppColors.attendanceColor(rate);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                        child: Text(r['date'] as String,
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'))),
                    Expanded(
                        child: Text(r['course'] as String,
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'))),
                    Expanded(
                        flex: 2,
                        child: Text(r['room'] as String,
                            style: const TextStyle(
                                color: AppColors.textPrimary, fontSize: 12))),
                    Expanded(
                        child: Text('${r['present']}',
                            style: const TextStyle(
                                color: AppColors.success,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'),
                            textAlign: TextAlign.center)),
                    Expanded(
                        child: Text('${r['total']}',
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'),
                            textAlign: TextAlign.center)),
                    Expanded(
                        child: Text('${rate.toStringAsFixed(1)}%',
                            style: TextStyle(
                                color: color,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'JetBrainsMono'),
                            textAlign: TextAlign.center)),
                  ],
                ),
              ),
              const Divider(color: AppColors.border, height: 1),
            ],
          );
        }).toList(),
      ],
    );
  }
}

// ── At-Risk table ──────────────────────────────────────────────────────────
class _AtRiskTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;
  const _AtRiskTable({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TableHeader(cols: const [
          'Student',
          'Matricule',
          'Dept',
          'Attendance',
          'Missed',
          'Risk'
        ]),
        const Divider(color: AppColors.border),
        ...rows.map((r) {
          final rate = r['rate'] as double;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                        flex: 3,
                        child: Text(r['name'] as String,
                            style: const TextStyle(
                                color: AppColors.textPrimary, fontSize: 13))),
                    Expanded(
                        flex: 2,
                        child: Text(r['mat'] as String,
                            style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'))),
                    Expanded(
                        child: Text(r['dept'] as String,
                            style: const TextStyle(
                                color: AppColors.secondary,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'))),
                    Expanded(
                        child: Text('${rate.toInt()}%',
                            style: const TextStyle(
                                color: AppColors.danger,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'JetBrainsMono'),
                            textAlign: TextAlign.center)),
                    Expanded(
                        child: Text('${r['missed']}',
                            style: const TextStyle(
                                color: AppColors.warning,
                                fontSize: 12,
                                fontFamily: 'JetBrainsMono'),
                            textAlign: TextAlign.center)),
                    Expanded(
                        child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'HIGH',
                        style: TextStyle(
                            color: AppColors.danger,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'JetBrainsMono'),
                        textAlign: TextAlign.center,
                      ),
                    )),
                  ],
                ),
              ),
              const Divider(color: AppColors.border, height: 1),
            ],
          );
        }).toList(),
      ],
    );
  }
}

// ── Table header ───────────────────────────────────────────────────────────
class _TableHeader extends StatelessWidget {
  final List<String> cols;
  const _TableHeader({required this.cols});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: cols
            .asMap()
            .entries
            .map((e) => Expanded(
                  flex: (e.key == 0)
                      ? 3
                      : (e.key == 1)
                          ? 2
                          : 1,
                  child: Text(
                    e.value.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      fontFamily: 'JetBrainsMono',
                    ),
                    textAlign: e.key > 2 ? TextAlign.center : TextAlign.start,
                  ),
                ))
            .toList(),
      ),
    );
  }
}
