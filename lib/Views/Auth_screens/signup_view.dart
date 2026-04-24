import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Resources/AppColors.dart';
import '../../Utils/routes/AppRoutes.dart';
import '../../Utils/utils.dart';
import '../../ViewModels/auth_viewModel.dart';
import '../admin/admin_theme.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  ValueNotifier<bool> isPasswordHidden = ValueNotifier<bool>(true);

  FocusNode nameFocus = FocusNode();
  FocusNode emailFocus = FocusNode();
  FocusNode phoneFocus = FocusNode();
  FocusNode passwordFocus = FocusNode();

  @override
  void dispose() {
    nameFocus.dispose();
    emailFocus.dispose();
    phoneFocus.dispose();
    passwordFocus.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    isPasswordHidden.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<AuthViewModel>(context, listen: false);

    return Scaffold(
      backgroundColor: MyColors.background,
      //backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [

          // ── Layer 1: Blurred burger background ────────────────
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Image.asset(
                'assets/burger_background.png',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // ── Layer 2: Dark gradient overlay ────────────────────
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.2),
                    Colors.black.withOpacity(0.85),
                  ],
                ),
              ),
            ),
          ),

          // ── Layer 3: Sign Up form ──────────────────────────────
          // ── Layer 3: Sign Up form ──────────────────────────────
          SafeArea(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height, // ← fills full screen
                ),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center, // ← centers content
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [

                        SizedBox(height: 20),

                        // Title
                        Text(
                          "Create Account 🍔",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(
                          "Sign up to start ordering",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white60,
                          ),
                        ),

                        SizedBox(height: 32),

                        // Name field
                        TextField(
                          controller: nameController,
                          focusNode: nameFocus,
                          style: TextStyle(color: Colors.white),
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            labelStyle: TextStyle(color: Colors.white70),
                            hintText: "Enter your name",
                            hintStyle: TextStyle(color: Colors.white38),
                            prefixIcon: Icon(Icons.person_outline, color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.15),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: Colors.orange, width: 1.5),
                            ),
                          ),
                          onSubmitted: (value) {
                            Utils.changeFocus(context, nameFocus, emailFocus);
                          },
                        ),

                        SizedBox(height: 14),

                        // Email field
                        TextField(
                          controller: emailController,
                          focusNode: emailFocus,
                          keyboardType: TextInputType.emailAddress,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: TextStyle(color: Colors.white70),
                            hintText: "Enter your email",
                            hintStyle: TextStyle(color: Colors.white38),
                            prefixIcon: Icon(Icons.email_outlined, color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.15),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: Colors.orange, width: 1.5),
                            ),
                          ),
                          onSubmitted: (value) {
                            Utils.changeFocus(context, emailFocus, phoneFocus);
                          },
                        ),

                        SizedBox(height: 14),

                        // Phone field
                        TextField(
                          controller: phoneController,
                          focusNode: phoneFocus,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Phone Number',
                            labelStyle: TextStyle(color: Colors.white70),
                            hintText: "Enter phone number",
                            hintStyle: TextStyle(color: Colors.white38),
                            prefixIcon: Icon(Icons.phone_outlined, color: Colors.white70),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.15),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: Colors.orange, width: 1.5),
                            ),
                          ),
                          onSubmitted: (value) {
                            Utils.changeFocus(context, phoneFocus, passwordFocus);
                          },
                        ),

                        SizedBox(height: 14),

                        // Password field
                        ValueListenableBuilder(
                          valueListenable: isPasswordHidden,
                          builder: (context, value, child) {
                            return TextField(
                              controller: passwordController,
                              focusNode: passwordFocus,
                              obscureText: isPasswordHidden.value,
                              style: TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                labelStyle: TextStyle(color: Colors.white70),
                                hintText: "Enter your password",
                                hintStyle: TextStyle(color: Colors.white38),
                                prefixIcon: Icon(Icons.lock_outline, color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.15),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    isPasswordHidden.value = !isPasswordHidden.value;
                                  },
                                  icon: Icon(
                                    isPasswordHidden.value
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    color: Colors.white70,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: Colors.orange, width: 1.5),
                                ),
                              ),
                            );
                          },
                        ),

                        SizedBox(height: 28),

                        // SignUp button
                        Consumer<AuthViewModel>(
                          builder: (context, value, child) {
                            return SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: value.isloading
                                    ? null
                                    : () async {
                                  String? response = await value.signup(
                                    emailController.text,
                                    passwordController.text,
                                    phoneController.text,
                                    nameController.text,
                                  );
                                  if (response == null) {
                                    Utils.flushToastSuccess(
                                        context, 'Account Created Successfully');
                                    Navigator.pushNamedAndRemoveUntil(
                                        context, RouteName.home, (route) => false);
                                  } else {
                                    Utils.flushToastError(context, response);
                                  }
                                },
                                child: value.isloading
                                    ? CircularProgressIndicator(color: Colors.white)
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
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Container(
                                    alignment: Alignment.center,
                                    child: Text(
                                      "Create Account",
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        SizedBox(height: 20),

                        // Already have account
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: TextStyle(color: Colors.white60, fontSize: 13),
                            ),
                            InkWell(
                              onTap: () => Navigator.pushNamed(context, RouteName.login),
                              child: Text(
                                'Login',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}