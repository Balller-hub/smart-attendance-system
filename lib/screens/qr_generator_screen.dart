import 'package:flutter/material.dart';
import 'dart:async';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/app_colors.dart';

class QRGeneratorScreen extends StatefulWidget {
  const QRGeneratorScreen({super.key});

  @override
  State<QRGeneratorScreen> createState() => _QRGeneratorScreenState();
}

class _QRGeneratorScreenState extends State<QRGeneratorScreen>
    with TickerProviderStateMixin {
  bool _sessionActive = false;

  // FIX: The dropdown now keys off a short, unique course CODE instead of
  // the full "CODE — Name" display string. Using the full string as the
  // dropdown value is what caused the crash: any mismatch (extra space,
  // different dash character, duplicate entry, etc.) between the stored
  // value and the item list means Flutter can't find exactly one matching
  // item, and DropdownButton throws the "should be exactly one item"
  // assertion. Codes are simple ASCII and guaranteed unique, so this can't
  // happen again.
  final Map<String, String> _courseMap = const {
    'SIT 412': 'Introduction to AI',
    'SIT 402': 'Report Writing',
    'SCS 102': 'CS Foundations',
    'SIT 301': 'Data Structures',
    'SIT 205': 'Web Technologies',
  };

  late String _selectedCourseCode;

  static const int _totalSeconds = 1200;
  int _secondsLeft = _totalSeconds;
  Timer? _sessionTimer;

  String _sessionId = '';
  String _qrData = '';
  String _generatedAt = '';

  int _scannedCount = 0;
  final int _totalStudents = 52;
  Timer? _scanSimTimer;

  late AnimationController _glowController;
  late AnimationController _qrFadeController;
  late AnimationController _idleController;
  late Animation<double> _glow;
  late Animation<double> _qrFade;
  late Animation<double> _idlePulse;

  bool _erendelListening = false;

  String get _courseCode => _selectedCourseCode;
  String get _courseName => _courseMap[_selectedCourseCode] ?? '';

  @override
  void initState() {
    super.initState();

    // FIX: Initialize from the map's own keys so the initial value is
    // always guaranteed to exist in the items list.
    _selectedCourseCode = _courseMap.keys.first;

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _qrFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _glow = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _qrFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _qrFadeController, curve: Curves.easeIn),
    );

    _idlePulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _idleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _scanSimTimer?.cancel();
    _glowController.dispose();
    _qrFadeController.dispose();
    _idleController.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────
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

  double get _attendanceRate =>
      _totalStudents > 0 ? (_scannedCount / _totalStudents * 100) : 0;

  String _nowTimeStr() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }

  String _generateSessionId() {
    final now = DateTime.now();
    final token = (now.millisecondsSinceEpoch % 999999)
        .toRadixString(36)
        .toUpperCase()
        .padLeft(6, '0');
    return 'SAMS-${_courseCode.replaceAll(' ', '')}-'
        '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}-$token';
  }

  // ── Generate session ──────────────────────────────────────────────────
  void _generateSession() {
    final id = _generateSessionId();
    setState(() {
      _sessionActive = true;
      _sessionId = id;
      _qrData = 'sams://attend?course=${_courseCode.replaceAll(' ', '')}'
          '&token=${id.split('-').last}&exp=1200';
      _generatedAt = _nowTimeStr();
      _secondsLeft = _totalSeconds;
      _scannedCount = 0;
    });

    _qrFadeController.reset();
    _qrFadeController.forward();

    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsLeft > 0) {
        setState(() => _secondsLeft--);
      } else {
        _sessionTimer?.cancel();
        _scanSimTimer?.cancel();
        setState(() => _sessionActive = false);
      }
    });

    // Simulate students scanning in
    _scanSimTimer?.cancel();
    _scanSimTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      if (_scannedCount < _totalStudents) {
        setState(() => _scannedCount++);
      } else {
        _scanSimTimer?.cancel();
      }
    });
  }

  // ── End session ───────────────────────────────────────────────────────
  void _showEndDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'End Session?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'End QR session for $_courseCode?\n'
          '$_scannedCount of $_totalStudents students have scanned in.',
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
              _sessionTimer?.cancel();
              _scanSimTimer?.cancel();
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
              child: _sessionActive ? _buildActiveState() : _buildIdleState(),
            ),
          ],
        ),
      ),
      floatingActionButton: _ErendelFAB(),
    );
  }

  // ── Top bar ───────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Icon(Icons.qr_code_rounded, color: AppColors.primary, size: 22),
          const SizedBox(width: 10),
          const Text(
            'QR Generator',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          // Lecturer badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.secondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
            ),
            child: const Text(
              'LECTURER',
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                fontFamily: 'JetBrainsMono',
                letterSpacing: 1,
              ),
            ),
          ),
          const Spacer(),

          // Erendel voice bar
          GestureDetector(
            onTap: () => setState(() => _erendelListening = !_erendelListening),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _erendelListening
                    ? AppColors.primary.withOpacity(0.2)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color:
                      _erendelListening ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.mic_rounded,
                    color: _erendelListening
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _erendelListening
                        ? 'Listening...'
                        : 'Erendel, generate QR...',
                    style: TextStyle(
                      color: _erendelListening
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 12,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Course selector (only when idle)
          if (!_sessionActive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                // FIX: value and items now both derive from the same
                // _courseMap.keys source, so they can never drift apart.
                child: DropdownButton<String>(
                  value: _selectedCourseCode,
                  isDense: true,
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 13),
                  icon: const Icon(Icons.expand_more_rounded,
                      color: AppColors.textSecondary, size: 16),
                  items: _courseMap.keys
                      .map(
                        (code) => DropdownMenuItem<String>(
                          value: code,
                          child: Text('$code — ${_courseMap[code]}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => _selectedCourseCode = v);
                  },
                ),
              ),
            ),

          // Timer in top bar when active
          if (_sessionActive) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _timerColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _timerColor.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.timer_rounded, color: _timerColor, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    _timerDisplay,
                    style: TextStyle(
                      color: _timerColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Idle state ────────────────────────────────────────────────────────
  Widget _buildIdleState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pulsing QR icon
          AnimatedBuilder(
            animation: _idlePulse,
            builder: (context, _) {
              return Opacity(
                opacity: _idlePulse.value,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.border, width: 2),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.qr_code_2_rounded,
                      color: AppColors.primary,
                      size: 80,
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 28),

          const Text(
            'No Active Session',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select a course and generate a QR session\nfor students to scan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 16),

          // Selected course preview
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.book_rounded,
                    color: AppColors.primary, size: 16),
                const SizedBox(width: 8),
                Text(
                  '$_courseCode — $_courseName',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Generate button
          ElevatedButton.icon(
            onPressed: _generateSession,
            icon: const Icon(Icons.qr_code_rounded, size: 20),
            label: const Text(
              'Generate QR Session',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Active state ──────────────────────────────────────────────────────
  Widget _buildActiveState() {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth > 700;
      if (wide) {
        return Row(
          children: [
            Expanded(child: _buildQRPanel()),
            const VerticalDivider(
                color: AppColors.border, width: 1, thickness: 1),
            SizedBox(width: 320, child: _buildStatsPanel()),
          ],
        );
      }
      return SingleChildScrollView(
        child: Column(
          children: [
            _buildQRPanel(),
            const Divider(color: AppColors.border, height: 1),
            _buildStatsPanel(),
          ],
        ),
      );
    });
  }

  // ── QR panel ──────────────────────────────────────────────────────────
  Widget _buildQRPanel() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Course label
          Text(
            _courseCode,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              fontFamily: 'JetBrainsMono',
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _courseName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 28),

          // Countdown ring
          _buildTimerRing(),

          const SizedBox(height: 28),

          // QR Code with fade-in + glow
          AnimatedBuilder(
            animation: Listenable.merge([_glow, _qrFade]),
            builder: (context, _) {
              return Opacity(
                opacity: _qrFade.value,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary
                            .withOpacity(0.2 + 0.3 * _glow.value),
                        blurRadius: 30 + 20 * _glow.value,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: _qrData,
                    version: QrVersions.auto,
                    size: 220,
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
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          Text(
            'Valid for 20 minutes · Generated at $_generatedAt',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 10),

          // Session ID
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.tag_rounded,
                    color: AppColors.textSecondary, size: 14),
                const SizedBox(width: 6),
                Text(
                  _sessionId,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontFamily: 'JetBrainsMono',
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // End session button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showEndDialog,
              icon: const Icon(Icons.stop_circle_outlined),
              label: const Text('End Session'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger.withOpacity(0.12),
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

  // ── Timer ring ────────────────────────────────────────────────────────
  Widget _buildTimerRing() {
    return SizedBox(
      width: 110,
      height: 110,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 110,
            height: 110,
            child: CircularProgressIndicator(
              value: _timerProgress,
              strokeWidth: 7,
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
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
              const Text(
                'remaining',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Stats panel ───────────────────────────────────────────────────────
  Widget _buildStatsPanel() {
    final absent = _totalStudents - _scannedCount;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Session Stats',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // 4 stat boxes
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.4,
            children: [
              _StatBox(
                label: 'Scanned In',
                value: '$_scannedCount',
                color: AppColors.success,
                icon: Icons.check_circle_rounded,
              ),
              _StatBox(
                label: 'Absent',
                value: '$absent',
                color: AppColors.danger,
                icon: Icons.cancel_rounded,
              ),
              _StatBox(
                label: 'Total',
                value: '$_totalStudents',
                color: AppColors.secondary,
                icon: Icons.people_rounded,
              ),
              _StatBox(
                label: 'Rate',
                value: '${_attendanceRate.toStringAsFixed(0)}%',
                color: AppColors.attendanceColor(_attendanceRate),
                icon: Icons.percent_rounded,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Scan progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Scan Progress',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '$_scannedCount / $_totalStudents',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontFamily: 'JetBrainsMono',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _scannedCount / _totalStudents,
                  minHeight: 10,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.attendanceColor(_attendanceRate),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Session info card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _InfoRow(label: 'Course', value: _courseCode, mono: true),
                _InfoRow(label: 'Generated', value: _generatedAt, mono: true),
                _InfoRow(
                  label: 'Expires',
                  value: _timerDisplay,
                  mono: true,
                  valueColor: _timerColor,
                ),
                _InfoRow(
                  label: 'Session ID',
                  value: _sessionId.split('-').last,
                  mono: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Live indicator
          Row(
            children: [
              _LiveDot(),
              const SizedBox(width: 8),
              const Text(
                'Session is live — students can scan now',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Stat box ───────────────────────────────────────────────────────────────
class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Info row ───────────────────────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.mono = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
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
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 12,
                fontFamily: mono ? 'JetBrainsMono' : null,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Live dot ───────────────────────────────────────────────────────────────
class _LiveDot extends StatefulWidget {
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _a;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _a = Tween<double>(begin: 0.4, end: 1.0).animate(_c);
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
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: AppColors.success,
          shape: BoxShape.circle,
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
