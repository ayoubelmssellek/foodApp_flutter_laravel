import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:food_app/core/api_client.dart';
import 'package:food_app/core/secure_storage.dart';

class AuthRepository {
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> login(String phone, String password) async {
    try {
      final res = await ApiClient.dio.post(
        '/login',
        data: {
          'number_phone': phone,
          'password': password,
        },
      );

      final data = res.data;
      final token = data['token'];

      if (token == null) {
        return {'success': false, 'message': 'لم يتم استلام رمز الدخول من الخادم'};
      }

      await storage.write(key: 'token', value: token);
      await SecureStorage.setToken(token);
      await ApiClient.setAuthHeader();

      return {'success': true, 'message': data['message'] ?? 'تم تسجيل الدخول بنجاح ✅'};
    } on DioException catch (e) {
      return _handleDioError(e);
    } on SocketException {
      return {'success': false, 'message': '⚠️ لا يوجد اتصال بالإنترنت'};
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ أثناء تسجيل الدخول: $e'};
    }
  }

  /// ✅ تسجيل مستخدم جديد
  Future<Map<String, dynamic>> registerClient({
    required String name,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final res = await ApiClient.dio.post(
        '/client-register',
        data: {
          'name': name,
          'number_phone': phone,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );

      final data = res.data;
      return {'success': true, 'message': data['message'] ?? 'تم إنشاء الحساب بنجاح ✅'};
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ أثناء التسجيل: $e'};
    }
  }

  /// ✅ التحقق من الكود
  Future<Map<String, dynamic>> verifyCode({
    required String phone,
    required String code,
  }) async {
    try {
      final res = await ApiClient.dio.post(
        '/verify-number',
        data: {
          'number_phone': phone,
          'verification_code': code,
        },
      );

      return {
        'success': true,
        'message': res.data['message'] ?? 'تم التحقق بنجاح ✅',
        'data': res.data,
      };
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ أثناء التحقق: $e'};
    }
  }

  /// ✅ جلب المستخدم الحالي
  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      await ApiClient.setAuthHeader();
      final res = await ApiClient.dio.get('/me');
      return {'success': true, 'data': res.data};
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ أثناء جلب المستخدم: $e'};
    }
  }

  // ✅ UPDATE: In logout method
  Future<void> logout() async {
    await storage.delete(key: 'token');
    await SecureStorage.deleteToken();
    ApiClient.clearAuthHeader();
  }

  /// ✅ جلب أنواع الأعمال من الباكند
  Future<Map<String, dynamic>> getBusinessTypes() async {
    try {
      final res = await ApiClient.dio.get('/business-types');
      return {
        'success': true,
        'data': res.data,
      };
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ أثناء جلب أنواع الأعمال: $e'};
    }
  }

  /// ✅ جلب أصحاب الأعمال من الباكند
  Future<Map<String, dynamic>> getBusinessOwners() async {
    try {
      final res = await ApiClient.dio.get('/business-owners');
      
      return {
        'success': true,
        'data': res.data,
      };
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ أثناء جلب أصحاب الأعمال: $e'};
    }
  }

  /// ✅ جلب منتجات الأعمال من الباكند
  Future<Map<String, dynamic>> getBusinessProducts(String businessId) async {
    try {
      final res = await ApiClient.dio.get('/business/$businessId/products');
      
      return {
        'success': true,
        'data': res.data,
      };
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ أثناء جلب المنتجات: $e'};
    }
  }

  /// 🧩 دالة مساعدة لمعالجة أخطاء Dio
  Map<String, dynamic> _handleDioError(DioException e) {
    if (e.response != null) {
      final data = e.response?.data;
      return {
        'success': false,
        'message': data['message'] ?? 'حدث خطأ من السيرفر',
        'errors': data['errors'] ?? {},
      };
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return {'success': false, 'message': '⏱ انتهى وقت الاتصال بالسيرفر'};
    } else if (e.type == DioExceptionType.connectionError) {
      return {'success': false, 'message': '⚠️ لا يوجد اتصال بالشبكة'};
    } else {
      return {'success': false, 'message': 'خطأ غير متوقع: ${e.message}'};
    }
  }
}