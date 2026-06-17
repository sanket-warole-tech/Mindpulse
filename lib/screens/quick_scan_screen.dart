import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/firestore_service.dart';
import 'results_screen.dart';

class QuickScanScreen extends StatefulWidget {
  const QuickScanScreen({super.key});

  @override
  State<QuickScanScreen> createState() => _QuickScanScreenState();
}

class _QuickScanScreenState extends State<QuickScanScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  static const int _stageSelect = 0;
  static const int _stageQuestions = 1;
  static const int _stageProcessing = 2;

  int _currentStage = _stageSelect;
  int _currentQuestionIndex = 0;
  int? _selectedOption;
  bool _isLoading = false;
  String _selectedCategory = '';

  List<dynamic> _questions = [];
  List<Map<String, dynamic>> _answers = [];

  final List<Map<String, dynamic>> _categories = [
    {
      'id': 'depression',
      'label': 'Depression Check',
      'icon': Icons.sentiment_very_dissatisfied_rounded,
      'color': Color(0xFF6C63FF),
      'desc': 'Assess signs of low mood and depression',
    },
    {
      'id': 'anxiety',
      'label': 'Anxiety Check',
      'icon': Icons.air_rounded,
      'color': Color(0xFF00BFA5),
      'desc': 'Measure your anxiety and worry levels',
    },
    {
      'id': 'stress',
      'label': 'Stress Check',
      'icon': Icons.bolt_rounded,
      'color': Color(0xFFFF6584),
      'desc': 'Evaluate your current stress levels',
    },
  ];

  Future<void> _selectCategory(String category) async {
    setState(() {
      _selectedCategory = category;
      _isLoading = true;
    });

    try {
      final questions = await ApiService.getQuestionsByCategory(category);
      setState(() {
        _questions = questions;
        _currentStage = _stageQuestions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not connect to server. Please try again.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppTheme.dangerColor,
          ),
        );
      }
    }
  }

  void _handleAnswer(int score, String category) {
    _answers.add({'category': category, 'score': score});

    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedOption = null;
      });
    } else {
      _startProcessing();
    }
  }

  Future<void> _startProcessing() async {
    setState(() {
      _currentStage = _stageProcessing;
      _isLoading = true;
    });

    try {
      final report = await ApiService.analyseText(
        _answers,
        'Quick scan for $_selectedCategory',
      );

      await _firestoreService.saveScanResult(
        scanType: 'quick_$_selectedCategory',
        report: report,
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ResultsScreen(
              report: report,
              scanType: 'Quick Scan',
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
          'Quick Scan',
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
      case _stageSelect:
        return _buildSelectStage();
      case _stageQuestions:
        return _buildQuestionsStage();
      case _stageProcessing:
        return _buildProcessingStage();
      default:
        return _buildSelectStage();
    }
  }

  // ── Category Selection Stage ──────────────────────────────

  Widget _buildSelectStage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            'What would you like\nto check today?',
            style: GoogleFonts.raleway(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Quick Scan uses only psychological questions.\nNo camera or microphone needed.',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.5),
              fontSize: 13,
              height: 1.5,
            ),
          ),

          // Note about accuracy
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.mildColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.mildColor.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppTheme.mildColor,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'For the most accurate results, use PulseCheck which includes face and voice analysis.',
                    style: GoogleFonts.poppins(
                      color: AppTheme.mildColor,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Text(
            'Select a category',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 16),

          // Category cards
          ..._categories.map((category) {
            final color = category['color'] as Color;
            return GestureDetector(
              onTap: _isLoading ? null : () => _selectCategory(category['id']),
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: color.withOpacity(0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        category['icon'] as IconData,
                        color: color,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category['label'],
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            category['desc'],
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isLoading && _selectedCategory == category['id'])
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: color,
                          strokeWidth: 2,
                        ),
                      )
                    else
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: color.withOpacity(0.6),
                        size: 16,
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── Questions Stage ───────────────────────────────────────

  Widget _buildQuestionsStage() {
    if (_questions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.primaryColor),
      );
    }

    final question = _questions[_currentQuestionIndex];
    final options = question['options'] as List<dynamic>;
    final progress = (_currentQuestionIndex + 1) / _questions.length;
    final catData = _categories.firstWhere(
      (c) => c['id'] == _selectedCategory,
      orElse: () => _categories[0],
    );
    final color = catData['color'] as Color;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress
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
                  color: color,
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
            valueColor: AlwaysStoppedAnimation<Color>(color),
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),

          const SizedBox(height: 28),

          // Question
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withOpacity(0.2)),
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
                  color:
                      isSelected ? color.withOpacity(0.15) : AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? color : Colors.white.withOpacity(0.08),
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
                        color:
                            isSelected ? color : Colors.white.withOpacity(0.05),
                        border: Border.all(
                          color: isSelected
                              ? color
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
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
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
          const CircularProgressIndicator(
            color: AppTheme.primaryColor,
            strokeWidth: 3,
          ),
          const SizedBox(height: 24),
          Text(
            'Analysing your responses...',
            style: GoogleFonts.raleway(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This will only take a moment',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.5),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
