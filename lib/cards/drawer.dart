import 'package:flutter/material.dart';
import 'package:piesnthighs/screens/login.dart';
import 'package:provider/provider.dart';
import 'package:piesnthighs/screens/bottomnav.dart';
import 'package:piesnthighs/screens/myorder.dart';
import 'package:piesnthighs/utils/user_preferences.dart';
import 'package:piesnthighs/providers/auth_provider.dart';

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({super.key});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  String userLastName = 'Only';
  String userFirstName = 'Guest';
  String userEmail = 'guest@example.com';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadUserInfo();
  }

  Future<void> loadUserInfo() async {
    final firstName = await getUserFirstName();
    final lastName = await getUserLastName();
    final email = await getUserEmail();
    if (!mounted) return;
    setState(() {
      userFirstName = firstName.isNotEmpty ? firstName : 'Guest';
      userLastName = lastName.isNotEmpty ? lastName : 'Only';
      userEmail = email.isNotEmpty ? email : 'guest@example.com';
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>(); // rebuilds on state change
    if (!auth.initialized) {
      return const Drawer(child: Center(child: CircularProgressIndicator()));
    }
    return Drawer(
      backgroundColor: const Color(0xff634A3F),
      child: ListView(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.brown),

            accountName: Row(
              children: [
                Text(
                  userFirstName,
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  userLastName,
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            accountEmail: Text(
              userEmail,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            currentAccountPicture: const CircleAvatar(
              backgroundImage: AssetImage('assets/dummy2.jpg'),
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.home, size: 30, color: Colors.white),
            title: const Text(
              "Home",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const Bottomnav(initialIndex: 0),
                ),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(
              Icons.shopping_cart,
              size: 30,
              color: Colors.white,
            ),
            title: const Text(
              "My Cart",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const Bottomnav(initialIndex: 2),
                ),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(Icons.person, size: 30, color: Colors.white),
            title: const Text(
              "Profile",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const Bottomnav(initialIndex: 4),
                ),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(
              Icons.local_shipping,
              size: 30,
              color: Colors.white,
            ),
            title: const Text(
              "Orders",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const MyOrder()),
                (route) => false,
              );
            },
          ),
          const SizedBox(height: 150),
          const Divider(color: Colors.white, thickness: 1.5),
          const SizedBox(height: 5),
          ListTile(
            leading: Icon(
              auth.isLoggedIn ? Icons.logout : Icons.login,
              size: 30,
              color: Colors.white,
            ),
            title: Text(
              auth.isLoggedIn ? "Sign Out" : "Sign In",
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () async {
              if (auth.isLoggedIn) {
                await auth.logout(context);
                await loadUserInfo(); // update UI to Guest
              } else {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const Login()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
