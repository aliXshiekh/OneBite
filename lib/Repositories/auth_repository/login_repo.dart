import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:onebite/Models/userModel.dart';

class LoginRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'users';
  final _auth = FirebaseAuth.instance;

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final String uid = _auth.currentUser!.uid;
      final String? freshToken = await FirebaseMessaging.instance.getToken();
      if (freshToken != null) {
        await _firestore.collection(_collection).doc(uid).update({'fcmToken': freshToken});
      }

      return null;
    } on FirebaseAuthException catch (e) {
      return e.toString();
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> verifyPhoneNumber(
      String phoneNumber,
      Function(String) onCodeSent,
      Function(FirebaseAuthException) onVerificationFailed) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: onVerificationFailed,
      codeSent: (String verificationId, int? resendToken) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  Future<String?> signInWithOTP(String verificationId, String smsCode) async {
    try {
      AuthCredential credential = PhoneAuthProvider.credential(
          verificationId: verificationId, smsCode: smsCode);
      UserCredential userCredential = await _auth.signInWithCredential(credential);

      DocumentSnapshot userDoc = await _firestore.collection(_collection).doc(userCredential.user!.uid).get();
      if (!userDoc.exists) {
        UserModel newUser = UserModel(
          id: userCredential.user!.uid,
          name: "Rider",
          phone: userCredential.user!.phoneNumber,
          email: "",
          role: "rider",
          createdAt: DateTime.now().toIso8601String(),
        );
        await _firestore.collection(_collection).doc(userCredential.user!.uid).set(newUser.toJson());
      }
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> Signup(String email, String password, String phone, String name, {String role = "user"}) async {
    try {
      await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password
      );
      String? fcmToken = await FirebaseMessaging.instance.getToken();

      UserModel newUser = UserModel(
        id: _auth.currentUser!.uid,
        name: name,
        phone: phone,
        email: email,
        address: "",
        profileImageUrl: "",
        orders: [],
        createdAt: DateTime.now().toIso8601String(),
        fcmToken: fcmToken,
        role: role,
      );
      await _firestore.collection(_collection).doc(_auth.currentUser!.uid).set(newUser.toJson());

      return null;
    } on FirebaseAuthException catch (e) {
      return e.toString();
    }
  }

  Future<String?> GoogleSignin() async {
    try {
      final gogleUser = await GoogleSignIn().signIn();
      if (gogleUser == null) {
        return 'denied by user';
      }
      final googleAuth = await gogleUser.authentication;
      final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken
      );
      await _auth.signInWithCredential(credential);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.toString();
    }
  }

  Future<bool> AddnewUser(UserModel newUser) async {
    try {
      await _firestore.collection(_collection).add(newUser.toJson());
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<UserModel>> getRiders() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('role', isEqualTo: 'rider')
          .get();
      return snapshot.docs.map((doc) => UserModel.fromJson(doc.data())).toList();
    } catch (e) {
      print("Error fetching riders: $e");
      return [];
    }
  }

  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection(_collection).doc(uid).get();
      if (doc.exists) {
        return doc.get('role') as String?;
      }
      return null;
    } catch (e) {
      print("Error fetching user role: $e");
      return null;
    }
  }

  // Check if rider already has a profile
  Future<bool> isRiderProfileComplete(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!doc.exists) return false;

      final data = doc.data();
      // Profile is complete if name exists and role is rider
      return data?['name'] != null &&
          data?['role'] == 'rider';
    } catch (e) {
      return false;
    }
  }

// Save rider profile (called from profile setup screen)
  Future<String?> saveRiderProfile({
    required String uid,
    required String name,
    required String phone,
  }) async {
    try {
      final userModel = UserModel(
        id: uid,
        name: name,
        phone: phone,
        role: 'rider',
        createdAt: DateTime.now().toIso8601String(),
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set(userModel.toJson());

      return null; // null = success
    } catch (e) {
      return e.toString();
    }
  }

}