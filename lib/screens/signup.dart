import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/screens/login.dart';
import 'package:piesnthighs/services/auth_api.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  //For Snackbar Message
  void showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmpasswordController = TextEditingController();

  bool isLoading = false;
  String error = '';

  Future<void> registerUser() async {
    final firstName = _firstnameController.text.trim();
    final lastName = _lastnameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmpasswordController.text;

    // --- Validation ---
    if (firstName.isEmpty ||
        lastName.isEmpty ||
        phone.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showSnackBar('Please fill all the fields');
      return;
    }

    if (phone.length < 10 || !RegExp(r'^\d+$').hasMatch(phone)) {
      showSnackBar('Enter a valid phone number');
      return;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      showSnackBar('Enter a valid email address');
      return;
    }

    if (password != confirmPassword) {
      showSnackBar('Passwords do not match');
      return;
    }

    if (password.length < 6) {
      showSnackBar('Password must be at least 6 characters');
      return;
    }

    // --- API Call ---
    setState(() {
      isLoading = true;
    });

    try {
      final response = await AuthAPI.register(
        firstName,
        lastName,
        phone,
        email,
        password,
        confirmPassword,
      );

      setState(() => isLoading = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        showSnackBar('Registered Successfully!');
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const Login()),
        );
      } else {
        final data = jsonDecode(response.body);
        showSnackBar(data['message'] ?? 'Signup failed');
      }
    } catch (e) {
      setState(() => isLoading = false);
      showSnackBar('Something went wrong. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            children: [
              Container(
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
                      'Register',
                      style: GoogleFonts.mochiyPopOne(
                        textStyle: const TextStyle(
                          fontSize: 25,
                          color: Color(0xff634A3F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Sign up to begin your journey with us!',
                      style: TextStyle(
                        fontFamily: 'Avenir',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Color(0xff525252),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Name *',
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Color(0xff000000),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          height: 50,
                          width: 170,
                          child: TextField(
                            controller: _firstnameController,
                            style: const TextStyle(
                              fontFamily: 'Avenir',
                              fontSize: 16,
                              color: Color(0xff1C1C1C),
                            ),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 15,
                              ),
                              hintText: 'First Name',
                              hintStyle: const TextStyle(
                                fontFamily: 'Avenir',
                                fontSize: 16,
                                color: Color(0xff1C1C1C),
                              ),
                              filled: true,
                              fillColor: const Color(0xffF9F9F9),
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
                                  color: Color(
                                    0xffD17829,
                                  ), // Optional: focus color
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 50,
                          width: 170,
                          child: TextField(
                            controller: _lastnameController,
                            style: const TextStyle(
                              fontFamily: 'Avenir',
                              fontSize: 16,
                              color: Color(0xff1C1C1C),
                            ),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 15,
                              ),
                              hintText: 'Last Name',
                              hintStyle: const TextStyle(
                                fontFamily: 'Avenir',
                                fontSize: 16,
                                color: Color(0xff1C1C1C),
                              ),
                              filled: true,
                              fillColor: const Color(0xffF9F9F9),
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
                                  color: Color(
                                    0xffD17829,
                                  ), // Optional: focus color
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Phone *',
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Color(0xff000000),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          fontFamily: 'Avenir',
                          fontSize: 16,
                          color: Color(0xff1C1C1C),
                        ),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 15,
                          ),
                          hintText: 'Phone Number',
                          hintStyle: const TextStyle(
                            fontFamily: 'Avenir',
                            fontSize: 16,
                            color: Color(0xff1C1C1C),
                          ),
                          filled: true,
                          fillColor: const Color(0xffF9F9F9),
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
                              color: Color(0xffD17829), // Optional: focus color
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Email *',
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Color(0xff000000),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(
                          fontFamily: 'Avenir',
                          fontSize: 16,
                          color: Color(0xff1C1C1C),
                        ),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 15,
                          ),
                          hintText: 'Email Id',
                          hintStyle: const TextStyle(
                            fontFamily: 'Avenir',
                            fontSize: 16,
                            color: Color(0xff1C1C1C),
                          ),
                          filled: true,
                          fillColor: const Color(0xffF9F9F9),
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
                              color: Color(0xffD17829), // Optional: focus color
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Password *',
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Color(0xff000000),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          height: 50,
                          width: 170,
                          child: TextField(
                            controller: _passwordController,
                            obscureText: true,
                            style: const TextStyle(
                              fontFamily: 'Avenir',
                              fontSize: 16,
                              color: Color(0xff1C1C1C),
                            ),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 15,
                              ),
                              hintText: 'Password',
                              hintStyle: const TextStyle(
                                fontFamily: 'Avenir',
                                fontSize: 16,
                                color: Color(0xff1C1C1C),
                              ),
                              filled: true,
                              fillColor: const Color(0xffF9F9F9),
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
                                  color: Color(
                                    0xffD17829,
                                  ), // Optional: focus color
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 50,
                          width: 170,
                          child: TextField(
                            controller: _confirmpasswordController,
                            style: const TextStyle(
                              fontFamily: 'Avenir',
                              fontSize: 16,
                              color: Color(0xff1C1C1C),
                            ),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 15,
                              ),
                              hintText: 'Confirm Password',
                              hintStyle: const TextStyle(
                                fontFamily: 'Avenir',
                                fontSize: 16,
                                color: Color(0xff1C1C1C),
                              ),
                              filled: true,
                              fillColor: const Color(0xffF9F9F9),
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
                                  color: Color(
                                    0xffD17829,
                                  ), // Optional: focus color
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    GestureDetector(
                      onTap: isLoading ? null : registerUser,

                      child: Container(
                        height: 40,
                        width: 120,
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
                                    'Register Now',
                                    style: TextStyle(
                                      fontFamily: 'Avenir',
                                      fontSize: 16,
                                      color: Color(0xffFFFFFF),
                                    ),
                                  ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
