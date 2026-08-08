import 'package:flutter/material.dart';
import 'dart:async';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/app_colors.dart';

class LiveAttendanceScreen extends StatefulWidget {
  const LiveAttendanceScreen({super.key});

  @override
  State<LiveAttendanceScreen> createState() => _LiveAttendanceScreenState();
}

class _LiveAttendanceScreenState extends State<LiveAttendanceScreen>
    with TickerProviderStateMixin {
  // Session timer — 20 minutes = 1200 seconds
  static const int _totalSeconds = 1200;
  int _secondsLeft = _totalSeconds;
  late Timer _sessionTimer;
  bool _sessionActive = true;

  // Search
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Student list
  final List<Map<String, dynamic>> _students = [
    {
      'name': 'Tita Dinga',
      'mat': '22SI-005265',
      'present': true,
      'time': '08:03'
    },
    {
      'name': 'Ambe Kingsly',
      'mat': '22SI-001234',
      'present': true,
      'time': '08:05'
    },
    {
      'name': 'Fon Nkemdirim',
      'mat': '21CS-009876',
      'present': false,
      'time': '--:--'
    },
    {
      'name': 'Njume Precious',
      'mat': '22BA-003344',
      'present': true,
      'time': '08:07'
    },
    {
      'name': 'Che Roland',
      'mat': '21SE-007788',
      'present': true,
      'time': '08:09'
    },
    {
      'name': 'Bih Vanessa',
      'mat': '22IT-005566',
      'present': false,
      'time': '--:--'
    },
    {
      'name': 'Nfor Emmanuel',
      'mat': '21CS-002211',
      'present': true,
      'time': '08:12'
    },
    {
      'name': 'Akum Grace',
      'mat': '22SE-008890',
      'present': true,
      'time': '08:14'
    },
    {
      'name': 'Tabi Collins',
      'mat': '21BA-004433',
      'present': false,
      'time': '--:--'
    },
    {
      'name': 'Wamba Laure',
      'mat': '22CS-006677',
      'present': true,
      'time': '08:16'
    },
    {
      'name': 'Ngwa Peter',
      'mat': '21IT-001122',
      'present': true,
      'time': '08:18'
    },
    {
      'name': 'Fobi Sandra',
      'mat': '22SI-009988',
      'present': false,
      'time': '--:--'
    },
  ];

  // QR token (changes every session)
  final String _sessionId = 'SAMS-SIT412-20260628-A7X9K2';
  final String _qrData = 'sams://attend?course=SIT412&token=A7X9K2&exp=1200';

  // QR glow animation
  late AnimationController _glowController;
  late Animation<double> _glow;

  // Timer color animation
  late AnimationController _timerColorController;

  @override
  void initState() {
    super.initState();

    // QR glow pulse
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _glow = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _timerColorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Session countdown
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _sessionTimer.cancel();
        setState(() => _sessionActive = false);
      }
    });
  }

  @override
  void dispose() {
    _sessionTimer.cancel();
    _glowController.dispose();
    _timerColorController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ── Timer helpers ─────────────────────────────────────────────────────
  String get _timerDisplay {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Color get _timerColor {
    if (_secondsLeft <= 60) return AppColors.danger;
    if (_secondsLeft <= 300) return AppColors.primary;
    return AppColors.success;
  }

  double get _timerProgress => _secondsLeft / _totalSeconds;

  // ── Stats ─────────────────────────────────────────────────────────────
  int get _presentCount => _students.where((s) => s['present'] == true).length;
  int get _totalCount => _students.length;
  double get _attendanceRate => _presentCount / _totalCount * 100;

  List<Map<String, dynamic>> get _filteredStudents {
    if (_searchQuery.isEmpty) return _students;
    return _students.where((s) {
      final name = (s['name'] as String).toLowerCase();
      final mat = (s['mat'] as String).toLowerCase();
      return name.contains(_searchQuery.toLowerCase()) ||
          mat.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  // ── End session dialog ────────────────────────────────────────────────
  void _showEndSessionDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('End Session?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'This will close the QR session for SIT 412.\n'
          '$_presentCount of $_totalCount students marked present.',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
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
              _sessionTimer.cancel();
              setState(() => _sessionActive = false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('End Session'),
          ),
        ],
      ),
    );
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
              child:
                  _sessionActive ? _buildActiveSession() : _buildSessionEnded(),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top bar ───────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // Course info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'SIT 412',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: AppColors.secondary.withOpacity(0.4)),
                      ),
                      child: const Text(
                        'LT-3',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 10,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Text(
                  'Introduction to Artificial Intelligence',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Rev. Fr. Epie Emmanuel  ·  08:00 – 10:00',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Large countdown timer
          AnimatedBuilder(
            animation: _glow,
            builder: (context, _) {
              return Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: _timerColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _timerColor.withOpacity(0.3 + 0.4 * _glow.value),
                        width: 2,
                      ),
                      boxShadow: _secondsLeft <= 300
                          ? [
                              BoxShadow(
                                color:
                                    _timerColor.withOpacity(0.2 * _glow.value),
                                blurRadius: 16,
                                spreadRadius: 2,
                              )
                            ]
                          : [],
                    ),
                    child: Text(
                      _timerDisplay,
                      style: TextStyle(
                        color: _timerColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _sessionActive ? 'remaining' : 'expired',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Active session body ───────────────────────────────────────────────
  Widget _buildActiveSession() {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth > 700;
      if (wide) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left — QR
            SizedBox(
              width: 380,
              child: _buildQRPanel(),
            ),
            const VerticalDivider(
                color: AppColors.border, width: 1, thickness: 1),
            // Right — student list
            Expanded(child: _buildStudentPanel()),
          ],
        );
      }
      return SingleChildScrollView(
        child: Column(
          children: [
            _buildQRPanel(),
            const Divider(color: AppColors.border, height: 1),
            SizedBox(height: 500, child: _buildStudentPanel()),
          ],
        ),
      );
    });
  }

  // ── QR panel ──────────────────────────────────────────────────────────
  Widget _buildQRPanel() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          // Timer progress ring
          _buildTimerRing(),
          const SizedBox(height: 28),

          // QR Code
          AnimatedBuilder(
            animation: _glow,
            builder: (context, _) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary
                          .withOpacity(0.25 + 0.25 * _glow.value),
                      blurRadius: 32 + 16 * _glow.value,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: QrImageView(
                  data: _qrData,
                  version: QrVersions.auto,
                  size: 200,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Color(0xFF071429),
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Color(0xFF071429),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Session ID
          Text(
            'Valid for 20 minutes · Generated at 08:00',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              _sessionId,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontFamily: 'JetBrainsMono',
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Stats row
          Row(
            children: [
              _MiniStat(
                  label: 'Scanned',
                  value: '$_presentCount',
                  color: AppColors.success),
              _MiniStat(
                  label: 'Absent',
                  value: '${_totalCount - _presentCount}',
                  color: AppColors.danger),
              _MiniStat(
                  label: 'Total',
                  value: '$_totalCount',
                  color: AppColors.secondary),
              _MiniStat(
                  label: 'Rate',
                  value: '${_attendanceRate.toStringAsFixed(0)}%',
                  color: AppColors.attendanceColor(_attendanceRate)),
            ],
          ),

          const SizedBox(height: 24),

          // End session button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showEndSessionDialog,
              icon: const Icon(Icons.stop_circle_rounded),
              label: const Text('End Session'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger.withOpacity(0.15),
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Timer progress ring ───────────────────────────────────────────────
  Widget _buildTimerRing() {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: CircularProgressIndicator(
              value: _timerProgress,
              strokeWidth: 6,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(_timerColor),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _timerDisplay,
                style: TextStyle(
                  color: _timerColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
              const Text(
                'left',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Student panel ─────────────────────────────────────────────────────
  Widget _buildStudentPanel() {
    final filtered = _filteredStudents;

    return Column(
      children: [
        // Header + search
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Student Attendance',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Count badge
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$_presentCount',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'JetBrainsMono',
                            ),
                          ),
                          TextSpan(
                            text: ' / $_totalCount present',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Search bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search by name or matricule...',
              hintStyle:
                  const TextStyle(color: AppColors.textSecondary, fontSize: 13),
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
              fillColor: AppColors.surface,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Student rows
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final s = filtered[i];
              final present = s['present'] as bool;
              return _StudentRow(student: s, present: present);
            },
          ),
        ),
      ],
    );
  }

  // ── Session ended screen ──────────────────────────────────────────────
  Widget _buildSessionEnded() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.danger.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.danger, width: 2),
            ),
            child: const Icon(Icons.stop_circle_rounded,
                color: AppColors.danger, size: 44),
          ),
          const SizedBox(height: 20),
          const Text(
            'Session Ended',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$_presentCount of $_totalCount students attended · '
            '${_attendanceRate.toStringAsFixed(0)}% attendance rate',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                onPressed: () => context.go('/reports'),
                icon: const Icon(Icons.download_rounded),
                label: const Text('Export Report'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () => context.go('/dashboard'),
                icon: const Icon(Icons.dashboard_rounded),
                label: const Text('Dashboard'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.border),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Mini stat ─────────────────────────────────────────────────────────────
class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'JetBrainsMono',
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Student row ───────────────────────────────────────────────────────────
class _StudentRow extends StatelessWidget {
  final Map<String, dynamic> student;
  final bool present;

  const _StudentRow({required this.student, required this.present});

  @override
  Widget build(BuildContext context) {
    final name = student['name'] as String;
    final mat = student['mat'] as String;
    final time = student['time'] as String;
    final initials = name.split(' ').map((w) => w[0]).take(2).join();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: present
              ? AppColors.success.withOpacity(0.25)
              : AppColors.danger.withOpacity(0.25),
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: present
                  ? AppColors.success.withOpacity(0.12)
                  : AppColors.danger.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: present
                    ? AppColors.success.withOpacity(0.4)
                    : AppColors.danger.withOpacity(0.4),
              ),
            ),
            child: Center(
              child: Text(
                initials,
                style: TextStyle(
                  color: present ? AppColors.success : AppColors.danger,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Name + mat
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  mat,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ],
            ),
          ),

          // Time scanned
          Text(
            time,
            style: TextStyle(
              color: present ? AppColors.success : AppColors.textSecondary,
              fontSize: 12,
              fontFamily: 'JetBrainsMono',
            ),
          ),

          const SizedBox(width: 12),

          // Status icon
          Icon(
            present ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: present ? AppColors.success : AppColors.danger,
            size: 20,
          ),
        ],
      ),
    );
  }
}
