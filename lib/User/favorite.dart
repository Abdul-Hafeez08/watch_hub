import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watch_hub/Provider/cart.dart';
import 'package:watch_hub/Provider/favorite.dart';

class fav extends StatelessWidget {
  const fav({super.key});

  @override
  Widget build(BuildContext context) {
    final cartob = Provider.of<favorite_p>(context);
    final cart = Provider.of<cartprovider>(context);
    final items = cartob.items.values.toList();
    return Scaffold(
      body: cartob.items.isEmpty
          ? const Center(child: Text('Product not added on Wishlist'))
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

                              // 🔹 Name + Price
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
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // 🔹 Quantity buttons
                              Row(
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      cart.addtocart(
                                        id: item['id'],
                                        name: item['name'],
                                        image: item['image'],
                                        price: item['price'],
                                      );
                                    },
                                    label: Text(
                                      'ADD TO CART',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    icon: Icon(Icons.shopping_cart),
                                  ),
                                  SizedBox(width: 10),
                                ],
                              ),

                              // 🔹 Delete button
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
              ],
            ),
    );
  }
}
