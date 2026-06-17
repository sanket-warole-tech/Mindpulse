import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

class MindGamesScreen extends StatefulWidget {
  const MindGamesScreen({super.key});

  @override
  State<MindGamesScreen> createState() => _MindGamesScreenState();
}

class _MindGamesScreenState extends State<MindGamesScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  final List<Map<String, dynamic>> _games = [
    {
      'id': 'breathing',
      'title': 'Breathing Box',
      'desc': 'Guided breathing exercise to calm your mind instantly',
      'icon': Icons.air_rounded,
      'color': Color(0xFF00BFA5),
      'category': 'Relaxation',
      'duration': '3-5 mins',
      'points': 15,
    },
    {
      'id': 'memory',
      'title': 'Memory Match',
      'desc': 'Flip cards to match pairs and boost your memory',
      'icon': Icons.grid_view_rounded,
      'color': Color(0xFF6C63FF),
      'category': 'Cognitive',
      'duration': '5-10 mins',
      'points': 20,
    },
    {
      'id': 'gratitude',
      'title': 'Gratitude Jar',
      'desc': 'Add things you are grateful for and read past entries',
      'icon': Icons.favorite_rounded,
      'color': Color(0xFFFF6584),
      'category': 'Mindfulness',
      'duration': '5 mins',
      'points': 15,
    },
    {
      'id': 'affirmations',
      'title': 'Daily Affirmations',
      'desc': 'Read and repeat powerful affirmations for positivity',
      'icon': Icons.format_quote_rounded,
      'color': Color(0xFF9C27B0),
      'category': 'Mindfulness',
      'duration': '3 mins',
      'points': 10,
    },
    {
      'id': 'colormood',
      'title': 'Color Mood',
      'desc': 'Pick colors that match your current mood and feelings',
      'icon': Icons.palette_rounded,
      'color': Color(0xFFFFAB40),
      'category': 'Mindfulness',
      'duration': '3 mins',
      'points': 10,
    },
    {
      'id': 'wordSearch',
      'title': 'Positive Words',
      'desc': 'Find hidden positive words to boost your mindset',
      'icon': Icons.search_rounded,
      'color': Color(0xFF4CAF50),
      'category': 'Cognitive',
      'duration': '5-8 mins',
      'points': 20,
    },
    {
      'id': 'bubblepop',
      'title': 'Bubble Pop',
      'desc': 'Pop stress bubbles and release your tension',
      'icon': Icons.bubble_chart_rounded,
      'color': Color(0xFF2196F3),
      'category': 'Relaxation',
      'duration': '3-5 mins',
      'points': 15,
    },
    {
      'id': 'numbercalm',
      'title': 'Number Calm',
      'desc': 'Simple number sequence to calm and focus your mind',
      'icon': Icons.calculate_rounded,
      'color': Color(0xFFFF6B35),
      'category': 'Cognitive',
      'duration': '3-5 mins',
      'points': 15,
    },
    {
      'id': 'schulte',
      'title': 'Schulte Table',
      'desc': 'Find numbers 1-25 in order as fast as possible',
      'icon': Icons.grid_on_rounded,
      'color': Color(0xFFE91E63),
      'category': 'Cognitive',
      'duration': '2-5 mins',
      'points': 25,
    },
  ];

  void _openGame(Map<String, dynamic> game) {
    switch (game['id']) {
      case 'breathing':
        _openBreathingGame(game);
        break;
      case 'memory':
        _openMemoryGame(game);
        break;
      case 'gratitude':
        _openGratitudeJar(game);
        break;
      case 'affirmations':
        _openAffirmations(game);
        break;
      case 'colormood':
        _openColorMood(game);
        break;
      case 'wordSearch':
        _openWordSearch(game);
        break;
      case 'bubblepop':
        _openBubblePop(game);
        break;
      case 'numbercalm':
        _openNumberCalm(game);
        break;
      case 'schulte':
        _openSchulteTable(game);
        break;
      default:
        _showComingSoon(game);
    }
  }

  void _awardPoints(Map<String, dynamic> game) async {
    await _firestoreService.saveDailyBoostProgress(
      taskId: 'game_${game['id']}',
      taskName: game['title'],
      points: game['points'],
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '+${game['points']} Pulse Points earned!',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: AppTheme.positiveColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'MindGames',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.2),
                    AppTheme.secondaryColor.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.games_rounded,
                    color: AppTheme.primaryColor,
                    size: 36,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Play & Feel Better',
                          style: GoogleFonts.raleway(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Games designed to reduce stress and improve mood',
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
            ),

            const SizedBox(height: 24),

            Text(
              'Choose a Game',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 14),

            // Games grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.85,
              ),
              itemCount: _games.length,
              itemBuilder: (context, index) {
                final game = _games[index];
                final color = game['color'] as Color;

                return GestureDetector(
                  onTap: () => _openGame(game),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: color.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            game['icon'] as IconData,
                            color: color,
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          game['title'],
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          game['desc'],
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 10,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '+${game['points']} pts',
                                style: GoogleFonts.poppins(
                                  color: color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.play_arrow_rounded,
                              color: color,
                              size: 20,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Breathing Game ────────────────────────────────────────

  void _openBreathingGame(Map<String, dynamic> game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _BreathingGameScreen(
          onComplete: () => _awardPoints(game),
        ),
      ),
    );
  }

  // ── Memory Game ───────────────────────────────────────────

  void _openMemoryGame(Map<String, dynamic> game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _MemoryGameScreen(
          onComplete: () => _awardPoints(game),
        ),
      ),
    );
  }

  // ── Gratitude Jar ─────────────────────────────────────────

  void _openGratitudeJar(Map<String, dynamic> game) {
    final controller = TextEditingController();
    final List<String> entries = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.favorite_rounded,
                    color: Color(0xFFFF6584),
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Gratitude Jar',
                    style: GoogleFonts.raleway(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: 'I am grateful for...',
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.3),
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (controller.text.isNotEmpty) {
                      setModalState(() {
                        entries.add(controller.text);
                        controller.clear();
                      });
                      _awardPoints(game);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6584),
                  ),
                  child: Text(
                    'Add to Jar',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                ),
              ),
              if (entries.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Added today:',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ...entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.favorite_rounded,
                            color: Color(0xFFFF6584),
                            size: 14,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              e,
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── Affirmations ──────────────────────────────────────────

  void _openAffirmations(Map<String, dynamic> game) {
    final affirmations = [
      'I am worthy of love and respect',
      'I have the power to create change in my life',
      'I am growing and improving every day',
      'I choose peace over worry',
      'I am enough exactly as I am',
      'I deserve happiness and good things',
      'I am resilient and can handle challenges',
      'My feelings are valid and I honor them',
      'I am surrounded by love and support',
      'Today I choose joy and positivity',
    ];

    affirmations.shuffle(Random());

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _AffirmationsScreen(
          affirmations: affirmations,
          onComplete: () => _awardPoints(game),
        ),
      ),
    );
  }

  void _openColorMood(Map<String, dynamic> game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ColorMoodScreen(
          onComplete: () => _awardPoints(game),
        ),
      ),
    );
  }

  void _openWordSearch(Map<String, dynamic> game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _WordSearchScreen(
          onComplete: () => _awardPoints(game),
        ),
      ),
    );
  }

  void _openBubblePop(Map<String, dynamic> game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _BubblePopScreen(
          onComplete: () => _awardPoints(game),
        ),
      ),
    );
  }

  void _openNumberCalm(Map<String, dynamic> game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _NumberCalmScreen(
          onComplete: () => _awardPoints(game),
        ),
      ),
    );
  }

  void _openSchulteTable(Map<String, dynamic> game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SchulteTableScreen(
          onComplete: () => _awardPoints(game),
        ),
      ),
    );
  }

  void _showComingSoon(Map<String, dynamic> game) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${game['title']} coming soon!',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: AppTheme.primaryColor,
      ),
    );
  }
}

// ── Breathing Game Screen ─────────────────────────────────────

class _BreathingGameScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const _BreathingGameScreen({required this.onComplete});

  @override
  State<_BreathingGameScreen> createState() => _BreathingGameScreenState();
}

class _BreathingGameScreenState extends State<_BreathingGameScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  int _phase = 0; // 0=inhale, 1=hold, 2=exhale, 3=rest
  int _cycleCount = 0;
  bool _isRunning = false;
  bool _completed = false;

  final List<String> _phaseLabels = ['Inhale', 'Hold', 'Exhale', 'Rest'];
  final List<int> _phaseDurations = [4, 7, 8, 2]; // seconds
  final List<Color> _phaseColors = [
    Color(0xFF00BFA5),
    Color(0xFF6C63FF),
    Color(0xFFFF6584),
    Color(0xFF4CAF50),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _animation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startBreathing() {
    setState(() => _isRunning = true);
    _runPhase();
  }

  void _runPhase() async {
    if (!mounted || !_isRunning) return;

    final duration = _phaseDurations[_phase];
    _controller.duration = Duration(seconds: duration);

    if (_phase == 0) {
      _controller.forward(from: 0);
    } else if (_phase == 2) {
      _controller.reverse(from: 1);
    }

    await Future.delayed(Duration(seconds: duration));

    if (!mounted || !_isRunning) return;

    setState(() {
      _phase = (_phase + 1) % 4;
      if (_phase == 0) _cycleCount++;
    });

    if (_cycleCount >= 3) {
      setState(() {
        _isRunning = false;
        _completed = true;
      });
      widget.onComplete();
      return;
    }

    _runPhase();
  }

  @override
  Widget build(BuildContext context) {
    final color = _phaseColors[_phase];

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Breathing Box',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_completed) ...[
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF4CAF50),
                size: 80,
              ),
              const SizedBox(height: 20),
              Text(
                'Well done!',
                style: GoogleFonts.raleway(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You completed 3 breathing cycles',
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                ),
                child: Text(
                  'Back to Games',
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
              ),
            ] else ...[
              Text(
                'Cycle ${_cycleCount + 1} of 3',
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 40),
              ScaleTransition(
                scale: _animation,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.15),
                    border: Border.all(
                      color: color.withOpacity(0.4),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.3),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _phaseLabels[_phase],
                      style: GoogleFonts.raleway(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Text(
                '${_phaseDurations[_phase]} seconds',
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 40),
              if (!_isRunning)
                ElevatedButton(
                  onPressed: _startBreathing,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                  ),
                  child: Text(
                    'Start Breathing',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Memory Game Screen ────────────────────────────────────────

class _MemoryGameScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const _MemoryGameScreen({required this.onComplete});

  @override
  State<_MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<_MemoryGameScreen> {
  final List<String> _emojis = [
    '🌸',
    '🌈',
    '⭐',
    '🦋',
    '🌺',
    '🍀',
    '🌸',
    '🌈',
    '⭐',
    '🦋',
    '🌺',
    '🍀',
  ];

  late List<String> _cards;
  List<bool> _flipped = List.filled(12, false);
  List<bool> _matched = List.filled(12, false);
  int? _firstIndex;
  bool _canFlip = true;
  int _moves = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _cards = List.from(_emojis)..shuffle(Random());
  }

  void _flipCard(int index) async {
    if (!_canFlip || _flipped[index] || _matched[index]) return;

    setState(() => _flipped[index] = true);

    if (_firstIndex == null) {
      _firstIndex = index;
    } else {
      setState(() => _canFlip = false);
      _moves++;

      if (_cards[_firstIndex!] == _cards[index]) {
        setState(() {
          _matched[_firstIndex!] = true;
          _matched[index] = true;
          _firstIndex = null;
          _canFlip = true;
        });

        if (_matched.every((m) => m)) {
          setState(() => _completed = true);
          widget.onComplete();
        }
      } else {
        await Future.delayed(const Duration(milliseconds: 800));
        setState(() {
          _flipped[_firstIndex!] = false;
          _flipped[index] = false;
          _firstIndex = null;
          _canFlip = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Memory Match',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                'Moves: $_moves',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
      body: _completed
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.celebration_rounded,
                    color: Color(0xFFFFD700),
                    size: 80,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Congratulations!',
                    style: GoogleFonts.raleway(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Completed in $_moves moves',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                    ),
                    child: Text(
                      'Back to Games',
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  final isFlipped = _flipped[index] || _matched[index];
                  return GestureDetector(
                    onTap: () => _flipCard(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: isFlipped
                            ? AppTheme.primaryColor.withOpacity(0.2)
                            : AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _matched[index]
                              ? AppTheme.positiveColor.withOpacity(0.5)
                              : AppTheme.primaryColor.withOpacity(0.2),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          isFlipped ? _cards[index] : '?',
                          style: TextStyle(
                            fontSize: isFlipped ? 32 : 24,
                            color: isFlipped
                                ? null
                                : Colors.white.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

// ── Affirmations Screen ───────────────────────────────────────

class _AffirmationsScreen extends StatefulWidget {
  final List<String> affirmations;
  final VoidCallback onComplete;

  const _AffirmationsScreen({
    required this.affirmations,
    required this.onComplete,
  });

  @override
  State<_AffirmationsScreen> createState() => _AffirmationsScreenState();
}

class _AffirmationsScreenState extends State<_AffirmationsScreen> {
  int _currentIndex = 0;
  bool _completed = false;

  void _next() {
    if (_currentIndex < widget.affirmations.length - 1) {
      setState(() => _currentIndex++);
    } else {
      setState(() => _completed = true);
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Daily Affirmations',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: _completed
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFFF6584),
                      size: 80,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'You did it!',
                      style: GoogleFonts.raleway(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You are amazing. Keep believing in yourself!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9C27B0),
                      ),
                      child: Text(
                        'Back to Games',
                        style: GoogleFonts.poppins(color: Colors.white),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${_currentIndex + 1} of ${widget.affirmations.length}',
                      style: GoogleFonts.poppins(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF9C27B0).withOpacity(0.2),
                            const Color(0xFF9C27B0).withOpacity(0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFF9C27B0).withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        widget.affirmations[_currentIndex],
                        textAlign: TextAlign.center,
                        style: GoogleFonts.raleway(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9C27B0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 16,
                        ),
                      ),
                      child: Text(
                        _currentIndex < widget.affirmations.length - 1
                            ? 'Next'
                            : 'Complete',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
// ── Color Mood Screen ─────────────────────────────────────────

class _ColorMoodScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const _ColorMoodScreen({required this.onComplete});

  @override
  State<_ColorMoodScreen> createState() => _ColorMoodScreenState();
}

class _ColorMoodScreenState extends State<_ColorMoodScreen> {
  Color? _selectedColor;
  String _moodLabel = '';
  bool _completed = false;

  final List<Map<String, dynamic>> _colorMoods = [
    {'color': Color(0xFFFFD700), 'mood': 'Happy & Energetic'},
    {'color': Color(0xFF4CAF50), 'mood': 'Calm & Peaceful'},
    {'color': Color(0xFF2196F3), 'mood': 'Sad & Low'},
    {'color': Color(0xFF9C27B0), 'mood': 'Creative & Inspired'},
    {'color': Color(0xFFFF6584), 'mood': 'Loving & Warm'},
    {'color': Color(0xFFFF6B35), 'mood': 'Excited & Motivated'},
    {'color': Color(0xFF607D8B), 'mood': 'Tired & Drained'},
    {'color': Color(0xFF00BFA5), 'mood': 'Refreshed & Clear'},
    {'color': Color(0xFFE53935), 'mood': 'Angry & Frustrated'},
    {'color': Color(0xFF795548), 'mood': 'Confused & Unsettled'},
    {'color': Color(0xFFFFAB40), 'mood': 'Anxious & Worried'},
    {'color': Color(0xFFCDDC39), 'mood': 'Hopeful & Optimistic'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Color Mood',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _completed
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _selectedColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Your mood:',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _moodLabel,
                    style: GoogleFonts.raleway(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                    ),
                    child: Text(
                      'Back to Games',
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    'Pick the color that best\nmatches how you feel right now',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1,
                    ),
                    itemCount: _colorMoods.length,
                    itemBuilder: (context, index) {
                      final item = _colorMoods[index];
                      final color = item['color'] as Color;
                      final mood = item['mood'] as String;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColor = color;
                            _moodLabel = mood;
                            _completed = true;
                          });
                          widget.onComplete();
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              mood.split(' & ')[0],
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}

// ── Word Search Screen ────────────────────────────────────────

class _WordSearchScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const _WordSearchScreen({required this.onComplete});

  @override
  State<_WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<_WordSearchScreen> {
  final List<String> _positiveWords = [
    'LOVE',
    'HOPE',
    'JOY',
    'CALM',
    'PEACE',
    'GROW',
    'HEAL',
    'GLOW',
    'BOLD',
    'RISE',
  ];

  final int _gridSize = 8;
  late List<List<String>> _grid;
  Set<String> _foundWords = {};
  Set<String> _selectedCells = {};
  String? _selectionStart;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _generateGrid();
  }

  void _generateGrid() {
    _grid = List.generate(
      _gridSize,
      (_) => List.generate(_gridSize, (_) {
        const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
        return letters[Random().nextInt(letters.length)];
      }),
    );

    // Place words horizontally
    for (int i = 0; i < _positiveWords.length && i < _gridSize; i++) {
      final word = _positiveWords[i];
      final row = i;
      final maxCol = _gridSize - word.length;
      final col = Random().nextInt(maxCol + 1);
      for (int j = 0; j < word.length; j++) {
        _grid[row][col + j] = word[j];
      }
    }
  }

  void _selectCell(int row, int col) {
    final key = '$row-$col';
    setState(() {
      if (_selectedCells.contains(key)) {
        _selectedCells.remove(key);
      } else {
        _selectedCells.add(key);
      }
    });
    _checkForWords();
  }

  void _checkForWords() {
    for (int row = 0; row < _gridSize; row++) {
      for (final word in _positiveWords) {
        if (_foundWords.contains(word)) continue;
        bool found = true;
        for (int j = 0; j < word.length; j++) {
          final col = j;
          if (col >= _gridSize) {
            found = false;
            break;
          }
          if (_grid[row][col] != word[j]) {
            found = false;
            break;
          }
          if (!_selectedCells.contains('$row-$col')) {
            found = false;
            break;
          }
        }
        if (found) {
          setState(() => _foundWords.add(word));
          if (_foundWords.length >= 5) {
            setState(() => _completed = true);
            widget.onComplete();
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Positive Words',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _completed
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.celebration_rounded,
                    color: Color(0xFF4CAF50),
                    size: 80,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Amazing!',
                    style: GoogleFonts.raleway(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You found ${_foundWords.length} positive words!',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                    ),
                    child: Text(
                      'Back to Games',
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Find 5 positive words — tap each letter',
                        style: GoogleFonts.poppins(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: _positiveWords.take(5).map((word) {
                          final found = _foundWords.contains(word);
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: found
                                  ? const Color(0xFF4CAF50).withOpacity(0.2)
                                  : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: found
                                    ? const Color(0xFF4CAF50)
                                    : Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Text(
                              word,
                              style: GoogleFonts.poppins(
                                color: found
                                    ? const Color(0xFF4CAF50)
                                    : Colors.white.withOpacity(0.5),
                                fontSize: 12,
                                decoration:
                                    found ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _gridSize,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemCount: _gridSize * _gridSize,
                    itemBuilder: (context, index) {
                      final row = index ~/ _gridSize;
                      final col = index % _gridSize;
                      final key = '$row-$col';
                      final isSelected = _selectedCells.contains(key);
                      final letter = _grid[row][col];

                      return GestureDetector(
                        onTap: () => _selectCell(row, col),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF4CAF50).withOpacity(0.3)
                                : AppTheme.cardColor,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF4CAF50)
                                  : Colors.white.withOpacity(0.05),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              letter,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

// ── Bubble Pop Screen ─────────────────────────────────────────

class _BubblePopScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const _BubblePopScreen({required this.onComplete});

  @override
  State<_BubblePopScreen> createState() => _BubblePopScreenState();
}

class _BubblePopScreenState extends State<_BubblePopScreen> {
  final List<Map<String, dynamic>> _bubbles = [];
  int _poppedCount = 0;
  bool _completed = false;
  final int _totalBubbles = 20;

  final List<Color> _bubbleColors = [
    Color(0xFF6C63FF),
    Color(0xFF00BFA5),
    Color(0xFFFF6584),
    Color(0xFFFFAB40),
    Color(0xFF4CAF50),
    Color(0xFF2196F3),
    Color(0xFF9C27B0),
  ];

  @override
  void initState() {
    super.initState();
    _generateBubbles();
  }

  void _generateBubbles() {
    for (int i = 0; i < _totalBubbles; i++) {
      _bubbles.add({
        'id': i,
        'x': Random().nextDouble(),
        'y': Random().nextDouble(),
        'size': 30.0 + Random().nextDouble() * 40,
        'color': _bubbleColors[Random().nextInt(_bubbleColors.length)],
        'popped': false,
      });
    }
  }

  void _popBubble(int id) {
    setState(() {
      final bubble = _bubbles.firstWhere((b) => b['id'] == id);
      if (!bubble['popped']) {
        bubble['popped'] = true;
        _poppedCount++;
        if (_poppedCount >= _totalBubbles) {
          _completed = true;
          widget.onComplete();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Bubble Pop',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '$_poppedCount/$_totalBubbles',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _completed
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🎉', style: TextStyle(fontSize: 80)),
                  const SizedBox(height: 20),
                  Text(
                    'All bubbles popped!',
                    style: GoogleFonts.raleway(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hope you feel lighter now!',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                    ),
                    child: Text(
                      'Back to Games',
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: _bubbles.map((bubble) {
                    if (bubble['popped']) return const SizedBox();
                    return Positioned(
                      left:
                          bubble['x'] * (constraints.maxWidth - bubble['size']),
                      top: bubble['y'] *
                          (constraints.maxHeight - bubble['size']),
                      child: GestureDetector(
                        onTap: () => _popBubble(bubble['id']),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: bubble['size'],
                          height: bubble['size'],
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (bubble['color'] as Color).withOpacity(0.7),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    (bubble['color'] as Color).withOpacity(0.3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
    );
  }
}

// ── Number Calm Screen ────────────────────────────────────────

class _NumberCalmScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const _NumberCalmScreen({required this.onComplete});

  @override
  State<_NumberCalmScreen> createState() => _NumberCalmScreenState();
}

class _NumberCalmScreenState extends State<_NumberCalmScreen> {
  int _currentNumber = 1;
  int _targetNumber = 20;
  bool _completed = false;
  List<int> _sequence = [];

  @override
  void initState() {
    super.initState();
    _generateSequence();
  }

  void _generateSequence() {
    _sequence = List.generate(20, (i) => i + 1)..shuffle(Random());
  }

  void _tapNumber(int number) {
    if (number == _currentNumber) {
      setState(() {
        _currentNumber++;
        if (_currentNumber > _targetNumber) {
          _completed = true;
          widget.onComplete();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Number Calm',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                'Next: $_currentNumber',
                style: GoogleFonts.poppins(
                  color: AppTheme.primaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _completed
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFFFF6B35),
                    size: 80,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Perfect!',
                    style: GoogleFonts.raleway(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You completed the number sequence!',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF6B35),
                    ),
                    child: Text(
                      'Back to Games',
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Tap numbers 1 to 20 in order',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                    ),
                    itemCount: _sequence.length,
                    itemBuilder: (context, index) {
                      final number = _sequence[index];
                      final isFound = number < _currentNumber;
                      final isNext = number == _currentNumber;

                      return GestureDetector(
                        onTap: () => _tapNumber(number),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isFound
                                ? const Color(0xFFFF6B35).withOpacity(0.2)
                                : isNext
                                    ? const Color(0xFFFF6B35).withOpacity(0.1)
                                    : AppTheme.cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isFound
                                  ? const Color(0xFFFF6B35).withOpacity(0.5)
                                  : isNext
                                      ? const Color(0xFFFF6B35)
                                      : Colors.white.withOpacity(0.08),
                              width: isNext ? 2 : 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              isFound ? '✓' : '$number',
                              style: GoogleFonts.poppins(
                                color: isFound
                                    ? const Color(0xFFFF6B35)
                                    : isNext
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.5),
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

// ── Schulte Table Screen ──────────────────────────────────────

class _SchulteTableScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const _SchulteTableScreen({required this.onComplete});

  @override
  State<_SchulteTableScreen> createState() => _SchulteTableScreenState();
}

class _SchulteTableScreenState extends State<_SchulteTableScreen> {
  late List<int> _numbers;
  int _nextNumber = 1;
  int _totalNumbers = 25;
  bool _completed = false;
  bool _started = false;
  int _elapsedSeconds = 0;
  late DateTime _startTime;

  @override
  void initState() {
    super.initState();
    _generateTable();
  }

  void _generateTable() {
    _numbers = List.generate(_totalNumbers, (i) => i + 1)..shuffle(Random());
    _nextNumber = 1;
    _completed = false;
    _started = false;
    _elapsedSeconds = 0;
  }

  void _tapNumber(int number) {
    if (!_started) {
      _started = true;
      _startTime = DateTime.now();
    }

    if (number == _nextNumber) {
      setState(() {
        _nextNumber++;
        if (_nextNumber > _totalNumbers) {
          _elapsedSeconds = DateTime.now().difference(_startTime).inSeconds;
          _completed = true;
          widget.onComplete();
        }
      });
    }
  }

  void _resetGame() {
    setState(() => _generateTable());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Schulte Table',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (_started && !_completed)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  'Find: $_nextNumber',
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFE91E63),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _resetGame,
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _completed
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.timer_rounded,
                    color: Color(0xFFE91E63),
                    size: 80,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Completed!',
                    style: GoogleFonts.raleway(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Time: $_elapsedSeconds seconds',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFE91E63),
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _elapsedSeconds < 30
                        ? 'Excellent focus!'
                        : _elapsedSeconds < 60
                            ? 'Good job!'
                            : 'Keep practicing!',
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: _resetGame,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE91E63),
                          side: const BorderSide(
                            color: Color(0xFFE91E63),
                          ),
                        ),
                        child: Text(
                          'Play Again',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE91E63),
                        ),
                        child: Text(
                          'Back to Games',
                          style: GoogleFonts.poppins(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : Column(
              children: [
                if (!_started)
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE91E63).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE91E63).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: Color(0xFFE91E63),
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Find numbers 1 to 25 in order as fast as you can. Tap 1 to start the timer!',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Find number: ',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '$_nextNumber',
                          style: GoogleFonts.raleway(
                            color: const Color(0xFFE91E63),
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemCount: _totalNumbers,
                      itemBuilder: (context, index) {
                        final number = _numbers[index];
                        final isFound = number < _nextNumber;

                        return GestureDetector(
                          onTap: () => _tapNumber(number),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            decoration: BoxDecoration(
                              color: isFound
                                  ? const Color(0xFFE91E63).withOpacity(0.2)
                                  : AppTheme.cardColor,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isFound
                                    ? const Color(0xFFE91E63).withOpacity(0.5)
                                    : Colors.white.withOpacity(0.08),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                isFound ? '✓' : '$number',
                                style: GoogleFonts.poppins(
                                  color: isFound
                                      ? const Color(0xFFE91E63)
                                      : Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
