import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ← add this
import 'package:flutter/material.dart';
import 'package:watch_hub/Services/firestore_services.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders found'));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final data = order.data() as Map<String, dynamic>;

              final int totalQuantity =
                  (data['products'] as List?)?.fold(
                    0,
                    (sum, item) => sum! + ((item['qty'] as num?)?.toInt() ?? 0),
                  ) ??
                  0;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                elevation: 2,
                child: ExpansionTile(
                  title: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${data['orderId'] ?? '—'}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Total: Rs ${data['totalprice'] ?? '—'}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                        Text(
                          'Status: ${data['status'] ?? 'pending'}',
                          style: TextStyle(
                            color: _getStatusColor(data['status']),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: Text('Name : ${data['userdata']['name']}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.email),
                      title: Text('Email : ${data['userdata']['email']}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.phone),
                      title: Text(
                        'Phone Number : ${data['userdata']['phone']}',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.home),
                      title: Text('Address : ${data['userdata']['address']}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.post_add_outlined),
                      title: Text(
                        'Postal Code : ${data['userdata']['postal code']}',
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.receipt),
                      title: Text('Order ID: ${data['orderId'] ?? '—'}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: Text('Placed on: ${data['createdAt']}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.payment),
                      title: Text('Payment: ${data['payment method'] ?? '—'}'),
                    ),
                    const Divider(),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: const Text(
                        'Items',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ...List.generate((data['products'] as List?)?.length ?? 0, (
                      i,
                    ) {
                      final item = (data['products'] as List)[i];
                      return ListTile(
                        dense: true,
                        leading: Image.network(
                          item['image'],
                          width: 70,
                          height: 70,
                          fit: BoxFit.contain,
                        ),
                        title: Text('${item['name'] ?? 'Product'}'),
                        subtitle: Text('Qty: ${item['qty'] ?? 1}'),
                        trailing: Text('Rs ${item['price'] ?? '—'}'),
                      );
                    }),
                    const Divider(),

                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: Text(
                        'Current Status: ${data['status'] ?? 'pending'}',
                        style: TextStyle(
                          color: _getStatusColor(data['status']),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'shipped':
        return Colors.blue;
      case 'processing':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      case 'pending':
      default:
        return Colors.grey.shade700;
    }
  }
}
