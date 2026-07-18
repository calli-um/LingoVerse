import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../screens/quiz_mood_screen.dart';
import '../screens/learn_screen.dart';
import '../screens/lang_screen.dart';
import '../screens/loading_screen.dart';
import '../screens/user_profile.dart';
import '../services/firestore_service.dart';

class HomeScreen extends StatefulWidget {
  final String language;

  const HomeScreen({super.key, required this.language});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late String selectedLang;

  int streak = 1;
  int attempts = 0;
  int correct = 0;
  int dailyPoints = 0;
  String username = 'User';

  // Continue Learning
  String? lastLessonTitle;
  String? lastLessonThumbnail;
  String? lastLessonUrl;

  // Word of the Day
  String? wordOfDay;
  String? wordOfDayRoman;
  bool isLoadingWord = true;

  double get accuracy => attempts == 0 ? 0 : (correct / attempts) * 100;

  late AnimationController _statsController;
  late AnimationController _featureController;

  late Animation<Offset> _slideAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    selectedLang = widget.language;
    _initAnimations();
    _loadPrefs();
    _loadWordOfDay();
  }

  void _initAnimations() {
    _statsController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _featureController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _statsController, curve: Curves.easeOut));

    _scaleAnim =
        CurvedAnimation(parent: _featureController, curve: Curves.elasticOut);
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      streak = prefs.getInt('streak') ?? 1;
      attempts = prefs.getInt('totalAttempts') ?? 0;
      correct = prefs.getInt('totalCorrect') ?? 0;
      dailyPoints = prefs.getInt('dailyPoints') ?? 0;
      username = prefs.getString('username') ?? 'User';

      // Load last lesson
      lastLessonTitle = prefs.getString('lastLessonTitle');
      lastLessonThumbnail = prefs.getString('lastLessonThumbnail');
      lastLessonUrl = prefs.getString('lastLessonUrl');
    });

    _statsController.forward();
    _featureController.forward();
  }

  Future<void> _loadWordOfDay() async {
    try {
      final firestoreService = FirestoreService();
      final vocabList = await firestoreService.getVocab(selectedLang);
      
      if (vocabList.isNotEmpty) {
        // Get a "random" word based on day (so it stays same throughout the day)
        final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
        final index = dayOfYear % vocabList.length;
        
        setState(() {
          wordOfDay = vocabList[index].text;
          wordOfDayRoman = vocabList[index].roman;
          isLoadingWord = false;
        });
      } else {
        setState(() => isLoadingWord = false);
      }
    } catch (e) {
      setState(() => isLoadingWord = false);
    }
  }

  Future<void> _openYouTube(String videoUrl) async {
    final Uri url = Uri.parse(videoUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $videoUrl';
    }
  }

  @override
  void dispose() {
    _statsController.dispose();
    _featureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: SafeArea(
        child: Column(
          children: [
            /// HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, ${username.split(' ').first} 👋',
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ready to learn today?',
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const LanguageSelectionScreen()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D4ED8).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.language,
                              color: Color(0xFF1D4ED8), size: 18),
                          const SizedBox(width: 6),
                          Text(
                            selectedLang[0].toUpperCase() +
                                selectedLang.substring(1),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1D4ED8)),
                          ),
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),

            /// MAIN CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    /// STATS ROW
                    SlideTransition(
                      position: _slideAnim,
                      child: Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              icon: Icons.local_fire_department,
                              iconColor: Colors.orange,
                              title: 'Streak',
                              value: '$streak days',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statCard(
                              icon: Icons.star,
                              iconColor: Colors.amber,
                              title: 'Points',
                              value: '$dailyPoints',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _statCard(
                              icon: Icons.check_circle,
                              iconColor: Colors.green,
                              title: 'Accuracy',
                              value: '${accuracy.toStringAsFixed(0)}%',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// LESSONS & QUIZ
                    ScaleTransition(
                      scale: _scaleAnim,
                      child: Row(
                        children: [
                          Expanded(
                            child: _featureCard(
                              'Lessons',
                              'assets/mascot_learn.png',
                              'Start learning new words',
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LoadingScreen(
                                      language: selectedLang,
                                      nextScreen:
                                          LearnScreen(languageId: selectedLang),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _featureCard(
                              'Quiz',
                              'assets/mascot_quiz.png',
                              'Test your knowledge',
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LoadingScreen(
                                      language: selectedLang,
                                      nextScreen: QuizMoodScreen(
                                          languageId: selectedLang),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// CONTINUE LEARNING
                    if (lastLessonTitle != null) ...[
                      const Text(
                        'Continue Learning',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _continueLearningCard(),
                      const SizedBox(height: 24),
                    ],

                    /// WORD OF THE DAY
                    const Text(
                      'Word of the Day',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    _wordOfDayCard(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            /// BOTTOM NAV
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _navItem(Icons.home, 'Home', true, () {}),
                  _navItem(Icons.person_outline, 'Profile', false, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UserProfileScreen()),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _featureCard(
      String title, String img, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Image.asset(img, height: 80),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _continueLearningCard() {
    return GestureDetector(
      onTap: () {
        if (lastLessonUrl != null) {
          _openYouTube(lastLessonUrl!);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                lastLessonThumbnail ?? '',
                width: 80,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 80,
                  height: 60,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.play_circle_fill),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lastLessonTitle ?? 'Continue your lesson',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap to continue watching',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1D4ED8).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow,
                  color: Color(0xFF1D4ED8), size: 24),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wordOfDayCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: isLoadingWord
          ? const Center(
              child: CircularProgressIndicator(color: Colors.white),
            )
          : wordOfDay != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lightbulb,
                            color: Colors.amber, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          selectedLang[0].toUpperCase() +
                              selectedLang.substring(1),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      wordOfDay!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (wordOfDayRoman != null && wordOfDayRoman!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        wordOfDayRoman!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                )
              : const Text(
                  'No word available',
                  style: TextStyle(color: Colors.white70),
                ),
    );
  }

  Widget _navItem(
      IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              color: isActive ? const Color(0xFF1D4ED8) : Colors.grey.shade400),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? const Color(0xFF1D4ED8) : Colors.grey.shade400,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
