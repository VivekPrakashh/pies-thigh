import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:piesnthighs/model/addressmodel.dart';
import 'package:piesnthighs/model/addtocart_model.dart';
import 'package:piesnthighs/providers/addaddress_provider.dart';
import 'package:piesnthighs/screens/address.dart';
import 'package:piesnthighs/utils/user_preferences.dart';
import 'package:provider/provider.dart';

class Addaddress extends StatefulWidget {
  final List<CartItem> cartItems;
  final double totalPrice;
  final AddressData? existingAddress; // ← Add this (optional)
  final bool isEdit;

  const Addaddress({
    super.key,
    required this.cartItems,
    required this.totalPrice,
    this.existingAddress,
    this.isEdit = false,
  });

  @override
  State<Addaddress> createState() => _AddaddressState();
}

class _AddaddressState extends State<Addaddress> {
  TextEditingController name = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController address = TextEditingController();
  TextEditingController landmark = TextEditingController();
  TextEditingController pin = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.existingAddress != null) {
      address.text = widget.existingAddress!.fullAddress;
      landmark.text = widget.existingAddress!.landmark;
      pin.text = widget.existingAddress!.pincode;
      name.text = widget.existingAddress!.receiverName;
      phone.text = widget.existingAddress!.receiverMobile;
    }
  }

  Future<void> handleSave(AddAddressProvider provider) async {
    if (address.text.isEmpty ||
        landmark.text.isEmpty ||
        pin.text.isEmpty ||
        name.text.isEmpty ||
        phone.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    if (pin.text.length != 6 || phone.text.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid PIN and Mobile')),
      );
      return;
    }

    final email = await getUserEmail();
    final custId = await getUserIdFromPrefs();

    // ✅ Build the update data
    final updateData = {
      "full_address": address.text.trim(),
      "landmark": landmark.text.trim(),
      "pincode": pin.text.trim(),
      "receiver_name": name.text.trim(),
      "receiver_mobile": phone.text.trim(),
      "email": email.trim(),
      "custId": custId.trim(),
    };

    if (widget.isEdit && widget.existingAddress != null) {
      // 🔄 CALL UPDATE API HERE
      final success = await provider.updateAddressAPI(
        widget.existingAddress!.id,
        updateData,
      );

      if (success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Address updated')));
        Navigator.pop(context); // or go to Address screen
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update address')),
        );
      }
    } else {
      // 👉 Regular add address flow
      await provider.addAddress(
        fullAddress: address.text,
        landmark: landmark.text,
        pincode: pin.text,
        receiverName: name.text,
        receiverMobile: phone.text,
        email: email,
        custId: custId,
      );

      if (provider.addressResponse != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => Address(
                  cartItems: widget.cartItems,
                  totalPrice: widget.totalPrice,
                ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            children: [
              // App bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios_new),
                  ),
                  Text(
                    widget.isEdit ? 'Edit Address' : 'Add New Address',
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

              // Form fields (same as before)
              buildTextField("Enter Full Address", address, maxLines: 2),
              const SizedBox(height: 15),
              buildTextField("Landmark", landmark),
              const SizedBox(height: 15),
              buildTextField(
                "Pincode",
                pin,
                keyboardType: TextInputType.number,
                maxLength: 6,
              ),
              const SizedBox(height: 15),
              buildTextField("Receiving Person’s Name", name),
              const SizedBox(height: 15),
              buildTextField(
                "Receiving Person’s Mobile Number",
                phone,
                keyboardType: TextInputType.number,
                maxLength: 10,
              ),

              const SizedBox(height: 25),

              Consumer<AddAddressProvider>(
                builder: (context, provider, _) {
                  return GestureDetector(
                    onTap: () => handleSave(provider),
                    child: Container(
                      height: 55,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: const Color(0xffD17829),
                      ),
                      child: Center(
                        child:
                            provider.isLoading
                                ? const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                )
                                : Text(
                                  widget.isEdit
                                      ? 'Update Address'
                                      : 'Save Address',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xff848484),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.grey.shade300,
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            maxLength: maxLength,
            keyboardType: keyboardType,
            decoration: const InputDecoration(
              border: InputBorder.none,
              counterText: "",
            ),
          ),
        ),
      ],
    );
  }
}
