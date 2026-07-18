import 'package:flutter/material.dart';
import 'login.dart';
import 'signup.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF7FAFF), // soft white
              Color(0xFFEAF2FB), // pastel blue
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 60),

                // 🌟 Mascot + Branding
                Column(
                  children: [
                    Image.asset(
                      'assets/mascot_main.png',
                      height: 220,
                    ),

                    const SizedBox(height: 36),

                    // App Name (LARGER)
                    const Text(
                      "LingoVerse",
                      style: TextStyle(
                        fontSize: 44, // 🔥 increased
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: Color(0xFF102A43), // deep navy
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Tagline (LARGER)
                    const Text(
                      "Learn languages. The fun way.",
                      style: TextStyle(
                        fontSize: 18, // 🔥 increased
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF486581),
                      ),
                    ),

                    const SizedBox(height: 48),

                    // 🔘 Get Started Button
                    SizedBox(
                      width: 240,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1D4ED8),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignupScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          "Get Started",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // 🔘 Login Line (at bottom)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Already have an account?",
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF486581),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        "Login",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
