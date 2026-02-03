import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:watch_hub/Admin/Admin_Home.dart';
import 'package:watch_hub/Admin/Product_upload.dart';
import 'package:watch_hub/Auth/Auth_check.dart';
import 'package:watch_hub/Auth/Login.dart';
import 'package:watch_hub/Provider/cart.dart';
import 'package:watch_hub/Provider/favorite.dart';
import 'package:watch_hub/Theme/theme.dart';
import 'package:watch_hub/User/Home.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => cartprovider()),
        ChangeNotifierProvider(create: (context) => favorite_p()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Watch Hub',
      theme: AppLightTheme.theme(),
      home: Auth_check(),
    );
  }
}
