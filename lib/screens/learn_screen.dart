import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Widgets/lesson_card.dart';
import 'package:url_launcher/url_launcher.dart';

class LearnScreen extends StatelessWidget {
  final String languageId;

  const LearnScreen({super.key, required this.languageId});

  // ------------------ Lessons by Language ------------------
  List<Map<String, String>> getLessons(String lang) {
    switch (lang.toLowerCase()) {
      case 'japanese':
        return [
          {
            'title': 'Japanese Basics 1',
            'thumbnail': 'https://i.ytimg.com/vi/m5ep6OViUlg/hq720.jpg',
            'videoUrl': 'https://www.youtube.com/watch?v=m5ep6OViUlg',
            'desc': 'Learn basic greetings and phrases.',
            'time': '10 min',
            'difficulty': 'Beginner'
          },
          {
            'title': 'Japanese Grammar',
            'thumbnail': 'https://img.youtube.com/vi/sbw5IDYyoF0/0.jpg',
            'videoUrl': 'https://www.youtube.com/watch?v=sbw5IDYyoF0',
            'desc': 'Introduction to Japanese grammar rules.',
            'time': '15 min',
            'difficulty': 'Intermediate'
          },
          {
            'title': 'Daily Japanese Practice',
            'thumbnail':
                'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTeliNKJjyUJWlElLWtgeuzkgUNqSg2LVY6lQ&s',
            'videoUrl': 'https://www.youtube.com/watch?v=FXvZgMY18WU',
            'desc': 'Practice daily phrases and conversation.',
            'time': '20 min',
            'difficulty': 'Expert'
          },
        ];

      case 'korean':
        return [
          {
            'title': 'Korean Basics',
            'thumbnail': 'https://i.ytimg.com/vi/V477C7I3U-s/sddefault.jpg',
            'videoUrl': 'https://www.youtube.com/watch?v=V477C7I3U-s',
            'desc': 'Learn Hangul and basic phrases.',
            'time': '12 min',
            'difficulty': 'Beginner'
          },
          {
            'title': 'Hangul Alphabet',
            'thumbnail':
                'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTeAMSKS8Owzhxvk7pJoovPYkPUp-ZPOkNcKQ&s',
            'videoUrl': 'https://www.youtube.com/watch?v=example2',
            'desc': 'Master the Korean alphabet.',
            'time': '15 min',
            'difficulty': 'Intermediate'
          },
        ];

      case 'urdu':
        return [
          {
            'title': 'Urdu Basics',
            'thumbnail':
                'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcStllB2dQCuvR0qpnG6XyP1iNgzP3svfAFJKg&s',
            'videoUrl': 'https://www.youtube.com/watch?v=a1aN_Ersp2k',
            'desc': 'Learn basic Urdu greetings and phrases.',
            'time': '8 min',
            'difficulty': 'Beginner'
          },
          {
            'title': 'Urdu Daily Conversations',
            'thumbnail': 'https://i.ytimg.com/vi/XOxI7ABedIY/hq720.jpg',
            'videoUrl': 'https://www.youtube.com/watch?v=npXBm2nvLfI',
            'desc': 'Practice daily Urdu conversations.',
            'time': '15 min',
            'difficulty': 'Intermediate'
          },
        ];

      case 'english':
        return [
          {
            'title': 'English Grammar for Beginners',
            'thumbnail': 'https://i.ytimg.com/vi/AVYfyTvc9KY/hqdefault.jpg',
            'videoUrl': 'https://www.youtube.com/watch?v=AVYfyTvc9KY',
            'desc': 'Basic English grammar rules.',
            'time': '12 min',
            'difficulty': 'Beginner'
          },
          {
            'title': 'English Speaking Practice',
            'thumbnail': 'https://i.ytimg.com/vi/dEcr9M0xKE4/hqdefault.jpg',
            'videoUrl': 'https://www.youtube.com/watch?v=dEcr9M0xKE4',
            'desc': 'Improve your speaking skills.',
            'time': '15 min',
            'difficulty': 'Intermediate'
          },
        ];

      default:
        return [];
    }
  }

  Future<void> _saveLastLesson(String title, String thumbnail, String videoUrl) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastLessonTitle', title);
    await prefs.setString('lastLessonThumbnail', thumbnail);
    await prefs.setString('lastLessonUrl', videoUrl);
  }

  Future<void> _openYouTube(String videoUrl, String title, String thumbnail) async {
    // Save the lesson before opening
    await _saveLastLesson(title, thumbnail, videoUrl);
    
    final Uri url = Uri.parse(videoUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $videoUrl';
    }
  }

  @override
  Widget build(BuildContext context) {
    final lessons = getLessons(languageId);

    const Color primaryPastel = Color.fromARGB(255, 109, 152, 202);
    const Color pastelBackground = Color.fromARGB(255, 66, 97, 117);

    return Scaffold(
      backgroundColor: pastelBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '${languageId[0].toUpperCase()}${languageId.substring(1)} Lessons',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mascot + Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          const Text(
                            'Choose your lesson',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.normal),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _difficultyLegend(Colors.greenAccent, 'Beginner'),
                              const SizedBox(width: 8),
                              _difficultyLegend(
                                  Colors.orangeAccent, 'Intermediate'),
                              const SizedBox(width: 8),
                              _difficultyLegend(Colors.redAccent, 'Expert'),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                    // Mascot image
                    Image.asset(
                      'assets/mascot_learn.png',
                      height: 120,
                      fit: BoxFit.contain,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: lessons.isEmpty
                      ? const Center(
                          child: Text(
                            'No lessons available',
                            style: TextStyle(color: Colors.white70),
                          ),
                        )
                      : ListView.separated(
                          itemCount: lessons.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final lesson = lessons[index];
                            return LessonCard(
                              title: lesson['title']!,
                              thumbnailUrl: lesson['thumbnail']!,
                              description: lesson['desc']!,
                              duration: lesson['time']!,
                              difficulty: lesson['difficulty']!,
                              onTap: () => _openYouTube(
                                lesson['videoUrl']!,
                                lesson['title']!,
                                lesson['thumbnail']!,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _difficultyLegend(Color color, String label) {
    return Row(
      children: [
        Container(
            width: 12,
            height: 16,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}
