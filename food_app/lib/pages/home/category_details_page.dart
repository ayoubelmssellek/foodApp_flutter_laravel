import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/pages/restaurant_profile/restaurant_profile.dart';
import 'package:food_app/widgets/home_page/ShopCard.dart';
import 'package:food_app/providers/auth_providers.dart';

class CategoryDetailsPage extends ConsumerStatefulWidget {
  final String categoryName;
  final Color categoryColor;

  const CategoryDetailsPage({
    super.key,
    required this.categoryName,
    required this.categoryColor,
  });

  @override
  ConsumerState<CategoryDetailsPage> createState() => _CategoryDetailsPageState();
}

class _CategoryDetailsPageState extends ConsumerState<CategoryDetailsPage> {
  void _navigateToShopPage(BuildContext context, Map<String, dynamic> shop) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantProfile(shop: shop, business: null,),
      ),
    );
  }

  // ✅ حساب هل النشاط مفتوح
  bool _isBusinessOpen(String? openingTime, String? closingTime, DateTime now) {
    if (openingTime == null || closingTime == null) return true;
    try {
      final openParts = openingTime.split(':');
      final closeParts = closingTime.split(':');
      final openTime = DateTime(now.year, now.month, now.day,
          int.parse(openParts[0]), int.parse(openParts[1]));
      final closeTime = DateTime(now.year, now.month, now.day,
          int.parse(closeParts[0]), int.parse(closeParts[1]));
      return now.isAfter(openTime) && now.isBefore(closeTime);
    } catch (e) {
      return true;
    }
  }

  List<Map<String, dynamic>> _getBusinessesByCategory(List<dynamic> businessOwners) {
    final now = DateTime.now();

    return businessOwners
        .where((b) => (b['business_type']?['type_name'] ?? '').toString().toLowerCase() == widget.categoryName.toLowerCase())
        .map((b) {
      final isOpen = _isBusinessOpen(b['opening_time']?.toString(), b['closing_time']?.toString(), now);
      return {
        'id': b['id'].toString(),
        'name': b['business_name'],
        'image': b['avatar'],
        'cover_image': b['cover_image'],
        'rating': double.tryParse(b['rating']?.toString() ?? '0') ?? 0.0,
        'isOpen': b['is_active'] == 1 && isOpen,
        'description': b['description'],
        'location': b['location'],
        'categories': (b['categories'] ?? []).map((c) => c['name']).toList(),
        'opening_time': b['opening_time'],
        'closing_time': b['closing_time'],
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final businessOwnersAsync = ref.watch(businessOwnersProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.categoryName,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: widget.categoryColor,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(
              Icons.category_rounded,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
      body: businessOwnersAsync.when(
        loading: () => _buildModernLoadingState(),
        error: (err, stack) => _buildModernErrorState('Error loading businesses: $err'),
        data: (result) {
          if (result['success'] != true) {
            return _buildModernErrorState('Failed to load businesses');
          }

          final backendBusinessOwners = result['data'] as List<dynamic>;
          final businesses = _getBusinessesByCategory(backendBusinessOwners);

          if (businesses.isEmpty) {
            return _buildModernEmptyState();
          }

          return _buildModernBusinessesList(context, businesses);
        },
      ),
    );
  }

  Widget _buildModernBusinessesList(BuildContext context, List<Map<String, dynamic>> businesses) {
    return Column(
      children: [
        // Header with business count
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade100,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: widget.categoryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: widget.categoryColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.store_rounded,
                      size: 16,
                      color: widget.categoryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${businesses.length} ${businesses.length == 1 ? 'Business' : 'Businesses'}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: widget.categoryColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Icon(
                Icons.filter_list_rounded,
                color: Colors.grey.shade500,
                size: 20,
              ),
            ],
          ),
        ),
        
        // Businesses list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: businesses.length,
            itemBuilder: (context, index) {
              final shop = businesses[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ShopCard(
                  shop: shop,
                  onTap: () => _navigateToShopPage(context, shop),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildModernLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: widget.categoryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Stack(
              children: [
                Center(
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(widget.categoryColor),
                      strokeWidth: 3,
                    ),
                  ),
                ),
                Center(
                  child: Icon(
                    Icons.category_rounded,
                    color: widget.categoryColor.withOpacity(0.7),
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Loading ${widget.categoryName}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Finding the best businesses for you',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: Colors.red.shade400,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              error,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                ref.refresh(businessOwnersProvider);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.categoryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 50,
                color: Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No ${widget.categoryName} Found',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'We couldn\'t find any businesses in this category at the moment.',
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Please check back later for updates.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}