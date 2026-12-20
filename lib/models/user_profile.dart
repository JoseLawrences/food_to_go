import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String fullName;
  final String username;
  final String email;
  final String role;
  final String contactNumber;

  // This now holds the local profile picture path.
  final String photoUrl;

  final DateTime? createdAt;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    this.username = '',
    this.contactNumber = '',
    this.photoUrl = '',
    this.createdAt,
  });

  String get displayName =>
      username.trim().isNotEmpty ? username : fullName;

  bool get isStaff => role == 'staff' || role == 'admin';

  bool get isAdmin => role == 'admin';

  factory UserProfile.fromMap(
    String uid,
    Map<String, dynamic> map,
  ) {
    final created = map['createdAt'];
    final name = (map['fullName'] ?? '') as String;

    return UserProfile(
      uid: uid,
      fullName: name,
      username: (map['username'] ?? name) as String,
      email: (map['email'] ?? '') as String,
      role: (map['role'] ?? 'student') as String,
      contactNumber: (map['contactNumber'] ?? '') as String,
      photoUrl: (map['photoUrl'] ?? '') as String,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'username': username,
      'email': email,
      'role': role,
      'contactNumber': contactNumber,
      'photoUrl': photoUrl,
    };
  }
}