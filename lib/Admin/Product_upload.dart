import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/v4.dart';
import 'package:watch_hub/Services/firestore_services.dart';
import 'package:watch_hub/Theme/theme.dart';
import 'package:uuid/uuid.dart';

class MyUpload extends StatefulWidget {
  const MyUpload({super.key});

  @override
  State<MyUpload> createState() => _MyUploadState();
}

class _MyUploadState extends State<MyUpload> {
  final FirestoreService _firestoreService = FirestoreService();
  File? image;
  final picker = ImagePicker();
  Uint8List? webImage;
  int rating = 0;
  TextEditingController name = TextEditingController();
  TextEditingController price = TextEditingController();
  TextEditingController specific = TextEditingController();
  TextEditingController discount = TextEditingController();

  String? stoc;
  List<String> st = ['In Stock', 'Outof Stock'];
  String? categ;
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
  bool loading = false;
  String error = '';

  final cloudinaryUrl =
      'https://api.cloudinary.com/v1_1/da8mvgjvl/image/upload';
  final uploadPreset = 'myimage';

  @override
  Widget build(BuildContext context) {
    final fs = FirebaseFirestore.instance.collection('Watch_Hub');
    Future<void> pickImage() async {
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        if (kIsWeb) {
          webImage = await picked.readAsBytes();
        } else {
          image = File(picked.path);
        }
        setState(() {});
      }
    }

    Future<void> captureimage() async {
      final picked = await picker.pickImage(source: ImageSource.camera);
      if (picked != null) {
        if (kIsWeb) {
          webImage = await picked.readAsBytes();
        } else {
          image = File(picked.path);
        }
        setState(() {});
      }
    }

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

    Future<void> prod_upload() async {
      try {
        setState(() {
          error = '';
          loading = true;
        });
        String? imageUrl;

        if (image != null || webImage != null) {
          imageUrl = await uploadToCloudinary();
        }
        if (name.text.isEmpty ||
            price.text.isEmpty ||
            stoc == null ||
            specific.text.isEmpty ||
            imageUrl == null) {
          setState(() {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Fill All Fields')));
            loading = false;
          });
          return;
        }

        // await fs.add({
        //   'name': name.text,
        //   'price': price.text,
        //   'discount': discount.text,
        //   'Stock': quantity.text,
        //   'details': details.text,
        //   'image': imageUrl,
        //   'rating': rating,
        //   'catg':
        //       'Sports Watch',
        //   'productId': Uuid().v4(),
        //   'createdAt': Timestamp.now(),
        // });
        await _firestoreService.addProduct(
          name: name.text,
          price: price.text,
          discount: discount.text,
          stock: stoc!,
          specific: specific.text,
          imageUrl: imageUrl,
          category: categ.toString(),
        );

        name.clear();
        price.clear();
        discount.clear();
        specific.clear();
        stoc = null;
        image = null;
        webImage = null;
        rating = 0;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Product Added')));
        Navigator.pop(context);
      } catch (e) {
        setState(() {
          error = e.toString();
        });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      } finally {
        setState(() {
          loading = false;
        });
      }
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              SizedBox(height: 50),
              if (kIsWeb && webImage != null)
                CircleAvatar(
                  radius: 40,
                  backgroundImage: MemoryImage(webImage!),
                ),
              // Image.memory(webImage!, height: 120),
              if (!kIsWeb && image != null)
                CircleAvatar(radius: 50, backgroundImage: FileImage(image!)),
              // Image.file(image!, height: 120),
              SizedBox(height: 30),
              Row(
                // mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      //  backgroundColor: Colors.lightBlueAccent,
                      //  foregroundColor: Colors.white,
                      //  shadowColor: Colors.blue.withOpacity(0.3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: pickImage,
                    child: const Text('Upload Image'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: captureimage,
                    child: const Text('Capture Image'),
                  ),
                ],
              ),
              SizedBox(height: 40),
              _textfield('Name', name),

              SizedBox(height: 10),
              _textfield('Price', price),

              SizedBox(height: 10),
              _textfield('Discount', discount),

              SizedBox(height: 10),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey.shade500, // Red border color
                      width: 1, // Border width
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: DropdownButton<String>(
                    focusColor: Colors.transparent,
                    underline: SizedBox(), // Remove default underline
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(16),
                    hint: Text(
                      'Select Category',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    items: cat
                        .map((y) => DropdownMenuItem(child: Text(y), value: y))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        categ = value!;
                      });
                    },
                    style: Theme.of(context).dropdownMenuTheme.textStyle,
                    iconEnabledColor: Theme.of(context).iconTheme.color,
                    dropdownColor: Colors.white,
                    value: cat.isEmpty
                        ? null
                        : categ, // Show placeholder if none selected
                  ),
                ),
              ),
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey.shade500, // Red border color
                      width: 1, // Border width
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: DropdownButton<String>(
                    focusColor: Colors.transparent,
                    underline: SizedBox(), // Remove default underline
                    isExpanded: true,
                    borderRadius: BorderRadius.circular(16),
                    hint: Text(
                      'Select Stock Avaliablity',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    items: st
                        .map((e) => DropdownMenuItem(child: Text(e), value: e))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        stoc = value!;
                      });
                    },
                    style: Theme.of(context).dropdownMenuTheme.textStyle,
                    iconEnabledColor: Theme.of(context).iconTheme.color,
                    dropdownColor: Colors.white,
                    value: st.isEmpty
                        ? null
                        : stoc, // Show placeholder if none selected
                  ),
                ),
              ),
              SizedBox(height: 10),
              _textfield('Details', specific),

              SizedBox(height: 10),

              if (loading) CircularProgressIndicator(),
              if (!loading) ...[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    //  backgroundColor: Colors.lightBlueAccent,
                    // foregroundColor: Colors.white,
                    // shadowColor: Colors.blue.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    prod_upload();
                  },
                  child: Text('Upload'),
                ),
                // Text(error),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _textfield(String label, TextEditingController cnt) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TextField(
        controller: cnt,
        style: Theme.of(context).textTheme.bodyMedium,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: Theme.of(context).textTheme.bodyMedium,

          filled: true,
          fillColor: Colors.white,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),

          // 🔲 Default Border
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),

          // 🔲 Enabled
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: Colors.grey.shade500),
          ),

          // 🔴 Focused (Primary Red)
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(
              color: Theme.of(context).primaryColor,
              width: 1.8,
            ),
          ),
        ),
      ),
    );
  }
}
