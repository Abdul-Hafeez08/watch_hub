import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:watch_hub/Provider/cart.dart';
import 'package:watch_hub/Provider/favorite.dart';
import 'package:watch_hub/Services/firestore_services.dart';
import 'package:watch_hub/Theme/theme.dart';
import 'package:watch_hub/User/cart.dart';
import 'package:watch_hub/User/product_view.dart';

class SearchProductsScreen extends StatefulWidget {
  const SearchProductsScreen({super.key});

  @override
  State<SearchProductsScreen> createState() => _SearchProductsScreenState();
}

class _SearchProductsScreenState extends State<SearchProductsScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  // Search & filter state
  String _searchQuery = '';
  String? _selectedFilter; // "highToLow", "lowToHigh", "discounted", "range"
  double? _minPrice;
  double? _maxPrice;

  // Local list after fetching
  List<QueryDocumentSnapshot> _allProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final snapshot = await _firestoreService.productsStream().first;
    if (mounted) {
      setState(() {
        _allProducts = snapshot.docs;
        _isLoading = false;
      });
    }
  }

  List<QueryDocumentSnapshot> get _filteredProducts {
    var list = _allProducts.where((doc) {
      final name = (doc['name'] ?? '').toString().toLowerCase();
      final catg = (doc['catg'] ?? '').toString().toLowerCase();
      final matchesSearch =
          name.contains(_searchQuery.toLowerCase()) ||
          catg.contains(_searchQuery.toLowerCase());
      return matchesSearch;
    }).toList();

    // Apply selected filter
    if (_selectedFilter == "highToLow") {
      list.sort((a, b) {
        final pa = double.tryParse(a['price'] ?? '0') ?? 0;
        final pb = double.tryParse(b['price'] ?? '0') ?? 0;
        return pb.compareTo(pa);
      });
    } else if (_selectedFilter == "lowToHigh") {
      list.sort((a, b) {
        final pa = double.tryParse(a['price'] ?? '0') ?? 0;
        final pb = double.tryParse(b['price'] ?? '0') ?? 0;
        return pa.compareTo(pb);
      });
    } else if (_selectedFilter == "discounted") {
      list = list.where((doc) {
        final d = double.tryParse(doc['discount'] ?? '0') ?? 0;
        return d > 0;
      }).toList();
      list.sort((a, b) {
        final da = double.tryParse(a['discount'] ?? '0') ?? 0;
        final db = double.tryParse(b['discount'] ?? '0') ?? 0;
        return db.compareTo(da);
      });
    } else if (_selectedFilter == "range" &&
        _minPrice != null &&
        _maxPrice != null) {
      list = list.where((doc) {
        final p = double.tryParse(doc['price'] ?? '0') ?? 0;
        return p >= _minPrice! && p <= _maxPrice!;
      }).toList();
    }

    return list;
  }

  void _showFilterDialog() {
    String? tempFilter = _selectedFilter;
    double? tempMin = _minPrice;
    double? tempMax = _maxPrice;

    final minCtrl = TextEditingController(text: tempMin?.toString() ?? '');
    final maxCtrl = TextEditingController(text: tempMax?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Filter Products"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RadioListTile<String?>(
                      value: null,
                      groupValue: tempFilter,
                      title: const Text("None (Show All)"),
                      onChanged: (v) => setDialogState(() {
                        tempFilter = v; // null
                        tempMin = null;
                        tempMax = null;
                      }),
                    ),
                    const Divider(height: 12),
                    RadioListTile<String>(
                      value: "highToLow",
                      groupValue: tempFilter,
                      title: const Text("Price: High to Low"),
                      onChanged: (v) => setDialogState(() {
                        tempFilter = v;
                        tempMin = null;
                        tempMax = null;
                      }),
                    ),
                    RadioListTile<String>(
                      value: "lowToHigh",
                      groupValue: tempFilter,
                      title: const Text("Price: Low to High"),
                      onChanged: (v) => setDialogState(() {
                        tempFilter = v;
                        tempMin = null;
                        tempMax = null;
                      }),
                    ),
                    RadioListTile<String>(
                      value: "discounted",
                      groupValue: tempFilter,
                      title: const Text(
                        "Discounted Only (High Discount First)",
                      ),
                      onChanged: (v) => setDialogState(() {
                        tempFilter = v;
                        tempMin = null;
                        tempMax = null;
                      }),
                    ),
                    RadioListTile<String>(
                      value: "range",
                      groupValue: tempFilter,
                      title: const Text("Price Range"),
                      onChanged: (v) => setDialogState(() => tempFilter = v),
                    ),
                    if (tempFilter == "range") ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: minCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Min Price (Rs)",
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => tempMin = double.tryParse(v),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: maxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Max Price (Rs)",
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => tempMax = double.tryParse(v),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedFilter = tempFilter;
                      _minPrice = tempMin;
                      _maxPrice = tempMax;

                      if (_selectedFilter != "range") {
                        _minPrice = null;
                        _maxPrice = null;
                      }
                    });
                    Navigator.pop(context);
                  },
                  child: const Text("Apply"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartob = Provider.of<cartprovider>(context);
    final favob = Provider.of<favorite_p>(context);
    final width = MediaQuery.of(context).size.width;

    final filtered = _filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: false,
          decoration: const InputDecoration(
            hintText: "Search by name or category...",
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white70),
          ),
          style: const TextStyle(color: Colors.white),
          onChanged: (value) {
            setState(() => _searchQuery = value.trim());
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            tooltip: "Filter",
            onPressed: _showFilterDialog,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => cart()),
                  ),
                  child: const Icon(
                    Icons.shopping_cart,
                    size: 28,
                    color: Colors.white,
                  ),
                ),
                if (cartob.items.isNotEmpty)
                  Positioned(
                    right: -2,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      height: 18,
                      width: 18,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          cartob.items.length.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : filtered.isEmpty
          ? const Center(
              child: Text(
                "No products found",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: filtered.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: width < 700 ? 2 : 5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 350,
              ),
              itemBuilder: (context, index) {
                final single = filtered[index];
                final id = single['productId'];
                final image = single['image'] ?? '';
                final name = single['name'] ?? '';
                final price = single['price'] ?? '';
                final discount = single['discount'] ?? '0';
                final rating = single['rating'] ?? 0;

                final dis = double.tryParse(discount) ?? 0;
                final pricenum = double.tryParse(price) ?? 0;
                final newprice = (pricenum - (pricenum * dis / 100)).round();

                return InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UserProductsView(data: single),
                      ),
                    );
                  },
                  child: Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(10),
                              ),
                              child: Image.network(
                                image,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.fitHeight,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.image_not_supported,
                                  size: 80,
                                ),
                              ),
                            ),
                            if (dis > 0)
                              Positioned(
                                top: 10,
                                left: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.black.withOpacity(0.85),
                                  ),
                                  child: Text(
                                    '-${dis.toStringAsFixed(0)}%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            // Favorite button (same logic)
                            // Positioned(
                            //   bottom: 10,
                            //   right: 10,
                            //   child: Container(
                            //     decoration: BoxDecoration(
                            //       shape: BoxShape.circle,
                            //       color: Colors.grey[300],
                            //     ),
                            //     child: IconButton(
                            //       onPressed: () {
                            //         favob.favorite(
                            //           id: id,
                            //           name: name,
                            //           price: newprice,
                            //           image: image,
                            //         );
                            //       },
                            //       icon: Icon(
                            //         favob.isFavorited(id) ? Icons.favorite : Icons.favorite_border,
                            //         color: favob.isFavorited(id) ? Colors.red : Colors.grey[600],
                            //         size: 18,
                            //       ),
                            //     ),
                            //   ),
                            // ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Row(
                            children: [
                              Text(
                                'Rs $newprice',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (dis > 0)
                                Text(
                                  'Rs $price',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8, top: 4),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                rating.toString(),
                                style: const TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Center(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              cartob.addtocart(
                                id: id,
                                name: name,
                                image: image,
                                price: newprice,
                              );
                            },
                            icon: const Icon(Icons.shopping_cart, size: 18),
                            label: const Text(
                              "ADD TO CART",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: AppLightTheme.primaryBlue,
                              ),
                              foregroundColor: AppLightTheme.primaryBlue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
