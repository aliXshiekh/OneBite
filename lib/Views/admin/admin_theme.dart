import 'package:flutter/material.dart';

class AdminColors {
  static const bg = Color(0xFFF5EFE6);
  static const surface = Color(0xFFFFFFFF);
  static const inputFill = Color(0xFFFAF3EC);
  static const border = Color(0xFFEADDD0);
  static const textPrimary = Color(0xFF2C1A0E);
  static const textSecondary = Color(0xFF8C6A50);
  static const accent1 = Color(0xFFD88C4A);
  static const accent2 = Color(0xFFD32F2F);
}

// ─── Shared field builder ─────────────────────────────────────────────────────

Widget buildAdminField(
    String label,
    TextEditingController controller,
    String hint, {
      int maxLines = 1,
      TextInputType keyboard = TextInputType.text,
      String? Function(String?)? validator,
    }) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          color: AdminColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
      SizedBox(height: 8),
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboard,
        validator: validator,
        style: TextStyle(color: AdminColors.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: AdminColors.textSecondary.withOpacity(0.5),
            fontSize: 14,
          ),
          filled: true,
          fillColor: AdminColors.inputFill,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AdminColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AdminColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AdminColors.accent1, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AdminColors.accent2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AdminColors.accent2, width: 1.5),
          ),
          contentPadding:
          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      SizedBox(height: 16),
    ],
  );
}

// ─── Shared dropdown builder ──────────────────────────────────────────────────

Widget buildAdminDropdown({
  required String label,
  required String value,
  required List<String> items,
  required void Function(String?) onChanged,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          color: AdminColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
      SizedBox(height: 8),
      DropdownButtonFormField<String>(
        value: value,
        onChanged: onChanged,
        style: TextStyle(color: AdminColors.textPrimary, fontSize: 15),
        dropdownColor: AdminColors.surface,
        icon: Icon(Icons.keyboard_arrow_down, color: AdminColors.textSecondary),
        decoration: InputDecoration(
          filled: true,
          fillColor: AdminColors.inputFill,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AdminColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AdminColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: AdminColors.accent1, width: 1.5),
          ),
          contentPadding:
          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        items: items
            .map((e) => DropdownMenuItem(
          value: e,
          child: Text(e,
              style: TextStyle(color: AdminColors.textPrimary)),
        ))
            .toList(),
      ),
      SizedBox(height: 16),
    ],
  );
}

// ─── Shared scaffold ──────────────────────────────────────────────────────────

class AdminFormScaffold extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor1;
  final Color iconColor2;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSave;
  final List<Widget> children;

  const AdminFormScaffold({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor1,
    required this.iconColor2,
    required this.formKey,
    required this.onSave,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.bg,
      body: Stack(
        children: [
          // Decorative blobs
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: iconColor1.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AdminColors.accent1.withOpacity(0.07),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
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
                      SizedBox(width: 14),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [iconColor1, iconColor2],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(13),
                          boxShadow: [
                            BoxShadow(
                              color: iconColor1.withOpacity(0.35),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(icon, color: Colors.white, size: 22),
                      ),
                      SizedBox(width: 12),
                      Text(
                        title,
                        style: TextStyle(
                          color: AdminColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),

                // Divider
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Divider(color: AdminColors.border, height: 1),
                ),

                SizedBox(height: 4),

                // Scrollable form
                Expanded(
                  child: SingleChildScrollView(
                    padding:
                    EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...children,
                          SizedBox(height: 8),

                          // Save button
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: onSave,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              child: Ink(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [iconColor1, iconColor2],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: iconColor1.withOpacity(0.35),
                                      blurRadius: 14,
                                      offset: Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Container(
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check_circle_outline,
                                          color: Colors.white, size: 20),
                                      SizedBox(width: 10),
                                      Text(
                                        'Save $title',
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
                          SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}