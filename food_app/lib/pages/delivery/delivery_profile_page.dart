// pages/delivery/delivery_profile_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/pages/auth/login_page.dart';
import 'package:food_app/providers/delivery_providers.dart';

class DeliveryProfilePage extends ConsumerWidget {
  const DeliveryProfilePage({super.key});

  // Mock delivery man data - replace with your actual data
  Map<String, dynamic> getDeliveryManData() {
    return {
      'name': 'Ahmed Delivery',
      'phone': '+212612345678',
      'email': 'ahmed.delivery@example.com',
      'vehicle': 'Motorcycle',
      'plate': 'CAS-1234',
      'rating': 4.8,
      'deliveries': 156,
      'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&h=200&fit=crop&crop=face',
    };
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _toggleStatus(WidgetRef ref) {
    final currentStatus = ref.read(deliveryManStatusProvider);
    final newStatus = currentStatus == DeliveryManStatus.online 
        ? DeliveryManStatus.offline 
        : DeliveryManStatus.online;
    
    ref.read(deliveryManStatusProvider.notifier).state = newStatus;
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Language'),
        content: const Text('Select your preferred language'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('English'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Arabic'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('French'),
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
        content: const Text('Email: support@foodapp.com\nPhone: +212 522 123 456'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showFeedback(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: const TextField(
          decoration: InputDecoration(
            hintText: 'Enter your feedback here...',
            border: OutlineInputBorder(),
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feedback sent successfully!')),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'We value your privacy and are committed to protecting your personal data...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deliveryData = getDeliveryManData();
    final status = ref.watch(deliveryManStatusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Profile Image
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: NetworkImage(deliveryData['image']),
                  ),
                  const SizedBox(height: 16),
                  
                  // Name and Rating
                  Text(
                    deliveryData['name'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star, color: Colors.amber.shade600, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${deliveryData['rating']} (${deliveryData['deliveries']} deliveries)',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Status Toggle
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: status == DeliveryManStatus.online 
                          ? Colors.green.shade50 
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: status == DeliveryManStatus.online 
                            ? Colors.green 
                            : Colors.grey,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          status == DeliveryManStatus.online ? 'Online' : 'Offline',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: status == DeliveryManStatus.online 
                                ? Colors.green 
                                : Colors.grey,
                          ),
                        ),
                        Switch(
                          value: status == DeliveryManStatus.online,
                          onChanged: (value) => _toggleStatus(ref),
                          activeColor: Colors.green,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Personal Information
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Personal Information'),
                ),
                const Divider(height: 1),
                _buildInfoItem('Phone', deliveryData['phone']),
                _buildInfoItem('Email', deliveryData['email']),
                _buildInfoItem('Vehicle', deliveryData['vehicle']),
                _buildInfoItem('Plate', deliveryData['plate']),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Settings
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Settings'),
                ),
                const Divider(height: 1),
                _buildMenuButton(
                  'Language',
                  Icons.language,
                  () => _showLanguageDialog(context),
                ),
                _buildMenuButton(
                  'Contact Support',
                  Icons.support_agent,
                  () => _showContactSupport(context),
                ),
                _buildMenuButton(
                  'Send Feedback',
                  Icons.feedback,
                  () => _showFeedback(context),
                ),
                _buildMenuButton(
                  'Privacy Policy',
                  Icons.privacy_tip,
                  () => _showPrivacyPolicy(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return ListTile(
      title: Text(label),
      subtitle: Text(value),
      dense: true,
    );
  }

  Widget _buildMenuButton(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}