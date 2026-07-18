class ProgressModel {
  final String languageId;
  final int lessonsCompleted;
  final int quizzesTaken;
  final double quizAccuracy; // in %
  final int dailyStreak; // number of consecutive days
  final Map<String, double> weeklyProgress; // day: accuracy %

  ProgressModel({
    required this.languageId,
    required this.lessonsCompleted,
    required this.quizzesTaken,
    required this.quizAccuracy,
    required this.dailyStreak,
    required this.weeklyProgress,
  });
}
