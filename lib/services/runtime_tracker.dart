import 'package:shared_preferences/shared_preferences.dart';

class RuntimeTracker {
  static DateTime? _sessionStart;

  // ---------------- INIT ----------------
  static Future<void> init() async {
    await logDailyUse();
  }

  // ---------------- APP LIFECYCLE ----------------
  static void onAppOpen() {
    _sessionStart = DateTime.now();
    logDailyUse();
  }

  static void onAppResume() {
    _sessionStart = DateTime.now();
  }

  static Future<void> onAppPause() async {
    await _saveSession();
  }

  static Future<void> onAppClose() async {
    await _saveSession();
  }

  static Future<void> _saveSession() async {
    if (_sessionStart == null) return;
    final duration = DateTime.now().difference(_sessionStart!);
    await logAppUsage(duration);
    _sessionStart = null;
  }

  // ---------------- STREAK ----------------
  static Future<void> logDailyUse() async {
    final prefs = await SharedPreferences.getInstance();

    final today = DateTime.now();
    final todayKey = _dateKey(today);

    final lastUsed = prefs.getString('lastUsedDate');
    int streak = prefs.getInt('streak') ?? 0;

    if (lastUsed == null) {
      // First ever launch
      streak = 1;
    } else {
      final lastDate = DateTime.parse(lastUsed);
      final diff = today.difference(lastDate).inDays;

      if (diff == 1) {
        streak++;
      } else if (diff > 1) {
        streak = 1;
      }
    }

    await prefs.setInt('streak', streak);
    await prefs.setString('lastUsedDate', todayKey);
  }

  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('streak') ?? 1;
  }

  // ---------------- QUIZ STATS ----------------
  static Future<void> addQuizAttempt(bool correct) async {
    final prefs = await SharedPreferences.getInstance();

    int attempts = prefs.getInt('totalAttempts') ?? 0;
    int corrects = prefs.getInt('totalCorrect') ?? 0;

    attempts++;
    if (correct) corrects++;

    await prefs.setInt('totalAttempts', attempts);
    await prefs.setInt('totalCorrect', corrects);
  }

  static Future<Map<String, int>> getQuizStats() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'attempts': prefs.getInt('totalAttempts') ?? 0,
      'corrects': prefs.getInt('totalCorrect') ?? 0,
    };
  }

  // ---------------- DAILY POINTS ----------------
  static Future<void> addDailyPoints(int points) async {
    final prefs = await SharedPreferences.getInstance();
    int total = prefs.getInt('dailyPoints') ?? 0;
    await prefs.setInt('dailyPoints', total + points);
  }

  static Future<int> getDailyPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('dailyPoints') ?? 0;
  }

  // ---------------- USAGE TRACKING ----------------
  static Future<void> logAppUsage(Duration duration) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _dateKey(DateTime.now());

    final prev = prefs.getDouble('usage_$key') ?? 0;
    final hours = duration.inSeconds / 3600;

    await prefs.setDouble('usage_$key', prev + hours);
  }

  static Future<Map<String, double>> getWeeklyUsage() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, double> data = {};

    final today = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final key = _dateKey(day);
      data[key] = prefs.getDouble('usage_$key') ?? 0;
    }
    return data;
  }

  // ---------------- UTIL ----------------
  static String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
