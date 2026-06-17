import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

class DailyBoostScreen extends StatefulWidget {
  const DailyBoostScreen({super.key});

  @override
  State<DailyBoostScreen> createState() => _DailyBoostScreenState();
}

class _DailyBoostScreenState extends State<DailyBoostScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  int _streakCount = 0;
  int _todayPoints = 0;
  bool _isLoading = true;
  Set<String> _completedTasks = {};

  // Daily task categories
  final List<Map<String, dynamic>> _tasks = [
    {
      'id': 'morning_stretch',
      'title': 'Morning Stretch',
      'desc': 'Do 5 minutes of light stretching after waking up',
      'points': 10,
      'icon': Icons.self_improvement_rounded,
      'color': Color(0xFFFF9800),
      'category': 'Physical',
      'duration': '5 mins',
    },
    {
      'id': 'deep_breathing',
      'title': 'Deep Breathing',
      'desc': 'Practice 4-7-8 breathing technique for relaxation',
      'points': 10,
      'icon': Icons.air_rounded,
      'color': Color(0xFF00BFA5),
      'category': 'Mental',
      'duration': '3 mins',
    },
    {
      'id': 'gratitude_journal',
      'title': 'Gratitude Journal',
      'desc': 'Write down 3 things you are grateful for today',
      'points': 15,
      'icon': Icons.edit_note_rounded,
      'color': Color(0xFF6C63FF),
      'category': 'Mental',
      'duration': '5 mins',
    },
    {
      'id': 'walk_outside',
      'title': 'Walk Outside',
      'desc': 'Take a 10 minute walk outside in fresh air',
      'points': 20,
      'icon': Icons.directions_walk_rounded,
      'color': Color(0xFF4CAF50),
      'category': 'Physical',
      'duration': '10 mins',
    },
    {
      'id': 'drink_water',
      'title': 'Stay Hydrated',
      'desc': 'Drink 8 glasses of water throughout the day',
      'points': 10,
      'icon': Icons.water_drop_rounded,
      'color': Color(0xFF2196F3),
      'category': 'Health',
      'duration': 'All day',
    },
    {
      'id': 'mindful_eating',
      'title': 'Mindful Eating',
      'desc': 'Eat one meal without distractions, savoring each bite',
      'points': 15,
      'icon': Icons.restaurant_rounded,
      'color': Color(0xFFFF6584),
      'category': 'Health',
      'duration': '20 mins',
    },
    {
      'id': 'connect_someone',
      'title': 'Connect With Someone',
      'desc': 'Call or message a friend or family member today',
      'points': 15,
      'icon': Icons.people_rounded,
      'color': Color(0xFFFFAB40),
      'category': 'Social',
      'duration': '10 mins',
    },
    {
      'id': 'no_screen_time',
      'title': 'Digital Detox',
      'desc': 'Spend 30 minutes away from all screens',
      'points': 20,
      'icon': Icons.phone_disabled_rounded,
      'color': Color(0xFF9C27B0),
      'category': 'Mental',
      'duration': '30 mins',
    },
    {
      'id': 'read_something',
      'title': 'Read Something',
      'desc': 'Read a book, article or anything positive for 10 minutes',
      'points': 10,
      'icon': Icons.menu_book_rounded,
      'color': Color(0xFF795548),
      'category': 'Mental',
      'duration': '10 mins',
    },
    {
      'id': 'sleep_on_time',
      'title': 'Sleep On Time',
      'desc': 'Go to bed before 11 PM for quality rest',
      'points': 20,
      'icon': Icons.bedtime_rounded,
      'color': Color(0xFF3F51B5),
      'category': 'Health',
      'duration': 'Tonight',
    },
  ];

  final List<String> _categories = [
    'All',
    'Physical',
    'Mental',
    'Health',
    'Social'
  ];
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final streak = await _firestoreService.getStreakCount();
    if (mounted) {
      setState(() {
        _streakCount = streak;
        _isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredTasks {
    if (_selectedCategory == 'All') return _tasks;
    return _tasks.where((t) => t['category'] == _selectedCategory).toList();
  }

  Future<void> _completeTask(Map<String, dynamic> task) async {
    if (_completedTasks.contains(task['id'])) return;

    setState(() {
      _completedTasks.add(task['id'] as String);
      _todayPoints += task['points'] as int;
    });

    await _firestoreService.saveDailyBoostProgress(
      taskId: task['id'],
      taskName: task['title'],
      points: task['points'],
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.bolt_rounded, color: Color(0xFFFFD700)),
              const SizedBox(width: 8),
              Text(
                '+${task['points']} Pulse Points earned!',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            ],
          ),
          backgroundColor: AppTheme.positiveColor,
          duration: const Duration(seconds: 2),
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
          'Daily Boost',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppTheme.primaryColor,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header stats
                  Row(
                    children: [
                      Expanded(
                        child: _buildHeaderCard(
                          icon: Icons.local_fire_department_rounded,
                          color: const Color(0xFFFF6B35),
                          label: 'Day Streak',
                          value: '$_streakCount',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildHeaderCard(
                          icon: Icons.bolt_rounded,
                          color: const Color(0xFFFFD700),
                          label: 'Today Points',
                          value: '+$_todayPoints',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildHeaderCard(
                          icon: Icons.check_circle_rounded,
                          color: AppTheme.positiveColor,
                          label: 'Completed',
                          value: '${_completedTasks.length}/${_tasks.length}',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Progress bar
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Today's Progress",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${_completedTasks.length} of ${_tasks.length} tasks',
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: _tasks.isEmpty
                              ? 0
                              : _completedTasks.length / _tasks.length,
                          backgroundColor: Colors.white.withOpacity(0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.positiveColor,
                          ),
                          borderRadius: BorderRadius.circular(4),
                          minHeight: 8,
                        ),
                        if (_completedTasks.length == _tasks.length) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.celebration_rounded,
                                color: Color(0xFFFFD700),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'All tasks completed! Amazing work!',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFFFFD700),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Category filter
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final isSelected = cat == _selectedCategory;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primaryColor
                                    : Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Text(
                              cat,
                              style: GoogleFonts.poppins(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.4),
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Daily Tasks',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Task cards
                  ..._filteredTasks.map((task) {
                    final isCompleted = _completedTasks.contains(task['id']);
                    final color = task['color'] as Color;

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? color.withOpacity(0.08)
                            : AppTheme.cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isCompleted
                              ? color.withOpacity(0.4)
                              : color.withOpacity(0.15),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? color.withOpacity(0.2)
                                    : color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                isCompleted
                                    ? Icons.check_rounded
                                    : task['icon'] as IconData,
                                color: color,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          task['title'],
                                          style: GoogleFonts.poppins(
                                            color: isCompleted
                                                ? Colors.white.withOpacity(0.5)
                                                : Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            decoration: isCompleted
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: color.withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '+${task['points']} pts',
                                          style: GoogleFonts.poppins(
                                            color: color,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    task['desc'],
                                    style: GoogleFonts.poppins(
                                      color: Colors.white.withOpacity(0.5),
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.05),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          task['category'],
                                          style: GoogleFonts.poppins(
                                            color:
                                                Colors.white.withOpacity(0.4),
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Icon(
                                        Icons.timer_outlined,
                                        color: Colors.white.withOpacity(0.3),
                                        size: 12,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        task['duration'],
                                        style: GoogleFonts.poppins(
                                          color: Colors.white.withOpacity(0.3),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (!isCompleted)
                              GestureDetector(
                                onTap: () => _completeTask(task),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: color.withOpacity(0.15),
                                    border: Border.all(
                                      color: color.withOpacity(0.4),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    color: color,
                                    size: 18,
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color.withOpacity(0.2),
                                ),
                                child: Icon(
                                  Icons.done_all_rounded,
                                  color: color,
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  // Motivational note
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryColor.withOpacity(0.15),
                          AppTheme.secondaryColor.withOpacity(0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.tips_and_updates_rounded,
                          color: AppTheme.primaryColor,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Small consistent actions build lasting mental wellness. Complete tasks daily to maintain your streak!',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.raleway(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.4),
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}
