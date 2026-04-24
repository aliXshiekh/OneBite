import 'dart:io';
import 'package:flutter/material.dart';
import 'package:onebite/Resources/AppColors.dart';
import 'package:onebite/Services/image_picker_service.dart';
import 'package:onebite/Utils/routes/AppRoutes.dart';
import 'package:onebite/Utils/utils.dart';
import 'package:onebite/ViewModels/profile_viewModel.dart';
import 'package:provider/provider.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProfileViewModel>(context, listen: false).loadUserData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileViewModel>(
      builder: (context, viewModel, child) {
        final user = viewModel.user;

        return Scaffold(
          backgroundColor: Color(0xFFFFF9E6),
          body: viewModel.isLoading
              ? Center(child: CircularProgressIndicator(color: MyColors.primary))
              : SingleChildScrollView(
            child: Column(
              children: [
                // ── Header ─────────────────────────────────────────
                _buildHeader(context, viewModel),

                Padding(
                  padding: EdgeInsets.fromLTRB(20, 24, 20, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Info chips ─────────────────────────────
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoChip(
                              icon: Icons.phone_outlined,
                              label: 'Phone',
                              value: user?.phone?.isEmpty ?? true
                                  ? 'Not set'
                                  : user!.phone!,
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: _buildInfoChip(
                              icon: Icons.location_on_outlined,
                              label: 'Address',
                              value: user?.address?.isEmpty ?? true
                                  ? 'Not set'
                                  : user!.address!,
                            ),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: _buildInfoChip(
                              icon: Icons.calendar_today_outlined,
                              label: 'Joined',
                              value: _formatDate(user?.createdAt),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24,),



                      // ── Edit profile button ────────────────────
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(
                            context, RouteName.editProfile),
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                MyColors.primary,
                                MyColors.titleRed
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color:
                                MyColors.primary.withOpacity(0.35),
                                blurRadius: 14,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.edit_outlined,
                                  color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Edit Profile',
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

                      SizedBox(height: 28),

                      // ── Account section ────────────────────────
                      _buildSectionLabel('Account'),
                      SizedBox(height: 10),
                      _buildOptionTile(
                        icon: Icons.lock_outline,
                        label: 'Change Password',
                        subtitle: 'Update your password',
                        color: MyColors.titleOrange,
                        onTap: () => Navigator.pushNamed(
                            context, RouteName.changePassword),
                      ),
                      SizedBox(height: 10),
                      _buildOptionTile(
                        icon: Icons.favorite_outline,
                        label: 'My Favourites',
                        subtitle: 'Your saved items',
                        color: Color(0xFFE53935),
                        onTap: () => Navigator.pushNamed(
                            context, RouteName.favorite),
                      ),
                      SizedBox(height: 10),
                      _buildOptionTile(
                        icon: Icons.contact_page,
                        label: 'My Orders',
                        subtitle: 'History',
                        color: Color(0xFFE53935),
                        onTap: () => Navigator.pushNamed(
                            context, RouteName.UserOrders),
                      ),
                      SizedBox(height: 10),
                      _buildOptionTile(
                        icon: Icons.contact_page,
                        label: 'Contact us',
                        subtitle: 'For any query',
                        color: Color(0xFFE53935),
                        onTap: () => Navigator.pushNamed(
                            context, RouteName.contactUS),
                      ),

                      SizedBox(height: 28),

                      // ── Danger section ─────────────────────────
                      _buildSectionLabel('Account Actions'),
                      SizedBox(height: 12),
                      _buildOptionTile(
                        icon: Icons.logout_rounded,
                        label: 'Logout',
                        subtitle: 'Sign out of your account',
                        color: MyColors.titleOrange,
                        onTap: () =>
                            _confirmLogout(context, viewModel),
                      ),
                      SizedBox(height: 10),
                      _buildOptionTile(
                        icon: Icons.delete_outline_rounded,
                        label: 'Delete Account',
                        subtitle: 'Permanently remove your account',
                        color: MyColors.error,
                        onTap: () => Navigator.pushNamed(
                            context, RouteName.deleteAccount),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context, ProfileViewModel viewModel) {
    final user = viewModel.user;
    return Column(
      children: [
        // Gradient background
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFD88C4A), Color(0xFFD32F2F)],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                // Decorative circles
                Positioned(
                  top: -20,
                  right: -30,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.08),
                    ),
                  ),
                ),
                Positioned(
                  top: 50,
                  right: 60,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.06),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Manage your account',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // White card — sits BELOW the gradient, no overlap
        Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Transform.translate(
            offset: Offset(0, -28), // ✅ pulls card up slightly over gradient edge
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Avatar
                  Stack(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: MyColors.lightYellowCategories, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: viewModel.isUploadingImage
                              ? Container(
                            color: MyColors.lightYellowCategories,
                            child: Center(
                              child: CircularProgressIndicator(
                                  color: MyColors.primary, strokeWidth: 2),
                            ),
                          )
                              : user?.profileImageUrl != null &&
                              user!.profileImageUrl!.isNotEmpty
                              ? Image.network(
                            user.profileImageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _defaultAvatar(user.name),
                          )
                              : _defaultAvatar(user?.name),
                        ),
                      ),
                      // Camera button
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () async {
                            File? image = await ImagePickerService.pickImage();
                            if (image == null) return;
                            bool success =
                            await viewModel.uploadProfilePicture(image);
                            if (success) {
                              Utils.flushToastSuccess(
                                  context, 'Profile picture updated!');
                            } else {
                              Utils.flushToastError(context, 'Upload failed');
                            }
                          },
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: MyColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Icon(Icons.camera_alt,
                                color: Colors.white, size: 13),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(width: 14),

                  // Name + email + member since
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'User',
                          style: TextStyle(
                            color: MyColors.text,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 3),
                        Text(
                          user?.email ?? '',
                          style: TextStyle(
                            color: MyColors.text.withOpacity(0.5),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: MyColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Since ${_formatDate(user?.createdAt)}',
                            style: TextStyle(
                              color: MyColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Info chip ──────────────────────────────────────────────────────────────

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: MyColors.primary, size: 18),
          SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              color: MyColors.text.withOpacity(0.4),
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: MyColors.text,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── Option tile ────────────────────────────────────────────────────────────

  Widget _buildOptionTile({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: MyColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: MyColors.text.withOpacity(0.45),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.arrow_forward_ios, color: color, size: 13),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _buildSectionLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: MyColors.text.withOpacity(0.4),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
    );
  }

  Widget _defaultAvatar(String? name) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [MyColors.primary, MyColors.titleRed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          name != null && name.isNotEmpty ? name[0].toUpperCase() : 'U',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  String _formatDate(String? isoDate) {
    if (isoDate == null) return '';
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return '';
    }
  }

  void _confirmLogout(BuildContext context, ProfileViewModel viewModel) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title:
        Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: MyColors.text.withOpacity(0.6))),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await viewModel.logout();
              Navigator.pushReplacementNamed(context, RouteName.login);
            },
            child: Text(
              'Logout',
              style: TextStyle(
                  color: MyColors.titleOrange,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}