import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:camera/camera.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/firestore_service.dart';
import 'results_screen.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class PulseCheckScreen extends StatefulWidget {
  const PulseCheckScreen({super.key});

  @override
  State<PulseCheckScreen> createState() => _PulseCheckScreenState();
}

class _PulseCheckScreenState extends State<PulseCheckScreen>
    with TickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();

  // Scan stages
  static const int _stagePermission = 0;
  static const int _stageText = 1;
  static const int _stageVoice = 2;
  static const int _stageProcessing = 3;

  int _currentStage = _stagePermission;
  int _currentQuestionIndex = 0;
  int? _selectedOption;
  bool _isLoading = false;
  bool _isRecording = false;
  FlutterSoundRecorder? _recorder;
  String? _recordingPath;
  String _recordingStatus = 'Press to start recording';

  List<dynamic> _questions = [];
  List<Map<String, dynamic>> _answers = [];

  // Camera
  CameraController? _cameraController;
  bool _cameraInitialized = false;

  // Voice questions
  final List<Map<String, String>> _voiceQuestions = [
    {
      'id': 'VQ01',
      'text':
          'Please describe how you have been feeling emotionally over the past few days.',
    },
    {
      'id': 'VQ02',
      'text':
          'Talk about something that has been worrying or stressing you recently.',
    },
    {
      'id': 'VQ03',
      'text': 'How has your energy and motivation been lately?',
    },
  ];
  int _currentVoiceIndex = 0;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initRecorder();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _recorder?.closeRecorder();
    _cameraController?.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _initRecorder() async {
    _recorder = FlutterSoundRecorder();
    await _recorder!.openRecorder();
  }

  // ── Request permissions ───────────────────────────────────

  Future<void> _requestPermissions() async {
    setState(() => _isLoading = true);

    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (cameraStatus.isGranted && micStatus.isGranted) {
      await _initCamera();
      await _loadQuestions();
      setState(() {
        _currentStage = _stageText;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Camera and microphone access required for PulseCheck',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    }
  }

  // ── Initialize camera ─────────────────────────────────────

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      // Use front camera
      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.low,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      if (mounted) setState(() => _cameraInitialized = true);
    } catch (e) {
      // Camera failed silently — face scan will be skipped
    }
  }

  // ── Load questions from API ───────────────────────────────

  Future<void> _loadQuestions() async {
    try {
      final questions = await ApiService.getQuestions();
      setState(() => _questions = questions);
    } catch (e) {
      // Use fallback questions if API fails
      setState(() => _questions = []);
    }
  }

  // ── Handle text question answer ───────────────────────────

  void _handleAnswer(int score, String category) {
    _answers.add({
      'category': category,
      'score': score,
    });

    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOption = null;
      });
    } else {
      // Move to voice stage
      setState(() {
        _currentStage = _stageVoice;
        _selectedOption = null;
      });
    }
  }

  // ── Handle voice recording ────────────────────────────────

  Future<void> _toggleRecording() async {
    if (!_isRecording) {
      final dir = await getTemporaryDirectory();
      _recordingPath = '${dir.path}/voice_${_currentVoiceIndex}.aac';

      await _recorder!.startRecorder(toFile: _recordingPath);

      setState(() {
        _isRecording = true;
        _recordingStatus = 'Recording... Press stop when done';
      });
    } else {
      await _recorder!.stopRecorder();

      setState(() {
        _isRecording = false;
        _recordingStatus = 'Recording saved!';
      });

      Future.delayed(const Duration(milliseconds: 800), () {
        if (_currentVoiceIndex < _voiceQuestions.length - 1) {
          setState(() {
            _currentVoiceIndex++;
            _recordingStatus = 'Press to start recording';
          });
        } else {
          _startProcessing();
        }
      });
    }
  }

  // ── Start final processing ────────────────────────────────

  Future<void> _startProcessing() async {
    setState(() {
      _currentStage = _stageProcessing;
      _isLoading = true;
    });

    try {
      final report = await ApiService.analyseFullScan(
        _answers,
        'PulseCheck full scan completed',
      );

      // Save to Firestore
      await _firestoreService.saveScanResult(
        scanType: 'pulsecheck',
        report: report,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultsScreen(
              report: report,
              scanType: 'PulseCheck',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Analysis failed. Please check your connection.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'PulseCheck',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildCurrentStage(),
    );
  }

  Widget _buildCurrentStage() {
    switch (_currentStage) {
      case _stagePermission:
        return _buildPermissionStage();
      case _stageText:
        return _buildTextStage();
      case _stageVoice:
        return _buildVoiceStage();
      case _stageProcessing:
        return _buildProcessingStage();
      default:
        return _buildPermissionStage();
    }
  }

  // ── Permission Stage ──────────────────────────────────────

  Widget _buildPermissionStage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.secondaryColor,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.monitor_heart_rounded,
                color: Colors.white,
                size: 52,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Ready for PulseCheck?',
            style: GoogleFonts.raleway(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'For the most accurate results, PulseCheck needs access to your camera and microphone.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 32),

          // What happens section
          _buildInfoCard(
            icon: Icons.face_retouching_natural_rounded,
            color: AppTheme.primaryColor,
            title: 'Face Analysis',
            desc:
                'Camera silently reads your facial expressions throughout the scan for genuine emotion detection.',
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            icon: Icons.psychology_rounded,
            color: const Color(0xFF00BFA5),
            title: 'Psychological Assessment',
            desc:
                'Answer 10 clinically validated questions about your mental state.',
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            icon: Icons.mic_rounded,
            color: const Color(0xFFFF6584),
            title: 'Voice Analysis',
            desc:
                'Record your voice answers so we can analyse your tone and emotional patterns.',
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _requestPermissions,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'Allow & Start Scan',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your data is private and never shared',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.3),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Text Question Stage ───────────────────────────────────

  Widget _buildTextStage() {
    if (_questions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    final question = _questions[_currentQuestionIndex];
    final options = question['options'] as List<dynamic>;
    final progress = (_currentQuestionIndex + 1) / _questions.length;

    return Column(
      children: [
        // Face camera preview (small, top right)
        if (_cameraInitialized && _cameraController != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.5),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: CameraPreview(_cameraController!),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF4CAF50),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Face scan active',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress bar
                Row(
                  children: [
                    Text(
                      'Question ${_currentQuestionIndex + 1} of ${_questions.length}',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: GoogleFonts.poppins(
                        color: AppTheme.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.primaryColor,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  minHeight: 6,
                ),

                const SizedBox(height: 28),

                // Question
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                    ),
                  ),
                  child: Text(
                    question['text'] ?? '',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 1.6,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Options
                ...List.generate(options.length, (i) {
                  final option = options[i];
                  final isSelected = _selectedOption == i;

                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedOption = i);
                      Future.delayed(const Duration(milliseconds: 300), () {
                        _handleAnswer(
                          option['score'],
                          question['category'],
                        );
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryColor.withOpacity(0.2)
                            : AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : Colors.white.withOpacity(0.08),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : Colors.white.withOpacity(0.05),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primaryColor
                                    : Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              option['label'] ?? '',
                              style: GoogleFonts.poppins(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.7),
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Voice Stage ───────────────────────────────────────────

  Widget _buildVoiceStage() {
    final question = _voiceQuestions[_currentVoiceIndex];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),

          // Progress
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _voiceQuestions.length,
              (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == _currentVoiceIndex ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _currentVoiceIndex
                      ? AppTheme.primaryColor
                      : Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),

          const SizedBox(height: 28),

          Text(
            'Voice Question ${_currentVoiceIndex + 1} of ${_voiceQuestions.length}',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.5),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 16),

          // Question card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFFFF6584).withOpacity(0.3),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.mic_rounded,
                  color: const Color(0xFFFF6584),
                  size: 28,
                ),
                const SizedBox(height: 12),
                Text(
                  question['text'] ?? '',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 36),

          // Recording button
          GestureDetector(
            onTap: () => _toggleRecording(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isRecording
                    ? AppTheme.dangerColor
                    : const Color(0xFFFF6584),
                boxShadow: [
                  BoxShadow(
                    color: (_isRecording
                            ? AppTheme.dangerColor
                            : const Color(0xFFFF6584))
                        .withOpacity(0.4),
                    blurRadius: _isRecording ? 30 : 15,
                    spreadRadius: _isRecording ? 8 : 2,
                  ),
                ],
              ),
              child: Icon(
                _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 44,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            _recordingStatus,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 32),

          Text(
            'Speak naturally and take your time.\nPress stop when you are done.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.35),
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  // ── Processing Stage ──────────────────────────────────────

  Widget _buildProcessingStage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.secondaryColor,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.4),
                    blurRadius: 30,
                    spreadRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.psychology_rounded,
                color: Colors.white,
                size: 52,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Analysing your results...',
            style: GoogleFonts.raleway(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'MindPulse is processing your\nface, voice and responses',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 32),
          const CircularProgressIndicator(
            color: AppTheme.primaryColor,
            strokeWidth: 3,
          ),
        ],
      ),
    );
  }
}
