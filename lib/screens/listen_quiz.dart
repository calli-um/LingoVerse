import 'dart:math';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/vocab_model.dart';
import '../services/tts_service.dart';
import '../services/runtime_tracker.dart';
import 'home_screen.dart';

class ListenQuizScreen extends StatefulWidget {
  final String languageId;
  const ListenQuizScreen({super.key, required this.languageId});

  @override
  State<ListenQuizScreen> createState() => _ListenQuizScreenState();
}

class _ListenQuizScreenState extends State<ListenQuizScreen>
    with SingleTickerProviderStateMixin {
  final FirestoreService _firestore = FirestoreService();
  final TtsService _tts = TtsService();

  List<VocabModel> _vocabList = [];
  late VocabModel _currentWord;
  List<VocabModel> _options = [];
  int _currentIndex = 0;
  int _score = 0;
  final int _totalQuestions = 5;
  double _speechRate = 1.5;
  String _lang = 'en-US';
  bool _quizFinished = false;
  Set<String> _askedQuestions = {};

  // Animation for feedback
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  String? _feedback;

  final Color primaryPastel =
      const Color.fromARGB(255, 109, 152, 202); // soft blue
  final Color pastelBackground =
      const Color.fromARGB(255, 66, 97, 117); // pastel bg

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.2).animate(
        CurvedAnimation(parent: _animController, curve: Curves.elasticOut));

    _initQuiz();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _initQuiz() async {
    await _tts.initTts();
    _vocabList = await _firestore.getVocab(widget.languageId);
    _lang = _getLangCode(widget.languageId);
    _nextQuestion();
  }

  String _getLangCode(String lang) {
    switch (lang.toLowerCase()) {
      case 'japanese':
        return 'ja-JP';
      case 'korean':
        return 'ko-KR';
      case 'urdu':
        return 'ur-PK';
      default:
        return 'en-US';
    }
  }

  Future<void> _nextQuestion() async {
    if (_currentIndex >= _totalQuestions) {
      setState(() => _quizFinished = true);
      return;
    }

    final remaining =
        _vocabList.where((v) => !_askedQuestions.contains(v.text)).toList();
    if (remaining.isEmpty) {
      setState(() => _quizFinished = true);
      return;
    }

    final rand = Random();
    _currentWord = remaining[rand.nextInt(remaining.length)];
    _askedQuestions.add(_currentWord.text);

    Set<VocabModel> temp = {_currentWord};
    while (temp.length < 4) {
      temp.add(_vocabList[rand.nextInt(_vocabList.length)]);
    }
    _options = temp.toList()..shuffle();

    await _tts.setSpeechRate(_speechRate);
    await _tts.speak(_currentWord.text, _lang);

    _feedback = null;
    setState(() {});
  }

  void _checkAnswer(VocabModel selected) async {
    bool correct = selected.text == _currentWord.text;

    if (correct) _score++;

    await RuntimeTracker.addQuizAttempt(correct);
    await RuntimeTracker.addDailyPoints(correct ? 10 : 5);

    setState(() => _feedback = correct ? '✅ Correct!' : '❌ Incorrect!');
    _animController.forward(from: 0);

    Future.delayed(const Duration(seconds: 1), () {
      _currentIndex++;
      _nextQuestion();
    });
  }

  void _toggleSpeed() {
    setState(() {
      _speechRate = _speechRate == 1.0 ? 0.7 : 1.0;
      _tts.setSpeechRate(_speechRate);
    });
  }

  void _showResultDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        final double accuracy = (_score / _totalQuestions) * 100;
        return AlertDialog(
          backgroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Center(
            child: Text(
              'Quiz Result',
              style: TextStyle(
                  color: primaryPastel,
                  fontWeight: FontWeight.w600,
                  fontSize: 20),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emoji_events, color: primaryPastel, size: 50),
              const SizedBox(height: 10),
              Text('Score: $_score / $_totalQuestions',
                  style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 18,
                      color: Colors.black87)),
              const SizedBox(height: 4),
              Text('Accuracy: ${accuracy.toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 14, color: Colors.black54)),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: _score / _totalQuestions,
                color: primaryPastel,
                backgroundColor: pastelBackground,
                minHeight: 8,
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            IconButton(
              icon: Icon(Icons.home, color: primaryPastel),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            HomeScreen(language: widget.languageId)),
                    (_) => false);
              },
            ),
            IconButton(
              icon: Icon(Icons.refresh, color: primaryPastel),
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _currentIndex = 0;
                  _score = 0;
                  _quizFinished = false;
                  _askedQuestions.clear();
                  _feedback = null;
                });
                _nextQuestion();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_quizFinished) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showResultDialog());
      return const Scaffold();
    }

    if (_vocabList.isEmpty)
      return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: pastelBackground,
      appBar: AppBar(
        backgroundColor: primaryPastel,
        elevation: 0,
        title: Text(
          'Listen & Select',
          style: TextStyle(fontWeight: FontWeight.w300, color: Colors.black),
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.volume_up, color: Colors.white),
              onPressed: () => _tts.speak(_currentWord.text, _lang)),
          IconButton(
              icon: Icon(
                  _speechRate == 1.0
                      ? Icons.fast_forward
                      : Icons.slow_motion_video,
                  color: Colors.white),
              onPressed: _toggleSpeed),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Progress bar with external text
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${_currentIndex} / $_totalQuestions',
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, color: Colors.white)),
                SizedBox(
                  width: MediaQuery.of(context).size.width - 70,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: _currentIndex / _totalQuestions,
                      minHeight: 8,
                      backgroundColor: Colors.white,
                      color: primaryPastel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4))
                    ]),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Listen and choose the correct word',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ..._options.map((opt) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _checkAnswer(opt),
                            splashColor: primaryPastel.withOpacity(0.3),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 16),
                              decoration: BoxDecoration(
                                color: primaryPastel.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                                border: Border.all(
                                    color: primaryPastel.withOpacity(0.5),
                                    width: 1),
                              ),
                              child: Center(
                                child: Text(
                                  '${opt.text} (${opt.roman})',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87),
                                ),
                              ),
                            ),
                          ),
                        )),
                    const SizedBox(height: 16),
                    if (_feedback != null)
                      ScaleTransition(
                        scale: _scaleAnim,
                        child: Text(
                          _feedback!,
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: _feedback!.contains('✅')
                                  ? Colors.green
                                  : Colors.red),
                        ),
                      )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
