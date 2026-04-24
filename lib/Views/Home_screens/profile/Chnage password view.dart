import 'package:flutter/material.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Utils/utils.dart';
import 'package:onebite/ViewModels/profile_viewModel.dart';
import 'package:provider/provider.dart';

class ChangePasswordView extends StatefulWidget {
  const ChangePasswordView({super.key});

  @override
  State<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<ChangePasswordView> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _hideCurrentPw = true;
  bool _hideNewPw = true;
  bool _hideConfirmPw = true;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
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
          'Change Password',
          style: TextStyle(
            color: MyColors.text,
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
            // Info banner
            Container(
              padding: EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: MyColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border:
                Border.all(color: MyColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      color: MyColors.primary, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your new password must be at least 6 characters long.',
                      style: TextStyle(
                        color: MyColors.primary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            _buildSectionLabel('Password Details'),
            SizedBox(height: 12),

            _buildCard([
              _buildPasswordField(
                controller: _currentCtrl,
                label: 'Current Password',
                hint: 'Enter current password',
                obscure: _hideCurrentPw,
                onToggle: () =>
                    setState(() => _hideCurrentPw = !_hideCurrentPw),
              ),
              _buildCardDivider(),
              _buildPasswordField(
                controller: _newCtrl,
                label: 'New Password',
                hint: 'Enter new password',
                obscure: _hideNewPw,
                onToggle: () => setState(() => _hideNewPw = !_hideNewPw),
              ),
              _buildCardDivider(),
              _buildPasswordField(
                controller: _confirmCtrl,
                label: 'Confirm New Password',
                hint: 'Re-enter new password',
                obscure: _hideConfirmPw,
                onToggle: () =>
                    setState(() => _hideConfirmPw = !_hideConfirmPw),
              ),
            ]),

            SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () async {
                  if (_newCtrl.text != _confirmCtrl.text) {
                    Utils.flushToastError(context, 'Passwords do not match');
                    return;
                  }
                  if (_newCtrl.text.trim().length < 6) {
                    Utils.flushToastError(context,
                        'Password must be at least 6 characters');
                    return;
                  }
                  String? error = await viewModel.changePassword(
                    currentPassword: _currentCtrl.text.trim(),
                    newPassword: _newCtrl.text.trim(),
                  );
                  if (error == null) {
                    Utils.flushToastSuccess(
                        context, 'Password changed successfully!');
                    Navigator.pop(context);
                  } else {
                    Utils.flushToastError(context, error);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [MyColors.primary, MyColors.titleRed],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: MyColors.primary.withOpacity(0.35),
                        blurRadius: 14,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    child: Text(
                      'Update Password',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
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

  Widget _buildSectionLabel(String label) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        color: MyColors.text.withOpacity(0.4),
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.4,
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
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
      child: Column(children: children),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: MyColors.text.withOpacity(0.5),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          TextField(
            controller: controller,
            obscureText: obscure,
            style: TextStyle(
                color: MyColors.text,
                fontSize: 15,
                fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                  color: MyColors.text.withOpacity(0.3), fontSize: 14),
              prefixIcon:
              Icon(Icons.lock_outline, color: MyColors.primary, size: 20),
              suffixIcon: IconButton(
                onPressed: onToggle,
                icon: Icon(
                  obscure ? Icons.visibility_off : Icons.visibility,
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
                borderSide: BorderSide(color: MyColors.primary, width: 1.5),
              ),
              contentPadding:
              EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardDivider() {
    return Divider(
        height: 1, indent: 16, color: Colors.black.withOpacity(0.05));
  }
}