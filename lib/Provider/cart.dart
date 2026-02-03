import 'package:flutter/material.dart';

class cartprovider extends ChangeNotifier {
  Map<String, Map<String, dynamic>> items = {};
  double totalprice = 0;

  void addtocart({
    required String id,
    required String name,
    required String image,
    required int price,
  }) {
    if (items.containsKey(id)) {
      if (items[id]!['qty'] < 1) {
        items[id]!['qty'] += 1;
      }
      totalAmount();
      return;
    }

    items[id] = {
      'id': id,
      'name': name,
      'image': image,
      'price': price,
      'qty': 1,
    };
    totalAmount();
  }

  void incre(String id) {
    if (items[id]!['qty'] == 5) {
      return;
    }
    items[id]!['qty'] += 1;
    totalAmount();
  }

  void dec(String id) {
    if (items[id]!['qty'] == 1) {
      return;
    }
    items[id]!['qty'] -= 1;
    totalAmount();
  }

  void clear() {
    items.clear();
    totalprice = 0;
    notifyListeners();
  }

  void removepro(String id) {
    items.remove(id);
    totalAmount();
  }

  void totalAmount() {
    totalprice = 0;
    items.forEach((key, value) {
      totalprice += value['price'] * value['qty'];
    });
    notifyListeners();
  }
}
