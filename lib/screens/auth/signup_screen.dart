import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  bool obscurePassword = true;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.6, -0.9),
              radius: 1.2,
              colors: [
                const Color(0xFFE7C44D).withOpacity(0.12),
                const Color(0xFF06070A),
                const Color(0xFF06070A),
              ],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 54),
                const Center(
                  child: Column(
                    children: [
                      Text(
                        'DeenMate',
                        style: TextStyle(
                          color: Color(0xFFE7C44D),
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'YOUR SPIRITUAL COMPANION',
                        style: TextStyle(
                          color: Color(0xFF848484),
                          fontSize: 8.5,
                          letterSpacing: 1.7,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 42),
                const Center(
                  child: Text(
                    'Create an account',
                    style: TextStyle(
                      color: Color(0xFFF2F2F2),
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: 34),
                const Text(
                  'FULL NAME',
                  style: TextStyle(
                    color: Color(0xFF8A8A8A),
                    fontSize: 9,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A3A3D).withOpacity(0.78),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: nameController,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      prefixIcon: Icon(
                        Icons.person_outline,
                        color: Color(0xFF9B9B9B),
                        size: 18,
                      ),
                      hintText: 'Enter your full name',
                      hintStyle: TextStyle(
                        color: Color(0xFF8A8A8A),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'EMAIL ADDRESS',
                  style: TextStyle(
                    color: Color(0xFF8A8A8A),
                    fontSize: 9,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A3A3D).withOpacity(0.78),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: emailController,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      prefixIcon: Icon(
                        Icons.mail_outline,
                        color: Color(0xFF9B9B9B),
                        size: 18,
                      ),
                      hintText: 'Enter your email',
                      hintStyle: TextStyle(
                        color: Color(0xFF8A8A8A),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'PASSWORD',
                  style: TextStyle(
                    color: Color(0xFF8A8A8A),
                    fontSize: 9,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A3A3D).withOpacity(0.78),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      prefixIcon: const Icon(
                        Icons.lock_outline,
                        color: Color(0xFF9B9B9B),
                        size: 18,
                      ),
                      hintText: '• • • • • • • •',
                      hintStyle: const TextStyle(
                        color: Color(0xFF8A8A8A),
                        fontSize: 14,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: const Color(0xFF9B9B9B),
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE7C44D),
                      foregroundColor: const Color(0xFF111111),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: isLoading ? null : () async {
                      if (emailController.text.isEmpty || nameController.text.isEmpty || passwordController.text.isEmpty) {
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
                         return;
                      }
                      if (passwordController.text.trim().length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password must be at least 6 characters")));
                        return;
                      }

                      setState(() => isLoading = true);
                      try {
                        final userCredential =
                         await FirebaseAuth.instance.createUserWithEmailAndPassword(
                           email: emailController.text.trim(),
                           password: passwordController.text.trim(),
                         );

                         final user = userCredential.user;
                         if (user != null) {
                           await user.updateDisplayName(nameController.text.trim());

                           await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
                            'uid': user.uid,
                            'name': nameController.text.trim(),
                            'email': emailController.text.trim(),
                            'joinedAt': FieldValue.serverTimestamp(),
                            'level': 'Level 1',
                            'rank': 'Beginner',
                            'dayStreak': 0,
                            'totalPoints': 0,
                            'profileImageUrl': '',
                            'darkMode': true,
                            'prayerNotifications': true,
                            'challengeReminders': true,
                          });

                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Account created! Please log in.')),
                          );
                          Navigator.pushReplacementNamed(context, '/login');
                         }
                      } on FirebaseAuthException catch (e) {
                        String message = e.message ?? 'Signup failed';
                        if (e.code == 'email-already-in-use') message = 'This email is already registered';
                        
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                      } finally {
                        if (mounted) setState(() => isLoading = false);
                      }
                    },
                    child: isLoading 
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                      : const Text('SIGN UP  →', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.8)),
                  ),
                ),
                const SizedBox(height: 42),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: RichText(
                      text: const TextSpan(
                        text: 'Already have an account? ',
                        style: TextStyle(
                          color: Color(0xFFC7C7C7),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                        children: [
                          TextSpan(
                            text: 'Login',
                            style: TextStyle(
                              color: Color(0xFFE7C44D),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/admin-login'),
                    child: const Text(
                      'Admin? Login here',
                      style: TextStyle(
                        color: Color(0xFF444444),
                        fontSize: 10,
                        decoration: TextDecoration.underline,
                        decorationColor: Color(0xFF444444),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
