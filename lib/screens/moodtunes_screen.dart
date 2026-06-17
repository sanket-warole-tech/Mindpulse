import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/app_theme.dart';
import '../services/firestore_service.dart';

class MoodTunesScreen extends StatefulWidget {
  const MoodTunesScreen({super.key});

  @override
  State<MoodTunesScreen> createState() => _MoodTunesScreenState();
}

class _MoodTunesScreenState extends State<MoodTunesScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final FirestoreService _firestoreService = FirestoreService();

  String? _currentlyPlayingTitle;
  bool _isLoadingTrack = false;
  String? _loadingTitle;
  bool _isLoadingMood = true;
  String _detectedMood = 'Calm';
  String _moodMessage = '';
  List<Map<String, dynamic>> _songs = [];

  // Groq API key
  static const String _groqApiKey =
      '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';

  // Full song library mapped to free MP3 URLs
  // 10 songs per mood — 5 English, 5 Hindi alternating
  final Map<String, List<Map<String, dynamic>>> _songLibrary = {
    'Positive': [
      {
        'title': 'Bright Wish',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFFD700),
        'icon': Icons.celebration_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Bright%20Wish.mp3'
      },
      {
        'title': 'Fluffing a Duck',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFF6584),
        'icon': Icons.music_note_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Fluffing%20a%20Duck.mp3'
      },
      {
        'title': 'Impact Moderato',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF00BFA5),
        'icon': Icons.bolt_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Impact%20Moderato.mp3'
      },
      {
        'title': 'Pump',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF6C63FF),
        'icon': Icons.fitness_center_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Pump.mp3'
      },
      {
        'title': 'Heroic Age',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFF6B35),
        'icon': Icons.star_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Heroic%20Age.mp3'
      },
      {
        'title': 'Life of Riley',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFFD700),
        'icon': Icons.celebration_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Life%20of%20Riley.mp3'
      },
      {
        'title': 'Carefree',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF4CAF50),
        'icon': Icons.air_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Carefree.mp3'
      },
      {
        'title': 'Pixelland',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF2196F3),
        'icon': Icons.queue_music_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Pixelland.mp3'
      },
      {
        'title': 'Happy Happy Game Show',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFE53935),
        'icon': Icons.radio_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Happy%20Happy%20Game%20Show.mp3'
      },
      {
        'title': 'Scheming Weasel',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF9C27B0),
        'icon': Icons.music_note_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Scheming%20Weasel%20faster.mp3'
      },
    ],
    'Stable': [
      {
        'title': 'Slow Burn',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF4CAF50),
        'icon': Icons.self_improvement_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Slow%20Burn.mp3'
      },
      {
        'title': 'Floating Cities',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF2196F3),
        'icon': Icons.cloud_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Floating%20Cities.mp3'
      },
      {
        'title': 'Chill Wave',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFFD700),
        'icon': Icons.waves_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Chill%20Wave.mp3'
      },
      {
        'title': 'Life of Riley',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF00BFA5),
        'icon': Icons.music_note_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Life%20of%20Riley.mp3'
      },
      {
        'title': 'Carefree',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFF6584),
        'icon': Icons.air_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Carefree.mp3'
      },
      {
        'title': 'Bright Wish',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF6C63FF),
        'icon': Icons.celebration_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Bright%20Wish.mp3'
      },
      {
        'title': 'Impact Moderato',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFF6B35),
        'icon': Icons.bolt_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Impact%20Moderato.mp3'
      },
      {
        'title': 'Pixelland',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF4CAF50),
        'icon': Icons.queue_music_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Pixelland.mp3'
      },
      {
        'title': 'Fluffing a Duck',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF9C27B0),
        'icon': Icons.music_note_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Fluffing%20a%20Duck.mp3'
      },
      {
        'title': 'Pump',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF2196F3),
        'icon': Icons.fitness_center_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Pump.mp3'
      },
    ],
    'Unsettled': [
      {
        'title': 'Slow Burn',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF9C27B0),
        'icon': Icons.spa_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Slow%20Burn.mp3'
      },
      {
        'title': 'Floating Cities',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF2196F3),
        'icon': Icons.nightlight_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Floating%20Cities.mp3'
      },
      {
        'title': 'Evening of Chaos',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF4CAF50),
        'icon': Icons.air_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Evening%20of%20Chaos.mp3'
      },
      {
        'title': 'Cipher',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF6C63FF),
        'icon': Icons.healing_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Cipher.mp3'
      },
      {
        'title': 'Dream Culture',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFF9800),
        'icon': Icons.bedtime_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Dream%20Culture.mp3'
      },
      {
        'title': 'Chill Wave',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFFD700),
        'icon': Icons.waves_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Chill%20Wave.mp3'
      },
      {
        'title': 'Touching Moment',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFE53935),
        'icon': Icons.favorite_border_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Touching%20Moment.mp3'
      },
      {
        'title': 'Life of Riley',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF00BFA5),
        'icon': Icons.music_note_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Life%20of%20Riley.mp3'
      },
      {
        'title': 'Carefree',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF4CAF50),
        'icon': Icons.air_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Carefree.mp3'
      },
      {
        'title': 'Bright Wish',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF9C27B0),
        'icon': Icons.celebration_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Bright%20Wish.mp3'
      },
    ],
    'Distressed': [
      {
        'title': 'Cipher',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF6C63FF),
        'icon': Icons.healing_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Cipher.mp3'
      },
      {
        'title': 'Touching Moment',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF4CAF50),
        'icon': Icons.spa_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Touching%20Moment.mp3'
      },
      {
        'title': 'Dream Culture',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF2196F3),
        'icon': Icons.bedtime_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Dream%20Culture.mp3'
      },
      {
        'title': 'Slow Burn',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFFD700),
        'icon': Icons.self_improvement_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Slow%20Burn.mp3'
      },
      {
        'title': 'Floating Cities',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF9C27B0),
        'icon': Icons.cloud_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Floating%20Cities.mp3'
      },
      {
        'title': 'Evening of Chaos',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFF9800),
        'icon': Icons.air_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Evening%20of%20Chaos.mp3'
      },
      {
        'title': 'Chill Wave',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF00BFA5),
        'icon': Icons.waves_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Chill%20Wave.mp3'
      },
      {
        'title': 'Life of Riley',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFE53935),
        'icon': Icons.music_note_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Life%20of%20Riley.mp3'
      },
      {
        'title': 'Carefree',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF4CAF50),
        'icon': Icons.air_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Carefree.mp3'
      },
      {
        'title': 'Bright Wish',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF6C63FF),
        'icon': Icons.celebration_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Bright%20Wish.mp3'
      },
    ],
    'Critical': [
      {
        'title': 'Dream Culture',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF2196F3),
        'icon': Icons.bedtime_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Dream%20Culture.mp3'
      },
      {
        'title': 'Touching Moment',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF9C27B0),
        'icon': Icons.spa_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Touching%20Moment.mp3'
      },
      {
        'title': 'Cipher',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF4CAF50),
        'icon': Icons.healing_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Cipher.mp3'
      },
      {
        'title': 'Slow Burn',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFFD700),
        'icon': Icons.self_improvement_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Slow%20Burn.mp3'
      },
      {
        'title': 'Floating Cities',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF6C63FF),
        'icon': Icons.cloud_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Floating%20Cities.mp3'
      },
      {
        'title': 'Evening of Chaos',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFFFF6B35),
        'icon': Icons.air_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Evening%20of%20Chaos.mp3'
      },
      {
        'title': 'Chill Wave',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF2196F3),
        'icon': Icons.waves_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Chill%20Wave.mp3'
      },
      {
        'title': 'Life of Riley',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF00BFA5),
        'icon': Icons.music_note_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Life%20of%20Riley.mp3'
      },
      {
        'title': 'Carefree',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF4CAF50),
        'icon': Icons.air_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Carefree.mp3'
      },
      {
        'title': 'Bright Wish',
        'artist': 'Kevin MacLeod',
        'lang': 'Instrumental',
        'color': Color(0xFF9C27B0),
        'icon': Icons.celebration_rounded,
        'url':
            'https://incompetech.com/music/royalty-free/mp3-royaltyfree/Bright%20Wish.mp3'
      },
    ],
  };

  final Map<String, Color> _moodColors = {
    'Positive': Color(0xFFFFD700),
    'Stable': Color(0xFF4CAF50),
    'Unsettled': Color(0xFF9C27B0),
    'Distressed': Color(0xFFFF6B35),
    'Critical': Color(0xFFE53935),
  };

  final Map<String, IconData> _moodIcons = {
    'Positive': Icons.sentiment_very_satisfied_rounded,
    'Stable': Icons.sentiment_satisfied_rounded,
    'Unsettled': Icons.sentiment_neutral_rounded,
    'Distressed': Icons.sentiment_dissatisfied_rounded,
    'Critical': Icons.sentiment_very_dissatisfied_rounded,
  };

  @override
  void initState() {
    super.initState();
    _loadMoodAndSongs();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadMoodAndSongs() async {
    setState(() => _isLoadingMood = true);

    try {
      // Fetch latest scan from Firestore
      final history = await _firestoreService.getScanHistory(limit: 1);

      String mood = 'Stable';

      if (history.isNotEmpty) {
        final report = history.first['report'] as Map<String, dynamic>?;
        if (report != null) {
          mood = report['overall_mood'] ?? 'Stable';
        }
      }

      // Use Groq to get mood message
      final message = await _getMoodMessageFromGroq(mood);

      // Get songs for this mood and shuffle them
      final songList = List<Map<String, dynamic>>.from(
        _songLibrary[mood] ?? _songLibrary['Stable']!,
      );
      songList.shuffle();

      setState(() {
        _detectedMood = mood;
        _moodMessage = message;
        _songs = songList;
        _isLoadingMood = false;
      });
    } catch (e) {
      // Fallback
      final songList = List<Map<String, dynamic>>.from(
        _songLibrary['Stable']!,
      );
      songList.shuffle();
      setState(() {
        _detectedMood = 'Stable';
        _moodMessage = 'Here are some songs to keep you going.';
        _songs = songList;
        _isLoadingMood = false;
      });
    }
  }

  Future<String> _getMoodMessageFromGroq(String mood) async {
    try {
      final response = await http
          .post(
            Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_groqApiKey',
            },
            body: jsonEncode({
              'model': 'llama-3.3-70b-versatile',
              'messages': [
                {
                  'role': 'system',
                  'content':
                      'You are MindPulse music curator. Write a short 1-2 sentence warm message for a user whose mental mood is detected as: $mood. Tell them why these songs are picked for them. Be empathetic and encouraging. No emojis.',
                },
                {
                  'role': 'user',
                  'content': 'Give me the message.',
                }
              ],
              'max_tokens': 80,
              'temperature': 0.7,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] ?? '';
      }
    } catch (e) {
      print('Groq error: $e');
    }
    return 'Here are songs selected based on your current mood.';
  }

  Future<void> _playOrStop(Map<String, dynamic> song) async {
    final title = song['title'] as String;
    final url = song['url'] as String;

    if (_currentlyPlayingTitle == title) {
      await _audioPlayer.stop();
      setState(() => _currentlyPlayingTitle = null);
      return;
    }

    setState(() {
      _isLoadingTrack = true;
      _loadingTitle = title;
    });

    try {
      await _audioPlayer.stop();
      await _audioPlayer.setUrl(url);
      await _audioPlayer.play();

      setState(() {
        _currentlyPlayingTitle = title;
        _isLoadingTrack = false;
        _loadingTitle = null;
      });
    } catch (e) {
      print('Audio error: $e');
      setState(() {
        _isLoadingTrack = false;
        _loadingTitle = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not play this song. Try another.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final moodColor = _moodColors[_detectedMood] ?? AppTheme.primaryColor;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Mood Tunes',
          style: GoogleFonts.raleway(fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () {
            _audioPlayer.stop();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadMoodAndSongs,
            tooltip: 'Refresh songs',
          ),
        ],
      ),
      body: _isLoadingMood
          ? _buildLoadingState()
          : Column(
              children: [
                _buildMoodBanner(moodColor),
                if (_currentlyPlayingTitle != null)
                  _buildNowPlayingBar(moodColor),
                Expanded(child: _buildSongList()),
              ],
            ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppTheme.primaryColor),
          const SizedBox(height: 16),
          Text(
            'Analysing your mood...',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.6),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodBanner(Color moodColor) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [moodColor.withOpacity(0.2), moodColor.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: moodColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: moodColor.withOpacity(0.2),
            ),
            child: Icon(
              _moodIcons[_detectedMood] ?? Icons.music_note_rounded,
              color: moodColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mood: $_detectedMood',
                  style: GoogleFonts.poppins(
                    color: moodColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _moodMessage,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 11,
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

  Widget _buildNowPlayingBar(Color moodColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: moodColor.withOpacity(0.15),
      child: Row(
        children: [
          Icon(Icons.music_note_rounded, color: moodColor, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Now Playing: $_currentlyPlayingTitle',
              style: GoogleFonts.poppins(
                color: moodColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: () async {
              await _audioPlayer.stop();
              setState(() => _currentlyPlayingTitle = null);
            },
            child: Icon(Icons.stop_rounded, color: moodColor, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildSongList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _songs.length,
      itemBuilder: (context, index) {
        final song = _songs[index];
        final color = song['color'] as Color;
        final title = song['title'] as String;
        final isPlaying = _currentlyPlayingTitle == title;
        final isLoadingThis = _loadingTitle == title;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isPlaying ? color.withOpacity(0.1) : AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isPlaying ? color.withOpacity(0.5) : color.withOpacity(0.2),
              width: isPlaying ? 1.5 : 1,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(song['icon'] as IconData, color: color, size: 26),
            ),
            title: Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 3),
                Text(
                  song['artist'],
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    song['lang'],
                    style: GoogleFonts.poppins(color: color, fontSize: 10),
                  ),
                ),
              ],
            ),
            trailing: GestureDetector(
              onTap: () => _playOrStop(song),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.15),
                ),
                child: isLoadingThis
                    ? Padding(
                        padding: const EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          color: color,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(
                        isPlaying
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        color: color,
                        size: 24,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
