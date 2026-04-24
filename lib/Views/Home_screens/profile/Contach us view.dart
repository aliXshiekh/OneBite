import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:onebite/Resources/AppColors.dart';

class ContactUsView extends StatelessWidget {
  const ContactUsView({super.key});

  @override
  Widget build(BuildContext context) {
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
          'Contact Us',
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
            // ── Hero banner ──────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [MyColors.primary, MyColors.titleRed],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: MyColors.primary.withOpacity(0.35),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -20,
                    right: -20,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.headset_mic_outlined,
                            color: Colors.white, size: 28),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'We\'re here to help!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Reach out to us through any of the channels below and we\'ll get back to you as soon as possible.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 28),

            // ── Contact details ──────────────────────────────────────────
            _buildSectionLabel('Get In Touch'),
            SizedBox(height: 12),

            _buildContactCard([
              _buildContactRow(
                icon: Icons.phone_outlined,
                iconColor: Color(0xFF4CAF50),
                bgColor: Color(0xFFE8F5E9),
                label: 'Phone',
                value: '+92 300 0000000',
                hint: 'Tap to copy',
                onTap: () => _copyToClipboard(context, '+92 300 0000000'),
              ),
              _buildDivider(),
              _buildContactRow(
                icon: Icons.email_outlined,
                iconColor: Color(0xFF5C8EFF),
                bgColor: Color(0xFFE8EFFF),
                label: 'Email',
                value: 'oneBite@gmail.com',
                hint: 'Tap to copy',
                onTap: () => _copyToClipboard(context, 'oneBite@gmail.com'),
              ),
              _buildDivider(),
              _buildContactRow(
                icon: Icons.location_on_outlined,
                iconColor: MyColors.titleRed,
                bgColor: Color(0xFFFFEDED),
                label: 'Address',
                value: 'Sahiwal, Pakistan',
                hint: 'Our main office',
                onTap: () {},
              ),
              _buildDivider(),
              _buildContactRow(
                icon: Icons.access_time_outlined,
                iconColor: MyColors.primary,
                bgColor: MyColors.lightYellowCategories,
                label: 'Working Hours',
                value: '11AM – 1Am',
                hint: 'Support available',
                onTap: () {},
              ),
            ]),

            SizedBox(height: 28),

            // ── Social media ─────────────────────────────────────────────
            _buildSectionLabel('Follow Us'),
            SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildSocialTile(
                    icon: Icons.facebook,
                    label: 'Facebook',
                    handle: '@OneBite',
                    color: Color(0xFF1877F2),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _buildSocialTile(
                    icon: Icons.camera_alt_outlined,
                    label: 'Instagram',
                    handle: '@onebite_pk',
                    color: Color(0xFFE1306C),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: _buildSocialTile(
                    icon: Icons.message_outlined,
                    label: 'WhatsApp',
                    handle: 'Chat with us',
                    color: Color(0xFF25D366),
                  ),
                ),
              ],
            ),

            SizedBox(height: 28),

            // ── FAQ ──────────────────────────────────────────────────────
            _buildSectionLabel('Quick Help'),
            SizedBox(height: 12),

            _buildFaqCard(
              question: 'How long does delivery take?',
              answer:
              'Typically 30–45 minutes depending on your location and order size.',
            ),
            SizedBox(height: 10),
            _buildFaqCard(
              question: 'Can I cancel my order?',
              answer:
              'You can cancel within 5 minutes of placing the order. After that, the kitchen has already started preparing it.',
            ),
            SizedBox(height: 10),
            _buildFaqCard(
              question: 'What if my order is wrong or missing items?',
              answer:
              'Contact us immediately via phone or email and we\'ll make it right with a replacement or refund.',
            ),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied to clipboard'),
        backgroundColor: MyColors.primary,
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

  Widget _buildContactCard(List<Widget> children) {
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

  Widget _buildContactRow({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required String value,
    required String hint,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: MyColors.text.withOpacity(0.5),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    value,
                    style: TextStyle(
                      color: MyColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              hint,
              style: TextStyle(
                color: MyColors.text.withOpacity(0.3),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
        height: 1, indent: 74, color: Colors.black.withOpacity(0.05));
  }

  Widget _buildSocialTile({
    required IconData icon,
    required String label,
    required String handle,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: MyColors.text,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 2),
          Text(
            handle,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFaqCard({
    required String question,
    required String answer,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: MyColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                'Q',
                style: TextStyle(
                  color: MyColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  question,
                  style: TextStyle(
                    color: MyColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  answer,
                  style: TextStyle(
                    color: MyColors.text.withOpacity(0.6),
                    fontSize: 13,
                    height: 1.5,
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