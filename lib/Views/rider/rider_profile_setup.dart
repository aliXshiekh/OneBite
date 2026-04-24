import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Resources/AppColors.dart';
import '../../Utils/utils.dart';
import '../../ViewModels/auth_viewModel.dart';
import '../admin/admin_theme.dart';

class RiderProfileSetupView extends StatefulWidget {
  const RiderProfileSetupView({super.key});

  @override
  State<RiderProfileSetupView> createState() => _RiderProfileSetupViewState();
}

class _RiderProfileSetupViewState extends State<RiderProfileSetupView> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-fill phone number from Firebase Auth
    final phone = FirebaseAuth.instance.currentUser?.phoneNumber ?? '';
    phoneController.text = phone;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      backgroundColor: MyColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),

              // Icon
              Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: MyColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delivery_dining,
                    size: 64,
                    color: MyColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                "Setup Your Profile",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: MyColors.text,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                "Please enter your details to continue",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: MyColors.text.withOpacity(0.6),
                ),
              ),

              const SizedBox(height: 40),

              // Name field
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Enter your full name',
                  prefixIcon: Icon(Icons.person, color: MyColors.primary),
                  filled: true,
                  fillColor: MyColors.primary.withOpacity(0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Phone field (pre-filled, read only)
              TextField(
                controller: phoneController,
                readOnly: true, // phone comes from Firebase Auth
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone, color: MyColors.primary),
                  filled: true,
                  fillColor: MyColors.primary.withOpacity(0.03),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Save button
              SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: authViewModel.isloading
                      ? null
                      : () async {
                    if (nameController.text.trim().isEmpty) {
                      Utils.flushToastError(
                          context, 'Please enter your name');
                      return;
                    }

                    final uid =
                        FirebaseAuth.instance.currentUser!.uid;

                    final error =
                    await authViewModel.saveRiderProfile(
                      uid: uid,
                      name: nameController.text.trim(),
                      phone: phoneController.text.trim(),
                    );

                    if (error == null) {
                      Utils.flushToastSuccess(
                          context, 'Profile saved! Welcome 🎉');
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        'riderDashboard',
                            (route) => false,
                      );
                    } else {
                      Utils.flushToastError(context,
                          'Something went wrong. Try again.');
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
                        colors: [
                          AdminColors.accent1,
                          AdminColors.accent2,
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Text(
                        "Save & Continue",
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
      ),
    );
  }
}