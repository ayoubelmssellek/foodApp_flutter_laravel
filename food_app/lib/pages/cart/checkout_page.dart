import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:food_app/pages/auth/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:food_app/providers/auth_providers.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _secureStorage = const FlutterSecureStorage();
  Map<String, Map<String, dynamic>> _cartItems = {};
  Map<String, List<Map<String, dynamic>>> _groupedCartItems = {};

  double _deliveryFee = 2.99;
  double _serviceFee = 1.50;

  String _selectedDeliveryOption = 'all';
  String? _selectedDeliveryMan;
  bool _isLoggedIn = false;
  bool _checkingLogin = true;
  bool _isSubmittingOrder = false;
  
  // User info variables
  Map<String, dynamic>? _currentUser;
  String _deliveryAddress = 'Getting your location...';
  bool _isLoadingLocation = false;

  // Enhanced delivery men with web images and ratings
  final List<Map<String, dynamic>> _deliveryMen = [
    {
      'id': 1,
      'name': 'Ahmed',
      'image': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face',
      'rating': 4.9,
      'deliveries': 127,
      'vehicle': 'Motorcycle'
    },
    {
      'id': 2,
      'name': 'Mohamed',
      'image': 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face',
      'rating': 4.8,
      'deliveries': 89,
      'vehicle': 'Bicycle'
    },
    {
      'id': 3,
      'name': 'Sara',
      'image': 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150&h=150&fit=crop&crop=face',
      'rating': 4.7,
      'deliveries': 156,
      'vehicle': 'Motorcycle'
    },
    {
      'id': 4,
      'name': 'Fatima',
      'image': 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&h=150&fit=crop&crop=face',
      'rating': 5.0,
      'deliveries': 203,
      'vehicle': 'Car'
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
    _loadCart();
    _getCurrentLocation();
    _loadUserFromLocalStorage(); // ✅ تحميل البيانات المحفوظة أولاً
  }

  Future<void> _checkLoginStatus() async {
    try {
      final isLogged = await _secureStorage.read(key: 'isLogged');
      setState(() {
        _isLoggedIn = isLogged == 'true';
        _checkingLogin = false;
      });
      
      if (_isLoggedIn) {
        // ✅ تحميل البيانات من التخزين المحلي أولاً (أسرع)
        await _loadUserFromLocalStorage();
        // ✅ ثم تحديث البيانات من السيرفر
        _loadUserInfo();
      }
    } catch (e) {
      setState(() {
        _isLoggedIn = false;
        _checkingLogin = false;
      });
    }
  }

  // ✅ حفظ بيانات المستخدم في التخزين المحلي
  Future<void> _saveUserToLocalStorage(Map<String, dynamic> userData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user', json.encode(userData));
      if (kDebugMode) {
        print('💾 User data saved to local storage');
        print('🆔 Saved User ID: ${userData['client_id']}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error saving user data: $e');
      }
    }
  }

  // ✅ تحميل البيانات من التخزين المحلي
  Future<void> _loadUserFromLocalStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString('current_user');
      
      if (userDataString != null && userDataString.isNotEmpty) {
        final userData = json.decode(userDataString) as Map<String, dynamic>;
        setState(() {
          _currentUser = userData;
        });
        if (kDebugMode) {
          print('📂 User data loaded from local storage');
          print('🆔 User ID from storage: ${_currentUser?['client_id']}');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error loading user data from storage: $e');
      }
    }
  }

  Future<void> _loadUserInfo() async {
    try {
      final userAsync = ref.read(currentUserProvider);
      userAsync.when(
        data: (result) {
          if (result['success'] == true && mounted) {
            setState(() {
              _currentUser = result['data'];
            });
            
            if (kDebugMode) {
              print('👤 Current User Data from API: $_currentUser');
              print('🆔 User ID from API: ${_currentUser?['client_id']}');
            }
            
            // ✅ حفظ بيانات المستخدم في التخزين المحلي
            _saveUserToLocalStorage(result['data']);
          }
        },
        loading: () {},
        error: (error, stack) {
          if (mounted) {
            setState(() {
              _currentUser = null;
            });
          }
          if (kDebugMode) {
            print('❌ Error loading user from API: $error');
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentUser = null;
        });
      }
      if (kDebugMode) {
        print('❌ Exception loading user: $e');
      }
    }
  }

  // ===================== LOCATION FUNCTIONS =====================
  Future<void> _getCurrentLocation({bool isRefresh = false}) async {
    if (_isLoadingLocation) return;
    
    setState(() => _isLoadingLocation = true);

    try {
      // Check location service status
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _deliveryAddress = 'Location services disabled';
        });
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied || 
          permission == LocationPermission.deniedForever) {
        setState(() {
          _deliveryAddress = 'Location permission required';
        });
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best);

      // Convert to address
      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      
      if (placemarks.isEmpty) {
        setState(() {
          _deliveryAddress = 'Address not found';
        });
        return;
      }

      Placemark place = placemarks.first;

      String city = place.locality ?? 'Unknown City';
      String street = place.street ?? 'Unknown Street';
      String thoroughfare = place.thoroughfare ?? '';
      String subLocality = place.subLocality ?? '';

      // Use more specific address components if available
      String displayStreet = street;
      if (street == 'Unknown Street' && thoroughfare.isNotEmpty) {
        displayStreet = thoroughfare;
      } else if (street == 'Unknown Street' && subLocality.isNotEmpty) {
        displayStreet = subLocality;
      }

      setState(() {
        _deliveryAddress = '$displayStreet, $city';
      });

      if (isRefresh && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location updated to $displayStreet, $city'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Location error: $e');
      setState(() {
        _deliveryAddress = 'Failed to get location';
      });
      
      if (isRefresh && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to get location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  void _showLocationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.location_on, color: Colors.deepOrange),
            SizedBox(width: 8),
            Text('Current Location'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Current Location
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_pin, color: Colors.deepOrange, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _deliveryAddress,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isLoadingLocation ? 'Updating location...' : 'Automatically detected',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Update Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoadingLocation ? null : () => _getCurrentLocation(isRefresh: true),
                icon: _isLoadingLocation 
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.refresh, size: 18),
                label: Text(_isLoadingLocation ? 'Updating...' : 'Refresh Location'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            
            // Info text
            Text(
              'Your location is automatically detected using GPS',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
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

  // ===================== ORDER DATA STRUCTURE =====================
  Map<String, dynamic> _buildOrderData() {
    // ✅ الآن البيانات متوفرة من التخزين المحلي
    if (_currentUser == null) {
      if (kDebugMode) {
        print('❌ User data is null in _buildOrderData');
      }
      throw Exception('User data not available');
    }

    int clientId = _currentUser!['client_id'] ?? 0;
    
    if (kDebugMode) {
      print('🆔 Client ID from storage: $clientId');
      print('👤 Full User Data from storage: $_currentUser');
    }

    if (clientId == 0) {
      throw Exception('Invalid user ID: $clientId');
    }

    // Get delivery driver ID if selected
    int? deliveryDriverId;
    if (_selectedDeliveryOption == 'choose' && _selectedDeliveryMan != null) {
      final selectedMan = _deliveryMen.firstWhere(
        (man) => man['name'] == _selectedDeliveryMan,
        orElse: () => {},
      );
      deliveryDriverId = selectedMan['id'];
    }

    // Build products list
    List<Map<String, dynamic>> products = [];
    for (var item in _cartItems.values) {
      int productId = int.tryParse(item['id'].toString()) ?? 0;
      if (productId > 0) {
        products.add({
          "product_id": productId,
          "quantity": item['quantity'],
        });
      }
    }

    if (kDebugMode) {
      print('📦 Order Products: $products');
    }

    return {
      "client_id": clientId,
      "delivery_driver_id": deliveryDriverId,
      "address": _deliveryAddress,
      "products": products,
    };
  }

  // ===================== ORDER PROCESSING =====================
  Future<void> _processOrder() async {
    if (!_isLoggedIn) {
      _showLoginRequiredDialog();
      return;
    }

    // ✅ تحقق إذا كانت بيانات المستخدم غير محملة
    if (_currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('User data not available. Loading...'),
          backgroundColor: Colors.orange,
        ),
      );
      await _loadUserInfo(); // ✅ إعادة تحميل البيانات
      return;
    }

    // ✅ تحقق من صحة الـ ID
    final clientId = _currentUser!['client_id'];
    if (clientId == null || clientId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Invalid user account. Please login again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate address
    if (_deliveryAddress == 'Getting your location...' || 
        _deliveryAddress == 'Location services disabled' ||
        _deliveryAddress == 'Location permission required' ||
        _deliveryAddress == 'Address not found' ||
        _deliveryAddress == 'Failed to get location') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please wait for location detection or refresh location'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      _showLocationDialog();
      return;
    }

    if (_selectedDeliveryOption == 'choose' && _selectedDeliveryMan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a delivery partner'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

    setState(() => _isSubmittingOrder = true);

    try {
      // Build order data
      final orderData = _buildOrderData();
      
      print('📦 Sending Order Data:');
      print(jsonEncode(orderData));

      // Send order to backend
      final orderResult = await ref.read(createOrderProvider(orderData).future);

      if (orderResult['success'] == true) {
        // Order created successfully
        _clearCartAndShowConfirmation(orderData);
      } else {
        // Handle error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create order: ${orderResult['message']}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error processing order: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmittingOrder = false);
      }
    }
  }

  void _clearCartAndShowConfirmation(Map<String, dynamic> orderData) {
    // Clear cart after successful order
    setState(() {
      _cartItems.clear();
      _groupedCartItems.clear();
    });
    _saveCart();

    _showOrderConfirmation(orderData);
  }

  void _showOrderConfirmation(Map<String, dynamic> orderData) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Order Confirmed!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Your order has been successfully placed',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _buildOrderInfoRow('Delivery Address', orderData['address']),
                      _buildOrderInfoRow('Delivery Option', 
                          _selectedDeliveryOption == 'all' ? 'All Partners' : 'Selected Partner'),
                      if (_selectedDeliveryOption == 'choose')
                        _buildOrderInfoRow('Delivery Partner', _selectedDeliveryMan!),
                      _buildOrderInfoRow('Total Amount', '${_total.toStringAsFixed(2)} MAD'),
                      _buildOrderInfoRow('Items Count', '${_cartItems.length} products'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context); // Go back to previous screen
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Continue Shopping',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ===================== USER INFO SECTION =====================
  Widget _buildUserInfoSection() {
    if (!_isLoggedIn) {
      return Container();
    }

    final userData = _currentUser!;
    final userName = userData['name']?.toString() ?? 'User';
    final userPhone = userData['number_phone']?.toString() ?? 'Phone not available';

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Colors.blue, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                'Delivery Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // User Name and Phone
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      userPhone,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Verified',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Delivery Address with Refresh Button
          GestureDetector(
            onTap: _showLocationDialog,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined, 
                    size: 16, 
                    color: _deliveryAddress.contains('Getting your location') 
                        ? Colors.orange 
                        : Colors.deepOrange
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Delivery Address',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _deliveryAddress,
                          style: TextStyle(
                            color: _deliveryAddress.contains('Getting your location') || 
                                   _deliveryAddress.contains('Failed') ||
                                   _deliveryAddress.contains('disabled') ||
                                   _deliveryAddress.contains('permission') ||
                                   _deliveryAddress.contains('not found')
                                ? Colors.orange[700]
                                : Colors.grey[700],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _isLoadingLocation ? null : () => _getCurrentLocation(isRefresh: true),
                    icon: _isLoadingLocation
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh, size: 18),
                    color: Colors.deepOrange,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 30,
                      maxWidth: 30,
                      minHeight: 30,
                      maxHeight: 30,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===================== EXISTING CART METHODS =====================
  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final cartData = prefs.getString('cart_items');
    if (cartData != null) {
      final Map<String, dynamic> decoded = json.decode(cartData);
      setState(() {
        _cartItems.clear();
        decoded.forEach((key, value) {
          _cartItems[key] = Map<String, dynamic>.from(value);
        });
        _groupCartItems();
      });
    }
  }

  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cart_items', json.encode(_cartItems));
  }

  void _groupCartItems() {
    _groupedCartItems.clear();
    for (var item in _cartItems.values) {
      final restaurantId = item['restaurantId'] as String;
      if (!_groupedCartItems.containsKey(restaurantId)) {
        _groupedCartItems[restaurantId] = [];
      }
      _groupedCartItems[restaurantId]!.add(item);
    }
  }

  double get _subtotal =>
      _cartItems.values.fold(0.0, (sum, item) => sum + (item['totalPrice'] as num).toDouble());
  double get _total => _subtotal + _deliveryFee + _serviceFee;

  void _increaseQuantity(String itemId) {
    setState(() {
      final price = double.tryParse(_cartItems[itemId]!['price'].toString()) ?? 0.0;
      _cartItems[itemId]!['quantity'] = (_cartItems[itemId]!['quantity'] as int) + 1;
      _cartItems[itemId]!['totalPrice'] = (_cartItems[itemId]!['quantity'] as int) * price;
      _saveCart();
      _groupCartItems();
    });
  }

  void _decreaseQuantity(String itemId) {
    setState(() {
      final price = double.tryParse(_cartItems[itemId]!['price'].toString()) ?? 0.0;
      final currentQty = _cartItems[itemId]!['quantity'] as int;
      if (currentQty > 1) {
        _cartItems[itemId]!['quantity'] = currentQty - 1;
        _cartItems[itemId]!['totalPrice'] = (currentQty - 1) * price;
      } else {
        _cartItems.remove(itemId);
      }
      _saveCart();
      _groupCartItems();
    });
  }

  void _selectDeliveryMan() async {
    if (!_isLoggedIn) {
      _showLoginRequiredDialog();
      return;
    }

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.delivery_dining, color: Colors.deepOrange, size: 24),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Choose Delivery Partner',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: _deliveryMen
                      .map((man) => _buildDeliveryManCard(man, context))
                      .toList(),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedDeliveryMan = selected;
      });
    }
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Login Required',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'You need to login to place orders. Guest users cannot complete orders.',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                        child: const Text(
                          'Continue as Guest',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _navigateToLogin();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Login Now',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToLogin() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => LoginPage()));
  }

  Widget _buildDeliveryManCard(Map<String, dynamic> man, BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 30,
          backgroundImage: NetworkImage(man['image']),
        ),
        title: Text(
          man['name'],
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber[600], size: 16),
                const SizedBox(width: 4),
                Text(
                  '${man['rating']}',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '${man['vehicle']} • ${man['deliveries']} deliveries',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.deepOrange,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text(
            'Select',
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
        onTap: () {
          Navigator.pop(context, man['name']);
        },
      ),
    );
  }

  Widget _buildOrderInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      )
    );
  }

  // ===================== CART ITEM WIDGET =====================
  Widget _buildCartItem(Map<String, dynamic> item) {
    final String itemId = item['id'].toString();
    final int quantity = item['quantity'] as int;
    final double price = double.tryParse(item['price'].toString()) ?? 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Image
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: NetworkImage(item['product_image']),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),
            
            // Product details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item['product_name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${price.toStringAsFixed(2)} MAD',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 6),
            
            // Quantity controls
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.remove, color: Colors.grey[600], size: 16),
                    onPressed: () => _decreaseQuantity(itemId),
                    padding: const EdgeInsets.all(2),
                    constraints: const BoxConstraints(
                      minWidth: 30,
                      maxWidth: 30,
                      minHeight: 30,
                      maxHeight: 30,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '$quantity',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.deepOrange, size: 16),
                    onPressed: () => _increaseQuantity(itemId),
                    padding: const EdgeInsets.all(2),
                    constraints: const BoxConstraints(
                      minWidth: 30,
                      maxWidth: 30,
                      minHeight: 30,
                      maxHeight: 30,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 6),
            
            // Total price
            Container(
              constraints: const BoxConstraints(minWidth: 60),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${item['totalPrice'].toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.deepOrange,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'MAD',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestaurantSection(String restaurantId, List<Map<String, dynamic>> items) {
    final restaurantName = items.first['restaurantName'] as String;
    final restaurantTotal =
        items.fold(0.0, (sum, item) => sum + (item['totalPrice'] as double));

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Restaurant Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Colors.deepOrange.withOpacity(0.1), Colors.orange.withOpacity(0.05)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.restaurant, color: Colors.deepOrange, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    restaurantName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${restaurantTotal.toStringAsFixed(2)} MAD',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...items.map((item) => _buildCartItem(item)),
        ],
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long, color: Colors.deepOrange, size: 18),
              SizedBox(width: 6),
              Text(
                'Order Summary',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Subtotal', _subtotal),
          _buildSummaryRow('Delivery Fee', _deliveryFee),
          _buildSummaryRow('Service Fee', _serviceFee),
          const Divider(height: 20),
          _buildSummaryRow('Total', _total, isTotal: true),
          const SizedBox(height: 16),
          
          // Delivery Options
          const Text(
            'Delivery Preference',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildDeliveryOption(
                  'All Partners',
                  'Fastest delivery',
                  'all',
                  Icons.group,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDeliveryOption(
                  'Choose Partner',
                  'Select preferred',
                  'choose',
                  Icons.person,
                ),
              ),
            ],
          ),
          
          if (_selectedDeliveryOption == 'choose' && _selectedDeliveryMan != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Selected: $_selectedDeliveryMan',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeliveryOption(String title, String subtitle, String value, IconData icon) {
    return GestureDetector(
      onTap: () {
        if (!_isLoggedIn && value == 'choose') {
          _showLoginRequiredDialog();
          return;
        }
        setState(() {
          _selectedDeliveryOption = value;
          if (value == 'choose') {
            _selectDeliveryMan();
          } else {
            _selectedDeliveryMan = null;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _selectedDeliveryOption == value 
              ? Colors.deepOrange.withOpacity(0.1)
              : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _selectedDeliveryOption == value 
                ? Colors.deepOrange 
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _selectedDeliveryOption == value ? Colors.deepOrange : Colors.grey, size: 18),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: _selectedDeliveryOption == value ? Colors.deepOrange : Colors.black,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 10,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 14 : 12,
              fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
              color: isTotal ? Colors.black : Colors.grey[700],
            ),
          ),
          Text(
            '${amount.toStringAsFixed(2)} MAD',
            style: TextStyle(
              fontSize: isTotal ? 16 : 12,
              fontWeight: FontWeight.w700,
              color: isTotal ? Colors.deepOrange : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestWarning() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Login Required to Order',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You need to login to place orders. Guest users can only view cart items.',
                  style: TextStyle(
                    color: Colors.orange[700],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingLogin) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      body: _cartItems.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 70, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                if (!_isLoggedIn) _buildGuestWarning(),
                if (_isLoggedIn) _buildUserInfoSection(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        ..._groupedCartItems.entries
                            .map((entry) => _buildRestaurantSection(entry.key, entry.value))
                            .toList(),
                        const SizedBox(height: 16),
                        _buildOrderSummary(),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomSheet: _cartItems.isEmpty
          ? null
          : Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: _isLoggedIn
                    ? ElevatedButton(
                        onPressed: _isSubmittingOrder ? null : _processOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isSubmittingOrder ? Colors.grey : Colors.deepOrange,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                        ),
                        child: _isSubmittingOrder
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Processing Order...',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.shopping_bag_outlined, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Place Order - ${_total.toStringAsFixed(2)} MAD',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                side: BorderSide(color: Colors.grey[300]!),
                              ),
                              child: const Text(
                                'Continue Browsing',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _navigateToLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepOrange,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Login to Order',
                                style: TextStyle(color: Colors.white, fontSize: 14),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
    );
  }
}