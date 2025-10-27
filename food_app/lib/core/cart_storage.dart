import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

const String CART_KEY = 'cart_items';

// حفظ الكارت كامل
Future<void> saveCart(Map<String, Map<String, dynamic>> cartItems) async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = jsonEncode(cartItems);
  await prefs.setString(CART_KEY, jsonString);
}

// قراءة الكارت من Local Storage
Future<Map<String, Map<String, dynamic>>> loadCart() async {
  final prefs = await SharedPreferences.getInstance();
  final jsonString = prefs.getString(CART_KEY);
  if (jsonString == null) return {};
  final Map<String, dynamic> decoded = jsonDecode(jsonString);
  return decoded.map((key, value) => MapEntry(key, Map<String, dynamic>.from(value)));
}

// تحديث عنصر واحد في الكارت
Future<void> updateCartItem(String itemId, Map<String, dynamic> item) async {
  final cart = await loadCart();
  cart[itemId] = item;
  await saveCart(cart);
}

// إزالة عنصر من الكارت
Future<void> removeCartItem(String itemId) async {
  final cart = await loadCart();
  cart.remove(itemId);
  await saveCart(cart);
}

// مسح الكارت بالكامل
Future<void> clearCart() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(CART_KEY);
}
