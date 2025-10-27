import 'package:flutter/material.dart';
import 'package:food_app/pages/home/profile_page/widgets/feature_item.dart';
import 'package:food_app/pages/home/profile_page/widgets/section_widget.dart';

class ClientProfile extends StatelessWidget {
  final Map<String, dynamic> userData;
  final VoidCallback onLogout;

  const ClientProfile({
    super.key,
    required this.userData,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildUserHeader(),
          _buildAccountSection(),
          _buildSettingsSection(context),
          _buildSupportSection(context),
          _buildLogoutButton(),
        ],
      ),
    );
  }

  Widget _buildUserHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.deepOrange.shade100,
            child: Icon(
              Icons.person_rounded,
              size: 40,
              color: Colors.deepOrange,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            userData['name'] ?? 'No Name',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            userData['number_phone'] ?? 'No Phone',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.deepOrange.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              userData['role_name']?.toString().toUpperCase() ?? 'CLIENT',
              style: TextStyle(
                color: Colors.deepOrange.shade800,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSection() {
    return SectionWidget(
      title: 'My Account',
      features: [
        FeatureItem(
          icon: Icons.shopping_bag_rounded,
          title: 'My Orders',
          subtitle: 'View your order history',
          onTap: () {
            // Navigate to orders page
          },
        ),
      ],
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return SectionWidget(
      title: 'Settings',
      features: [
        FeatureItem(
          icon: Icons.language_rounded,
          title: 'Language',
          subtitle: 'Change app language',
          onTap: () => _showLanguageDialog(context),
        ),
        FeatureItem(
          icon: Icons.notifications_rounded,
          title: 'Notifications',
          subtitle: 'Manage your notifications',
          onTap: () {},
        ),
        FeatureItem(
          icon: Icons.security_rounded,
          title: 'Privacy & Security',
          subtitle: 'Manage your account security',
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildSupportSection(BuildContext context) {
    return SectionWidget(
      title: 'Support',
      features: [
        FeatureItem(
          icon: Icons.help_center_rounded,
          title: 'Help Center',
          subtitle: 'Get help and FAQs',
          onTap: () => _showHelpCenter(context),
        ),
        FeatureItem(
          icon: Icons.support_agent_rounded,
          title: 'Contact Support',
          subtitle: '24/7 customer support',
          onTap: () => _showContactSupport(context),
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout_rounded),
          label: const Text(
            'Logout',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade50,
            foregroundColor: Colors.red,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.red.shade200),
            ),
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption('English', true, context),
            _buildLanguageOption('Arabic', false, context),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String language, bool isSelected, BuildContext context) {
    return ListTile(
      title: Text(language),
      trailing: isSelected ? const Icon(Icons.check, color: Colors.deepOrange) : null,
      onTap: () {
        Navigator.pop(context);
      },
    );
  }

  void _showHelpCenter(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help Center'),
        content: const Text('Find answers to frequently asked questions and get help with common issues.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showContactSupport(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Text('Our support team is available 24/7 to help you with any issues or questions.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}