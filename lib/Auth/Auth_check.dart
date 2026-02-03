import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:watch_hub/Admin/Admin_Home.dart';
import 'package:watch_hub/Admin/menu.dart';
import 'package:watch_hub/Auth/Login.dart';
import 'package:watch_hub/User/Home.dart';
import 'package:watch_hub/User/menu.dart';
import 'package:watch_hub/User/product_view.dart';
import 'package:watch_hub/main.dart';

class Auth_check extends StatefulWidget {
  const Auth_check({super.key});

  @override
  State<Auth_check> createState() => _Auth_checkState();
}

class _Auth_checkState extends State<Auth_check> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasData) {
          return RoleCheck();
        } else {
          return Login();
        }
      },
    );
  }
}

class RoleCheck extends StatelessWidget {
  const RoleCheck({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FutureBuilder(
      future: FirebaseFirestore.instance.collection('users').doc(uid).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        final role = snapshot.data!['role'];
        if (role == 'user') {
          return userHomeScreen();
        } else if (role == 'admin') {
          return HomeScreen();
        } else {
          return Login();
        }
      },
    );
  }
}
