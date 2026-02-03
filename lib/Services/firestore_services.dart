import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CollectionReference _products = FirebaseFirestore.instance.collection(
    'Watch_Hub',
  );
  final CollectionReference _orders = FirebaseFirestore.instance.collection(
    'orders',
  );

  Future<void> createUser({
    required String uid,
    required String name,
    required String email,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'name': name,
      'email': email,
      'role': 'user',
      'createdAt': DateTime.now(),
    });
  }

  Future<Map<String, dynamic>?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.exists ? doc.data() : null;
  }

  Stream<QuerySnapshot> productsStream() {
    return _firestore.collection('Watch_Hub').snapshots();
  }

  Stream<QuerySnapshot> userrecordStream() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'user')
        .snapshots();
  }

  Future<void> deleteProduct(String docId) async {
    await _firestore.collection('Watch_Hub').doc(docId).delete();
  }

  Future<void> deleteuser(String uId) async {
    await _firestore.collection('users').doc(uId).delete();
  }

  Future<void> updateProduct({
    required String id,
    required String name,
    required String price,
    required String discount,
    required String catg,
    required String stock,
    required String specific,
    required String imageUrl,
  }) async {
    await _products.doc(id).update({
      'name': name,
      'price': price,
      'discount': discount,
      'Stock': stock,
      'specific': specific,
      'catg': catg,
      'image': imageUrl,
    });
  }

  Future<void> addProduct({
    required String name,
    required String price,
    required String discount,
    required String stock,
    required String specific,
    required String imageUrl,
    required String category,
  }) async {
    await _products.add({
      'name': name,
      'price': price,
      'discount': discount,
      'Stock': stock,
      'specific': specific,
      'image': imageUrl,
      'rating': '',
      'catg': category,
      'productId': Uuid().v4(),
      'createdAt': Timestamp.now(),
    });
  }

  Future<void> deleteorder(String id) async {
    await _firestore.collection('orders').doc(id).delete();
  }
 
}
