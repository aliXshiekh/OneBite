import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../data/models/user.dart';
import 'tenant_controller.dart';

/// Authentication + the signed-in user's profile and role.
class SessionController extends ChangeNotifier {
  SessionController(this._tenant) {
    _authSub = _auth.authStateChanges().listen(_onAuth);
  }

  final TenantController _tenant;
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSub;

  AppUser? _user;
  bool _loading = true;
  String? _verificationId;

  AppUser? get user => _user;
  bool get loading => _loading;
  bool get signedIn => _user != null;
  String? get uid => _auth.currentUser?.uid;

  Future<void> _onAuth(User? u) async {
    await _userSub?.cancel();
    if (u == null) {
      _user = null;
      _loading = false;
      notifyListeners();
      return;
    }
    var isSuper = false;
    try {
      isSuper =
          (await _db.collection('platformAdmins').doc(u.uid).get()).exists;
    } catch (_) {}

    _userSub = _db
        .collection('users')
        .doc(u.uid)
        .snapshots()
        .listen(
          (s) async {
            final base = s.exists
                ? AppUser.fromMap(u.uid, s.data()!)
                : AppUser(
                    uid: u.uid,
                    email: u.email ?? '',
                    phone: u.phoneNumber ?? '',
                  );
            _user = isSuper
                ? AppUser(
                    uid: base.uid,
                    name: base.name,
                    email: base.email,
                    phone: base.phone,
                    address: base.address,
                    photoUrl: base.photoUrl,
                    role: UserRole.superAdmin,
                    restaurantId: base.restaurantId,
                  )
                : base;
            final rid = _user!.restaurantId;
            if (_user!.isStaff &&
                rid != null &&
                _tenant.restaurant?.id != rid) {
              await _tenant.bindStaff(rid);
            }
            _loading = false;
            notifyListeners();
          },
          onError: (_) {
            _loading = false;
            notifyListeners();
          },
        );
  }

  // ---------------------------------------------------------------- email

  Future<String?> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    ),
  );

  Future<String?> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) => _guard(() async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user?.updateDisplayName(name);
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email.trim(),
      'phone': phone,
      'role': 'customer',
      'createdAt': FieldValue.serverTimestamp(),
    });
  });

  Future<String?> resetPassword(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  Future<String?> changePassword(String current, String next) =>
      _guard(() async {
        final u = _auth.currentUser!;
        await u.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: u.email!, password: current),
        );
        await u.updatePassword(next);
      });

  Future<String?> deleteAccount(String password) => _guard(() async {
    final u = _auth.currentUser!;
    if (u.email != null) {
      await u.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: u.email!, password: password),
      );
    }
    await _db.collection('users').doc(u.uid).delete();
    await u.delete();
  });

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ---------------------------------------------------------------- profile

  Future<String?> updateProfile({
    String? name,
    String? phone,
    String? address,
    String? photoUrl,
  }) => _guard(() async {
    final data = <String, dynamic>{
      'name': ?name,
      'phone': ?phone,
      'address': ?address,
      'photoUrl': ?photoUrl,
    };
    await _db.collection('users').doc(uid).set(data, SetOptions(merge: true));
  });

  // ---------------------------------------------------------------- rider

  /// Starts phone verification. [onCodeSent] fires when the SMS is on its way.
  Future<String?> sendOtp(String phone, VoidCallback onCodeSent) async {
    final completer = Completer<String?>();
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (cred) async {
        // Instant verification on some Android devices.
        try {
          await _auth.signInWithCredential(cred);
        } catch (_) {}
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) completer.complete(_message(e));
      },
      codeSent: (id, _) {
        _verificationId = id;
        onCodeSent();
        if (!completer.isCompleted) completer.complete(null);
      },
      codeAutoRetrievalTimeout: (id) => _verificationId = id,
    );
    return completer.future;
  }

  /// Verifies the SMS code and links the number to a restaurant's rider list.
  Future<String?> verifyRiderOtp(String code) async {
    final id = _verificationId;
    if (id == null) return 'Request a new code first';
    final err = await _guard(
      () => _auth.signInWithCredential(
        PhoneAuthProvider.credential(verificationId: id, smsCode: code.trim()),
      ),
    );
    if (err != null) return err;
    return completeRiderLogin();
  }

  Future<String?> completeRiderLogin() async {
    final u = _auth.currentUser;
    final phone = u?.phoneNumber;
    if (u == null || phone == null) return 'Phone sign-in failed';
    try {
      final invite = await _db.collection('riderPhones').doc(phone).get();
      final data = invite.data();
      if (data == null || data['isActive'] == false) {
        await _auth.signOut();
        return 'This number is not registered as a rider. Ask your restaurant to add it.';
      }
      final rid = data['restaurantId'] as String;
      await _db.collection('users').doc(u.uid).set({
        'name': data['name'] ?? '',
        'phone': phone,
        'role': 'rider',
        'restaurantId': rid,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await _db.collection('riderPhones').doc(phone).update({'uid': u.uid});
      return null;
    } on FirebaseException catch (e) {
      await _auth.signOut();
      return _message(e);
    }
  }

  // ------------------------------------------------------------- platform

  /// One-time claim of the platform owner role. Only succeeds while nobody
  /// has claimed it yet (enforced by Firestore rules).
  Future<String?> claimPlatform() => _guard(() async {
    final u = _auth.currentUser!;
    final batch = _db.batch();
    batch.set(_db.collection('platform').doc('config'), {
      'ownerUid': u.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_db.collection('platformAdmins').doc(u.uid), {'email': u.email});
    await batch.commit();
    await _onAuth(u);
  });

  /// First-time setup: creates the owner account and claims the platform.
  /// If the platform was already claimed the new account is removed again.
  Future<String?> setupPlatform({
    required String name,
    required String email,
    required String password,
  }) async {
    final err = await _guard(() async {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    });
    if (err != null) return err;
    final claim = await claimPlatform();
    if (claim != null) {
      try {
        await _auth.currentUser?.delete();
      } catch (_) {
        await _auth.signOut();
      }
      return 'The platform has already been set up. Sign in with the owner account.';
    }
    await updateProfile(name: name);
    return null;
  }

  // ---------------------------------------------------------------- utils

  Future<String?> _guard(Future<void> Function() fn) async {
    try {
      await fn();
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e);
    } on FirebaseException catch (e) {
      return _message(e);
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  static String _message(FirebaseException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Incorrect email or password';
      case 'email-already-in-use':
        return 'An account with this email already exists';
      case 'weak-password':
        return 'Password must be at least 6 characters';
      case 'invalid-email':
        return 'Enter a valid email address';
      case 'network-request-failed':
      case 'unavailable':
        return 'No internet connection';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      case 'invalid-verification-code':
        return 'That code is incorrect';
      case 'invalid-phone-number':
        return 'Enter a valid phone number with country code';
      case 'requires-recent-login':
        return 'Please sign in again and retry';
      case 'permission-denied':
        return 'You do not have permission to do that';
      default:
        return e.message ?? 'Something went wrong (${e.code})';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
