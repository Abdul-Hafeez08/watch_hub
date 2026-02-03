// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:carousel_slider/carousel_slider.dart';
// class AdminSliderUpload extends StatefulWidget {
//   const AdminSliderUpload({super.key});

//   @override
//   State<AdminSliderUpload> createState() => _AdminSliderUploadState();
// }

// class _AdminSliderUploadState extends State<AdminSliderUpload> {
//   final picker = ImagePicker();
//   List<Uint8List> webImages = [];
//   bool loading = false;

//   final cloudinaryUrl =
//       "https://api.cloudinary.com/v1_1/da8mvgjvl/image/upload";
//   final uploadPreset = "myimage";

//   /// PICK MULTIPLE IMAGES
//   Future<void> pickImages() async {
//     final pickedFiles = await picker.pickMultiImage();

//     if (pickedFiles.isNotEmpty) {
//       webImages.clear();
//       for (var file in pickedFiles) {
//         webImages.add(await file.readAsBytes());
//       }
//       setState(() {});
//     }
//   }

//   /// UPLOAD ONE IMAGE TO CLOUDINARY
//   Future<String?> uploadToCloudinary(Uint8List imageBytes) async {
//     try {
//       var request = http.MultipartRequest(
//         'POST',
//         Uri.parse(cloudinaryUrl),
//       );

//       request.fields['upload_preset'] = uploadPreset;

//       request.files.add(
//         http.MultipartFile.fromBytes(
//           'file',
//           imageBytes,
//           filename: 'slider.jpg',
//         ),
//       );

//       final response = await request.send();
//       final resBody = await response.stream.bytesToString();
//       final data = json.decode(resBody);

//       return data['secure_url'];
//     } catch (e) {
//       debugPrint(e.toString());
//       return null;
//     }
//   }

//   /// UPLOAD ALL IMAGES
//   Future<void> uploadSlider() async {
//     if (webImages.length < 3) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Select at least 3 images")),
//       );
//       return;
//     }

//     setState(() => loading = true);

//     List<String> imageUrls = [];

//     for (var img in webImages) {
//       final url = await uploadToCloudinary(img);
//       if (url != null) imageUrls.add(url);
//     }

//     await FirebaseFirestore.instance.collection('sliders').add({
//       "images": imageUrls,
//       "createdAt": Timestamp.now(),
//     });

//     setState(() {
//       loading = false;
//       webImages.clear();
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text("Slider Uploaded Successfully")),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Upload Slider")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             ElevatedButton(
//               onPressed: pickImages,
//               child: Text("Select Images (3–4)"),
//             ),

//             const SizedBox(height: 10),

//             Wrap(
//               spacing: 10,
//               children: webImages
//                   .map(
//                     (img) => Image.memory(
//                       img,
//                       height: 80,
//                       width: 80,
//                       fit: BoxFit.cover,
//                     ),
//                   )
//                   .toList(),
//             ),

//             const Spacer(),

//             ElevatedButton(
//               onPressed: loading ? null : uploadSlider,
//               child: loading
//                   ? CircularProgressIndicator(color: Colors.white)
//                   : Text("Upload Slider"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSliderUpload extends StatefulWidget {
  const AdminSliderUpload({super.key});

  @override
  State<AdminSliderUpload> createState() => _AdminSliderUploadState();
}

class _AdminSliderUploadState extends State<AdminSliderUpload> {
  final picker = ImagePicker();
  Uint8List? _pendingImage; // only one at a time
  bool _uploading = false;

  final cloudinaryUrl = "https://api.cloudinary.com/v1_1/da8mvgjvl/image/upload";
  final uploadPreset = "myimage";

  Future<String?> _uploadToCloudinary(Uint8List bytes) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(cloudinaryUrl));
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: 'slider_${DateTime.now().millisecondsSinceEpoch}.jpg'));

      final response = await request.send();
      final resBody = await response.stream.bytesToString();
      final data = json.decode(resBody);
      return data['secure_url'] as String?;
    } catch (e) {
      debugPrint("Upload error: $e");
      return null;
    }
  }

  Future<void> _pickAndPreview() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() => _pendingImage = bytes);
    }
  }

  Future<void> _uploadSingleImage() async {
    if (_pendingImage == null) return;

    setState(() => _uploading = true);

    final url = await _uploadToCloudinary(_pendingImage!);
    if (url == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Upload failed")),
        );
      }
      setState(() => _uploading = false);
      return;
    }

    // Get or create the latest slider document (we keep only one active slider)
    final query = await FirebaseFirestore.instance
        .collection('sliders')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      // Update existing
      final docRef = query.docs.first.reference;
      await docRef.update({
        'images': FieldValue.arrayUnion([url]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      // Create new
      await FirebaseFirestore.instance.collection('sliders').add({
        'images': [url],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    setState(() {
      _pendingImage = null;
      _uploading = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image added to slider")),
      );
    }
  }

  Future<void> _removeImage(String urlToRemove) async {
    final query = await FirebaseFirestore.instance
        .collection('sliders')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return;

    final docRef = query.docs.first.reference;
    await docRef.update({
      'images': FieldValue.arrayRemove([urlToRemove]),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Optional: if images become empty → delete document
    final snap = await docRef.get();
    final list = List<String>.from(snap['images'] ?? []);
    if (list.isEmpty) {
      await docRef.delete();
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Image removed")),
      );
    }

    // Note: image still exists in Cloudinary (needs backend delete)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Slider")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sliders')
            .orderBy('createdAt', descending: true)
            .limit(1)
            .snapshots(),
        builder: (context, snapshot) {
          List<String> currentImages = [];

          if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
            currentImages = List<String>.from(snapshot.data!.docs.first['images'] ?? []);
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Pending image preview + upload button
                if (_pendingImage != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(_pendingImage!, height: 180, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: _uploading ? null : () => setState(() => _pendingImage = null),
                        child: const Text("Cancel"),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _uploading ? null : _uploadSingleImage,
                        child: _uploading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text("Add to Slider"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ] else ...[
                  ElevatedButton.icon(
                    onPressed: _pickAndPreview,
                    icon: const Icon(Icons.add_photo_alternate),
                    label: const Text("Pick Image"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                const Text("Current Slider Images", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),

                if (currentImages.isEmpty)
                  const Center(child: Text("No images yet", style: TextStyle(color: Colors.grey))),
                
                Expanded(
                  child: ListView.builder(
                    itemCount: currentImages.length,
                    itemBuilder: (context, index) {
                      final url = currentImages[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(url, width: 60, height: 60, fit: BoxFit.cover),
                          ),
                          title: Text("Image ${index + 1}", style: const TextStyle(fontSize: 14)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeImage(url),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}