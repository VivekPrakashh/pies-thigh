import 'package:shared_preferences/shared_preferences.dart';

// Get User ID
Future<String> getUserIdFromPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('userId') ?? '';
}

// Save User Info (name & email)
Future<void> saveUserInfo(
  String firstName,
  String lastName,
  String email,
  String phone,
) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('userFirstName', firstName);
  await prefs.setString('userLastName', lastName);
  await prefs.setString('userEmail', email);
  await prefs.setString('userPhone', phone);
}

// Get User Name
Future<String> getUserFirstName() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('userFirstName') ?? 'Guest';
}

Future<String> getUserLastName() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('userLastName') ?? 'Only';
}

// Get User Email
Future<String> getUserEmail() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('userEmail') ?? 'guest@example.com';
}

// Get User Phone
Future<String> getUserPhone() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('userPhone') ?? 'No Number';
}
