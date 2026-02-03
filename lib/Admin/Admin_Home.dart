import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:watch_hub/Admin/Product_upload.dart';
import 'package:watch_hub/Admin/Users_view.dart';
import 'package:watch_hub/Admin/orders.dart';
import 'package:watch_hub/Admin/reviews.dart';
import 'package:watch_hub/Admin/uploadsliderImages.dart';
import 'package:watch_hub/Auth/Login.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:watch_hub/Services/auth_services.dart';
import 'package:watch_hub/Services/firestore_services.dart';
import 'package:watch_hub/Theme/theme.dart';
import 'package:watch_hub/Widget/Product_details.dart';

class Admin_Home extends StatefulWidget {
  const Admin_Home({super.key});

  @override
  State<Admin_Home> createState() => _Admin_HomeState();
}

class _Admin_HomeState extends State<Admin_Home> {
  final dox = FirebaseFirestore.instance.collection('Watch_Hub');
  File? image;
  final picker = ImagePicker();
  Uint8List? webImage;
  final cloudinaryUrl =
      'https://api.cloudinary.com/v1_1/da8mvgjvl/image/upload';
  final uploadPreset = 'myimage';
  String userName = 'Guest';
  String userEmail = '';

  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _auth = AuthService();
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
    //image update work

    Future<String?> uploadToCloudinary() async {
      try {
        var request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl));

        request.fields['upload_preset'] = uploadPreset;

        if (kIsWeb) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'file',
              webImage!,
              filename: 'web_image.jpg',
            ),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath('file', image!.path),
          );
        }

        final response = await request.send();
        final resBody = await response.stream.bytesToString();
        final data = json.decode(resBody);

        return data['secure_url'];
      } catch (e) {
        debugPrint('Cloudinary Error: $e');

        return null;
      }
    }

    delete(QueryDocumentSnapshot single) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Delete'),
            content: Text(
              'Do You Want to Delete ${single['name'] ?? ''} Product?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('Cancel', style: TextStyle(color: Colors.black)),
              ),
              TextButton(
                onPressed: () async {
                  try {
                    await _firestoreService.deleteProduct(single.id);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Product Deleted Successfully')),
                    );
                  } catch (e) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                },
                child: Text('Ok', style: TextStyle(color: Colors.red)),
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('WATCH HUB'),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MyUpload()),
          );
        },
        child: Icon(Icons.add_box_rounded),
      ),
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
                  MaterialPageRoute(builder: (context) => AdminSliderUpload()),
                );
              },
              leading: Icon(Icons.reviews, color: AppLightTheme.primaryBlue),
              title: Text('Add Slider'),
              trailing: Icon(
                Icons.arrow_forward_ios_outlined,
                color: AppLightTheme.primaryBlue,
              ),
            ),
            ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => reviews()),
                );
              },
              leading: Icon(Icons.reviews, color: AppLightTheme.primaryBlue),
              title: Text('Reviews'),
              trailing: Icon(
                Icons.arrow_forward_ios_outlined,
                color: AppLightTheme.primaryBlue,
              ),
            ),
            ListTile(
              onTap: () {
                _auth.logout();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Login()),
                );
              },
              leading: Icon(Icons.logout, color: AppLightTheme.primaryBlue),
              title: Text('LogOut'),
              trailing: Icon(
                Icons.arrow_forward_ios_outlined,
                color: AppLightTheme.primaryBlue,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder(
        stream: _firestoreService.productsStream(), // FROM SERVICE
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
          final width = MediaQuery.of(context).size.width;

          return GridView.builder(
            itemCount: data.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              crossAxisSpacing: 10,
              mainAxisExtent: 150,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final single = data[index];
              var image = single['image'] ?? '';
              final name = single['name'] ?? '';
              final price = single['price'] ?? '';
              final details = single['specific'] ?? '';
              final qty = single['Stock'] ?? '';
              final discount = single['discount'] ?? '';
              final rating = single['rating'] ?? 0;

              final dis = double.tryParse(discount) ?? 0;
              final pricenum = double.tryParse(price) ?? 0;
              final newprice = (pricenum - (pricenum * dis / 100)).round();

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetails(data: single),
                    ),
                  );
                },
                onLongPress: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      return AlertDialog(
                        title: const Text('Delete'),
                        content: Text(
                          'Do You Want to Delete ${single['name'] ?? ''} Products',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () async {
                              await _firestoreService.deleteProduct(
                                single.id,
                              ); // USE SERVICE
                              Navigator.pop(context);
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
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(10),
                                ),
                                child: Image.network(
                                  image,
                                  height: 150,
                                  width: 150,
                                  fit: BoxFit.cover,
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
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      'Rs: ',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    Text(
                                      newprice.toString(),
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                    Text(
                                      ' Rs:$price',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amberAccent,
                                    ),
                                    Text(rating.toString()),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          IconButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  TextEditingController nameCtrl =
                                      TextEditingController(
                                        text: single['name'],
                                      );
                                  TextEditingController priceCtrl =
                                      TextEditingController(
                                        text: single['price'],
                                      );
                                  TextEditingController detailsCtrl =
                                      TextEditingController(
                                        text: single['specific'],
                                      );
                                  TextEditingController stockCtrl =
                                      TextEditingController(
                                        text: single['Stock'],
                                      );
                                  List<String> stoc = [
                                    'In Stock',
                                    'Outof Stock',
                                  ];
                                  TextEditingController catCtrl =
                                      TextEditingController(
                                        text: single['catg'],
                                      );
                                  List<String> cat = [
                                    'Dress Watches',
                                    'Dive Watches',
                                    'Sports Watches',
                                    'Casual Watches',
                                    'Chronograph Watches',
                                    'Field Watches',
                                    'Pilot Watches',
                                    'Digital Watches',
                                    'Smartwatches',
                                    'Vintage Watches',
                                    'Fashion Watches',
                                    'Luxury Watches',
                                    'Minimalist Watches',
                                    'Racing Watches',
                                    'Tactical Watches',
                                  ];
                                  TextEditingController discountCtrl =
                                      TextEditingController(
                                        text: single['discount'],
                                      );

                                  return StatefulBuilder(
                                    builder: (context, matan) {
                                      Future<void> pickImage() async {
                                        final picked = await picker.pickImage(
                                          source: ImageSource.gallery,
                                        );
                                        if (picked != null) {
                                          if (kIsWeb) {
                                            webImage = await picked
                                                .readAsBytes();
                                          } else {
                                            image = File(picked.path);
                                          }
                                          matan(() {});
                                        }
                                      }

                                      return AlertDialog(
                                        title: const Text('Edit'),
                                        content: SingleChildScrollView(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (kIsWeb && webImage != null)
                                                CircleAvatar(
                                                  radius: 50,
                                                  backgroundImage: MemoryImage(
                                                    webImage!,
                                                  ),
                                                ),
                                              // Image.memory(webImage!, height: 120),
                                              if (!kIsWeb && image != null)
                                                CircleAvatar(
                                                  radius: 50,
                                                  backgroundImage: FileImage(
                                                    image!,
                                                  ),
                                                ),
                                              if (image == null ||
                                                  webImage == null)
                                                CircleAvatar(
                                                  radius: 50,
                                                  backgroundImage: NetworkImage(
                                                    single['image'],
                                                  ),
                                                ),
                                              // Image.file(image!, height: 120),
                                              Row(
                                                // mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceAround,
                                                children: [
                                                  ElevatedButton(
                                                    style: ElevatedButton.styleFrom(
                                                      //  backgroundColor: Colors.lightBlueAccent,
                                                      //  foregroundColor: Colors.white,
                                                      //  shadowColor: Colors.blue.withOpacity(0.3),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              16,
                                                            ),
                                                      ),
                                                    ),
                                                    onPressed: pickImage,
                                                    child: const Text(
                                                      'Upload Image',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              TextField(
                                                controller: nameCtrl,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: 'Name',
                                                    ),
                                              ),
                                              TextField(
                                                controller: priceCtrl,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: 'Price',
                                                    ),
                                              ),
                                              TextField(
                                                controller: detailsCtrl,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText:
                                                          'Specification',
                                                    ),
                                              ),
                                              // TextField(
                                              //   controller: qtyCtrl,
                                              //   decoration: const InputDecoration(
                                              //     labelText: 'Stock',
                                              //   ),
                                              // ),
                                              DropdownButton<String>(
                                                focusColor: Colors.transparent,
                                                underline: SizedBox(),
                                                isExpanded: true,
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                items: stoc
                                                    .map(
                                                      (s) => DropdownMenuItem(
                                                        child: Text(
                                                          s,
                                                          style: TextStyle(
                                                            color: AppLightTheme
                                                                .primaryBlue,
                                                          ),
                                                        ),
                                                        value: s,
                                                      ),
                                                    )
                                                    .toList(),
                                                onChanged: (value) {
                                                  setState(() {
                                                    stockCtrl.text = value!;
                                                  });
                                                },
                                                style: Theme.of(
                                                  context,
                                                ).dropdownMenuTheme.textStyle,
                                                iconEnabledColor: Theme.of(
                                                  context,
                                                ).iconTheme.color,
                                                dropdownColor: Colors.white,
                                                value: stockCtrl.text,
                                              ),
                                              DropdownButton<String>(
                                                focusColor: Colors.transparent,
                                                underline:
                                                    SizedBox(), // Remove default underline
                                                isExpanded: true,
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                items: cat
                                                    .map(
                                                      (c) => DropdownMenuItem(
                                                        child: Text(
                                                          c,
                                                          style: TextStyle(
                                                            color: AppLightTheme
                                                                .primaryBlue,
                                                          ),
                                                        ),
                                                        value: c,
                                                      ),
                                                    )
                                                    .toList(),
                                                onChanged: (value) {
                                                  setState(() {
                                                    catCtrl.text = value!;
                                                  });
                                                },
                                                style: Theme.of(
                                                  context,
                                                ).dropdownMenuTheme.textStyle,
                                                iconEnabledColor: Theme.of(
                                                  context,
                                                ).iconTheme.color,
                                                dropdownColor: Colors.white,
                                                value: catCtrl
                                                    .text, // Show placeholder if none selected
                                              ),
                                              TextField(
                                                controller: discountCtrl,
                                                decoration:
                                                    const InputDecoration(
                                                      labelText: 'Discount',
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              image = null;
                                              webImage = null;
                                              Navigator.pop(context);
                                            },
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () async {
                                              String? imgUrl;
                                              if (image != null ||
                                                  webImage != null) {
                                                imgUrl =
                                                    await uploadToCloudinary();
                                              }
                                              await _firestoreService
                                                  .updateProduct(
                                                    id: single.id,
                                                    name: nameCtrl.text,
                                                    price: priceCtrl.text,
                                                    discount: discountCtrl.text,
                                                    stock: stockCtrl.text,
                                                    specific: detailsCtrl.text,
                                                    catg: catCtrl.text,
                                                    imageUrl: imgUrl!,
                                                  );
                                              image = null;
                                              webImage = null;
                                              Navigator.pop(context);
                                            },
                                            child: const Text(
                                              'Update',
                                              style: TextStyle(
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                              );
                            },
                            icon: const Icon(Icons.edit, color: Colors.blue),
                          ),
                          IconButton(
                            onPressed: () {
                              delete(single);
                            },
                            icon: const Icon(Icons.delete, color: Colors.red),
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
    );
  }
}
