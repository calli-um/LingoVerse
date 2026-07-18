import 'package:flutter/material.dart';

class LessonCard extends StatelessWidget {
  final String title;
  final String thumbnailUrl;
  final VoidCallback onTap;
  final String? description;
  final String? duration;
  final String? difficulty;
  final Color? backgroundColor;

  const LessonCard({
    super.key,
    required this.title,
    required this.thumbnailUrl,
    required this.onTap,
    this.description,
    this.duration,
    this.difficulty,
    this.backgroundColor,
  });

  Color _difficultyColor(String? level) {
    switch (level?.toLowerCase()) {
      case 'beginner':
        return Colors.greenAccent;
      case 'intermediate':
        return Colors.orangeAccent;
      case 'expert':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                thumbnailUrl,
                width: 100,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.normal,
                        color: Colors.black87),
                  ),
                  if (description != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2.0),
                      child: Text(
                        description!,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black54),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (difficulty != null)
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _difficultyColor(difficulty),
                            shape: BoxShape.circle,
                          ),
                        ),
                      if (difficulty != null) const SizedBox(width: 6),
                      if (duration != null)
                        Text(
                          duration!,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black54),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
