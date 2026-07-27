import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:nexevent/screens/auth/login_screen.dart';
import 'package:nexevent/services/auth_service.dart';
import 'package:nexevent/ui/new_home_page.dart';

// ---- Design tokens shared with login_screen.dart ----
const Color _kPurpleTop = Color(0xFFA79CF7);
const Color _kPurpleBottom = Color(0xFF6E5DE7);
const Color _kFieldFill = Colors.white;
const Color _kFieldIcon = Color(0xFF9B93C9);
const Color _kFieldHint = Color(0xFFB3ACD6);
const Color _kSolidBtn = Color(0xFF4B3FBF);

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  String? selectedBranch;

  final List<String> branches = ["CSE", "ECE", "ME", "CE"];

  String? selectedBatch;

  final List<String> batches = ["2023-27", "2024-28", "2025-29", "2026-30"];

  Future<void> createAccount() async {
    try {
      String email = _email.text.trim();

      if (!email.endsWith("@iiitbh.ac.in")) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Only IIIT Bhagalpur official email addresses are allowed.",
            ),
            backgroundColor: Colors.red,
          ),
        );

        Navigator.pop(context);
      }
      final authService = AuthService();
      // String rollNumber = _email.text.trim().split("@")[0].split(".")[1];
      String username = _email.text.trim().split("@")[0];

      List<String> parts = username.split(".");

      if (parts.length < 2) {
        throw Exception("Invalid college email format");
      }

      String rollNumber = parts[1];
      await authService.signUp(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text.trim(),
        role: 'student',
        batch: selectedBatch!,
        branch: selectedBranch!,
        tag: 'Default',
        roll: rollNumber,
      );
    } on FirebaseAuthException catch (e) {
      final eSnackbar = SnackBar(content: Text(e.toString()));
      ScaffoldMessenger.of(context).showSnackBar(eSnackbar);
    }
  }

  List<String> roles = ['student', 'admin'];

  // Pill-shaped, filled-white field decoration to match the reference design.
  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: _kFieldHint,
        fontSize: 14.5,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(icon, color: _kFieldIcon, size: 20),
      filled: true,
      fillColor: _kFieldFill,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: _kSolidBtn, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.6),
      ),
      errorStyle: const TextStyle(
        fontSize: 11.5,
        height: 0.9,
        color: Color(0xFFFFD7D7),
      ),
    );
  }

  // Pill-shaped dropdown decoration, same footprint as the text fields.
  InputDecoration _dropdownDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: _kFieldHint,
        fontSize: 14.5,
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(icon, color: _kFieldIcon, size: 20),
      filled: true,
      fillColor: _kFieldFill,
      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: _kSolidBtn, width: 1.6),
      ),
    );
  }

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
            colors: [_kPurpleTop, _kPurpleBottom],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 28.0,
                vertical: 20.0,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ---- Illustration ----
                    // Swap this for `Image.asset('assets/images/rocket.png')`
                    // once you have the matching art asset.
                    SizedBox(
                      height: 150,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            top: 6,
                            left: 24,
                            child: Icon(
                              Icons.cloud_rounded,
                              color: Colors.white.withValues(alpha: 0.35),
                              size: 34,
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            right: 16,
                            child: Icon(
                              Icons.cloud_rounded,
                              color: Colors.white.withValues(alpha: 0.35),
                              size: 28,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                            child: const Icon(
                              Icons.person_add_rounded,
                              color: Colors.white,
                              size: 48,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Hi there!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Create Account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Join NexEvent and unlock amazing events',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Colors.white.withValues(alpha: 0.75),
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 26),

                    // Form Fields
                    TextFormField(
                      controller: _name,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontSize: 14.5),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Name is required";
                        }
                        return null;
                      },
                      decoration: _fieldDecoration(
                        hint: 'Enter your name',
                        icon: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(fontSize: 14.5),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Email is required";
                        }

                        if (!value.endsWith("@iiitbh.ac.in")) {
                          return "Only IIIT Bhagalpur official email is allowed.";
                        }

                        return null;
                      },
                      textInputAction: TextInputAction.next,
                      decoration: _fieldDecoration(
                        hint: 'Enter your email',
                        icon: Icons.email_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: selectedBranch,
                      dropdownColor: Colors.white,
                      style: const TextStyle(
                        color: Color(0xFF3A3568),
                        fontSize: 14.5,
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _kFieldIcon,
                      ),
                      decoration: _dropdownDecoration(
                        label: "Branch",
                        icon: Icons.school,
                      ),
                      items: branches.map((branch) {
                        return DropdownMenuItem(
                          value: branch,
                          child: Text(branch),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedBranch = value;
                        });
                      },
                    ),
                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      value: selectedBatch,
                      dropdownColor: Colors.white,
                      style: const TextStyle(
                        color: Color(0xFF3A3568),
                        fontSize: 14.5,
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: _kFieldIcon,
                      ),
                      decoration: _dropdownDecoration(
                        label: "Batch",
                        icon: Icons.calendar_today,
                      ),
                      items: batches.map((batch) {
                        return DropdownMenuItem(
                          value: batch,
                          child: Text(batch),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedBatch = value;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      obscureText: false,
                      style: const TextStyle(fontSize: 14.5),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Password is required";
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                      decoration: _fieldDecoration(
                        hint: 'Enter your password',
                        icon: Icons.lock_outlined,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ---- Submit button (primary / solid pill) ----
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _kSolidBtn,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: _kSolidBtn.withValues(
                            alpha: 0.6,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) {
                            return;
                          }
                          setState(() {
                            isLoading = true;
                          });

                          try {
                            await createAccount();
                            print('create account');
                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Account Created")),
                            );

                            Navigator.pushAndRemoveUntil(
                              context,

                              MaterialPageRoute(
                                builder: (_) => const NewHomePage(),
                              ),

                              (route) => false,
                            );
                          } finally {
                            if (mounted) {
                              setState(() {
                                isLoading = false;
                              });
                            }
                          }
                        },
                        child: isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Sign Up',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Toggle Auth Mode
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const loginScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
