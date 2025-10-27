// lib/pages/restaurant_profile/restaurant_profile.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/core/cart_storage.dart';
import 'package:food_app/core/image_helper.dart';
import 'package:food_app/pages/cart/checkout_page.dart';
import 'package:food_app/providers/auth_providers.dart';

class RestaurantProfile extends ConsumerStatefulWidget {
  final Map<String, dynamic> shop;

  const RestaurantProfile({super.key, required this.shop, required business});

  @override
  ConsumerState<RestaurantProfile> createState() => _RestaurantProfilePageState();
}

class _RestaurantProfilePageState extends ConsumerState<RestaurantProfile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;

  String _selectedCategory = 'All';
  bool _isFavorite = false;

  // Local cart state (mirrors local storage)
  final Map<String, Map<String, dynamic>> _cartItems = {};
  double _cartTotal = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();

    // load cart from SharedPreferences on init
    _loadCartFromStorage();
  }

  Future<void> _loadCartFromStorage() async {
    final loaded = await loadCart();
    setState(() {
      _cartItems.clear();
      _cartItems.addAll(loaded);
      _recalculateTotal();
    });
  }

  Future<void> _persistCart() async {
    await saveCart(_cartItems);
  }

  void _recalculateTotal() {
    _cartTotal = _cartItems.values.fold<double>(
      0.0,
      (sum, item) => sum + ((item['totalPrice'] as num?)?.toDouble() ?? 0.0),
    );
  }

  // Categories helpers (same as عندك)
  List<String> _getCategories(List<dynamic> products) {
    final categories = ['All'];
    final uniqueCategories =
        products.map((product) => product['category_name']?.toString() ?? 'Other').toSet();
    categories.addAll(uniqueCategories.toList());
    return categories;
  }

  List<dynamic> _getFilteredProducts(List<dynamic> products) {
    if (_selectedCategory == 'All') return products;
    return products.where((p) => p['category_name'] == _selectedCategory).toList();
  }

  Map<String, List<dynamic>> _groupProductsByCategory(List<dynamic> products) {
    final Map<String, List<dynamic>> grouped = {};
    for (final p in products) {
      final c = p['category_name']?.toString() ?? 'Other';
      grouped.putIfAbsent(c, () => []).add(p);
    }
    return grouped;
  }

  // ---- Cart operations ----
  Future<void> _addToCartDirect(Map<String, dynamic> product, {int qty = 1}) async {
    final String id = product['id'].toString();
    final double price = double.tryParse(product['price']?.toString() ?? '0.0') ?? 0.0;

    setState(() {
      if (_cartItems.containsKey(id)) {
        _cartItems[id]!['quantity'] = (_cartItems[id]!['quantity'] as int) + qty;
        _cartItems[id]!['totalPrice'] = (_cartItems[id]!['quantity'] as int) * price;
      } else {
        // store consistent keys used in checkout page
        _cartItems[id] = {
          'id': product['id'],
          'product_name': product['product_name'] ?? product['name'] ?? '',
          'price': price,
          'quantity': qty,
          'totalPrice': qty * price,
          'product_image': product['product_image'] ?? product['image'] ?? '',
          'restaurantId': widget.shop['id'].toString(),
          'restaurantName': widget.shop['business_name'] ?? widget.shop['name'] ?? '',
        };
      }
      _recalculateTotal();
    });

    await _persistCart();
  }

  Future<void> _increaseItem(String itemId) async {
    if (!_cartItems.containsKey(itemId)) return;
    final price = double.tryParse(_cartItems[itemId]!['price'].toString()) ?? 0.0;
    setState(() {
      _cartItems[itemId]!['quantity'] = (_cartItems[itemId]!['quantity'] as int) + 1;
      _cartItems[itemId]!['totalPrice'] = (_cartItems[itemId]!['quantity'] as int) * price;
      _recalculateTotal();
    });
    await _persistCart();
  }

  Future<void> _decreaseItem(String itemId) async {
    if (!_cartItems.containsKey(itemId)) return;
    final price = double.tryParse(_cartItems[itemId]!['price'].toString()) ?? 0.0;
    setState(() {
      final current = _cartItems[itemId]!['quantity'] as int;
      if (current > 1) {
        _cartItems[itemId]!['quantity'] = current - 1;
        _cartItems[itemId]!['totalPrice'] = (current - 1) * price;
      } else {
        _cartItems.remove(itemId);
      }
      _recalculateTotal();
    });
    await _persistCart();
  }

  int _getItemQuantity(String itemId) => _cartItems[itemId]?['quantity'] as int? ?? 0;
  int _getTotalItemsCount() => _cartItems.values.fold<int>(0, (s, it) => s + (it['quantity'] as int));

  // ---- Modal detail + add ----
  void _showProductModal(Map<String, dynamic> product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        int qty = 1;
        return StatefulBuilder(builder: (context, setModalState) {
          final price = double.tryParse(product['price']?.toString() ?? '0.0') ?? 0.0;
          return Container(
            height: MediaQuery.of(context).size.height * 0.62,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                     child: CustomNetworkImage(
                        imageUrl: product['product_image']?.toString() ?? '',
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        placeholder: 'restaurant',
                      ),

                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product['product_name'] ?? product['name'] ?? 'Product',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            product['category_name'] ?? '',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${price.toStringAsFixed(2)} DH',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.deepOrange),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  product['description'] ?? '',
                  style: TextStyle(color: Colors.grey.shade700, height: 1.4),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // quantity selector
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            splashRadius: 18,
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              if (qty > 1) {
                                setModalState(() => qty--);
                              }
                            },
                          ),
                          Text(qty.toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
                          IconButton(
                            splashRadius: 18,
                            icon: const Icon(Icons.add),
                            onPressed: () => setModalState(() => qty++),
                          ),
                        ],
                      ),
                    ),

                    // total preview
                    Text(
                      'Total: ${(price * qty).toStringAsFixed(2)} DH',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      // add to cart with qty
                      await _addToCartDirect(product, qty: qty);
                      // close modal
                      if (mounted) Navigator.pop(context);
                      // show simple confirmation (snack)
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${product['product_name'] ?? 'Item'} added to cart')),
                      );
                    },
                    child: const Text('Add to cart', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  // ---- UI pieces (kept your design) ----
  Widget _buildCoverSection() {
    return Stack(
      children: [
        SizedBox(
          height: 200,
          width: double.infinity,
          child: CustomNetworkImage(
            imageUrl: widget.shop['cover_image'],
            width: double.infinity,
            height: 200,
            fit: BoxFit.cover,
            placeholder: 'cover',
          ),
        ),
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.3),
                Colors.transparent,
                Colors.black.withOpacity(0.5),
              ],
            ),
          ),
        ),
        Positioned(
          top: 50,
          left: 20,
          right: 20,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), shape: BoxShape.circle),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white, width: 3), color: Colors.white),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
            child: CustomNetworkImage(
              imageUrl: (widget.shop['cover_image'] ?? widget.shop['avatar'])?.toString() ?? '',
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              placeholder: 'avatar',
            ),

            ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    widget.shop['name'] ?? 'Unknown Business',
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, shadows: [Shadow(blurRadius: 10, color: Colors.black)]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: (widget.shop['isOpen'] == true) ? Colors.green : Colors.red, borderRadius: BorderRadius.circular(12)),
                    child: Text((widget.shop['isOpen'] == true) ? 'OPEN NOW' : 'CLOSED', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.white,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(8)),
            child: Row(children: [
              const Icon(Icons.star, size: 16, color: Colors.orange),
              const SizedBox(width: 4),
              Text((widget.shop['rating'] ?? '0.0').toString(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            ]),
          ),
          const SizedBox(width: 8),
          Text('${((double.tryParse(widget.shop['rating']?.toString() ?? '0.0') ?? 0.0) * 50).toInt()} reviews', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const Spacer(),
          const Icon(Icons.access_time, size: 16, color: Colors.grey),
          const SizedBox(width: 4),
          Text('${widget.shop['opening_time'] ?? '09:00'} - ${widget.shop['closing_time'] ?? '23:00'}', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        ]),
        const SizedBox(height: 12),
        Text(widget.shop['description'] ?? 'No description available', style: TextStyle(color: Colors.grey.shade700, fontSize: 14, height: 1.5)),
        const SizedBox(height: 16),
        Row(children: [
          _buildInfoChip(Icons.location_on, widget.shop['location'] ?? 'Location not specified'),
          const SizedBox(width: 12),
          _buildInfoChip(Icons.category, _getBusinessTypeName(widget.shop['business_type_id'])),
        ]),
      ]),
    );
  }

  String _getBusinessTypeName(dynamic id) {
    final map = {1: 'Restaurant', 2: 'Snack', 3: 'Parapharmacy', 4: 'Service'};
    return map[id] ?? 'General';
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.grey.shade200)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(text.length > 20 ? '${text.substring(0, 20)}...' : text, style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w500)),
      ]),
    );
  }

  Widget _buildCategoriesRow(List<dynamic> products) {
    final categories = _getCategories(products);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      color: Colors.white,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Categories', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87)),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final sel = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: sel,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                  selectedColor: Colors.deepOrange,
                  labelStyle: TextStyle(color: sel ? Colors.white : Colors.grey.shade700, fontWeight: FontWeight.w500),
                  backgroundColor: Colors.grey.shade100,
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _buildProductsList(List<dynamic> products) {
    final filtered = _getFilteredProducts(products);
    final grouped = _groupProductsByCategory(filtered);
    if (filtered.isEmpty) return _buildEmptyState();

    return Expanded(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (_selectedCategory == 'All')
            ...grouped.entries.map((e) => _buildProductCategorySection(e.key, e.value)).toList()
          else
            _buildProductCategorySection(_selectedCategory, filtered),
        ]),
      ),
    );
  }

  Widget _buildProductCategorySection(String category, List<dynamic> products) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(category, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.black87)),
      const SizedBox(height: 16),
      Column(children: products.map<Widget>((p) => _buildProductCard(p)).toList()),
      const SizedBox(height: 24),
    ]);
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    final String itemId = product['id'].toString();
    final int quantity = _getItemQuantity(itemId);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 4))]),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.grey.shade100),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
        child: CustomNetworkImage(
          imageUrl: product['product_image']?.toString() ?? '',
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          placeholder: 'restaurant',
        ),

        ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product['product_name'] ?? 'Unknown Product', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 4),
            Text(product['category_name'] ?? 'General', style: TextStyle(color: Colors.grey.shade600, fontSize: 12, height: 1.4)),
            const SizedBox(height: 8),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(4)),
                child: Row(children: const [Icon(Icons.star, size: 12, color: Colors.orange), SizedBox(width: 2), Text('4.5', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600))]),
              ),
              const Spacer(),
              Text('${(double.tryParse(product['price']?.toString() ?? '0.0') ?? 0.0).toStringAsFixed(2)} DH', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.deepOrange)),
            ]),
            const SizedBox(height: 12),
            // IMPORTANT: replace popup with modal bottom sheet for details
            _buildModernQuantitySelector(itemId, product, quantity),
          ]),
        ),
      ]),
    );
  }

  Widget _buildModernQuantitySelector(String itemId, Map<String, dynamic> product, int quantity) {
    // if quantity = 0 => show Add button which opens modal detail
    return Container(
      width: 140,
      height: 40,
      decoration: BoxDecoration(
        color: quantity > 0 ? Colors.deepOrange : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: quantity > 0 ? Colors.deepOrange : Colors.grey.shade300),
      ),
      child: quantity == 0
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _showProductModal(product),
                child: Center(
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.add, size: 16, color: Colors.deepOrange),
                    const SizedBox(width: 6),
                    Text('Add', style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            )
          : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              IconButton(icon: const Icon(Icons.remove, size: 18, color: Colors.white), onPressed: () => _decreaseItem(itemId), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, maxWidth: 36)),
              Text(quantity.toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              IconButton(icon: const Icon(Icons.add, size: 18, color: Colors.white), onPressed: () => _increaseItem(itemId), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 36, maxWidth: 36)),
            ]),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10)]),
      child: Column(children: [
        Icon(Icons.fastfood_outlined, size: 64, color: Colors.grey.shade400),
        const SizedBox(height: 16),
        Text('No products found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
        const SizedBox(height: 8),
        Text('Try selecting a different category', style: TextStyle(color: Colors.grey.shade500), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildCartBottomBar() {
    if (_cartItems.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))]),
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutPage())).then((_) {
            // after returning from checkout reload cart (in case user modified there)
            _loadCartFromStorage();
          });
        },
        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('View Cart (${_getTotalItemsCount()} items) - ${_cartTotal.toStringAsFixed(2)} DH', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
        ]),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(businessProductsProvider(widget.shop['id'].toString()));

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: productsAsync.when(
          loading: () => Column(children: [_buildCoverSection(), _buildInfoSection(), const Expanded(child: Center(child: CircularProgressIndicator(color: Colors.deepOrange)))]),
          error: (e, _) => Column(children: [_buildCoverSection(), _buildInfoSection(), Expanded(child: Center(child: Text('Error loading products: $e', style: const TextStyle(color: Colors.red))))]),
          data: (result) {
            if (result['success'] != true) {
              return Column(children: [_buildCoverSection(), _buildInfoSection(), Expanded(child: Center(child: Text('Failed to load products', style: const TextStyle(color: Colors.red))))]);
            }
            final products = result['data'] as List<dynamic>;
            return Column(children: [_buildCoverSection(), _buildInfoSection(), _buildCategoriesRow(products), _buildProductsList(products)]);
          },
        ),
      ),
      bottomNavigationBar: _buildCartBottomBar(),
    );
  }
}
