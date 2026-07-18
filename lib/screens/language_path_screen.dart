import 'package:flutter/material.dart';
import 'learn_screen.dart';

class LanguagePathScreen extends StatelessWidget {
  final String language; // e.g. "Japanese"
  const LanguagePathScreen({super.key, required this.language});

  // Map language to flag emoji
  String getFlag(String language) {
    switch (language.toLowerCase()) {
      case 'japanese':
        return '🇯🇵';
      case 'korean':
        return '🇰🇷';
      case 'urdu':
        return '🇵🇰';
      case 'english':
        return '🇬🇧';
      default:
        return '🌐';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$language Path')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _item(Icons.book_outlined, 'Lessons', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LearnScreen(languageId: language),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _item(IconData icon, String title, VoidCallback onTap) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
