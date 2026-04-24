import 'package:flutter/cupertino.dart';
import 'package:onebite/Models/userModel.dart';
import 'package:onebite/Repositories/auth_repository/login_repo.dart';

import '../Utils/utils.dart';

class AuthViewModel extends ChangeNotifier{
  final repo=LoginRepository();
  bool _isloading=false;
  bool get isloading=>_isloading;
  String? _verificationId;
  String? get verificationId => _verificationId;

  void setState(bool isloading){
    _isloading=isloading;
    notifyListeners();
  }

  Future<String?> signin(String email,String password)async{
     _isloading=true;
     notifyListeners();
     final response=await repo.login(email, password);
      _isloading=false;
      notifyListeners();

      return response;
  }
  Future<String?> signup(String email,String password,String phone,String name)async{
    _isloading=true;
    notifyListeners();
    final response=await repo.Signup(email, password, phone, name, role: "user");
    _isloading=false;
    return response;
  }

  Future<String?> googleSignIn()async{
    _isloading=true;
    notifyListeners();
    final response=await repo.GoogleSignin();
    _isloading=false;
    notifyListeners();
    return response;
  }

  Future<void> verifyPhone(String phoneNumber, BuildContext context, Function onCodeSent) async {
    _isloading = true;
    notifyListeners();
    await repo.verifyPhoneNumber(
      phoneNumber,
      (verificationId) {
        _verificationId = verificationId;
        _isloading = false;
        notifyListeners();
        onCodeSent();
      },
      (error) {
        _isloading = false;
        notifyListeners();
        Utils.flushToastError(context, error.message ?? "Verification failed");
      },
    );
  }

  Future<String?> verifyOtp(String smsCode) async {
    if (_verificationId == null) return "Verification ID is null";
    _isloading = true;
    notifyListeners();
    final response = await repo.signInWithOTP(_verificationId!, smsCode);
    _isloading = false;
    notifyListeners();
    return response;
  }

  Future<bool?>addNewUser(UserModel newUser,BuildContext context)async{
    bool success=await repo.AddnewUser(newUser);
    if(success){
      Utils.flushToastSuccess(context, 'User added Successfully');
    }else{
      Utils.flushToastError(context, 'there occur an error in loading data to firestore');
    }
    return success;
  }

  // Check if rider profile is complete
  Future<bool> isRiderProfileComplete(String uid) async {
    return await repo.isRiderProfileComplete(uid);
  }

// Save rider profile
  Future<String?> saveRiderProfile({
    required String uid,
    required String name,
    required String phone,
  }) async {
    _isloading = true;
    notifyListeners();
    final response = await repo.saveRiderProfile(
      uid: uid,
      name: name,
      phone: phone,
    );
    _isloading = false;
    notifyListeners();
    return response;
  }

// Get all riders for admin
  Future<List<UserModel>> getRiders() async {
    return await repo.getRiders();
  }

  Future<String?> getUserRole(String uid) async {
    return await repo.getUserRole(uid);
  }
}