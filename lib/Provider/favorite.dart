import 'package:flutter/material.dart';

class favorite_p extends ChangeNotifier {
  Map<String, Map<String, dynamic>> items = {};
  void favorite({
    required String id,
    required String name,
    required int price,
    required String image,
  }) {
    items[id] = {'id': id, 'name': name, 'image': image, 'price': price};
    notifyListeners();
  }

  void removepro(String id) {
    items.remove(id);
    notifyListeners();
  }
}
