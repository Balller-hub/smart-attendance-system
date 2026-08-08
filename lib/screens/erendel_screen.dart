import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../core/app_colors.dart';

class ErendelScreen extends StatefulWidget {
  const ErendelScreen({super.key});

  @override
  State<ErendelScreen> createState() => _ErendelScreenState();
}

class _ErendelScreenState extends State<ErendelScreen>
    with TickerProviderStateMixin {
  // Orb state
  _OrbState _orbState = _OrbState.idle;

  // Animations
  late final AnimationController _pulseCtrl;
  late final AnimationController _ringCtrl;
  late final AnimationController _waveCtrl;
  late final Animation<double> _pulseAnim;
  late final Animation<double> _ringAnim;

  // Transcript
  final List<Map<String, dynamic>> _transcript = [];
  int _waveIndex = 0;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _ringAnim = Tween<double>(begin: 0, end: 1).animate(_ringCtrl);

    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          setState(() => _waveIndex = (_waveIndex + 1) % 20);
          if (_orbState == _OrbState.listening) _waveCtrl.forward(from: 0);
        }
      });

    // Seed transcript
    _addMessage('erendel', 'Ready. How can I help you today?');
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _ringCtrl.dispose();
    _waveCtrl.dispose();
    super.dispose();
  }

  void _addMessage(String role, String text) {
    setState(() {
      _transcript.add({
        'role': role,
        'text': text,
        'time': _timeNow(),
      });
    });
  }

  String _timeNow() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _activateOrb() {
    if (_orbState == _OrbState.listening) {
      _stopListening();
      return;
    }
    setState(() => _orbState = _OrbState.listening);
    _waveCtrl.forward(from: 0);

    // Simulate listening → processing → response
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() => _orbState = _OrbState.processing);
      _addMessage('user', 'Generate QR for SIT 412');

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() => _orbState = _OrbState.success);
        _addMessage(
          'erendel',
          'QR session generated for SIT 412 — Mobile Application Development. '
              'Session ID: SIT412-20240620-A3F7. Valid for 20 minutes.',
        );

        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          setState(() => _orbState = _OrbState.idle);
        });
      });
    });
  }

  void _stopListening() {
    setState(() => _orbState = _OrbState.idle);
    _waveCtrl.stop();
  }

  void _runCommand(String cmd) {
    if (_orbState != _OrbState.idle) return;
    setState(() => _orbState = _OrbState.processing);
    _addMessage('user', cmd);

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _orbState = _OrbState.success);
      _addMessage('erendel', _responseFor(cmd));

      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() => _orbState = _OrbState.idle);
      });
    });
  }

  String _responseFor(String cmd) {
    if (cmd.contains('QR')) {
      return 'QR session generated. Session active and ready for scanning.';
    }
    if (cmd.contains('attendance')) {
      return 'SIT 412 attendance this week: 84% average across 3 sessions.';
    }
    if (cmd.contains('at-risk')) {
      return '3 students are currently at risk: Bih Vanessa (52%), Tabi Collins (58%), Fobi Sandra (61%).';
    }
    if (cmd.contains('report')) {
      return 'Attendance report generated. Ready to export as PDF or Excel.';
    }
    return 'Command received. Task completed successfully.';
  }

  // ── Build ──────────────────────────────────────────────────────────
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
                children: [
                  // Left — command reference
                  _buildCommandPanel(),
                  const VerticalDivider(color: AppColors.border, width: 1),

                  // Centre — orb + transcript
                  Expanded(child: _buildCentrePanel()),

                  const VerticalDivider(color: AppColors.border, width: 1),

                  // Right — last response
                  _buildResponsePanel(),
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
      child: Row(
        children: [
          const Text(
            'Erendel AI',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          _OrbStatusBadge(state: _orbState),
        ],
      ),
    );
  }

  // ── Left: command reference panel ─────────────────────────────────
  Widget _buildCommandPanel() {
    const studentCmds = [
      'Check my attendance',
      'What courses am I enrolled in',
      'Show my attendance for SIT 412',
      'Am I at risk of failing',
      'When is my next class',
    ];
    const lecturerCmds = [
      'Generate QR for SIT 412',
      'Show attendance for SIT 412',
      'List at-risk students',
      'Generate attendance report',
      'End current session',
      'How many students are present',
    ];

    return SizedBox(
      width: 240,
      child: Container(
        color: AppColors.surface,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Voice Commands',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _CommandSection(
                title: 'Student Commands',
                icon: Icons.school_rounded,
                color: AppColors.secondary,
                commands: studentCmds,
                onTap: _runCommand,
              ),
              const SizedBox(height: 20),
              _CommandSection(
                title: 'Lecturer Commands',
                icon: Icons.person_rounded,
                color: AppColors.primary,
                commands: lecturerCmds,
                onTap: _runCommand,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Centre: orb + waveform + transcript ───────────────────────────
  Widget _buildCentrePanel() {
    return Column(
      children: [
        // Orb section
        Expanded(
          flex: 2,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Orb
                GestureDetector(
                  onTap: _activateOrb,
                  child: _OrbWidget(
                    state: _orbState,
                    pulseAnim: _pulseAnim,
                    ringAnim: _ringAnim,
                  ),
                ),
                const SizedBox(height: 24),

                // Label
                Text(
                  _orbLabel,
                  style: TextStyle(
                    color: _orbLabelColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tap the orb to activate voice input',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 24),

                // Waveform
                if (_orbState == _OrbState.listening)
                  _WaveformBar(index: _waveIndex),
              ],
            ),
          ),
        ),

        const Divider(color: AppColors.border, height: 1),

        // Transcript
        Expanded(
          flex: 3,
          child: _TranscriptView(messages: _transcript),
        ),
      ],
    );
  }

  String get _orbLabel {
    switch (_orbState) {
      case _OrbState.idle:
        return 'READY';
      case _OrbState.listening:
        return 'LISTENING…';
      case _OrbState.processing:
        return 'PROCESSING…';
      case _OrbState.success:
        return 'DONE';
    }
  }

  Color get _orbLabelColor {
    switch (_orbState) {
      case _OrbState.idle:
        return AppColors.textSecondary;
      case _OrbState.listening:
        return AppColors.primary;
      case _OrbState.processing:
        return AppColors.secondary;
      case _OrbState.success:
        return AppColors.success;
    }
  }

  // ── Right: last response panel ─────────────────────────────────────
  Widget _buildResponsePanel() {
    final last = _transcript.lastWhere(
      (m) => m['role'] == 'erendel',
      orElse: () => {'text': '', 'time': ''},
    );

    return SizedBox(
      width: 260,
      child: Container(
        color: AppColors.surface,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Last Response',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (last['text']!.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.mic_rounded,
                            color: AppColors.primary, size: 14),
                        const SizedBox(width: 6),
                        const Text(
                          'Erendel',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          last['time'] as String,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontFamily: 'JetBrainsMono',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      last['text'] as String,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

            const Spacer(),

            // Capability hints
            const Text(
              'CAPABILITIES',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 10),
            ...[
              'Generate & manage QR sessions',
              'Real-time attendance queries',
              'At-risk student alerts',
              'Report generation',
              'Course & student lookup',
            ].map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.success, size: 13),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          c,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

// ── Orb state enum ─────────────────────────────────────────────────────────
enum _OrbState { idle, listening, processing, success }

// ── Orb widget ─────────────────────────────────────────────────────────────
class _OrbWidget extends StatelessWidget {
  final _OrbState state;
  final Animation<double> pulseAnim;
  final Animation<double> ringAnim;

  const _OrbWidget({
    required this.state,
    required this.pulseAnim,
    required this.ringAnim,
  });

  Color get _orbColor {
    switch (state) {
      case _OrbState.idle:
        return AppColors.surface;
      case _OrbState.listening:
        return AppColors.primary.withOpacity(0.15);
      case _OrbState.processing:
        return AppColors.secondary.withOpacity(0.15);
      case _OrbState.success:
        return AppColors.success.withOpacity(0.15);
    }
  }

  Color get _borderColor {
    switch (state) {
      case _OrbState.idle:
        return AppColors.border;
      case _OrbState.listening:
        return AppColors.primary;
      case _OrbState.processing:
        return AppColors.secondary;
      case _OrbState.success:
        return AppColors.success;
    }
  }

  IconData get _icon {
    switch (state) {
      case _OrbState.idle:
        return Icons.mic_none_rounded;
      case _OrbState.listening:
        return Icons.mic_rounded;
      case _OrbState.processing:
        return Icons.sync_rounded;
      case _OrbState.success:
        return Icons.check_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([pulseAnim, ringAnim]),
      builder: (context, _) {
        return SizedBox(
          width: 180,
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Expanding rings (listening only)
              if (state == _OrbState.listening) ...[
                _ExpandingRing(
                    progress: ringAnim.value, color: AppColors.primary),
                _ExpandingRing(
                    progress: (ringAnim.value + 0.33) % 1.0,
                    color: AppColors.primary),
                _ExpandingRing(
                    progress: (ringAnim.value + 0.66) % 1.0,
                    color: AppColors.primary),
              ],

              // Processing spinning ring
              if (state == _OrbState.processing)
                Transform.rotate(
                  angle: ringAnim.value * 2 * math.pi,
                  child: CustomPaint(
                    size: const Size(160, 160),
                    painter: _SpinRingPainter(AppColors.secondary),
                  ),
                ),

              // Orb body
              Transform.scale(
                scale: state == _OrbState.listening ? pulseAnim.value : 1.0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: _orbColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: _borderColor, width: 2.5),
                    boxShadow: state != _OrbState.idle
                        ? [
                            BoxShadow(
                              color: _borderColor.withOpacity(0.4),
                              blurRadius: 30,
                              spreadRadius: 5,
                            )
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Icon(
                      _icon,
                      color: state == _OrbState.idle
                          ? AppColors.textSecondary
                          : _borderColor,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Expanding ring ─────────────────────────────────────────────────────────
class _ExpandingRing extends StatelessWidget {
  final double progress;
  final Color color;

  const _ExpandingRing({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    final size = 120 + progress * 60;
    return Opacity(
      opacity: (1 - progress).clamp(0.0, 1.0),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 1.5),
        ),
      ),
    );
  }
}

// ── Spin ring painter ──────────────────────────────────────────────────────
class _SpinRingPainter extends CustomPainter {
  final Color color;
  const _SpinRingPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      0,
      math.pi * 1.5,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_SpinRingPainter old) => old.color != color;
}

// ── Waveform ───────────────────────────────────────────────────────────────
class _WaveformBar extends StatelessWidget {
  final int index;
  const _WaveformBar({required this.index});

  @override
  Widget build(BuildContext context) {
    final rng = math.Random(index);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(24, (i) {
        final h = 6.0 + rng.nextDouble() * 28;
        return Container(
          width: 3,
          height: h,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.7),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

// ── Orb status badge ───────────────────────────────────────────────────────
class _OrbStatusBadge extends StatelessWidget {
  final _OrbState state;
  const _OrbStatusBadge({required this.state});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (state) {
      case _OrbState.idle:
        color = AppColors.success;
        label = 'Ready';
        break;
      case _OrbState.listening:
        color = AppColors.primary;
        label = 'Listening';
        break;
      case _OrbState.processing:
        color = AppColors.secondary;
        label = 'Processing';
        break;
      case _OrbState.success:
        color = AppColors.success;
        label = 'Done';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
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
    );
  }
}

// ── Transcript view ────────────────────────────────────────────────────────
class _TranscriptView extends StatelessWidget {
  final List<Map<String, dynamic>> messages;
  const _TranscriptView({required this.messages});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Row(
            children: [
              const Text(
                'Conversation',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${messages.length} messages',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            itemCount: messages.length,
            itemBuilder: (context, i) {
              final m = messages[i];
              final isUser = m['role'] == 'user';
              return _BubbleRow(
                text: m['text'] as String,
                time: m['time'] as String,
                isUser: isUser,
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Chat bubble ────────────────────────────────────────────────────────────
class _BubbleRow extends StatelessWidget {
  final String text;
  final String time;
  final bool isUser;

  const _BubbleRow(
      {required this.text, required this.time, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withOpacity(0.4)),
              ),
              child: const Center(
                child:
                    Icon(Icons.mic_rounded, color: AppColors.primary, size: 14),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isUser
                        ? AppColors.primary.withOpacity(0.15)
                        : AppColors.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(14),
                      topRight: const Radius.circular(14),
                      bottomLeft: Radius.circular(isUser ? 14 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 14),
                    ),
                    border: Border.all(
                      color: isUser
                          ? AppColors.primary.withOpacity(0.3)
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    text,
                    style: TextStyle(
                      color: isUser ? AppColors.primary : AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ],
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// ── Command section ────────────────────────────────────────────────────────
class _CommandSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> commands;
  final ValueChanged<String> onTap;

  const _CommandSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.commands,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...commands.map((c) => GestureDetector(
              onTap: () => onTap(c),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.play_arrow_rounded, color: color, size: 13),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '"$c"',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
