import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:provider/provider.dart';
import '../../Resources/AppColors.dart';
import '../../Utils/utils.dart';
import '../../ViewModels/auth_viewModel.dart';
import '../admin/admin_theme.dart';

class RiderLoginView extends StatefulWidget {
  const RiderLoginView({super.key});

  @override
  State<RiderLoginView> createState() => _RiderLoginViewState();
}

class _RiderLoginViewState extends State<RiderLoginView> {
  final TextEditingController phoneController = TextEditingController();
  String completePhoneNumber = "";

  @override
  Widget build(BuildContext context) {
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      backgroundColor: MyColors.background,
      appBar: AppBar(
        title: const Text("Rider Login"),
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
              "Experience the OneBite as a Rider",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: MyColors.text,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Enter your phone number to receive an OTP",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: MyColors.text.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 40),
            IntlPhoneField(
              decoration: InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: MyColors.primary.withOpacity(0.3)),
                ),
                filled: true,
                fillColor: MyColors.primary.withOpacity(0.05),
              ),
              initialCountryCode: 'PK', // Default to Pakistan, can be changed
              onChanged: (phone) {
                completePhoneNumber = phone.completeNumber;
              },
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: authViewModel.isloading
                    ? null
                    : () {
                        if (completePhoneNumber.isEmpty) {
                          Utils.flushToastError(context, "Please enter phone number");
                          return;
                        }
                        authViewModel.verifyPhone(
                          completePhoneNumber,
                          context,
                          () {
                            Navigator.pushNamed(context, 'riderOtp');
                          },
                        );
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
                            "Get OTP",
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
