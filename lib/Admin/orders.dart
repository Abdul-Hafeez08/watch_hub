import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:watch_hub/Services/firestore_services.dart';
import 'package:watch_hub/Theme/theme.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  @override
  Widget build(BuildContext context) {
    final FirestoreService _firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Total Orders')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No Orders Found'));
          }

          final orders = snapshot.data!.docs;

          final int processingOrders = orders.where((o) {
            final data = o.data() as Map<String, dynamic>;
            return data['status'] == 'pending' ||
                data['status'] == 'processing';
          }).length;

          final double processingTotal = orders.fold(0, (sum, o) {
            final data = o.data() as Map<String, dynamic>;
            if (data['status'] == 'pending' || data['status'] == 'processing') {
              return sum + (data['totalprice'] as num).toDouble();
            }
            return sum;
          });

          final int completedOrders = orders.where((o) {
            final data = o.data() as Map<String, dynamic>;
            return data['status'] == 'delivered';
          }).length;

          final double completedTotal = orders.fold(0, (sum, o) {
            final data = o.data() as Map<String, dynamic>;
            if (data['status'] == 'delivered') {
              return sum + (data['totalprice'] as num).toDouble();
            }
            return sum;
          });

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: SummaryCards(
                  processingOrders: processingOrders,
                  processingTotal: processingTotal,
                  completedOrders: completedOrders,
                  completedTotal: completedTotal,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final data = order.data() as Map<String, dynamic>;

                    final int totalQuantity = (data['products'] as List).fold(
                      0,
                      (sum, item) => sum + (item['qty'] as int),
                    );

                    return InkWell(
                      onLongPress: () {
                        showDialog(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text('Delete'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Do You Want to Delete This Order?',
                                  ),
                                  const SizedBox(height: 8),
                                  Text('Name: ${data['userdata']['name']}'),
                                  Text('Email: ${data['userdata']['email']}'),
                                  Text('Total Quantity: $totalQuantity'),
                                  Text('Total Price: ${data['totalprice']}'),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    _firestoreService.deleteorder(order.id);
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Order Deleted Successfully',
                                        ),
                                      ),
                                    );
                                    setState(() {});
                                  },
                                  child: const Text(
                                    'Ok',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      child: Card(
                        color: AppLightTheme.primaryBlue,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ExpansionTile(
                          collapsedIconColor: Colors.white,
                          iconColor: Colors.white,
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          childrenPadding: const EdgeInsets.only(bottom: 12),
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.person, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      data['userdata']['name'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.email, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      data['userdata']['email'],
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Chip(
                                    backgroundColor: Colors.white,
                                    avatar: const Icon(
                                      Icons.shopping_cart,
                                      size: 16,
                                      color: Colors.blue,
                                    ),
                                    label: Text('Qty: $totalQuantity'),
                                  ),
                                  const SizedBox(width: 8),
                                  Chip(
                                    backgroundColor: Colors.white,
                                    avatar: const Icon(
                                      Icons.money,
                                      size: 16,
                                      color: Colors.blue,
                                    ),
                                    label: Text('${data['totalprice']}'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: _StatusDropdown(
                            orderDocId: order.id,
                            currentStatus: data['status'],
                          ),
                          children: [
                            const Divider(color: Colors.white24),
                            _detailTile(Icons.badge, 'Order ID', data['orderId']),
                            _detailTile(Icons.phone, 'Phone', data['userdata']['phone']),
                            _detailTile(Icons.location_on, 'Address', data['userdata']['address']),
                            _detailTile(Icons.local_post_office, 'Postal Code', data['userdata']['postal code']),
                            const Divider(),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: const Text(
                                'Products',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            ...List.generate(
                              (data['products'] as List).length,
                              (i) {
                                final item = data['products'][i];
                                return ListTile(
                                  dense: true,
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      item['image'],
                                      width: 55,
                                      height: 55,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  title: Text(
                                    item['name'],
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  subtitle: Text(
                                    'Qty: ${item['qty']}',
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                  trailing: Text(
                                    'Rs ${item['price']}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Divider(),
                            _detailTile(Icons.receipt, 'Total', 'Rs ${data['totalprice']}'),
                            _detailTile(Icons.payment, 'Payment', data['payment method']),
                            _detailTile(Icons.info, 'Status', data['status']),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class SummaryCards extends StatelessWidget {
  final int processingOrders;
  final double processingTotal;
  final int completedOrders;
  final double completedTotal;

  const SummaryCards({
    super.key,
    required this.processingOrders,
    required this.processingTotal,
    required this.completedOrders,
    required this.completedTotal,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Card(
            color: Colors.orange,
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.timelapse, color: Colors.white, size: 30),
                  const SizedBox(height: 8),
                  const Text('Processing', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text(
                    '$processingOrders',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rs ${processingTotal.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Card(
            color: Colors.green,
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white, size: 30),
                  const SizedBox(height: 8),
                  const Text('Completed', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text(
                    '$completedOrders',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rs ${completedTotal.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}


class _StatusDropdown extends StatelessWidget {
  final String orderDocId;
  final String currentStatus;

  const _StatusDropdown({
    required this.orderDocId,
    required this.currentStatus,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: currentStatus,
      dropdownColor: AppLightTheme.primaryBlue,
      underline: Container(),
      icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      items: const [
        DropdownMenuItem(
          value: 'pending',
          child: Text('Pending', style: TextStyle(color: Colors.white)),
        ),
        DropdownMenuItem(
          value: 'processing',
          child: Text('Processing', style: TextStyle(color: Colors.white)),
        ),
        DropdownMenuItem(
          value: 'shipped',
          child: Text('Shipped', style: TextStyle(color: Colors.white)),
        ),
        DropdownMenuItem(
          value: 'delivered',
          child: Text('Delivered', style: TextStyle(color: Colors.white)),
        ),
        DropdownMenuItem(
          value: 'cancelled',
          child: Text('Cancelled', style: TextStyle(color: Colors.white)),
        ),
      ],
      onChanged: (newStatus) async {
        if (newStatus == null) return;

        await FirebaseFirestore.instance
            .collection('orders')
            .doc(orderDocId)
            .update({'status': newStatus});

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Status updated to $newStatus')));
      },
    );
  }
}

Widget _infoChip({required IconData icon, required String label}) {
  return Chip(
    backgroundColor: Colors.blue.shade50,
    avatar: Icon(icon, size: 16, color: Colors.blue),
    label: Text(label),
  );
}

Widget _detailTile(IconData icon, String title, String value) {
  return ListTile(
    leading: Icon(icon, color: Colors.blue),
    title: Text(title),
    subtitle: Text(value),
  );
}
