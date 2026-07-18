import 'dart:math';
import 'package:flutter/material.dart';
import '../models/vocab_model.dart';
import '../services/firestore_service.dart';
import '../services/tts_service.dart';
import '../services/runtime_tracker.dart';
import 'home_screen.dart';

class DragDropQuizScreen extends StatefulWidget {
  final String languageId;

  const DragDropQuizScreen({super.key, required this.languageId});

  @override
  State<DragDropQuizScreen> createState() => _DragDropQuizScreenState();
}

class _DragDropQuizScreenState extends State<DragDropQuizScreen>
    with SingleTickerProviderStateMixin {
  final FirestoreService _firestore = FirestoreService();
  final TtsService _tts = TtsService();

  List<VocabModel> _vocab = [];
  late VocabModel _current;
  List<String> _correctWords = [];
  List<String> _options = [];
  List<String?> _slots = [];

  int _question = 0;
  int _correct = 0;
  final int _maxQuestions = 5;

  double _speechRate = 1.5;
  String _lang = 'en-US';

  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  String? _feedback;

  final Color primaryPastel = const Color(0xFF6D98CA);
  final Color pastelBackground = const Color(0xFFE3EDF5);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.2).animate(
        CurvedAnimation(parent: _animController, curve: Curves.elasticOut));

    _init();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await _tts.initTts();
    _vocab = await _firestore.getVocab(widget.languageId);
    _lang = _getLang(widget.languageId);
    _next();
  }

  String _getLang(String lang) {
    switch (lang.toLowerCase()) {
      case 'urdu':
        return 'ur-PK';
      case 'japanese':
        return 'ja-JP';
      case 'korean':
        return 'ko-KR';
      default:
        return 'en-US';
    }
  }

  void _next() {
    if (_question == _maxQuestions) {
      _showResult();
      return;
    }

    _question++;
    _feedback = null;

    _current = _vocab[Random().nextInt(_vocab.length)];
    _correctWords = _current.text.split(' ');

    final wrong = _vocab
        .where((v) => v.text != _current.text)
        .map((v) => v.text.split(' ').first)
        .toList()
      ..shuffle();

    _options = [..._correctWords, ...wrong.take(2)]..shuffle();
    _slots = List.filled(_correctWords.length, null);

    _tts.setSpeechRate(_speechRate);
    _tts.speak(_current, _lang);

    setState(() {});
  }

  void _check() async {
    if (_slots.contains(null)) return;

    bool correct = true;
    for (int i = 0; i < _correctWords.length; i++) {
      if (_slots[i] != _correctWords[i]) correct = false;
    }

    if (correct) _correct++;

    await RuntimeTracker.addQuizAttempt(correct);
    await RuntimeTracker.addDailyPoints(correct ? 10 : 5);

    setState(() {
      _feedback = correct ? '✅ Correct!' : '❌ Incorrect!';
      _animController.forward(from: 0);
    });

    Future.delayed(const Duration(seconds: 1), _next);
  }

  void _toggleSpeed() {
    setState(() {
      _speechRate = _speechRate == 1.0 ? 0.7 : 1.0;
      _tts.setSpeechRate(_speechRate);
    });
  }

  void _showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Center(
            child: Text('Quiz Result',
                style: TextStyle(
                    color: primaryPastel,
                    fontWeight: FontWeight.w600,
                    fontSize: 20))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, color: primaryPastel, size: 50),
            const SizedBox(height: 10),
            Text('Score: $_correct / $_maxQuestions',
                style:
                    const TextStyle(fontWeight: FontWeight.w500, fontSize: 18)),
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
              }),
          IconButton(
              icon: Icon(Icons.refresh, color: primaryPastel),
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _question = 0;
                  _correct = 0;
                  _slots.clear();
                  _feedback = null;
                });
                _next();
              }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_vocab.isEmpty)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: pastelBackground,
      appBar: AppBar(
        backgroundColor: primaryPastel,
        elevation: 0,
        title: Text('Drag & Drop (${_question}/$_maxQuestions)',
            style: const TextStyle(color: Colors.white)),
        actions: [
          IconButton(
              icon: const Icon(Icons.volume_up, color: Colors.white),
              onPressed: () => _tts.speak(_current, _lang)),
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
            // Progress bar with text outside
            Row(
              children: [
                Text('${_question}/$_maxQuestions',
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, color: Colors.black87)),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: _question / _maxQuestions,
                      minHeight: 8,
                      color: primaryPastel,
                      backgroundColor: Colors.white,
                    ),
                  ),
                )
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
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Drag and drop the words in correct order',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _options
                          .map((w) => Draggable<String>(
                                data: w,
                                feedback: _chip(w, dragging: true),
                                childWhenDragging: _chip(w, faded: true),
                                child: _chip(w),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 30),
                    Wrap(
                      spacing: 12,
                      children: List.generate(_slots.length, (i) {
                        return DragTarget<String>(
                          onAccept: (data) {
                            setState(() {
                              _slots[i] = data;
                              _check();
                            });
                          },
                          builder: (_, __, ___) => _slot(_slots[i]),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    if (_feedback != null)
                      ScaleTransition(
                          scale: _scaleAnim,
                          child: Text(_feedback!,
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: _feedback!.contains('✅')
                                      ? Colors.green
                                      : Colors.red))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text, {bool faded = false, bool dragging = false}) {
    return Opacity(
      opacity: faded ? 0.4 : 1,
      child: Material(
        elevation: dragging ? 4 : 2,
        borderRadius: BorderRadius.circular(16),
        color: primaryPastel,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Text(text,
              style: const TextStyle(color: Colors.white, fontSize: 18)),
        ),
      ),
    );
  }

  Widget _slot(String? text) {
    return Container(
      width: 100,
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: primaryPastel, width: 2),
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 3))
        ],
      ),
      child: Text(text ?? '', style: const TextStyle(fontSize: 18)),
    );
  }
}
