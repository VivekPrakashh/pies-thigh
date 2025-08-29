import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Mynotification extends StatefulWidget {
  const Mynotification({super.key});

  @override
  State<Mynotification> createState() => _MynotificationState();
}

class _MynotificationState extends State<Mynotification> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        child: Column(children: [
          Text('Notification',
              style: GoogleFonts.mochiyPopOne(
                textStyle:
                    const TextStyle(fontSize: 20, color: Color(0xffD17829)),
              )),
          const SizedBox(
            height: 10,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                  children: List.generate(
                3,
                (index) => const Yournotification(),
              )),
            ),
          ),
        ]),
      ),
    ));
  }
}

class Yournotification extends StatefulWidget {
  const Yournotification({super.key});

  @override
  State<Yournotification> createState() => _YournotificationState();
}

class _YournotificationState extends State<Yournotification> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(10),
        // height: 100,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
                color: Colors.brown.shade100,
                borderRadius: BorderRadius.circular(40)),
            child: const Icon(
              Icons.local_shipping_outlined,
              size: 40,
              color: Color(0xff634A3F),
            ),
            // child: Image.asset(
            //   'assets/shipping.png',
            //   height: 30,
            //   width: 30,
            //   fit: BoxFit.cover,
            // ),
          ),
          const SizedBox(
            width: 10,
          ),
          const Expanded(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order Shipped',
                        style: TextStyle(
                            fontFamily: 'AvenirLTStd',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff634A3F)),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Text(
                    'Enjoy free shipping on all U.S. orders or orders above ₹200. Enjoy free shipping on all U.S. orders or orders above ₹200. Enjoy free shipping on all U.S. orders or orders above ₹200',
                    style: TextStyle(
                        fontFamily: 'AvenirLTStd',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xff777777)),
                    maxLines: 3,
                  ),
                ]),
          ),
        ]),
      ),
    );
  }
}
