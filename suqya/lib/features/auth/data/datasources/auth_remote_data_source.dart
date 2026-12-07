import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:suqya/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> signUp({required String name, required String email, required String password});
  Future<UserModel> loginWithGoogle();
  Future<UserModel> loginWithFacebook();
  Future<void> sendPasswordResetEmail({required String email});
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final GoogleSignIn googleSignIn;

  AuthRemoteDataSourceImpl({required this.firebaseAuth, required this.googleSignIn});

  @override
  Future<UserModel> login({required String email, required String password}) async {
    final userCredential = await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return UserModel.fromFirebaseAuth(userCredential.user!);
  }

  @override
  Future<UserModel> signUp({required String name, required String email, required String password}) async {
    final userCredential = await firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await userCredential.user?.updateDisplayName(name);
    
    final userModel = UserModel.fromFirebaseAuth(userCredential.user!, name: name);
    
    // Save to Firestore
    await FirebaseFirestore.instance.collection('users').doc(userModel.id).set(userModel.toJson());
    
    return userModel;
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(code: 'ERROR_ABORTED_BY_USER', message: 'Sign in aborted by user');
    }
    
    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final AuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    
    final userCredential = await firebaseAuth.signInWithCredential(credential);
    return UserModel.fromFirebaseAuth(userCredential.user!);
  }

  @override
  Future<UserModel> loginWithFacebook() async {
    final LoginResult result = await FacebookAuth.instance.login();
    if (result.status == LoginStatus.success) {
      final OAuthCredential credential = FacebookAuthProvider.credential(result.accessToken!.tokenString);
      final userCredential = await firebaseAuth.signInWithCredential(credential);
      return UserModel.fromFirebaseAuth(userCredential.user!);
    } else if (result.status == LoginStatus.cancelled) {
      throw FirebaseAuthException(code: 'ERROR_ABORTED_BY_USER', message: 'Sign in aborted by user');
    } else {
      throw FirebaseAuthException(code: 'ERROR_FACEBOOK_LOGIN_FAILED', message: result.message ?? 'Facebook login failed');
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      final formattedEmail = email.trim().toLowerCase();
      debugPrint('AuthRemoteDataSource: Sending password reset email to $formattedEmail');
      await firebaseAuth.sendPasswordResetEmail(email: formattedEmail);
      debugPrint('AuthRemoteDataSource: Password reset email sent successfully.');
    } on FirebaseAuthException catch (e) {
      debugPrint('AuthRemoteDataSource: FirebaseAuthException caught: ${e.code}');
      throw e;
    } catch (e) {
      debugPrint('AuthRemoteDataSource: General exception caught: $e');
      throw Exception(e.toString());
    }
  }

  @override
  Future<void> logout() async {
    await googleSignIn.signOut();
    await firebaseAuth.signOut();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = firebaseAuth.currentUser;
    if (user != null) {
      return UserModel.fromFirebaseAuth(user);
    }
    return null;
  }
}
