import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthAPI {
  static Future<http.Response> register(
    String firstName,
    String lastName,
    String phone,
    String email,
    String password,
    String confirmPassword,
  ) {
    return http.post(
      Uri.parse(
        'https://prajnabyparth.com/api/register/',
      ), // Adjust endpoint if needed
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'first_name': firstName,
        'last_name': lastName,
        'phone': phone,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
      }),
    );
  }

  static Future<http.Response> login(String email, String password) {
    return http.post(
      Uri.parse('https://prajnabyparth.com/api/login/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
  }
}
