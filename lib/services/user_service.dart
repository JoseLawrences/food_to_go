import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String _profilePictureKey(String uid) => 'profile_picture_path_$uid';

  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    final cleanName = name.trim();

    await _db.collection('users').doc(uid).set({
      'fullName': cleanName,
      'username': cleanName,
      'email': email.trim(),
      'role': 'student',
      'contactNumber': '',
      'photoUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getProfile(
    String uid,
  ) {
    return _db.collection('users').doc(uid).get();
  }

  Future<UserProfile?> fetchProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data();

    if (data == null) return null;

    // Retrieve the profile picture path saved on this device.
    final prefs = await SharedPreferences.getInstance();
    final localPhotoPath = prefs.getString(_profilePictureKey(uid));

    // Use the local picture path instead of a Firebase Storage URL.
    final profileData = Map<String, dynamic>.from(data);

    profileData['photoUrl'] = localPhotoPath ?? '';

    return UserProfile.fromMap(uid, profileData);
  }

  Future<UserProfile> updateProfile({
    required String uid,
    required String username,
    required String contactNumber,
    File? newProfilePicture,
  }) async {
    final cleanUsername = username.trim();

    // Update account information in Firestore.
    await _db.collection('users').doc(uid).set({
      'username': cleanUsername,
      'fullName': cleanUsername,
      'contactNumber': contactNumber.trim(),
    }, SetOptions(merge: true));

    // Save the selected picture path locally.
    if (newProfilePicture != null) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        _profilePictureKey(uid),
        newProfilePicture.path,
      );
    }

    final updated = await fetchProfile(uid);

    if (updated == null) {
      throw StateError(
        'Unable to reload the updated user profile.',
      );
    }

    return updated;
  }
}