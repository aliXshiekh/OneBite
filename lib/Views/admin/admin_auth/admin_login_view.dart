import 'package:flutter/material.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import '../admin_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';



class AdminLoginView extends StatefulWidget {
  const AdminLoginView({super.key});

  @override
  State<AdminLoginView> createState() => _AdminLoginViewState();
}

class _AdminLoginViewState extends State<AdminLoginView> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isPasswordHidden = true;
  bool _isLoading = false;
  String? _errorMessage;

  static const String _adminEmail = 'ali@gmail.com';
  static const String _adminPassword = '123456';

  void _login() async {
    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });
    
    try {
      if (emailController.text.trim() == _adminEmail) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
        Navigator.pushReplacementNamed(context, RouteName.adminDashboard);
      } else {
        setState(() {
          _errorMessage = 'Not authorized as admin';
          _isLoading = false;
        });
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = e.message ?? 'Invalid email or password';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.bg,
      body: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AdminColors.accent1.withOpacity(0.12),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: 20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AdminColors.accent2.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -50,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AdminColors.accent1.withOpacity(0.08),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 24),

                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AdminColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AdminColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: AdminColors.accent1.withOpacity(0.08),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(Icons.arrow_back,
                          color: AdminColors.textPrimary, size: 20),
                    ),
                  ),

                  SizedBox(height: 40),

                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AdminColors.accent1, AdminColors.accent2],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AdminColors.accent1.withOpacity(0.35),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(Icons.admin_panel_settings,
                        color: Colors.white, size: 36),
                  ),

                  SizedBox(height: 20),

                  Text(
                    'Admin Portal',
                    style: TextStyle(
                      color: AdminColors.textPrimary,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Restricted access. Authorized personnel only.',
                    style: TextStyle(
                        color: AdminColors.textSecondary, fontSize: 14),
                  ),

                  SizedBox(height: 40),

                  _buildLabel('Email Address'),
                  SizedBox(height: 8),
                  _buildTextField(
                    controller: emailController,
                    hint: 'Enter admin email',
                    icon: Icons.alternate_email,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  SizedBox(height: 18),

                  _buildLabel('Password'),
                  SizedBox(height: 8),
                  _buildTextField(
                    controller: passwordController,
                    hint: 'Enter password',
                    icon: Icons.lock_outline,
                    obscure: _isPasswordHidden,
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                              () => _isPasswordHidden = !_isPasswordHidden),
                      icon: Icon(
                        _isPasswordHidden
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AdminColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),

                  if (_errorMessage != null) ...[
                    SizedBox(height: 14),
                    Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: MyColors.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: MyColors.error.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline,
                              color: MyColors.error, size: 18),
                          SizedBox(width: 10),
                          Text(_errorMessage!,
                              style: TextStyle(
                                  color: MyColors.error, fontSize: 13)),
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: 36),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _isLoading
                                ? [
                              Colors.grey.shade400,
                              Colors.grey.shade300
                            ]
                                : [AdminColors.accent1, AdminColors.accent2],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AdminColors.accent1.withOpacity(0.35),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          child: _isLoading
                              ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                              : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.lock_open_rounded,
                                  color: Colors.white, size: 20),
                              SizedBox(width: 10),
                              Text(
                                'Access Dashboard',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 32),

                  Center(
                    child: Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AdminColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AdminColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.info_outline,
                              color: AdminColors.textSecondary, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'Contact system admin for credentials',
                            style: TextStyle(
                                color: AdminColors.textSecondary,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: AdminColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.inputFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminColors.border),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: TextStyle(color: AdminColors.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
              color: AdminColors.textSecondary.withOpacity(0.6),
              fontSize: 14),
          prefixIcon:
          Icon(icon, color: AdminColors.textSecondary, size: 20),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding:
          EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}