// إعداد الطلاب: محمد العريقي، عمرو البناء، علي العامري - المشروع النهائي فلاتر - اشراف الدكتور/بديع الملك ، الجامعة الوطنية
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:suqya/features/auth/data/models/user_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserModel> uploadProfileImage(File file);
  Future<UserModel> updateProfileData(String newName, String newPhone);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final FirebaseStorage firebaseStorage;

  ProfileRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.firestore,
    required this.firebaseStorage,
  });

  @override
  Future<UserModel> uploadProfileImage(File file) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) throw Exception('User not logged in');

      // 1. Safe Deletion: Get old URL and try to delete it silently
      final userDoc = await firestore.collection('users').doc(user.uid).get();
      final oldUrl = userDoc.data()?['profilePictureUrl'] as String?;
      
      if (oldUrl != null && oldUrl.isNotEmpty) {
        try {
          final oldRef = firebaseStorage.refFromURL(oldUrl);
          await oldRef.delete();
        } catch (_) {
          // Silently catch exceptions (like object-not-found)
        }
      }

      // 2. Upload image to Firebase Storage with a unique timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ref = firebaseStorage
          .ref()
          .child('profile_pictures')
          .child('${user.uid}_$timestamp.jpg');
          
      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();

      // 3. Update Firestore
      await firestore.collection('users').doc(user.uid).update({
        'profilePictureUrl': downloadUrl,
      });

      // 4. Get updated user
      final doc = await firestore.collection('users').doc(user.uid).get();
      return UserModel.fromJson(doc.data()!);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<UserModel> updateProfileData(String newName, String newPhone) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) throw Exception('User not logged in');

      // Update Firestore
      await firestore.collection('users').doc(user.uid).update({
        'name': newName,
        'phoneNumber': newPhone,
      });

      // Get updated user
      final doc = await firestore.collection('users').doc(user.uid).get();
      return UserModel.fromJson(doc.data()!);
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
