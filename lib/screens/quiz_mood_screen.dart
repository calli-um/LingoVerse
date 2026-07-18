import 'package:flutter/material.dart';
import 'drag_drop_quiz.dart';
import 'listen_quiz.dart';
import 'rapid_quiz.dart';

enum QuizType { listen, rapid, drag }

class QuizMoodScreen extends StatefulWidget {
  final String languageId; // 'ur-PK', 'en-US', etc.

  const QuizMoodScreen({super.key, required this.languageId});

  @override
  State<QuizMoodScreen> createState() => _QuizMoodScreenState();
}

class _QuizMoodScreenState extends State<QuizMoodScreen> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1D4ED8),
        title: const Text('Select Mode'),
        centerTitle: true,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),

                  // Mascot
                  Center(
                    child: Image.asset(
                      'assets/mascot_quiz.png',
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Choose your learning mode',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF102A43)),
                  ),
                  const SizedBox(height: 32),

                  _quizButton(context, 'Listen & Select', QuizType.listen,
                      Icons.headset),
                  const SizedBox(height: 16),
                  _quizButton(
                      context, 'Rapid Repeat', QuizType.rapid, Icons.repeat),
                  const SizedBox(height: 16),
                  _quizButton(context, 'Drag & Drop', QuizType.drag,
                      Icons.drag_indicator),
                ],
              ),
            ),
    );
  }

  Widget _quizButton(
      BuildContext context, String title, QuizType type, IconData icon) {
    return GestureDetector(
      onTap: () async {
        setState(() => _loading = true);
        await Future.delayed(const Duration(milliseconds: 500)); // small delay
        Widget screen;
        switch (type) {
          case QuizType.listen:
            screen = ListenQuizScreen(languageId: widget.languageId);
            break;
          case QuizType.rapid:
            screen = RapidQuizScreen(languageId: widget.languageId);
            break;
          case QuizType.drag:
            screen = DragDropQuizScreen(languageId: widget.languageId);
            break;
        }
        setState(() => _loading = false);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF93C5FD), // pastel blue
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: const Color(0xFF1D4ED8)),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF102A43)),
            ),
          ],
        ),
      ),
    );
  }
}
