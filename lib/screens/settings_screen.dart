import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();

  // Settings toggles
  bool _notificationsEnabled = true;
  bool _dailyReminderEnabled = true;
  bool _soundEnabled = true;
  bool _faceAnalysisEnabled = true;
  bool _voiceAnalysisEnabled = true;
  bool _dataSavingEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Settings & Privacy',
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
            // Notifications section
            _buildSectionTitle('Notifications'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              children: [
                _buildToggleTile(
                  icon: Icons.notifications_rounded,
                  color: AppTheme.primaryColor,
                  title: 'Push Notifications',
                  desc: 'Receive app notifications',
                  value: _notificationsEnabled,
                  onChanged: (val) =>
                      setState(() => _notificationsEnabled = val),
                ),
                _buildDivider(),
                _buildToggleTile(
                  icon: Icons.alarm_rounded,
                  color: const Color(0xFFFF9800),
                  title: 'Daily Reminder',
                  desc: 'Remind me to do daily scan',
                  value: _dailyReminderEnabled,
                  onChanged: (val) =>
                      setState(() => _dailyReminderEnabled = val),
                ),
                _buildDivider(),
                _buildToggleTile(
                  icon: Icons.volume_up_rounded,
                  color: const Color(0xFF00BFA5),
                  title: 'Sound Effects',
                  desc: 'Play sounds during scans',
                  value: _soundEnabled,
                  onChanged: (val) => setState(() => _soundEnabled = val),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Analysis section
            _buildSectionTitle('Analysis Settings'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              children: [
                _buildToggleTile(
                  icon: Icons.face_retouching_natural_rounded,
                  color: const Color(0xFF6C63FF),
                  title: 'Face Analysis',
                  desc: 'Enable camera during PulseCheck',
                  value: _faceAnalysisEnabled,
                  onChanged: (val) =>
                      setState(() => _faceAnalysisEnabled = val),
                ),
                _buildDivider(),
                _buildToggleTile(
                  icon: Icons.mic_rounded,
                  color: const Color(0xFFFF6584),
                  title: 'Voice Analysis',
                  desc: 'Enable microphone during PulseCheck',
                  value: _voiceAnalysisEnabled,
                  onChanged: (val) =>
                      setState(() => _voiceAnalysisEnabled = val),
                ),
                _buildDivider(),
                _buildToggleTile(
                  icon: Icons.data_saver_on_rounded,
                  color: const Color(0xFF4CAF50),
                  title: 'Data Saving Mode',
                  desc: 'Reduce data usage during analysis',
                  value: _dataSavingEnabled,
                  onChanged: (val) => setState(() => _dataSavingEnabled = val),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Privacy section
            _buildSectionTitle('Privacy'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              children: [
                _buildNavTile(
                  icon: Icons.lock_outline_rounded,
                  color: AppTheme.primaryColor,
                  title: 'Data & Privacy Policy',
                  onTap: () => _showPrivacyPolicy(),
                ),
                _buildDivider(),
                _buildNavTile(
                  icon: Icons.delete_outline_rounded,
                  color: AppTheme.dangerColor,
                  title: 'Delete My Data',
                  onTap: () => _showDeleteDataDialog(),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // About section
            _buildSectionTitle('About'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              children: [
                _buildNavTile(
                  icon: Icons.info_outline_rounded,
                  color: const Color(0xFF00BFA5),
                  title: 'About MindPulse',
                  onTap: () => _showAboutDialog(),
                ),
                _buildDivider(),
                _buildNavTile(
                  icon: Icons.star_outline_rounded,
                  color: const Color(0xFFFFD700),
                  title: 'Rate the App',
                  onTap: () {},
                ),
                _buildDivider(),
                _buildInfoTile(
                  icon: Icons.verified_rounded,
                  color: AppTheme.positiveColor,
                  title: 'Version',
                  value: '1.0.0',
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Sign out
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _showSignOutDialog(),
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppTheme.dangerColor,
                  size: 18,
                ),
                label: Text(
                  'Sign Out',
                  style: GoogleFonts.poppins(
                    color: AppTheme.dangerColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: AppTheme.dangerColor.withOpacity(0.4),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Section Title ─────────────────────────────────────────

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        color: Colors.white.withOpacity(0.5),
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.0,
      ),
    );
  }

  // ── Settings Card ─────────────────────────────────────────

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.06),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      color: Colors.white.withOpacity(0.06),
      indent: 60,
    );
  }

  // ── Toggle Tile ───────────────────────────────────────────

  Widget _buildToggleTile({
    required IconData icon,
    required Color color,
    required String title,
    required String desc,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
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
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  desc,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.primaryColor,
            inactiveTrackColor: Colors.white.withOpacity(0.1),
          ),
        ],
      ),
    );
  }

  // ── Nav Tile ──────────────────────────────────────────────

  Widget _buildNavTile({
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        color: Colors.white.withOpacity(0.2),
        size: 14,
      ),
    );
  }

  // ── Info Tile ─────────────────────────────────────────────

  Widget _buildInfoTile({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.4),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ── Dialogs ───────────────────────────────────────────────

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(
          'Sign Out',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out of MindPulse?',
          style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.6),
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.5),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              await _authService.signOut();
              if (mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerColor,
            ),
            child: Text(
              'Sign Out',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDataDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Text(
          'Delete My Data',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'This will permanently delete all your scan history, appointments and progress data. This action cannot be undone.',
          style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.6),
            fontSize: 13,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.5),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Data deletion request submitted.',
                    style: GoogleFonts.poppins(color: Colors.white),
                  ),
                  backgroundColor: AppTheme.dangerColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerColor,
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy Policy',
                style: GoogleFonts.raleway(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _buildPrivacyItem(
                'Data Collection',
                'MindPulse collects scan results, voice recordings and facial data solely for mental health analysis within the app.',
              ),
              _buildPrivacyItem(
                'Data Storage',
                'All data is stored securely on Firebase. Voice and face data is processed locally and not stored permanently.',
              ),
              _buildPrivacyItem(
                'Data Sharing',
                'We never sell or share your personal data with third parties.',
              ),
              _buildPrivacyItem(
                'Data Deletion',
                'You can request deletion of all your data at any time from Settings.',
              ),
              _buildPrivacyItem(
                'Medical Disclaimer',
                'MindPulse is a wellness screening tool and not a medical device. Results should not replace professional medical advice.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyItem(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
          const SizedBox(height: 4),
          Text(
            desc,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.5),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor,
                    AppTheme.secondaryColor,
                  ],
                ),
              ),
              child: const Icon(
                Icons.monitor_heart_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'MindPulse',
              style: GoogleFonts.raleway(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Mental Wellness Companion',
              style: GoogleFonts.poppins(
                color: AppTheme.primaryColor,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'MindPulse uses AI-powered analysis of text, voice and facial expressions to provide comprehensive mental wellness insights.',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Version 1.0.0\nDeveloped as Final Year Project',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.3),
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: GoogleFonts.poppins(
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
