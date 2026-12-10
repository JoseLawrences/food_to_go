import 'package:cloud_firestore/cloud_firestore.dart';

class MenuService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _outlets =>
      _db.collection('outlets');

  // OUTLETS

  Stream<QuerySnapshot<Map<String, dynamic>>> outletsStream({
    required String uid,
    required bool isAdmin,
  }) {
    if (isAdmin) return _outlets.snapshots();
    return _outlets.where('ownerUid', isEqualTo: uid).snapshots();
  }

  Future<void> addOutlet({
    required String name,
    required String description,
    required String ownerUid,
  }) {
    return _outlets.add({
      'name': name.trim(),
      'description': description.trim(),
      'ownerUid': ownerUid,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateOutlet(String outletId, Map<String, dynamic> data) {
    return _outlets.doc(outletId).update(data);
  }

  // Deletes the menu items first, because deleting an outlet
  // does not delete its subcollection.
  Future<void> deleteOutlet(String outletId) async {
    final menu = await _outlets.doc(outletId).collection('menu').get();
    for (final doc in menu.docs) {
      await doc.reference.delete();
    }
    await _outlets.doc(outletId).delete();
  }

  // MENU ITEMS

  Stream<QuerySnapshot<Map<String, dynamic>>> menuStream(String outletId) {
    return _outlets
        .doc(outletId)
        .collection('menu')
        .orderBy('name')
        .snapshots();
  }

  Future<void> addMenuItem({
    required String outletId,
    required String name,
    required String description,
    required double price,
  }) {
    return _outlets.doc(outletId).collection('menu').add({
      'name': name.trim(),
      'description': description.trim(),
      'price': price,
      'isAvailable': true,
    });
  }

  Future<void> updateMenuItem(
    String outletId,
    String itemId,
    Map<String, dynamic> data,
  ) {
    return _outlets
        .doc(outletId)
        .collection('menu')
        .doc(itemId)
        .update(data);
  }

  Future<void> deleteMenuItem(String outletId, String itemId) {
    return _outlets
        .doc(outletId)
        .collection('menu')
        .doc(itemId)
        .delete();
  }
}