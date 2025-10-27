// pages/delivery/order_details_page.dart (Updated for API structure)
import 'package:flutter/material.dart';
import '../../models/order_model.dart';

class OrderDetailsPage extends StatelessWidget {
  final Order order;

  const OrderDetailsPage({super.key, required this.order});

  void _showCallDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Call Customer'),
        content: Text('Would you like to call ${order.customerPhone ?? "the customer"}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Phone call functionality would go here
              _showNotImplementedSnackbar(context);
            },
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }

  void _showMapsDialog(BuildContext context, String address, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Open $title Location'),
        content: Text('Would you like to open maps for: $address?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Maps functionality would go here
              _showNotImplementedSnackbar(context);
            },
            child: const Text('Open Maps'),
          ),
        ],
      ),
    );
  }

  void _showNotImplementedSnackbar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This feature will be implemented with url_launcher'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order.orderId}'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Status Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Order Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _getStatusColor(order.status).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _getStatusColor(order.status)),
                      ),
                      child: Text(
                        _getStatusText(order.status),
                        style: TextStyle(
                          color: _getStatusColor(order.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Order Summary
            _buildSection(
              title: 'Order Summary',
              icon: Icons.receipt,
              children: [
                _buildInfoRow('Order ID', order.orderId.toString()),
                _buildInfoRow('Total Amount', '${order.totalPrice.toStringAsFixed(2)} MAD'),
                _buildInfoRow('Status', _getStatusText(order.status)),
                if (order.deliveryDriverId != null)
                  _buildInfoRow('Delivery Driver ID', order.deliveryDriverId.toString()),
              ],
            ),
            const SizedBox(height: 16),

            // Delivery Information
            _buildSection(
              title: 'Delivery Information',
              icon: Icons.location_on,
              children: [
                _buildInfoRow('Delivery Address', order.address),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showMapsDialog(context, order.address, 'Delivery'),
                    icon: const Icon(Icons.map, size: 18),
                    label: const Text('Open in Maps'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Restaurant Information
            if (order.restaurantName != null || order.restaurantAddress != null)
              _buildSection(
                title: 'Restaurant Information',
                icon: Icons.restaurant,
                children: [
                  if (order.restaurantName != null)
                    _buildInfoRow('Name', order.restaurantName!),
                  if (order.restaurantAddress != null)
                    _buildInfoRow('Address', order.restaurantAddress!),
                  const SizedBox(height: 8),
                  if (order.restaurantAddress != null)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showMapsDialog(context, order.restaurantAddress!, 'Restaurant'),
                        icon: const Icon(Icons.directions, size: 18),
                        label: const Text('Directions to Restaurant'),
                      ),
                    ),
                ],
              ),
            if (order.restaurantName != null || order.restaurantAddress != null)
              const SizedBox(height: 16),

            // Order Items
            _buildSection(
              title: 'Order Items',
              icon: Icons.shopping_bag,
              children: [
                ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Image
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey.shade200,
                          image: item.productImage.isNotEmpty ? DecorationImage(
                            image: NetworkImage(_getFullImageUrl(item.productImage)),
                            fit: BoxFit.cover,
                          ) : null,
                        ),
                        child: item.productImage.isEmpty 
                            ? const Icon(Icons.fastfood, color: Colors.grey, size: 24)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      
                      // Product Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.quantity}x ${item.price.toStringAsFixed(2)} MAD',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            if (item.businessName.isNotEmpty)
                              Text(
                                'From: ${item.businessName}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                      
                      // Total for this item
                      Text(
                        '${(item.quantity * item.price).toStringAsFixed(2)} MAD',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
                
                const Divider(),
                
                // Order Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${order.totalPrice.toStringAsFixed(2)} MAD',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.deepOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Customer Information (if available)
            if (order.customerName != null || order.customerPhone != null)
              _buildSection(
                title: 'Customer Information',
                icon: Icons.person,
                children: [
                  if (order.customerName != null)
                    _buildInfoRow('Name', order.customerName!),
                  if (order.customerPhone != null)
                    _buildInfoRow('Phone', order.customerPhone!),
                  const SizedBox(height: 8),
                  if (order.customerPhone != null)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showCallDialog(context),
                            icon: const Icon(Icons.phone, size: 18),
                            label: const Text('Call Customer'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _getFullImageUrl(String imagePath) {
    // Adjust this based on your API base URL
    if (imagePath.startsWith('http')) {
      return imagePath;
    } else {
      // Replace with your actual base URL
      return 'http://192.168.1.73:8000/storage/$imagePath';
    }
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Colors.deepOrange),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.accepted:
        return Colors.blue;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }
}