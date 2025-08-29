import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/model/addtocart_model.dart';
import 'package:piesnthighs/providers/cart_provider.dart';
import 'package:piesnthighs/providers/quantity_provider.dart';
import 'package:piesnthighs/screens/address.dart';
import 'package:piesnthighs/screens/login.dart';
import 'package:piesnthighs/utils/user_preferences.dart';
import 'package:provider/provider.dart';

class Cart extends StatefulWidget {
  const Cart({super.key});

  @override
  State<Cart> createState() => _CartState();
}

class _CartState extends State<Cart> {
  @override
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialized) {
      _isInitialized = true;
      _loadCartData();
    }
  }

  void _loadCartData() async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final quantityProvider = Provider.of<QuantityProvider>(
      context,
      listen: false,
    );
    final userId = await getUserIdFromPrefs();

    if (userId.isNotEmpty) {
      await cartProvider.loadCart(
        userId,
        onUnauthorized: () {
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const Login()),
              (route) => false,
            );
          }
        },
      );

      // 🟢 Sync quantities with the loaded cart items
      if (cartProvider.cart != null) {
        for (var item in cartProvider.cart!.cartItems) {
          quantityProvider.setQuantity(item.product.id, item.quantity);
        }
      }
    } else {
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const Login()),
          (route) => false,
        );
      }
    }
  }

  // Map<int, int> itemQuantities = {}; // productId -> quantity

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

  // void updateQuantity(int itemId, int quantity) {
  //   setState(() {
  //     itemQuantities[itemId] = quantity;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    final quantityProvider = Provider.of<QuantityProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final cart = cartProvider.cart;

    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 40),
          Text(
            'Cart',
            style: GoogleFonts.mochiyPopOne(
              textStyle: const TextStyle(
                fontSize: 20,
                color: Color(0xffD17829),
              ),
            ),
          ),
          const SizedBox(height: 10),

          if (cartProvider.isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (cartProvider.errorMessage != null)
            Expanded(child: Center(child: Text(cartProvider.errorMessage!)))
          else if (cart == null || cart.cartItems.isEmpty)
            const Expanded(child: Center(child: Text("Cart is empty")))
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: cart.cartItems.length,
                itemBuilder: (context, index) {
                  final item = cart.cartItems[index];
                  int quantity = quantityProvider.getQuantity(item.product.id);
                  return Products(
                    item: item,
                    quantity: quantity,
                    onDeleted:
                        () => _loadCartData(), // 🟡 Refresh cart after delete
                    // quantity: itemQuantities[item.product.id] ?? 1,
                    // onQuantityChanged:
                    //     (newQty) => updateQuantity(item.product.id, newQty),
                  );
                },
              ),
            ),

          Container(
            height: 300,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 5),
                const Divider(thickness: 1.5),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Text(
                      "Sub Total",
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const Spacer(),
                    Text(
                      '₹ ${totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontFamily: 'AvenirLTStd',
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xff634A3F),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) => Address(
                              cartItems: cart!.cartItems,
                              totalPrice: totalPrice,
                            ),
                      ),
                    );
                  },
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xffD17829),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Checkout',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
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
    );
  }
}

class Products extends StatefulWidget {
  final CartItem item;
  final int quantity;
  final VoidCallback onDeleted;

  const Products({
    super.key,
    required this.item,
    required this.quantity,
    required this.onDeleted,
  });

  @override
  State<Products> createState() => _ProductsState();
}

class _ProductsState extends State<Products> {
  Future<void> _confirmAndDelete(BuildContext context) async {
    final userId = await getUserIdFromPrefs();
    final item = widget.item;
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Delete Item"),
            content: const Text("Are you sure you want to delete this item?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "Delete",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      final success = await cartProvider.deleteItem(
        userId: userId,
        itemId: item.product.id,
        price: item.price,
      );

      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Item deleted")));
        widget.onDeleted(); // 🔄 refresh cart
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Failed to delete item")));
      }
    }
  }

  bool isadded = false;
  int count = 1;
  bool isLoading = false;

  Uint8List decodeImage(String data) {
    return base64Decode(data);
  }

  @override
  void initState() {
    super.initState();
    count = widget.quantity;
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.item.product;
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final quantityProvider = Provider.of<QuantityProvider>(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(10),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            SizedBox(
              height: 98,
              width: 98,
              child:
                  product.productImagesBase64Output.isNotEmpty
                      ? Image.memory(
                        base64Decode(product.productImagesBase64Output.first),
                        fit: BoxFit.cover,
                      )
                      : Image.asset('assets/arrivals.png', fit: BoxFit.cover),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 150,
                        child: Text(
                          product.name,
                          maxLines: 2,
                          style: const TextStyle(
                            fontFamily: 'AvenirLTStd',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xff634A3F),
                          ),
                        ),
                      ),
                      Spacer(),
                      IconButton(
                        onPressed: () => _confirmAndDelete(context),
                        icon: const Icon(Icons.delete, color: Colors.red),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text(
                        'Price',
                        style: TextStyle(
                          fontFamily: 'AvenirLTStd',
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xff634A3F),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '₹ ${widget.item.price}',
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 10,
                            color: Color(0xff634A3F),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '₹ ${widget.item.discountPrice}',

                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        height: 25,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: const Color(0xffD17829),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Decrease Quantity Button
                            InkWell(
                              onTap: () {
                                if (widget.quantity > 1) {
                                  quantityProvider.decrease(
                                    widget.item.product.id,
                                  );
                                  cartProvider.updateCartQuantity(
                                    widget.item.product.id,
                                    quantityProvider.getQuantity(
                                      widget.item.product.id,
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                height: 25,
                                width: 31,
                                decoration: const BoxDecoration(
                                  color: Color(0xffD17829),
                                ),
                                child: const Align(
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.remove,
                                    size: 15,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),

                            // Quantity Display
                            Container(
                              height: 25,
                              width: 26,
                              color: Colors.white,
                              child: Align(
                                alignment: Alignment.center,
                                child: Text(widget.quantity.toString()),
                              ),
                            ),

                            // Increase Quantity Button
                            InkWell(
                              onTap: () {
                                quantityProvider.increase(
                                  widget.item.product.id,
                                );
                                cartProvider.updateCartQuantity(
                                  widget.item.product.id,
                                  quantityProvider.getQuantity(
                                    widget.item.product.id,
                                  ),
                                );
                              },
                              child: Container(
                                height: 25,
                                width: 31,
                                decoration: const BoxDecoration(
                                  color: Color(0xffD17829),
                                ),
                                child: const Align(
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.add,
                                    size: 15,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),
                      const Text(
                        'Total',
                        style: TextStyle(
                          fontFamily: 'AvenirLTStd',
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xff634A3F),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '₹ ${(widget.item.price - widget.item.discountPrice) * widget.item.quantity}',
                        style: GoogleFonts.mochiyPopOne(
                          textStyle: const TextStyle(
                            fontSize: 10,
                            color: Color(0xff634A3F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
