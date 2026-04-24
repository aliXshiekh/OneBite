import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:onebite/Models/userModel.dart';
import 'package:onebite/Services/cloudinary_service.dart';

class ProfileViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;
  bool _isUploadingImage = false;

  UserModel? _user;

  bool get isLoading => _isLoading;
  bool get isUploadingImage => _isUploadingImage;
  UserModel? get user => _user;

  // ── Load user data ─────────────────────────────────────────────────────────

  Future<void> loadUserData({bool forceRefresh = false}) async {
    if (_user != null && !forceRefresh) {
      notifyListeners();
      return;
    }
    try {
      _isLoading = true;
      notifyListeners();

      final authUser = _auth.currentUser;
      if (authUser == null) return;

      final doc =
      await _firestore.collection('users').doc(authUser.uid).get();

      if (doc.exists) {
        _user = UserModel.fromJson(doc.data()!);
        // Fill from Auth if Firestore fields are empty
        _user!.email ??= authUser.email;
        _user!.name ??= authUser.displayName ?? 'User';
        _user!.profileImageUrl ??= authUser.photoURL;
      } else {
        // First time — create the user document
        _user = UserModel(
          id: authUser.uid,
          name: authUser.displayName ?? 'User',
          email: authUser.email,
          profileImageUrl: authUser.photoURL,
          createdAt: DateTime.now().toIso8601String(),
          orders: [],
        );
        await _firestore
            .collection('users')
            .doc(authUser.uid)
            .set(_user!.toJson());
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Upload profile picture ─────────────────────────────────────────────────

  Future<bool> uploadProfilePicture(File imageFile) async {
    try {
      _isUploadingImage = true;
      notifyListeners();

      final authUser = _auth.currentUser;
      if (authUser == null) return false;

      final url = await CloudinaryService.uploadImage(imageFile);
      if (url == null) return false;

      await _firestore.collection('users').doc(authUser.uid).update({
        'imageUrl': url,
      });

      _user?.profileImageUrl = url;
      return true;
    } catch (e) {
      return false;
    } finally {
      _isUploadingImage = false;
      notifyListeners();
    }
  }

  // ── Update profile ─────────────────────────────────────────────────────────

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final authUser = _auth.currentUser;
      if (authUser == null) return false;

      await _firestore.collection('users').doc(authUser.uid).update({
        'name': name,
        'phone': phone,
        'address': address,
      });

      await authUser.updateDisplayName(name);

      _user?.name = name;
      _user?.phone = phone;
      _user?.address = address;

      return true;
    } catch (e) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Change password ────────────────────────────────────────────────────────

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final authUser = _auth.currentUser;
      if (authUser == null || authUser.email == null) return 'User not found';

      final credential = EmailAuthProvider.credential(
        email: authUser.email!,
        password: currentPassword,
      );
      await authUser.reauthenticateWithCredential(credential);
      await authUser.updatePassword(newPassword);
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') return 'Current password is incorrect';
      return e.message ?? 'Something went wrong';
    } catch (e) {
      return e.toString();
    }
  }

  // ── Logout ─────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    _user = null;
    await _auth.signOut();
    notifyListeners();
  }

  // ── Delete account ─────────────────────────────────────────────────────────

  Future<String?> deleteAccount(String password) async {
    try {
      final authUser = _auth.currentUser;
      if (authUser == null || authUser.email == null) return 'User not found';

      final credential = EmailAuthProvider.credential(
        email: authUser.email!,
        password: password,
      );
      await authUser.reauthenticateWithCredential(credential);

      // Delete all user data from Firestore
      await _firestore.collection('users').doc(authUser.uid).delete();
      await _firestore.collection('carts').doc(authUser.uid).delete();

      // Delete Firebase Auth account
      await authUser.delete();
      _user = null;
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') return 'Password is incorrect';
      return e.message ?? 'Something went wrong';
    } catch (e) {
      return e.toString();
    }
  }
}