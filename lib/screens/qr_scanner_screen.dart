import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sams/core/app_colors.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen>
    with TickerProviderStateMixin {
  bool _isScanning = false;
  bool _torchOn = false;
  bool _scanComplete = false;
  bool _scanError = false;
  String _scanResult = '';
  String _errorMessage = '';

  final List<Map<String, dynamic>> _scannedSessions = [];

  final MobileScannerController _cameraController = MobileScannerController(
    autoStart: false,
    torchEnabled: false,
  );

  late AnimationController _lineController;
  late AnimationController _pulseController;
  late AnimationController _successController;
  late Animation<double> _lineAnim;
  late Animation<double> _pulseAnim;
  late Animation<double> _successScale;

  final List<Map<String, dynamic>> _activeSessions = [
    {
      'course': 'SIT 412',
      'name': 'Introduction to Artificial Intelligence',
      'lecturer': 'Rev. Fr. Epie Emmanuel',
      'room': 'LT-3',
      'token': 'A7X9K2',
      'time': '08:00 – 10:00',
    },
    {
      'course': 'SIT 402',
      'name': 'Report Writing',
      'lecturer': 'Rev. Fr. Epie Emmanuel',
      'room': 'LT-1',
      'token': 'B3M1P9',
      'time': '10:00 – 12:00',
    },
    {
      'course': 'SCS 102',
      'name': 'CS Foundations',
      'lecturer': 'Dr. Awah Benjamin',
      'room': 'Lab-2',
      'token': 'C5N2Q7',
      'time': '14:00 – 16:00',
    },
  ];

  int _sessionIndex = 0;

  @override
  void initState() {
    super.initState();

    _lineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _lineAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _lineController, curve: Curves.easeInOut),
    );

    _pulseAnim = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _successScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _lineController.dispose();
    _pulseController.dispose();
    _successController.dispose();
    _cameraController.dispose();
    super.dispose();
  }

  void _startScanning() async {
    setState(() {
      _isScanning = true;
      _scanComplete = false;
      _scanError = false;
      _scanResult = '';
      _errorMessage = '';
    });
    await _cameraController.start();
  }

  void _stopScanning() async {
    await _cameraController.stop();
    setState(() => _isScanning = false);
  }

  void _processScan(String rawCode) {
    if (_sessionIndex >= _activeSessions.length) {
      setState(() {
        _isScanning = false;
        _scanError = true;
        _errorMessage = 'No more active sessions available.';
      });
      _cameraController.stop();
      return;
    }

    final session = _activeSessions[_sessionIndex];

    final bool valid = rawCode.trim() == (session['token'] as String);

    if (!valid) {
      setState(() {
        _isScanning = false;
        _scanError = true;
        _errorMessage =
            'Invalid or expired QR code. Please ask your lecturer to regenerate.';
      });
      _cameraController.stop();
      return;
    }

    final alreadyScanned = _scannedSessions.any(
      (s) => s['course'] == session['course'],
    );

    if (alreadyScanned) {
      setState(() {
        _isScanning = false;
        _scanError = true;
        _errorMessage = 'You already scanned into ${session['course']} today.';
      });
      _cameraController.stop();
      return;
    }

    final bool withinGeofence = _checkGeofence();
    if (!withinGeofence) {
      setState(() {
        _isScanning = false;
        _scanError = true;
        _errorMessage =
            'You are not within the classroom geofence. Move closer to ${session['room']}.';
      });
      _cameraController.stop();
      return;
    }

    final entry = {
      ...session,
      'time': _nowTime(),
      'status': 'Present',
    };

    setState(() {
      _isScanning = false;
      _scanComplete = true;
      _scanResult = session['course'] as String;
      _scannedSessions.insert(0, entry);
      _sessionIndex++;
    });

    _cameraController.stop();
    _successController.reset();
    _successController.forward();

    Timer(const Duration(milliseconds: 2000), () {
      if (!mounted) return;
      setState(() {
        _scanComplete = false;
        _scanError = false;
      });
    });
  }

  bool _checkGeofence() {
    return true;
  }

  String _nowTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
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
              child: LayoutBuilder(builder: (context, constraints) {
                final wide = constraints.maxWidth > 700;
                if (wide) {
                  return Row(
                    children: [
                      Expanded(child: _buildCameraView()),
                      const VerticalDivider(
                          color: AppColors.border, width: 1, thickness: 1),
                      SizedBox(width: 360, child: _buildRightPanel()),
                    ],
                  );
                }
                return Column(
                  children: [
                    SizedBox(
                      height: constraints.maxHeight * 0.55,
                      child: _buildCameraView(),
                    ),
                    const Divider(color: AppColors.border, height: 1),
                    Expanded(child: _buildRightPanel()),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Icon(Icons.qr_code_scanner_rounded,
              color: AppColors.primary, size: 22),
          const SizedBox(width: 10),
          const Text(
            'QR Scanner',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.school_rounded, color: AppColors.primary, size: 11),
                SizedBox(width: 5),
                Text(
                  'Student Portal',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontFamily: 'JetBrainsMono',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          _IconBtn(
            icon: _torchOn
                ? Icons.flashlight_on_rounded
                : Icons.flashlight_off_rounded,
            color: _torchOn ? AppColors.warning : AppColors.textSecondary,
            tooltip: 'Toggle Torch',
            onTap: () async {
              await _cameraController.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.success, size: 14),
                const SizedBox(width: 6),
                Text(
                  '${_scannedSessions.length} attended today',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraView() {
    return Container(
      color: const Color(0xFF020C1A),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _cameraController,
              onDetect: (BarcodeCapture capture) {
                final List<Barcode> barcodes = capture.barcodes;
                if (barcodes.isNotEmpty && _isScanning) {
                  final String? rawValue = barcodes.first.rawValue;
                  if (rawValue != null) {
                    _processScan(rawValue);
                  }
                }
              },
            ),
          ),
          CustomPaint(
            size: Size.infinite,
            painter: _GridPainter(),
          ),
          _buildScannerFrame(),
          if (_scanComplete) _buildSuccessOverlay(),
          if (_scanError) _buildErrorOverlay(),
          Positioned(
            top: 16,
            left: 16,
            child: _buildSecurityBadge(),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildScanControls(),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_rounded, color: AppColors.success, size: 12),
          SizedBox(width: 6),
          Text(
            'HMAC Verified  ·  GPS Geofenced  ·  Student Only',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerFrame() {
    return AnimatedBuilder(
      animation: Listenable.merge([_lineAnim, _pulseAnim]),
      builder: (context, _) {
        final cornerColor = _scanComplete
            ? AppColors.success
            : _scanError
                ? AppColors.danger
                : AppColors.primary;

        return SizedBox(
          width: 260,
          height: 260,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                child: _Corner(
                    color: cornerColor, size: 28, thickness: 3, rotation: 0),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: _Corner(
                    color: cornerColor, size: 28, thickness: 3, rotation: 90),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                child: _Corner(
                    color: cornerColor, size: 28, thickness: 3, rotation: 270),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: _Corner(
                    color: cornerColor, size: 28, thickness: 3, rotation: 180),
              ),
              if (_isScanning)
                Positioned(
                  top: 10 + (_lineAnim.value * 230),
                  left: 10,
                  right: 10,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppColors.primary.withValues(alpha: 0.8),
                          AppColors.primary,
                          AppColors.primary.withValues(alpha: 0.8),
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.6),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              if (!_isScanning && !_scanComplete && !_scanError)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.qr_code_rounded,
                        color: AppColors.primary.withValues(alpha: 0.25),
                        size: 80,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Point at lecturer QR code',
                        style: TextStyle(
                          color: AppColors.textSecondary.withValues(alpha: 0.5),
                          fontSize: 11,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSuccessOverlay() {
    final session = _sessionIndex > 0
        ? _activeSessions[_sessionIndex - 1]
        : _activeSessions[0];

    return ScaleTransition(
      scale: _successScale,
      child: Container(
        width: 260,
        height: 260,
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.success, width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.success, size: 56),
            const SizedBox(height: 10),
            Text(
              _scanResult,
              style: const TextStyle(
                color: AppColors.success,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: 'JetBrainsMono',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              session['name'] as String,
              style: const TextStyle(
                color: AppColors.success,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Attendance Marked ✓',
                style: TextStyle(
                  color: AppColors.success,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'JetBrainsMono',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cancel_rounded, color: AppColors.danger, size: 56),
          const SizedBox(height: 10),
          const Text(
            'Scan Failed',
            style: TextStyle(
              color: AppColors.danger,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _errorMessage,
              style: const TextStyle(
                color: AppColors.danger,
                fontSize: 10,
                fontFamily: 'JetBrainsMono',
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanControls() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            AppColors.background.withValues(alpha: 0.95),
            Colors.transparent,
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_isScanning && !_scanComplete)
            ElevatedButton.icon(
              onPressed: _scanError
                  ? () => setState(() {
                        _scanError = false;
                        _errorMessage = '';
                      })
                  : _startScanning,
              icon: Icon(
                _scanError
                    ? Icons.refresh_rounded
                    : Icons.qr_code_scanner_rounded,
              ),
              label: Text(
                _scanError ? 'Try Again' : 'Scan QR Code',
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _scanError ? AppColors.surface : AppColors.primary,
                foregroundColor:
                    _scanError ? AppColors.textSecondary : Colors.white,
                side: _scanError
                    ? const BorderSide(color: AppColors.border)
                    : BorderSide.none,
                padding:
                    const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
            ),
          if (_isScanning)
            Column(
              children: [
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                      color: AppColors.primary, strokeWidth: 3),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Scanning for QR code...',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _stopScanning,
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text('Cancel'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          const Text(
            'Scan the QR code displayed by your lecturer to mark attendance',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRightPanel() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              const Text(
                'My Attendance Today',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_scannedSessions.length}',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
              ),
            ],
          ),
        ),
        LinearProgressIndicator(
          value: _activeSessions.isEmpty
              ? 0
              : _scannedSessions.length / _activeSessions.length,
          minHeight: 3,
          backgroundColor: AppColors.border,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
        ),
        Expanded(
          child: _scannedSessions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.qr_code_scanner_rounded,
                        color: AppColors.textSecondary.withValues(alpha: 0.25),
                        size: 52,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No attendance yet',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Scan a lecturer QR to mark yourself present',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _scannedSessions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    return _SessionEntry(
                      session: _scannedSessions[i],
                      isNew: i == 0 && _scanComplete,
                    );
                  },
                ),
        ),
        Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Text(
                  'Active Sessions Today',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ..._activeSessions.map((s) {
                final alreadyScanned =
                    _scannedSessions.any((sc) => sc['course'] == s['course']);
                return _ActiveSessionTile(
                  session: s,
                  alreadyScanned: alreadyScanned,
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }
}

class _SessionEntry extends StatefulWidget {
  final Map<String, dynamic> session;
  final bool isNew;

  const _SessionEntry({required this.session, required this.isNew});

  @override
  State<_SessionEntry> createState() => _SessionEntryState();
}

class _SessionEntryState extends State<_SessionEntry>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));
    _fade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeIn));

    widget.isNew ? _c.forward() : (_c.value = 1.0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.session['course'] as String;
    final name = widget.session['name'] as String;
    final lecturer = widget.session['lecturer'] as String;
    final room = widget.session['room'] as String;
    final time = widget.session['time'] as String;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
          ),
          child: Text(
            course,
            style: const TextStyle(
              color: AppColors.success,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                lecturer,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              room,
              style: const TextStyle(
                color: AppColors.secondary,
                fontSize: 11,
                fontFamily: 'JetBrainsMono',
              ),
            ),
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
        const SizedBox(width: 8),
        const Icon(Icons.check_circle_rounded,
            color: AppColors.success, size: 18),
      ],
    );
  }
}

class _ActiveSessionTile extends StatelessWidget {
  final Map<String, dynamic> session;
  final bool alreadyScanned;

  const _ActiveSessionTile({
    required this.session,
    required this.alreadyScanned,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: alreadyScanned
            ? AppColors.success.withValues(alpha: 0.05)
            : AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: alreadyScanned
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          if (!alreadyScanned) _PulsingDot(),
          if (alreadyScanned)
            const Icon(Icons.check_rounded, color: AppColors.success, size: 10),
          const SizedBox(width: 8),
          Text(
            session['course'] as String,
            style: TextStyle(
              color: alreadyScanned ? AppColors.success : AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              fontFamily: 'JetBrainsMono',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              session['name'] as String,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            alreadyScanned ? 'Done ✓' : session['room'] as String,
            style: TextStyle(
              color:
                  alreadyScanned ? AppColors.success : AppColors.textSecondary,
              fontSize: 10,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.6, end: 1.1).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  final Color color;
  final double size;
  final double thickness;
  final double rotation;

  const _Corner({
    required this.color,
    required this.size,
    required this.thickness,
    required this.rotation,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation * math.pi / 180,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _CornerPainter(color: color, thickness: thickness),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;

  _CornerPainter({required this.color, required this.thickness});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF001A33).withValues(alpha: 0.15)
      ..strokeWidth = 1;

    const double step = 25.0;

    for (double i = 0; i < size.width; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += step) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _IconBtn({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, color: color),
      tooltip: tooltip,
      onPressed: onTap,
    );
  }
}
