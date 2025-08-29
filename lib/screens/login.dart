import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/providers/auth_provider.dart';
import 'package:piesnthighs/screens/bottomnav.dart';

import 'package:piesnthighs/screens/signup.dart';
import 'package:piesnthighs/services/auth_api.dart';
import 'package:piesnthighs/utils/user_preferences.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Login extends StatefulWidget {
  final bool fromProductScreen;

  const Login({super.key, this.fromProductScreen = false});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool isLoading = false;

  void _loginUser() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all fields")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await AuthAPI.login(email, password);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Login Response: $data"); //  Debug

        final token = data['access_token'];
        final userId = data['user']['id'].toString(); //  Convert to String
        final firstName = data['user']['first_name'].toString();
        final lastName = data['user']['last_name'].toString();
        final email = data['user']['email'].toString();
        final phone = data['user']['phone'].toString();

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('token', token);
        await prefs.setString('userId', userId); //  Save it
        await saveUserInfo(firstName, lastName, email, phone);
        // THEN update provider state:
        context.read<AuthProvider>().loginSuccess(userId);

        print("Saved userId: $userId"); //  Confirm in terminal
        print("Loaded phone: $phone");

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Login successful")));

        if (widget.fromProductScreen) {
          Navigator.pop(context); // go back to Product screen
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => const Bottomnav(),
            ), // or your dashboard
          );
        }
        // or your main screen
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login failed: ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanUpdate: (details) {
        // Swipe in any direction
        if (details.delta.dx.abs() > 20 || details.delta.dy.abs() < 10) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const Bottomnav(initialIndex: 0),
            ),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        body:
        // Background Image
        Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/background.png'), // path to your image
              fit: BoxFit.cover,
            ),
          ),
          child: // Foreground Content
              Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 420,
                  width: 380,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(
                      0.7,
                    ), // optional background for contrast

                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Login',
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 25,
                            color: Color(0xff634A3F),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Access your account and enjoy our treats!',
                        style: TextStyle(
                          fontFamily: 'Avenir',
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xff525252),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Username TextField
                      SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: TextField(
                          controller: _emailController,
                          style: const TextStyle(
                            fontFamily: 'Avenir',
                            fontSize: 16,
                            color: Color(0xff1C1C1C),
                          ),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.person_2_outlined,
                              color: Color(0xff1C1C1C),
                            ),
                            hintText: 'Username',
                            hintStyle: const TextStyle(
                              fontFamily: 'Avenir',
                              fontSize: 16,
                              color: Color(0xff1C1C1C),
                            ),
                            filled: true,
                            fillColor: const Color(0xffF9F9F9),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xff999999),
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xffD17829),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Password TextField
                      SizedBox(
                        height: 50,
                        width: double.infinity,
                        child: TextField(
                          controller: _passwordController,
                          obscureText: true, // Hides the password
                          style: const TextStyle(
                            fontFamily: 'Avenir',
                            fontSize: 16,
                            color: Color(0xff1C1C1C),
                          ),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              color: Color(0xff1C1C1C),
                            ),
                            hintText: 'Password',
                            hintStyle: const TextStyle(
                              fontFamily: 'Avenir',
                              fontSize: 16,
                              color: Color(0xff1C1C1C),
                            ),
                            filled: true,
                            fillColor: const Color(0xffF9F9F9),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xff999999),
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xffD17829),
                                width: 1.5,
                              ),
                            ),
                            // 👁️ Suffix eye icon button
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: const Color(0xff1C1C1C),
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: isLoading ? null : _loginUser,
                        child: Container(
                          height: 40,
                          width: 100,
                          decoration: BoxDecoration(
                            color: const Color(0xff634A3F),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Center(
                            child:
                                isLoading
                                    ? const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    )
                                    : const Text(
                                      'Login',
                                      style: TextStyle(
                                        fontFamily: 'Avenir',
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const Signup()),
                          );
                        },
                        child: const Text(
                          'Register Your account',
                          style: TextStyle(
                            fontFamily: 'Avenir',
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Color(0xff1C1C1C),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => const Bottomnav(initialIndex: 0),
                            ),
                            (route) => false,
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 30,
                              width: 30,
                              child: Icon(
                                Icons.arrow_back,
                                color: Color(0xff634A3F),
                              ),
                            ),

                            const Text(
                              'Back to Home',
                              style: TextStyle(
                                fontFamily: 'Avenir',
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                color: Color(0xff634A3F),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
