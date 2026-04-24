import 'package:flutter/material.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/Utils/utils.dart';
import 'package:onebite/ViewModels/profile_viewModel.dart';
import 'package:provider/provider.dart';

class DeleteAccountView extends StatefulWidget {
  const DeleteAccountView({super.key});

  @override
  State<DeleteAccountView> createState() => _DeleteAccountViewState();
}

class _DeleteAccountViewState extends State<DeleteAccountView> {
  final _passwordCtrl = TextEditingController();
  bool _hidePassword = true;
  bool _confirmed = false;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<ProfileViewModel>(context);

    return Scaffold(
      backgroundColor: Color(0xFFFFF9E6),
      appBar: AppBar(
        backgroundColor: Color(0xFFFFF9E6),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: MyColors.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Delete Account',
          style: TextStyle(
            color: MyColors.error,
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: MyColors.error.withOpacity(0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: MyColors.error.withOpacity(0.2), width: 1),
              ),
              child: Column(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: MyColors.error.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.warning_amber_rounded,
                        color: MyColors.error, size: 32),
                  ),
                  SizedBox(height: 14),
                  Text(
                    'This action cannot be undone',
                    style: TextStyle(
                      color: MyColors.error,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Deleting your account will permanently remove all your data including your profile, cart, and favourites.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: MyColors.text.withOpacity(0.6),
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 28),

            Text(
              'CONFIRM WITH PASSWORD',
              style: TextStyle(
                color: MyColors.text.withOpacity(0.4),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
            SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Password',
                      style: TextStyle(
                        color: MyColors.text.withOpacity(0.5),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
                    TextField(
                      controller: _passwordCtrl,
                      obscureText: _hidePassword,
                      style: TextStyle(color: MyColors.text, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Enter your password to confirm',
                        hintStyle: TextStyle(
                            color: MyColors.text.withOpacity(0.3),
                            fontSize: 14),
                        prefixIcon: Icon(Icons.lock_outline,
                            color: MyColors.error, size: 20),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                                  () => _hidePassword = !_hidePassword),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: MyColors.text.withOpacity(0.4),
                            size: 20,
                          ),
                        ),
                        filled: true,
                        fillColor: Color(0xFFFFF9E6),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                          BorderSide(color: MyColors.error, width: 1.5),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 14, vertical: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            // Confirmation checkbox
            GestureDetector(
              onTap: () => setState(() => _confirmed = !_confirmed),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    margin: EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      color:
                      _confirmed ? MyColors.error : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: _confirmed
                            ? MyColors.error
                            : MyColors.text.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: _confirmed
                        ? Icon(Icons.check, color: Colors.white, size: 14)
                        : null,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'I understand this action is permanent and cannot be reversed',
                      style: TextStyle(
                        color: MyColors.text.withOpacity(0.65),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: !_confirmed
                    ? null
                    : () async {
                  if (_passwordCtrl.text.trim().isEmpty) {
                    Utils.flushToastError(
                        context, 'Please enter your password');
                    return;
                  }
                  String? error = await viewModel
                      .deleteAccount(_passwordCtrl.text.trim());
                  if (error == null) {
                    Navigator.pushReplacementNamed(
                        context, RouteName.login);
                  } else {
                    Utils.flushToastError(context, error);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _confirmed
                      ? MyColors.error
                      : MyColors.error.withOpacity(0.35),
                  disabledBackgroundColor: MyColors.error.withOpacity(0.35),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text(
                  'Delete My Account',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}