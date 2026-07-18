import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import 'login.dart';
import 'lang_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final AuthService authService = AuthService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool showPassword = false;
  bool showConfirmPassword = false;

  bool isValidEmail(String email) {
    final regex = RegExp(r"^[a-zA-Z0-9._%-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$");
    return regex.hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              //const SizedBox(height: 20),

              // Mascot
              Image.asset('assets/mascot_login_signup_loading.png',
                  height: MediaQuery.of(context).size.height * 0.22,
                  fit: BoxFit.contain),

              const SizedBox(height: 6),

              const Text(
                "JOIN US",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF102A43),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Start learning languages the fun way!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF486581),
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 32),

              _buildTextField(
                controller: nameController,
                hint: "Full Name",
                icon: Icons.person,
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: emailController,
                hint: "Email Address",
                icon: Icons.email,
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: passwordController,
                hint: "Password",
                icon: Icons.lock,
                obscureText: !showPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    showPassword ? Icons.visibility : Icons.visibility_off,
                    color: const Color(0xFF1D4ED8),
                    size: 20,
                  ),
                  onPressed: () => setState(() => showPassword = !showPassword),
                ),
                helperText: 'Must be at least 8 characters',
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: confirmPasswordController,
                hint: "Confirm Password",
                icon: Icons.lock,
                obscureText: !showConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    showConfirmPassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: const Color(0xFF1D4ED8),
                    size: 20,
                  ),
                  onPressed: () => setState(
                      () => showConfirmPassword = !showConfirmPassword),
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: 200,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D4ED8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () async {
                    String name = nameController.text.trim();
                    String email = emailController.text.trim();
                    String password = passwordController.text.trim();
                    String confirmPassword =
                        confirmPasswordController.text.trim();

                    if (name.isEmpty) return _showSnack('Enter your name!');
                    if (email.isEmpty) return _showSnack('Enter your email!');
                    if (!isValidEmail(email))
                      return _showSnack('Enter valid email!');
                    if (password.isEmpty || confirmPassword.isEmpty)
                      return _showSnack('Enter password!');
                    if (password.length < 8)
                      return _showSnack('Password min 8 chars!');
                    if (password != confirmPassword)
                      return _showSnack('Passwords do not match!');

                    try {
                      await authService.signup(email, password, name);
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setString('username', name);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LanguageSelectionScreen(),
                        ),
                      );
                    } catch (e) {
                      _showSnack(e.toString());
                    }
                  },
                  child: const Text(
                    'Sign Up',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 60),

              Column(
                children: [
                  const Divider(color: Color(0xFFE0E7FF), thickness: 1),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account?",
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF486581),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const LoginScreen()),
                          );
                        },
                        child: const Text(
                          "Login",
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1D4ED8)),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    String? helperText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: obscureText,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13),
            prefixIcon: Icon(icon, color: const Color(0xFF1D4ED8), size: 20),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4),
            child: Text(helperText,
                style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
          ),
      ],
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
