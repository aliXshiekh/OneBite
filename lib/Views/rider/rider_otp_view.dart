import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:onebite/ViewModels/profile_viewModel.dart';
import 'package:provider/provider.dart';
import '../../Resources/AppColors.dart';
import '../../Utils/utils.dart';
import '../../ViewModels/auth_viewModel.dart';
import '../admin/admin_theme.dart';
import '../../Utils/routes/AppRoutes.dart';

class RiderOtpView extends StatefulWidget {
  const RiderOtpView({super.key});

  @override
  State<RiderOtpView> createState() => _RiderOtpViewState();
}

class _RiderOtpViewState extends State<RiderOtpView> {
  final TextEditingController otpController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        title: const Text("OTP Verification"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: MyColors.text,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Verify your Phone",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: MyColors.text,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Enter the 6-digit code sent to your phone",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: MyColors.text.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              style: const TextStyle(fontSize: 24, letterSpacing: 8),
              decoration: InputDecoration(
                counterText: "",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: MyColors.primary.withOpacity(0.3)),
                ),
                filled: true,
                fillColor: MyColors.primary.withOpacity(0.05),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: authViewModel.isloading
                    ? null
                    : () async {
                  if (otpController.text.length < 6) {
                    Utils.flushToastError(context, "Enter 6-digit OTP");
                    return;
                  }

                  String? response = await authViewModel.verifyOtp(otpController.text);

                  if (response == null) {
                    Utils.flushToastSuccess(context, "Verified successfully");

                    // ✅ Get current user uid
                    final uid = FirebaseAuth.instance.currentUser!.uid;

                    // ✅ Load/Refresh user data
                    await Provider.of<ProfileViewModel>(
                      context,
                      listen: false,
                    ).loadUserData(forceRefresh: true);

                    // ✅ Check if rider already has a profile
                    final isComplete = await authViewModel.isRiderProfileComplete(uid);

                    if (isComplete) {
                      // Existing rider → go to dashboard
                      Navigator.pushNamedAndRemoveUntil(
                          context, 'riderDashboard', (route) => false);
                    } else {
                      // New rider → go to profile setup
                      Navigator.pushNamedAndRemoveUntil(
                          context, 'riderProfileSetup', (route) => false);
                    }
                  } else {
                    Utils.flushToastError(context, response);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: authViewModel.isloading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AdminColors.accent1, AdminColors.accent2],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: const Text(
                            "Verify OTP",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
