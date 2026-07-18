import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'loading_screen.dart';
import 'home_screen.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() =>
      _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  final List<Map<String, String>> languages = [
    {'name': 'Japanese', 'flag': '🇯🇵'},
    {'name': 'English', 'flag': '🇬🇧'},
    {'name': 'Korean', 'flag': '🇰🇷'},
    {'name': 'Urdu', 'flag': '🇵🇰'},
    {'name': 'Spanish', 'flag': '🇪🇸'},
    {'name': 'French', 'flag': '🇫🇷'},
    {'name': 'German', 'flag': '🇩🇪'},
    {'name': 'Italian', 'flag': '🇮🇹'},
    {'name': 'Chinese', 'flag': '🇨🇳'},
    {'name': 'Arabic', 'flag': '🇸🇦'},
  ];

  String searchQuery = '';

  final List<String> supportedLanguages = [
    'japanese',
    'english',
    'korean',
    'urdu',
  ];

  @override
  Widget build(BuildContext context) {
    final filteredLanguages = languages
        .where((lang) =>
            lang['name']!.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Select Language',
          style: TextStyle(
            color: Color(0xFF102A43),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔍 Search
            TextField(
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search language...',
                prefixIcon: const Icon(Icons.search, color: Color(0xFF1D4ED8)),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            /// 🌍 Language List
            Expanded(
              child: ListView.builder(
                itemCount: filteredLanguages.length,
                itemBuilder: (context, index) {
                  final lang = filteredLanguages[index];
                  final langName = lang['name']!.toLowerCase();

                  return GestureDetector(
                    onTap: () async {
                      if (!supportedLanguages.contains(langName)) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Coming soon 🚀')),
                        );
                        return;
                      }

                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setString('selectedLanguage', langName);

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LoadingScreen(
                            language: langName,
                            nextScreen: HomeScreen(language: langName),
                          ),
                        ),
                      );
                    },
                    child: Card(
                      color: const Color(0xFFD6E4FF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: Text(
                          lang['flag']!,
                          style: const TextStyle(fontSize: 28),
                        ),
                        title: Text(
                          lang['name']!,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF102A43),
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
