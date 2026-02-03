import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:watch_hub/Auth/Login.dart';
import 'package:watch_hub/Provider/cart.dart';
import 'package:watch_hub/Provider/favorite.dart';
import 'package:watch_hub/Services/auth_services.dart';
import 'package:watch_hub/Services/firestore_services.dart';
import 'package:watch_hub/Theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:watch_hub/User/cart.dart';
import 'package:watch_hub/User/customer.dart';
import 'package:watch_hub/User/faq.dart';
import 'package:watch_hub/User/product_view.dart';
import 'package:watch_hub/User/profile.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:watch_hub/User/search.dart';
import 'package:watch_hub/Widget/slider.dart';

class UserHome extends StatefulWidget {
  const UserHome({super.key});

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _auth = AuthService();
  bool _isFavorited = false;
  String userName = 'Guest';
  String userEmail = '';
  Future<void> loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final data = await _firestoreService.getUser(uid);
    if (data != null) {
      setState(() {
        userName = data['name'] ?? 'Guest';
        userEmail = data['email'] ?? '';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  @override
  Widget build(BuildContext context) {
    final cartob = Provider.of<cartprovider>(context);
    final favob = Provider.of<favorite_p>(context);
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(userName.toUpperCase()),
              accountEmail: Text(userEmail),
            ),
            ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UserProfile()),
                );
              },
              leading: Icon(Icons.person, color: AppLightTheme.primaryBlue),
              title: Text('Profile'),
              trailing: Icon(
                Icons.arrow_forward_ios_outlined,
                color: AppLightTheme.primaryBlue,
              ),
            ),
            ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => customer_s()),
                );
              },
              leading: Icon(Icons.phone, color: AppLightTheme.primaryBlue),
              title: Text('Customer Support'),
              trailing: Icon(
                Icons.arrow_forward_ios_outlined,
                color: AppLightTheme.primaryBlue,
              ),
            ),
            ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => FAQScreen()),
                );
              },
              leading: Icon(
                Icons.question_answer,
                color: AppLightTheme.primaryBlue,
              ),
              title: Text('FAQ'),
              trailing: Icon(
                Icons.arrow_forward_ios_outlined,
                color: AppLightTheme.primaryBlue,
              ),
            ),

            ListTile(
              onTap: () {
                _auth.logout();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => Login()),
                );
              },
              title: Text('LogOut'),
              leading: Icon(Icons.logout, color: AppLightTheme.primaryBlue),

              trailing: Icon(
                Icons.arrow_forward_ios_outlined,
                color: AppLightTheme.primaryBlue,
              ),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SearchProductsScreen()),
              );
            },
            icon: Icon(Icons.search),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 7),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => cart()),
                    );
                  },
                  child: Icon(
                    Icons.shopping_cart,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => cart()),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.all(2),
                      height: 18,
                      width: 18,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          cartob.items.length.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        title: Text('WatchHub'),
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            style: IconButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              overlayColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
            ),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
            icon: const Icon(Icons.menu),
          ),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(0, 8, 0, 12),
            child: HomeSlider(),
          ),
          Expanded(
            child: StreamBuilder(
              stream: _firestoreService.productsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No Data'));
                }

                final data = snapshot.data!.docs;

                return GridView.builder(
                  itemCount: data.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: width < 700 ? 2 : 5,
                    crossAxisSpacing: 10,
                    mainAxisExtent: 350,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final single = data[index];
                    final id = single['productId'];
                    final image = single['image'] ?? '';
                    final name = single['name'] ?? '';
                    final price = single['price'] ?? '';
                    final details = single['specific'] ?? '';
                    final qty = single['Stock'] ?? '';
                    final discount = single['discount'] ?? '';
                    final rating = single['rating'] ?? 0;

                    final dis = double.tryParse(discount) ?? 0;
                    final pricenum = double.tryParse(price) ?? 0;
                    final newprice = (pricenum - (pricenum * dis / 100))
                        .round();

                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                UserProductsView(data: single),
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
                                        color: Colors.black,
                                      ),
                                      child: Text(
                                        '-${dis.toString()}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  bottom: 10,
                                  right: 10,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.grey[300],
                                    ),
                                    child: IconButton(
                                      onPressed: () {
                                        favob.favorite(
                                          id: id,
                                          name: name,
                                          price: newprice,
                                          image: image,
                                        );

                                        _isFavorited = !_isFavorited;
                                      },
                                      icon: Icon(
                                        _isFavorited
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: _isFavorited
                                            ? Colors.red
                                            : Colors.grey[600],
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Row(
                                children: [
                                  Row(
                                    children: [
                                      const Text(
                                        'Rs: ',
                                        maxLines: 1,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      Text(
                                        newprice.toString(),
                                        maxLines: 1,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    ' Rs:$price',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amberAccent,
                                ),
                                Text(
                                  rating.toString(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    cartob.addtocart(
                                      id: id,
                                      name: name,
                                      image: image,
                                      price: newprice,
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
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
