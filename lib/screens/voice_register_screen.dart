import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:io'
    show
        Directory; // <--- Added this to resolve the 'Directory' class error safely
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/app_colors.dart';

class VoiceRegisterScreen extends StatefulWidget {
  const VoiceRegisterScreen({super.key});

  @override
  State<VoiceRegisterScreen> createState() => _VoiceRegisterScreenState();
}

class _VoiceRegisterScreenState extends State<VoiceRegisterScreen>
    with TickerProviderStateMixin {
  // Biometric Recording Engine
  final AudioRecorder _audioRecorder = AudioRecorder();
  String? _recordedFilePath;

  // Role
  bool _isStudent = true;

  // Form field controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _matriculeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  String _fullName = '';
  String _matricule = '';
  String _email = '';
  String _department = '';
  bool _voiceRecorded = false;

  // Recording state: 0=idle, 1=recording, 2=done
  int _recordingState = 0;

  // Animation controllers
  late AnimationController _orbController;
  late AnimationController _waveController;
  late AnimationController _successController;
  late Animation<double> _orbScale;

  final List<Map<String, dynamic>> _departments = [
    {'label': 'Computer Science', 'value': 'CS'},
    {'label': 'Software Engineering', 'value': 'SE'},
    {'label': 'Information Technology', 'value': 'IT'},
    {'label': 'Business Administration', 'value': 'BA'},
    {'label': 'Law', 'value': 'LAW'},
  ];
  String _selectedDept = 'CS';

  @override
  void initState() {
    super.initState();
    _department = _selectedDept;

    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat();

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _orbScale = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _orbController, curve: Curves.easeInOut),
    );

    // Sync state strings with controllers
    _nameController
        .addListener(() => setState(() => _fullName = _nameController.text));
    _matriculeController.addListener(
        () => setState(() => _matricule = _matriculeController.text));
    _emailController
        .addListener(() => setState(() => _email = _emailController.text));
  }

  @override
  void dispose() {
    _orbController.dispose();
    _waveController.dispose();
    _successController.dispose();
    _nameController.dispose();
    _matriculeController.dispose();
    _emailController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<bool> _requestMicrophonePermission() async {
    if (kIsWeb) {
      // Browsers handle permissions natively inside the recorder initialization
      return true;
    }

    final status = await Permission.microphone.status;
    if (status.isGranted) return true;

    final result = await Permission.microphone.request();
    return result.isGranted;
  }

  // RECORD REAL VOICEPRINT AUDIO
  Future<void> _recordVoicePassword() async {
    final hasPermission = await _requestMicrophonePermission();
    if (!hasPermission) {
      _showErrorSnackBar(
          'Microphone permission is required to save your voiceprint.');
      return;
    }

    try {
      String path = '';

      if (!kIsWeb) {
        final Directory tempDir = await getTemporaryDirectory();
        path = '${tempDir.path}/voice_biometric_profile.wav';
      }

      setState(() => _recordingState = 1);

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );

      // Record for 4 seconds
      await Future.delayed(const Duration(seconds: 4));

      if (!mounted) return;

      final String? finalPath = await _audioRecorder.stop();

      // Ensure path is handled cleanly on Web vs Native
      if (finalPath != null) {
        setState(() {
          _recordedFilePath = finalPath;
          _recordingState = 2;
          _voiceRecorded = true;
        });
        _successController.forward();
      } else {
        throw Exception("Failed to output a valid audio file path");
      }
    } catch (e) {
      setState(() => _recordingState = 0);
      _showErrorSnackBar('Recording failed: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  bool get _canRegister {
    if (_isStudent) {
      return _fullName.isNotEmpty &&
          _matricule.isNotEmpty &&
          _department.isNotEmpty &&
          _voiceRecorded;
    }
    return _fullName.isNotEmpty &&
        _email.isNotEmpty &&
        _department.isNotEmpty &&
        _voiceRecorded;
  }

  Future<void> _submitRegistration() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.pop(context);
    _showSuccessDialog();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.success, width: 2),
              ),
              child: const Icon(Icons.check_rounded,
                  color: AppColors.success, size: 40),
            ),
            const SizedBox(height: 20),
            const Text(
              'Registration Complete',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your account is linked to this device.\nVoice password saved securely.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.go('/login');
                },
                child: const Text('Go to Login'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 800;
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 11,
                        child: _buildLeftPanel(),
                      ),
                      const Spacer(flex: 1),
                      Expanded(
                        flex: 12,
                        child: _buildFormCardPanel(),
                      ),
                    ],
                  );
                }
                return Column(
                  children: [
                    _buildLeftPanel(),
                    const SizedBox(height: 40),
                    _buildFormCardPanel(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeftPanel() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.qr_code_scanner_rounded,
                  color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SAMS',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Powered by Erendel AI - CUIB',
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 32),
        const Text(
          'Voice Registration',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Speak your password three times. Erendel will build your voiceprint.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.8),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 40),
        AnimatedBuilder(
          animation: Listenable.merge([_orbScale, _waveController]),
          builder: (context, _) {
            final isRecording = _recordingState == 1;
            return Stack(
              alignment: Alignment.center,
              children: [
                if (isRecording) ...[
                  _Ring(
                    size: 240 + 60 * _successController.value,
                    color: AppColors.primary.withValues(alpha: 0.08),
                  ),
                  _Ring(
                    size: 220 + 50 * _successController.value,
                    color: AppColors.primary.withValues(alpha: 0.04),
                  ),
                ],
                Transform.scale(
                  scale: isRecording ? _orbScale.value : 1.0,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isRecording
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : _voiceRecorded
                              ? AppColors.success.withValues(alpha: 0.1)
                              : AppColors.surface,
                      border: Border.all(
                        color: isRecording
                            ? AppColors.primary
                            : _voiceRecorded
                                ? AppColors.success
                                : AppColors.border,
                        width: 2,
                      ),
                      boxShadow: isRecording
                          ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                blurRadius: 40,
                                spreadRadius: 4,
                              )
                            ]
                          : [],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.mic_rounded,
                        color: isRecording
                            ? AppColors.primary
                            : _voiceRecorded
                                ? AppColors.success
                                : AppColors.textSecondary,
                        size: 64,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 32),
        if (_recordingState == 1) ...[
          SizedBox(
            height: 40,
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: List.generate(14, (i) {
                    final h = 6.0 +
                        16 *
                            math
                                .sin((_waveController.value * 2 * math.pi) +
                                    i * 0.45)
                                .abs();
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 4,
                      height: h,
                      decoration: BoxDecoration(
                        color: AppColors.primary
                            .withValues(alpha: 0.5 + 0.5 * (h / 22)),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: 220,
          child: ElevatedButton.icon(
            onPressed: _recordingState == 1 ? null : _recordVoicePassword,
            icon: Icon(
              _voiceRecorded ? Icons.refresh_rounded : Icons.mic_rounded,
              size: 18,
            ),
            label: Text(
              _recordingState == 1
                  ? 'Recording...'
                  : _voiceRecorded
                      ? 'Re-record Password'
                      : 'Record voice password',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFormCardPanel() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Role',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<bool>(
                value: _isStudent,
                isExpanded: true,
                dropdownColor: AppColors.surface,
                style:
                    const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary),
                items: const [
                  DropdownMenuItem(value: true, child: Text('Student')),
                  DropdownMenuItem(value: false, child: Text('Lecturer')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _isStudent = v);
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Full Name',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          _buildTextField(
            controller: _nameController,
            hintText: 'Your full name',
          ),
          const SizedBox(height: 20),
          Text(
            _isStudent ? 'Matricule' : 'Email Address',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          _isStudent
              ? _buildTextField(
                  controller: _matriculeController,
                  hintText: 'CUIB/24/1000',
                  fontFamily: 'JetBrainsMono',
                )
              : _buildTextField(
                  controller: _emailController,
                  hintText: 'lecturer@cuib.edu.cm',
                ),
          const SizedBox(height: 20),
          const Text(
            'Department',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedDept,
                isExpanded: true,
                dropdownColor: AppColors.surface,
                style:
                    const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecondary),
                items: _departments.map((d) {
                  return DropdownMenuItem<String>(
                    value: d['value'],
                    child: Text(d['label']),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _selectedDept = v;
                      _department = v;
                    });
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                const Icon(Icons.phone_android_rounded,
                    color: Colors.orange, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This account will be permanently linked to this device.',
                    style: TextStyle(
                      color: AppColors.textPrimary.withValues(alpha: 0.9),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _canRegister ? _submitRegistration : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor:
                    AppColors.primary.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Complete registration',
                style: TextStyle(
                  color: _canRegister ? Colors.white : Colors.white60,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: GestureDetector(
              onTap: () => context.go('/login'),
              child: RichText(
                text: const TextSpan(
                  text: 'Already registered? ',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  children: [
                    TextSpan(
                      text: 'Voice login →',
                      style: TextStyle(
                        color: Colors.orangeAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    String? fontFamily,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: TextFormField(
        controller: controller,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontFamily: fontFamily,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: AppColors.textSecondary.withValues(alpha: 0.5),
            fontFamily: fontFamily,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  final Color color;
  const _Ring({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.5),
      ),
    );
  }
}
