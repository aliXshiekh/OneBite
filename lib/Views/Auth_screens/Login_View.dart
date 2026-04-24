import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:onebite/ViewModels/profile_viewModel.dart';
import 'package:onebite/Views/Home_screens/profile_view.dart';
import 'package:provider/provider.dart';
import '../../Resources/AppColors.dart';
import '../../Utils/routes/AppRoutes.dart';
import '../../Utils/utils.dart';
import '../../ViewModels/auth_viewModel.dart';
import '../admin/admin_theme.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  ValueNotifier<bool> isPasswordHidden = ValueNotifier<bool>(true);

  FocusNode emailFocus = FocusNode();
  FocusNode passwordFocus = FocusNode();
  @override
  void dispose() {
    // TODO: implement dispose
    emailFocus.dispose();
    passwordFocus.dispose();
    emailController.dispose();
    passwordController.dispose();
    isPasswordHidden.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<AuthViewModel>(context, listen: false);
    return Scaffold(
      backgroundColor: MyColors.background,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Layer 1: Burger background image (blurred) ────────
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Image.asset(
                'assets/burger_background.png',
                fit: BoxFit.cover,
              ),
            ),
          ),

          // ── Layer 2: Dark gradient overlay (makes text readable) ──
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.2), // light at top
                    Colors.black.withOpacity(0.75), // dark at bottom
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 20),

                        // Title
                        Text(
                          "Welcome Back 👋",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Email field
                        TextField(
                          controller: emailController,
                          focusNode: emailFocus,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: TextStyle(color: Colors.white70),
                            hintText: "Enter your email",
                            hintStyle: TextStyle(color: Colors.white38),
                            prefixIcon: Icon(
                              Icons.email_outlined,
                              color: Colors.white70,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.15),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: Colors.orange,
                                width: 1.5,
                              ),
                            ),
                          ),
                          onSubmitted: (value) {
                            Utils.changeFocus(
                              context,
                              emailFocus,
                              passwordFocus,
                            );
                          },
                        ),

                        const SizedBox(height: 15),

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
                                prefixIcon: Icon(
                                  Icons.lock_outline,
                                  color: Colors.white70,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.15),
                                suffixIcon: IconButton(
                                  onPressed: () {
                                    isPasswordHidden.value =
                                        !isPasswordHidden.value;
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
                                  borderSide: BorderSide(
                                    color: Colors.orange,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 25),

                        // Login button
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
                                        String? response = await value.signin(
                                          emailController.text,
                                          passwordController.text,
                                        );
                                        if (response == null) {
                                          Utils.flushToastSuccess(
                                            context,
                                            'Login Successfully',
                                          );
                                          Provider.of<ProfileViewModel>(
                                            context,
                                            listen: false,
                                          ).loadUserData(forceRefresh: true);
                                          final String uid = FirebaseAuth
                                              .instance
                                              .currentUser!
                                              .uid;
                                          final String? role = await value
                                              .getUserRole(uid);
                                          if (role == 'rider') {
                                            Navigator.pushNamedAndRemoveUntil(
                                              context,
                                              RouteName.riderDashboard,
                                              (route) => false,
                                            );
                                          } else {
                                            Navigator.pushNamedAndRemoveUntil(
                                              context,
                                              RouteName.home,
                                              (route) => false,
                                            );
                                          }
                                        } else {
                                          Utils.flushToastError(
                                            context,
                                            response,
                                          );
                                        }
                                      },
                                child: value.isloading
                                    ? CircularProgressIndicator(
                                        color: Colors.white,
                                      )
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
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        child: Container(
                                          alignment: Alignment.center,
                                          child: const Text(
                                            "Sign In",
                                            style: TextStyle(
                                              fontSize: 20,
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

                        SizedBox(height: 16),

                        // SignUp row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Do you have an account? ',
                              style: TextStyle(color: Colors.white70),
                            ),
                            InkWell(
                              onTap: () => Navigator.pushNamed(
                                context,
                                RouteName.signup,
                              ),
                              child: Text(
                                'SignUp',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 16),

                        // OR divider
                        Row(
                          children: [
                            Expanded(child: Divider(color: Colors.white24)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'OR',
                                style: TextStyle(color: Colors.white54),
                              ),
                            ),
                            Expanded(child: Divider(color: Colors.white24)),
                          ],
                        ),

                        SizedBox(height: 16),

                        // Google button
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: Consumer<AuthViewModel>(
                            builder: (context, value, child) {
                              return OutlinedButton.icon(
                                onPressed: value.isloading
                                    ? null
                                    : () async {
                                        String? result = await value
                                            .googleSignIn();
                                        if (result == null) {
                                          Utils.flushToastSuccess(
                                            context,
                                            "SignIn successfully via google",
                                          );
                                          Provider.of<ProfileViewModel>(
                                            context,
                                            listen: false,
                                          ).loadUserData(forceRefresh: true);
                                          final String uid = FirebaseAuth
                                              .instance
                                              .currentUser!
                                              .uid;
                                          final String? role = await value
                                              .getUserRole(uid);
                                          if (role == 'rider') {
                                            Navigator.pushNamedAndRemoveUntil(
                                              context,
                                              RouteName.riderDashboard,
                                              (route) => false,
                                            );
                                          } else {
                                            Navigator.pushNamedAndRemoveUntil(
                                              context,
                                              RouteName.home,
                                              (route) => false,
                                            );
                                          }
                                        } else {
                                          Utils.flushToastError(
                                            context,
                                            result,
                                          );
                                        }
                                      },
                                icon: Icon(
                                  Icons.g_mobiledata,
                                  size: 28,
                                  color: Colors.white,
                                ),
                                label: Text(
                                  'Continue with Google',
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(
                                    0.12,
                                  ),
                                  side: BorderSide(color: Colors.white24),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // Spacer pushes admin+rider to bottom
                        //Spacer(),
                        SizedBox(height: 60),

                        // Admin + Rider section
                        Center(
                          child: Column(
                            children: [
                              Text(
                                'Are you an Admin?',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 10),
                              GestureDetector(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  RouteName.adminLogin,
                                ),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        MyColors.primary,
                                        MyColors.titleRed,
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(
                                        color: MyColors.primary.withOpacity(
                                          0.3,
                                        ),
                                        blurRadius: 12,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.admin_panel_settings,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Login as Admin',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 20),
                              GestureDetector(
                                onTap: () =>
                                    Navigator.pushNamed(context, 'riderLogin'),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.delivery_dining,
                                        color: Colors.white70,
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Login as Rider',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 30),
                            ],
                          ),
                        ),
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
