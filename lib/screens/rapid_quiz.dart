import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/tts_service.dart';
import '../services/runtime_tracker.dart';
import '../models/vocab_model.dart';
import 'home_screen.dart';

class RapidQuizScreen extends StatefulWidget {
  final String languageId;
  const RapidQuizScreen({super.key, required this.languageId});

  @override
  State<RapidQuizScreen> createState() => _RapidQuizScreenState();
}

class _RapidQuizScreenState extends State<RapidQuizScreen>
    with SingleTickerProviderStateMixin {
  final FirestoreService _firestore = FirestoreService();
  final TtsService _tts = TtsService();

  List<VocabModel> _vocabList = [];
  late VocabModel _currentWord;
  List<VocabModel> _options = [];
  Set<String> _asked = {};

  int _index = 0;
  int _score = 0;
  final int _total = 5;
  int _timeLeft = 10;
  Timer? _timer;
  String _lang = 'en-US';
  double _speechRate = 1.8;

  final Color primaryPastel = const Color.fromARGB(255, 109, 152, 202);
  final Color pastelBackground = const Color.fromARGB(255, 66, 97, 117);

  // Feedback animation below options
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.2).animate(
        CurvedAnimation(parent: _animController, curve: Curves.elasticOut));

    _init();
  }

  Future<void> _init() async {
    await _tts.initTts();
    _vocabList = await _firestore.getVocab(widget.languageId);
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

  void _startTimer() {
    _timeLeft = 10;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _timeLeft--);
      if (_timeLeft <= 0) {
        t.cancel();
        _index++;
        _next();
      }
    });
  }

  void _next() {
    if (_index >= _total) {
      _showResult();
      return;
    }

    final remaining =
        _vocabList.where((v) => !_asked.contains(v.text)).toList();
    _currentWord = remaining[Random().nextInt(remaining.length)];
    _asked.add(_currentWord.text);

    _options = {_currentWord}
        .followedBy(List.generate(
            3, (_) => _vocabList[Random().nextInt(_vocabList.length)]))
        .toSet()
        .toList()
      ..shuffle();

    _tts.setSpeechRate(_speechRate);
    _tts.speak(_currentWord.text, _lang);

    _startTimer();
    setState(() => _feedback = null);
  }

  void _check(VocabModel selected) async {
    bool correct = selected.text == _currentWord.text;
    if (correct) _score++;

    await RuntimeTracker.addQuizAttempt(correct);
    await RuntimeTracker.addDailyPoints(correct ? 10 : 5);

    // Feedback below options
    setState(() => _feedback = correct ? '✅ Correct!' : '❌ Incorrect!');
    _animController.forward(from: 0);

    _timer?.cancel();
    Future.delayed(const Duration(seconds: 1), () {
      _index++;
      _next();
    });
  }

  void _toggleSpeed() {
    setState(() {
      _speechRate = _speechRate == 1.0 ? 1.8 : 1.0;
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
          child: Text('Rapid Result',
              style:
                  TextStyle(color: primaryPastel, fontWeight: FontWeight.w600)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Score: $_score / $_total',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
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
                    builder: (_) => HomeScreen(language: widget.languageId)),
                (_) => false,
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: primaryPastel),
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _index = 0;
                _score = 0;
                _asked.clear();
                _feedback = null;
              });
              _next();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_vocabList.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: pastelBackground,
      appBar: AppBar(
        backgroundColor: primaryPastel,
        elevation: 0,
        title: const Text('Rapid Quiz',
            style: TextStyle(fontWeight: FontWeight.w300, color: Colors.black)),
        actions: [
          IconButton(
              icon: const Icon(Icons.volume_up, color: Colors.black),
              onPressed: () => _tts.speak(_currentWord.text, _lang)),
          IconButton(
              icon: Icon(
                  _speechRate > 1.0
                      ? Icons.fast_forward
                      : Icons.slow_motion_video,
                  color: Colors.black),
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
                Text('${_index} / $_total',
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, color: Colors.white)),
                SizedBox(
                  width: MediaQuery.of(context).size.width - 70,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: (_index) / _total,
                      minHeight: 8,
                      backgroundColor: Colors.white,
                      color: primaryPastel,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Timer circle
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: (_timeLeft) / 10,
                      strokeWidth: 4,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      color: primaryPastel,
                    ),
                    Text(
                      '$_timeLeft',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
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
                    ..._options.map((o) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _check(o),
                            splashColor: primaryPastel.withOpacity(0.3),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16, horizontal: 16),
                              decoration: BoxDecoration(
                                color: primaryPastel.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [
                                  BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 8,
                                      offset: Offset(0, 3))
                                ],
                                border: Border.all(
                                    color: primaryPastel.withOpacity(0.5),
                                    width: 1),
                              ),
                              child: Center(
                                child: Text(
                                  o.text,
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
                                : Colors.red,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }
}
