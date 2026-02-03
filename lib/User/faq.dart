import 'package:flutter/material.dart';

class FAQScreen extends StatelessWidget {
  const FAQScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text('FAQs'),
        leading: IconButton(
          style: IconButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            overlayColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SizedBox(height: 20),
          FAQTile(
            question: 'How can I place an order?',
            answer:
                'You can place an order by selecting a product, adding it to the cart, and proceeding to checkout.',
          ),
          FAQTile(
            question: 'What payment methods are supported?',
            answer:
                'We support credit cards, debit cards, UPI, net banking, and cash on delivery.',
          ),
          FAQTile(
            question: 'How can I track my order?',
            answer:
                'Once your order is shipped, you can track it from the Orders section in your profile.',
          ),
          FAQTile(
            question: 'Can I cancel or return a product?',
            answer:
                'Yes, you can cancel or return a product within 7 days of delivery, subject to our return policy.',
          ),
          FAQTile(
            question: 'How do I contact customer support?',
            answer:
                'You can reach our support team via the Help & Support section in the app.',
          ),
        ],
      ),
    );
  }
}

/// HEADER SECTION

/// FAQ TILE
class FAQTile extends StatelessWidget {
  final String question;
  final String answer;

  const FAQTile({super.key, required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: const Icon(Icons.help_outline, color: Colors.blue),
        title: Text(
          question,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        children: [
          Text(
            answer,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
