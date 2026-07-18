import 'package:flutter/material.dart';
import 'package:project/screens/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

import 'splash_screen.dart'; // ✅ adjust path if needed

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  // stats
  int streak = 1;
  int attempts = 0;
  int correct = 0;
  int dailyPoints = 0;

  // user
  String username = '';
  String selectedLanguage = '';

  // ui states
  bool darkMode = false;
  bool showAppSettings = false;
  bool showHelpSupport = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    username = prefs.getString('username') ?? 'User';
    selectedLanguage = prefs.getString('selectedLanguage') ?? 'English';
    darkMode = prefs.getBool('darkMode') ?? false;

    streak = prefs.getInt('streak') ?? 1;
    attempts = prefs.getInt('totalAttempts') ?? 0;
    correct = prefs.getInt('totalCorrect') ?? 0;
    dailyPoints = prefs.getInt('dailyPoints') ?? 0;

    setState(() {});
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    setState(() => darkMode = value);
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();

    // clear session-related data
    await prefs.remove('username');
    await prefs.remove('selectedLanguage');
    await prefs.remove('streak');
    await prefs.remove('totalAttempts');
    await prefs.remove('totalCorrect');
    await prefs.remove('dailyPoints');

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SplashScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final accuracy = attempts == 0 ? 0.0 : (correct / attempts) * 100;

    return Theme(
      data: darkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 30),

              _expandableTile(
                title: 'App Settings',
                icon: Icons.settings,
                expanded: showAppSettings,
                onTap: () => setState(() => showAppSettings = !showAppSettings),
                children: [
                  SwitchListTile(
                    value: darkMode,
                    onChanged: _toggleDarkMode,
                    title: const Text('Dark Mode'),
                  ),
                ],
              ),

              _expandableTile(
                title: 'Help & Support',
                icon: Icons.help_outline,
                expanded: showHelpSupport,
                onTap: () => setState(() => showHelpSupport = !showHelpSupport),
                children: const [
                  ListTile(title: Text('Help Center')),
                  ListTile(title: Text('Contact Support')),
                  ListTile(title: Text('About App')),
                ],
              ),

              const SizedBox(height: 30),
              _sectionTitle('Your Stats'),
              const SizedBox(height: 16),

              _statRow(
                _statCard(
                  icon: Icons.local_fire_department,
                  title: 'Streak',
                  value: '$streak days',
                  color: Colors.orange,
                ),
                _statCard(
                  icon: Icons.star,
                  title: 'Daily Points',
                  value: '$dailyPoints',
                  color: Colors.amber,
                ),
              ),

              const SizedBox(height: 16),
              _statRow(
                _statCard(
                  icon: Icons.check_circle,
                  title: 'Accuracy',
                  value: '${accuracy.toStringAsFixed(1)}%',
                  color: Colors.green,
                ),
                _statCard(
                  icon: Icons.quiz,
                  title: 'Answered',
                  value: '$attempts',
                  color: Colors.blue,
                ),
              ),

              const SizedBox(height: 30),
              _sectionTitle('Weekly Streak'),
              const SizedBox(height: 10),
              _streakBar(),

              const SizedBox(height: 40),

              // 🔴 LOGOUT BUTTON
              Center(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: _logout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- UI HELPERS ----------------

  String _languageLabel(String key) {
    switch (key.toLowerCase()) {
      case 'japanese':
        return '🇯🇵 Japanese';
      case 'korean':
        return '🇰🇷 Korean';
      case 'urdu':
        return '🇵🇰 Urdu';
      case 'english':
        return '🇬🇧 English';
      default:
        return key;
    }
  }

  Widget _header() {
    return Center(
      child: Column(
        children: [
          const CircleAvatar(
            radius: 46,
            child: Icon(Icons.person, size: 48),
          ),
          const SizedBox(height: 12),
          Text(
            'Hi, ${username.split(' ').first} 👋',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Learning ${_languageLabel(selectedLanguage)}',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _expandableTile({
    required String title,
    required IconData icon,
    required bool expanded,
    required VoidCallback onTap,
    required List<Widget> children,
  }) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
          onTap: onTap,
        ),
        if (expanded) ...children,
        const Divider(),
      ],
    );
  }

  Widget _statRow(Widget a, Widget b) {
    return Row(
      children: [
        Expanded(child: a),
        const SizedBox(width: 12),
        Expanded(child: b),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 12),
          Text(title),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }

  Widget _streakBar() {
    final activeDays = min(streak, 7);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        return CircleAvatar(
          radius: 14,
          backgroundColor:
              i < activeDays ? Colors.orange : Colors.grey.shade300,
          child: i < activeDays
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : null,
        );
      }),
    );
  }
}
