import 'package:flutter/material.dart';
import 'package:watch_hub/Admin/Admin_Home.dart';
import 'package:watch_hub/Theme/theme.dart';
import 'package:watch_hub/User/Home.dart';
import 'package:watch_hub/User/cart.dart';
import 'package:watch_hub/User/favorite.dart';
import 'package:watch_hub/User/orders.dart';

class userHomeScreen extends StatefulWidget {
  const userHomeScreen({super.key});

  @override
  State<userHomeScreen> createState() => _userHomeScreenState();
}

class _userHomeScreenState extends State<userHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [UserHome(), fav(),MyOrdersScreen()];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: AppLightTheme.primaryBlue,
        unselectedItemColor: Colors.black,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Wishlist',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Order',
          ),
        ],
      ),
    );
  }
}
