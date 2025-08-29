import 'package:flutter/material.dart';
import 'package:piesnthighs/providers/addaddress_provider.dart';
import 'package:piesnthighs/providers/address_provider.dart';
import 'package:piesnthighs/providers/addtocart_provider.dart';
import 'package:piesnthighs/providers/auth_provider.dart';
import 'package:piesnthighs/providers/cart_provider.dart';
import 'package:piesnthighs/providers/catogprovider.dart';
import 'package:piesnthighs/providers/coupon_provider.dart';
import 'package:piesnthighs/providers/homeprovider.dart';
import 'package:piesnthighs/providers/myorder_provider.dart';
import 'package:piesnthighs/providers/quantity_provider.dart';
import 'package:piesnthighs/providers/search_provider.dart';
import 'package:piesnthighs/screens/splash.dart';
import 'package:provider/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CatogProvider()..getAllCatog()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..checkLoginStatus(),
        ),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => AddToCartProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => QuantityProvider()),
        ChangeNotifierProvider(create: (_) => AddAddressProvider()),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
        ChangeNotifierProvider(create: (_) => MyOrderProvider()),
        ChangeNotifierProvider(create: (_) => CouponProvider()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const Splash(),
      ),
    );
  }
}
