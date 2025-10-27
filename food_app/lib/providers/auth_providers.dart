import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/core/api_client.dart';
import 'package:food_app/providers/auth_repository.dart';
import 'package:food_app/providers/order_repository.dart';


/// ✅ Repository Providers
final authRepositoryProvider = Provider((ref) => AuthRepository());
final businessRepositoryProvider = Provider((ref) => AuthRepository());
final orderRepositoryProvider = Provider((ref) => OrderRepository());

/// ✅ حالة تسجيل الدخول (true = logged in)
final authStateProvider = StateProvider<bool>((ref) => false);

/// ✅ Login Provider
final loginProvider =
    FutureProvider.family<Map<String, dynamic>, Map<String, String>>(
        (ref, creds) async {
  final repo = ref.read(authRepositoryProvider);
  final result =
      await repo.login(creds['number_phone']!, creds['password']!);

  if (result['success'] == true) {
    await ApiClient.setAuthHeader();
    ref.read(authStateProvider.notifier).state = true;
  }

  return result;
});

// Add this to your auth_providers.dart file
final currentUserProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.read(authRepositoryProvider);
  final result = await repo.getCurrentUser();
  return result;
});

/// ✅ Register Provider
final registerProvider =
    FutureProvider.family<Map<String, dynamic>, Map<String, String>>(
        (ref, creds) async {
  final repo = ref.read(authRepositoryProvider);
  final result = await repo.registerClient(
    name: creds['name']!,
    phone: creds['number_phone']!,
    password: creds['password']!,
    passwordConfirmation: creds['password_confirmation']!,
  );
  return result;
});

/// ✅ Verify Code Provider
final verifyCodeProvider =
    FutureProvider.family<Map<String, dynamic>, Map<String, String>>(
        (ref, creds) async {
  final repo = ref.read(authRepositoryProvider);
  final result =
      await repo.verifyCode(phone: creds['number_phone']!, code: creds['code']!);
  return result;
});

/// ✅ Business Types Provider
final businessTypesProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.read(businessRepositoryProvider);
  return await repo.getBusinessTypes();
});

/// ✅ Business owners Provider
final businessOwnersProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.read(businessRepositoryProvider);
  return await repo.getBusinessOwners();
});

// Provider for fetching business products
final businessProductsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, businessId) async {
  final authRepository = ref.read(authRepositoryProvider);
  return await authRepository.getBusinessProducts(businessId);
});

/// ✅ Order Providers
final createOrderProvider = FutureProvider.family<Map<String, dynamic>, Map<String, dynamic>>((ref, orderData) async {
  final orderRepo = ref.read(orderRepositoryProvider);
  return await orderRepo.createOrder(orderData);
});

final userOrdersProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final orderRepo = ref.read(orderRepositoryProvider);
  return await orderRepo.getUserOrders();
});

final orderDetailsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, orderId) async {
  final orderRepo = ref.read(orderRepositoryProvider);
  return await orderRepo.getOrderDetails(orderId);
});

/// 🌐 Language Provider — اللغة الحالية للتطبيق
final languageProvider = StateProvider<String>((ref) => 'en'); // en or ar

/// 📍 Location Allowed Provider — هل المستخدم في الداخلة؟
final locationAllowedProvider = StateProvider<bool>((ref) => false);

/// 🚀 First Launch Provider — أول تشغيل للتطبيق
final firstLaunchProvider = StateProvider<bool>((ref) => true);

/// 🧭 Location Checked Provider — هل تم التحقق من الموقع؟
final locationCheckedProvider = StateProvider<bool>((ref) => false);

/// 🏙️ User Location Provider — المدينة والشارع
final userLocationProvider = StateProvider<Map<String, String>?>((ref) => {
  'city': 'Unknown',
  'street': 'Unknown',
});