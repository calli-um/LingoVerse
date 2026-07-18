import 'package:flutter/material.dart';
import 'dart:async';

class LoadingScreen extends StatefulWidget {
  final String language;
  final Widget nextScreen;

  const LoadingScreen({
    super.key,
    required this.language,
    required this.nextScreen,
  });

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progress;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();

    Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => widget.nextScreen),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double barWidth = 260;
    const double barHeight = 16;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// 🐣 Mascot + Progress Bar
            SizedBox(
              width: barWidth,
              height: 70,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  /// 🟦 Background Bar
                  Container(
                    width: barWidth,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3ECFF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),

                  /// 🟩 Filled Bar
                  AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) {
                      return Container(
                        width: barWidth * _progress.value,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 122, 146, 202),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      );
                    },
                  ),

                  /// 🐥 Mascot moving with bar
                  AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) {
                      return Positioned(
                        left: (barWidth - 40) * _progress.value,
                        bottom: 22,
                        child: Image.asset(
                          'assets/mascot_login_signup_loading.png',
                          width: 50,
                          height: 50,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// 📝 Loading Text
            Text(
              'Loading ${widget.language[0].toUpperCase()}${widget.language.substring(1)}...',
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF0E0B4E),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
