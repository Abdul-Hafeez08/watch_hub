import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:watch_hub/Provider/cart.dart';
import 'package:watch_hub/User/menu.dart';

class cart extends StatelessWidget {
  const cart({super.key});

  @override
  Widget build(BuildContext context) {
    final cartob = Provider.of<cartprovider>(context);
    final items = cartob.items.values.toList();
    return Scaffold(
      body: cartob.items.isEmpty
          ? const Center(child: Text('Cart is Empty'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cartob.items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              // 🔹 Product Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  item['image'],
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                ),
                              ),

                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['name'],
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          "Rs ${item['price']} ",
                                          style: const TextStyle(
                                            color: Colors.green,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          ' X ${item['qty']} = ${item['qty'] * item['price']}',
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                    onPressed: () {
                                      cartob.dec(item['id']);
                                    },
                                  ),
                                  Text(
                                    item['qty'].toString(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () {
                                      cartob.incre(item['id']);
                                    },
                                  ),
                                ],
                              ),

                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  cartob.removepro(item['id']);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            'Total Amount = ${cartob.totalprice.toString()}',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CheckoutScreen(),
                            ),
                          );
                        },
                        label: Text(
                          'CHECKOUT',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        icon: Icon(Icons.arrow_forward_outlined),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
              ],
            ),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  bool _isLoading = false;
  String _selectedPayment = 'Cash on Delevery';
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController phone = TextEditingController();
  TextEditingController address = TextEditingController();
  TextEditingController pstcode = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final cartob = Provider.of<cartprovider>(context);
    double shipping = 150;
    double tax = 30;
    double subtotal = cartob.totalprice;
    double total = cartob.totalprice + shipping + tax;

    return Scaffold(
      // appBar: AppBar(
      //   title: const Text('Checkout'),
      //   centerTitle: true,
      //   backgroundColor: Colors.grey.shade50,
      //   foregroundColor: Colors.black87,
      //   elevation: 0,
      // ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionTitle('Delivery Address'),
                const SizedBox(height: 8),
                _AddressCard(),
                const SizedBox(height: 24),

                _SectionTitle('Your Order'),
                const SizedBox(height: 8),
                ...cartob.items.values.map((item) => _CartItemTile(item)),
                const Divider(height: 32, thickness: 1),

                _PriceRow('Subtotal', subtotal),
                _PriceRow('Shipping', shipping),
                _PriceRow('Estimated Tax', tax),
                const Divider(height: 24, thickness: 2),
                _PriceRow('Total', total, isTotal: true),
                const SizedBox(height: 32),

                _SectionTitle('Payment Method'),
                const SizedBox(height: 8),
                _PaymentOption(
                  title: 'Cash On Delevery',
                  icon: Icons.money_off,
                  selected: _selectedPayment == 'Cash On Delevery',
                  onTap: () =>
                      setState(() => _selectedPayment = 'Cash On Delevery'),
                ),
                _PaymentOption(
                  title: 'Credit / Debit Card',
                  icon: Icons.credit_card,
                  selected: _selectedPayment == 'Credit / Debit Card',
                  onTap: () =>
                      setState(() => _selectedPayment = 'Credit / Debit Card'),
                ),
                _PaymentOption(
                  title: 'JazzCash / EasyPaisa',
                  icon: Icons.payment,
                  selected: _selectedPayment == 'JazzCash / EasyPaisa',
                  onTap: () =>
                      setState(() => _selectedPayment = 'JazzCash / EasyPaisa'),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),

          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: SafeArea(
              child: ElevatedButton.icon(
                onPressed: _isLoading
                    ? null
                    : () async {
                        final uid = FirebaseAuth.instance.currentUser!.uid;
                        setState(() => _isLoading = true);
                        await Future.delayed(const Duration(seconds: 2));
                        if (!mounted) return;
                        FirebaseFirestore.instance.collection('orders').add({
                          'userId': uid,
                          'orderId': Uuid().v4(),
                          'userdata': {
                            'name': name.text,
                            'email': email.text,
                            'phone': phone.text,
                            'address': address.text,
                            'postal code': pstcode.text,
                          },
                          'products': cartob.items.values.toList(),
                          'totalprice': total,
                          'payment method': _selectedPayment,
                          'status': 'pending',
                          'createdAt': DateTime.now(),
                        });
                        name.clear();
                        email.clear();
                        phone.clear();
                        address.clear();
                        pstcode.clear();

                        setState(() => _isLoading = false);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Order placed successfully! 🎉'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        cartob.clear();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => userHomeScreen(),
                          ),
                        );

                        // In real app → Navigator.pushReplacement → Order Confirmation
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Icon(Icons.lock, size: 20),
                label: Text(
                  _isLoading
                      ? 'Processing...'
                      : 'Pay \$${(total).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _SectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _AddressCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.grey.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: 'Enter Your Name',
                prefixIcon: Icon(Icons.person),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: email,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'Enter Your Email',
                prefixIcon: Icon(Icons.email),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: phone,
              decoration: InputDecoration(
                labelText: 'Number',
                hintText: 'Enter Your Number',
                prefixIcon: Icon(Icons.phone),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: address,
              decoration: InputDecoration(
                labelText: 'Address',
                hintText: 'Enter Your Address',
                prefixIcon: Icon(Icons.home),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: pstcode,
              decoration: InputDecoration(
                labelText: 'Postal Code',
                hintText: 'Enter Your Postal Code',
                prefixIcon: Icon(Icons.post_add),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _CartItemTile(Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 64,
              height: 64,
              color: Colors.grey.shade200,
              child: Image.network(item['image'], fit: BoxFit.cover),
              // child: const Icon(Icons.watch, size: 32, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Qty: ${item['qty']}',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
              ],
            ),
          ),
          Text(
            '\$${(item['price'] as double).toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _PriceRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: isTotal ? 20 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: isTotal ? Colors.black : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _PaymentOption({
    required String title,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? Colors.black : Colors.grey.shade300,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(16),
          color: selected ? Colors.black.withOpacity(0.04) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? Colors.black : Colors.grey.shade700),
            const SizedBox(width: 12),
            Text(
              title,
              style: TextStyle(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? Colors.black : null,
              ),
            ),
            const Spacer(),
            if (selected)
              const Icon(Icons.check_circle, color: Colors.green, size: 22),
          ],
        ),
      ),
    );
  }
}
