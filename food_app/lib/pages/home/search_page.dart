import 'package:flutter/material.dart';
import 'package:food_app/core/image_helper.dart';
import 'package:food_app/pages/restaurant_profile/restaurant_profile.dart';

class SearchPage extends StatefulWidget {
  final List<dynamic> businesses;

  const SearchPage({super.key, required this.businesses});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _filteredBusinesses = [];
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _filteredBusinesses = widget.businesses;
  }

  // Map backend business owners data to shop format (SAME AS IN ShopsList)
  Map<String, dynamic> _mapBusinessToShop(dynamic business) {
    // Calculate if business is currently open
    final now = DateTime.now();
    final currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final isOpen = _isBusinessOpen(business['opening_time'], business['closing_time'], currentTime);
    
    return {
      'id': business['id'].toString(),
      'name': business['business_name'] ?? 'Unknown Business',
      'image': business['avatar'], // Use avatar for profile image
      'rating': double.tryParse(business['rating']?.toString() ?? '0.0') ?? 0.0,
      'category': _getBusinessTypeName(business['business_type_id']),
      'type': _getBusinessType(business['business_type_id']),
      'isOpen': business['is_active'] == 1 && isOpen,
      'description': business['description'],
      'location': business['location'],
      'opening_time': business['opening_time'],
      'closing_time': business['closing_time'],
      'cover_image': business['cover_image'], // Use cover_image for cover
    };
  }

  // Helper method to check if business is currently open
  bool _isBusinessOpen(String? openingTime, String? closingTime, String currentTime) {
    if (openingTime == null || closingTime == null) return true;
    
    try {
      return currentTime.compareTo(openingTime) >= 0 && currentTime.compareTo(closingTime) <= 0;
    } catch (e) {
      return true;
    }
  }

  // Helper method to get business type from ID
  String _getBusinessType(dynamic businessTypeId) {
    final typeMap = {
      1: 'restaurant',
      2: 'snack', 
      3: 'parapharmacy',
      4: 'service',
    };
    return typeMap[businessTypeId] ?? 'restaurant';
  }

  // Helper method to get business type name from ID
  String _getBusinessTypeName(dynamic businessTypeId) {
    final typeMap = {
      1: 'Restaurant',
      2: 'Snack', 
      3: 'Parapharmacy',
      4: 'Service',
    };
    return typeMap[businessTypeId] ?? 'General';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Businesses'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar
          _buildSearchBar(),
          
          // Categories Filter
          _buildCategoriesFilter(),
          
          // Results Count
          _buildResultsCount(),
          
          // Businesses List
          _buildBusinessesList(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search for businesses, categories...',
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: () {
                      _searchController.clear();
                      _performSearch('');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          onChanged: _performSearch,
        ),
      ),
    );
  }

  Widget _buildCategoriesFilter() {
    final allCategories = _getAllCategories();
    
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // All Categories
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: _selectedCategory == 'All',
              label: const Text('All'),
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = 'All';
                  _filterBusinesses();
                });
              },
              backgroundColor: Colors.grey.shade100,
              selectedColor: Colors.blue.shade100,
              checkmarkColor: Colors.blue,
            ),
          ),
          
          // Other Categories
          ...allCategories.map((category) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: _selectedCategory == category,
                label: Text(category),
                onSelected: (selected) {
                  setState(() {
                    _selectedCategory = category;
                    _filterBusinesses();
                  });
                },
                backgroundColor: Colors.grey.shade100,
                selectedColor: Colors.blue.shade100,
                checkmarkColor: Colors.blue,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildResultsCount() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            '${_filteredBusinesses.length} businesses found',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusinessesList() {
    if (_filteredBusinesses.isEmpty) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'No businesses found',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try different keywords or categories',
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

    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _filteredBusinesses.length,
        itemBuilder: (context, index) {
          final business = _filteredBusinesses[index];
          // Map the business to shop format before passing to BusinessCard
          final shop = _mapBusinessToShop(business);
          return BusinessCard(
            business: business,
            shop: shop, // Pass the mapped shop data
            onTap: () {
              _navigateToBusinessDetails(shop);
            },
          );
        },
      ),
    );
  }

  void _performSearch(String query) {
    setState(() {
      _filterBusinesses(query: query);
    });
  }

  void _filterBusinesses({String query = ''}) {
    List<dynamic> results = widget.businesses;

    // Filter by search query
    if (query.isNotEmpty) {
      results = results.where((business) {
        final name = business['business_name']?.toString().toLowerCase() ?? '';
        final description = business['description']?.toString().toLowerCase() ?? '';
        final location = business['location']?.toString().toLowerCase() ?? '';
        final categories = _getBusinessCategories(business);
        
        return name.contains(query.toLowerCase()) ||
            description.contains(query.toLowerCase()) ||
            location.contains(query.toLowerCase()) ||
            categories.any((category) => category.toLowerCase().contains(query.toLowerCase()));
      }).toList();
    }

    // Filter by category
    if (_selectedCategory != 'All') {
      results = results.where((business) {
        final categories = _getBusinessCategories(business);
        return categories.contains(_selectedCategory);
      }).toList();
    }

    setState(() {
      _filteredBusinesses = results;
    });
  }

  List<String> _getAllCategories() {
    final allCategories = <String>{};
    
    for (final business in widget.businesses) {
      final categories = _getBusinessCategories(business);
      allCategories.addAll(categories);
    }
    
    return allCategories.toList()..sort();
  }

  List<String> _getBusinessCategories(dynamic business) {
    final categories = business['categories'] as List?;
    if (categories == null || categories.isEmpty) {
      return [business['business_type']?['type_name'] ?? 'General'];
    }
    
    return categories.map<String>((category) => category['name']?.toString() ?? 'Unknown').toList();
  }

  void _navigateToBusinessDetails(Map<String, dynamic> shop) {
    // Navigate to restaurant profile with the mapped shop data
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RestaurantProfile(shop: shop, business: null,),
      ),
    );
  }
}

class BusinessCard extends StatelessWidget {
  final dynamic business;
  final Map<String, dynamic> shop; // Add shop parameter
  final VoidCallback onTap;

  const BusinessCard({
    super.key,
    required this.business,
    required this.shop, // Add this
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isOpen = _isBusinessOpen();
    
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            // Image Section
            _buildImageSection(isOpen),
            
            // Info Section
            _buildInfoSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(bool isOpen) {
    return Stack(
      children: [
        // Cover Image
        Container(
          height: 120,
          width: double.infinity,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            child: CustomNetworkImage(
              imageUrl: business['cover_image'] ?? business['avatar'],
              width: double.infinity,
              height: 120,
              fit: BoxFit.cover,
            ),
          ),
        ),
        
        // Status Badge
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isOpen ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isOpen ? 'OPEN' : 'CLOSED',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    final categories = _getCategories();
    
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name and Rating
          Row(
            children: [
              Expanded(
                child: Text(
                  business['business_name'] ?? 'Unknown Business',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              // Rating
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: Colors.amber.shade700,
                      size: 14,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      business['rating']?.toString() ?? '0.0',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.amber.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 4),
          
          // Categories
          if (categories.isNotEmpty)
            Wrap(
              spacing: 4,
              children: categories.take(2).map((category) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          
          const SizedBox(height: 4),
          
          // Location
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 12,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  business['location'] ?? 'Location not specified',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          
          // Hours
          if (business['opening_time'] != null && business['closing_time'] != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 12,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${business['opening_time']} - ${business['closing_time']}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<String> _getCategories() {
    final categories = business['categories'] as List?;
    if (categories == null || categories.isEmpty) {
      final businessType = business['business_type']?['type_name'];
      return businessType != null ? [businessType] : [];
    }
    
    return categories.map<String>((category) => category['name']?.toString() ?? 'Unknown').toList();
  }

  bool _isBusinessOpen() {
    final now = TimeOfDay.now();
    final opening = _parseTime(business['opening_time']);
    final closing = _parseTime(business['closing_time']);
    
    if (opening == null || closing == null) return true;
    
    return now.hour > opening.hour || 
           (now.hour == opening.hour && now.minute >= opening.minute) &&
           (now.hour < closing.hour || 
           (now.hour == closing.hour && now.minute <= closing.minute));
  }

  TimeOfDay? _parseTime(String? timeString) {
    if (timeString == null) return null;
    try {
      final parts = timeString.split(':');
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (e) {
      return null;
    }
  }
}