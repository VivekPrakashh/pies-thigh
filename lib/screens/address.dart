// Keep your existing imports
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/model/addtocart_model.dart';
import 'package:piesnthighs/providers/address_provider.dart';
import 'package:piesnthighs/screens/addaddress.dart';
import 'package:piesnthighs/screens/checkout.dart';
import 'package:piesnthighs/utils/user_preferences.dart';
import 'package:provider/provider.dart';

class Address extends StatefulWidget {
  final List<CartItem> cartItems;
  final double totalPrice;

  const Address({super.key, required this.cartItems, required this.totalPrice});

  @override
  State<Address> createState() => _AddressState();
}

class _AddressState extends State<Address> {
  int selectedIndex = 0;
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadUserIdAndFetchAddress();
  }

  Future<void> _loadUserIdAndFetchAddress() async {
    userId = await getUserIdFromPrefs();
    if (!mounted || userId == null) return;
    Provider.of<AddressProvider>(context, listen: false).loadAddresses(userId!);
  }

  Future<void> _deleteAddress(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text("Confirm Deletion"),
            content: const Text(
              "Are you sure you want to delete this address?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("No"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text("Yes"),
              ),
            ],
          ),
    );

    if (confirm == true) {
      final success = await Provider.of<AddressProvider>(
        context,
        listen: false,
      ).deleteAddress(id);
      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Address deleted')));
        _loadUserIdAndFetchAddress();
      }
    }
  }

  void _editAddress(dynamic address) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => Addaddress(
              cartItems: widget.cartItems,
              totalPrice: widget.totalPrice,
              isEdit: true,
              existingAddress: address,
            ),
      ),
    ).then((_) => _loadUserIdAndFetchAddress()); // Refresh on return
  }

  @override
  Widget build(BuildContext context) {
    final addressProvider = Provider.of<AddressProvider>(context);
    final isLoading = addressProvider.isLoading;
    final addresses = addressProvider.addresses;

    return Scaffold(
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        child: GestureDetector(
          onTap: () {
            if (selectedIndex == -1) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please select an address')),
              );
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => Checkout(
                      cartItems: widget.cartItems,
                      totalPrice: widget.totalPrice,
                      address: addresses[selectedIndex],
                    ),
              ),
            );
          },
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xffD17829),
            ),
            child: const Align(
              alignment: Alignment.center,
              child: Text(
                'Apply',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios_new),
                  ),
                  Text(
                    'Shipping Address',
                    style: GoogleFonts.mochiyPopOne(
                      textStyle: const TextStyle(
                        fontSize: 20,
                        color: Color(0xffD17829),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40, width: 40),
                ],
              ),
              const SizedBox(height: 30),
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (addresses.isEmpty)
                const Text('No addresses found')
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      final address = addresses[index];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          padding: const EdgeInsets.all(12),

                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.white,
                            border: Border.all(
                              color:
                                  selectedIndex == index
                                      ? const Color(0xff00C767)
                                      : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.location_on, size: 40),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      address.fullAddress,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      address.landmark,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xff565656),
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Row(
                                      children: [
                                        const Text(
                                          'Mobile: ',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(address.receiverMobile),
                                      ],
                                    ),
                                    SizedBox(height: 5),
                                    Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () => _editAddress(address),
                                          child: const Text(
                                            'Edit',
                                            style: TextStyle(
                                              color: Colors.blueAccent,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 20),
                                        GestureDetector(
                                          onTap:
                                              () => _deleteAddress(address.id),
                                          child: const Text(
                                            'Delete',
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.bold,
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
                    },
                  ),
                ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) => Addaddress(
                            cartItems: widget.cartItems,
                            totalPrice: widget.totalPrice,
                          ),
                    ),
                  ).then((_) => _loadUserIdAndFetchAddress());
                },
                child: Container(
                  height: 55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.grey.shade300,
                  ),
                  child: const Align(
                    alignment: Alignment.center,
                    child: Text(
                      '+ Add New Address',
                      style: TextStyle(
                        fontSize: 17,
                        color: Color(0xff666666),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
