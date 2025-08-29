import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/providers/cart_provider.dart';
import 'package:piesnthighs/providers/quantity_provider.dart';
import 'package:piesnthighs/screens/bottomnav.dart';
import 'package:piesnthighs/screens/contactus.dart';
import 'package:piesnthighs/screens/myorder.dart';
import 'package:piesnthighs/utils/user_preferences.dart';
import 'package:provider/provider.dart';

class Profile extends StatefulWidget {
  final bool fromBottomNav;

  const Profile({super.key, this.fromBottomNav = false});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  String userLastName = 'Only';
  String userFirstName = 'Guest';
  String userEmail = 'guest@example.com';
  String userPhone = 'No Number';

  @override
  void initState() {
    super.initState();
    loadUserInfo();
  }

  void loadUserInfo() async {
    String firstName = await getUserFirstName();
    String lastName = await getUserLastName();
    String email = await getUserEmail();
    String phone = await getUserPhone();
    setState(() {
      userFirstName = firstName.isNotEmpty ? firstName : 'Guest';
      userLastName = lastName.isNotEmpty ? lastName : 'Only';
      userEmail = email.isNotEmpty ? email : 'guest@example.com';
      userPhone = phone.isNotEmpty ? phone : 'No Number';
    });
  }

  double get totalPrice {
    final cart = Provider.of<CartProvider>(context, listen: false).cart;
    final quantityProvider = Provider.of<QuantityProvider>(
      context,
      listen: false,
    );

    double total = 0;
    if (cart != null) {
      for (var item in cart.cartItems) {
        int quantity = quantityProvider.getQuantity(item.product.id);
        total += item.price * quantity;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final cart = cartProvider.cart;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(
          children: [
            Text(
              'Profile',
              style: GoogleFonts.mochiyPopOne(
                textStyle: const TextStyle(
                  fontSize: 20,
                  color: Color(0xffD17829),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xff634A3F), width: 1.5),
                borderRadius: BorderRadius.circular(60),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(60),
                child: Image.asset(
                  'assets/dummy2.jpg',
                  height: 120,
                  width: 120,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  userFirstName,
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  userLastName,
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              userEmail,
              style: TextStyle(
                fontSize: 16,
                color: Color(0xff634A3F),
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 40),
            Column(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const MyOrder()),
                      (route) => false,
                    );
                  },
                  child: Container(
                    height: 70,
                    width: double.infinity,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xff634A3F)),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(
                            color: Colors.brown.shade100,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Icon(
                            Icons.local_shipping,
                            size: 30,
                            color: Color(0xff634A3F),
                          ),
                          // child: Image.asset(
                          //   'assets/shipping.png',
                          //   height: 30,
                          //   width: 30,
                          //   fit: BoxFit.cover,
                          // ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Orders',
                          style: TextStyle(fontSize: 20, color: Colors.black),
                        ),
                        Spacer(),
                        Icon(Icons.arrow_forward_ios),
                      ],
                    ),
                  ),
                ),
                // SizedBox(height: 15),
                // GestureDetector(
                //   onTap: () {
                //     Navigator.push(
                //       context,
                //       MaterialPageRoute(
                //         builder:
                //             (context) => Address(
                //               cartItems: cart!.cartItems,
                //               totalPrice: totalPrice,
                //             ),
                //       ),
                //     );
                //   },
                //   child: Container(
                //     height: 70,
                //     width: double.infinity,
                //     padding: EdgeInsets.all(10),
                //     decoration: BoxDecoration(
                //       border: Border.all(color: Color(0xff634A3F)),
                //       borderRadius: BorderRadius.circular(15),
                //     ),
                //     child: Row(
                //       children: [
                //         Container(
                //           height: 50,
                //           width: 50,
                //           decoration: BoxDecoration(
                //             color: Colors.brown.shade100,
                //             borderRadius: BorderRadius.circular(25),
                //           ),
                //           child: const Icon(
                //             Icons.add_home,
                //             size: 30,
                //             color: Color(0xff634A3F),
                //           ),
                //           // child: Image.asset(
                //           //   'assets/shipping.png',
                //           //   height: 30,
                //           //   width: 30,
                //           //   fit: BoxFit.cover,
                //           // ),
                //         ),
                //         const SizedBox(width: 10),
                //         const Text(
                //           'Address',
                //           style: TextStyle(fontSize: 20, color: Colors.black),
                //         ),
                //         Spacer(),
                //         Icon(Icons.arrow_forward_ios),
                //       ],
                //     ),
                //   ),
                // ),
                SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Bottomnav(initialIndex: 2),
                      ),
                      (route) => false,
                    );
                  },
                  child: Container(
                    height: 70,
                    width: double.infinity,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xff634A3F)),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(
                            color: Colors.brown.shade100,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Icon(
                            Icons.shopping_cart,
                            size: 30,
                            color: Color(0xff634A3F),
                          ),
                          // child: Image.asset(
                          //   'assets/shipping.png',
                          //   height: 30,
                          //   width: 30,
                          //   fit: BoxFit.cover,
                          // ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Cart',
                          style: TextStyle(fontSize: 20, color: Colors.black),
                        ),
                        Spacer(),
                        Icon(Icons.arrow_forward_ios),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ContactUs()),
                    );
                  },
                  child: Container(
                    height: 70,
                    width: double.infinity,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xff634A3F)),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 50,
                          width: 50,
                          decoration: BoxDecoration(
                            color: Colors.brown.shade100,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: const Icon(
                            Icons.help,
                            size: 30,
                            color: Color(0xff634A3F),
                          ),
                          // child: Image.asset(
                          //   'assets/shipping.png',
                          //   height: 30,
                          //   width: 30,
                          //   fit: BoxFit.cover,
                          // ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Contact Us',
                          style: TextStyle(fontSize: 20, color: Colors.black),
                        ),
                        Spacer(),
                        Icon(Icons.arrow_forward_ios),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
