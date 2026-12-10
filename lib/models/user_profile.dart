import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String fullName;
  final String email;
  final String role; // 'student', 'staff' or 'admin' // admin gets to add outlets while staff can add menu and change prices
  final DateTime? createdAt;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.role,
    this.createdAt,
  });

  bool get isStaff => role == 'staff' || role == 'admin';
  bool get isAdmin => role == 'admin';

  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    final created = map['createdAt'];

    return UserProfile(
      uid: uid,
      fullName: (map['fullName'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      role: (map['role'] ?? 'student') as String,
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'role': role,
    };
  }
}