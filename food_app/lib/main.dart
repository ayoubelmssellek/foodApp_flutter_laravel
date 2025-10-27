import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:food_app/core/api_client.dart';
import 'package:food_app/pages/home/client_home_page.dart';
import 'package:food_app/pages/delivery/delivery_home_page.dart';
import 'package:food_app/pages/home/restaurant_home_page.dart';
import 'package:food_app/pages/welcome/language_selection_page.dart';
import 'package:food_app/providers/auth_providers.dart';
import 'package:food_app/services/location_service_widget.dart';
import 'package:food_app/pages/cart/checkout_page.dart';

// استقبال الإشعارات في الخلفية
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("📩 رسالة في الخلفية: ${message.notification?.title}");
}

// Provider for notification count
final notificationCountProvider = StateProvider<int>((ref) => 0);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Firebase
  await Firebase.initializeApp();

  // تهيئة ApiClient قبل أي request
  ApiClient.init();

  // إعداد Firebase Messaging
  await _setupFirebaseMessaging();

  runApp(const ProviderScope(child: MyApp()));
}

Future<void> _setupFirebaseMessaging() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  // طلب إذن الإشعارات
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  print('User granted permission: ${settings.authorizationStatus}');

  // الحصول على FCM Token
  String? token = await messaging.getToken();
  if (kDebugMode) {
    print("🔑 FCM Token: $token");
  }

  // إعداد استقبال الرسائل في الخلفية
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final _secureStorage = const FlutterSecureStorage();
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  bool _isLoading = true;
  Widget _initialPage = const LanguagePage();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
    _setupFirebaseMessagingListeners();
  }

  Future<void> _checkLoginStatus() async {
    try {
      // Check if user is logged in
      final isLogged = await _secureStorage.read(key: 'isLogged');
      
      if (isLogged == 'true') {
        // User is logged in, get user data and determine role
        await _loadUserAndNavigate();
      } else {
        // User is not logged in, go to client home as guest
        if (mounted) {
          setState(() {
            _initialPage = const ClientHomePage();
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      // If any error occurs, default to client home as guest
      if (mounted) {
        setState(() {
          _initialPage = const ClientHomePage();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadUserAndNavigate() async {
    try {
      final authRepo = ref.read(authRepositoryProvider);
      final userResult = await authRepo.getCurrentUser();
      
      if (userResult['success'] == true && mounted) {
        final userData = userResult['data'];
        final role = userData['role_name']?.toString().toLowerCase();
        
        Widget targetPage;
        
        switch (role) {
          case 'client':
            targetPage = const ClientHomePage();
            break;
          case 'restaurant':
          case 'business_owner':
            targetPage = const RestaurantHomePage();
            break;
          case 'delivery_driver':
          case 'delivery_man':
          case 'delivery':
            targetPage = const DeliveryHomePage();
            break;
          default:
            // Unknown role, default to client home
            targetPage = const ClientHomePage();
        }
        
        if (mounted) {
          setState(() {
            _initialPage = targetPage;
            _isLoading = false;
          });
        }
      } else {
        // Failed to get user data, go to client home as guest
        if (mounted) {
          setState(() {
            _initialPage = const ClientHomePage();
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      // Error loading user data, go to client home as guest
      if (mounted) {
        setState(() {
          _initialPage = const ClientHomePage();
          _isLoading = false;
        });
      }
    }
  }

  void _setupFirebaseMessagingListeners() {
    // استقبال الرسائل أثناء فتح التطبيق (foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("📩 رسالة أمامية: ${message.notification?.title}");
      print("📦 بيانات الرسالة: ${message.data}");
      
      // زيادة عداد الإشعارات
      ref.read(notificationCountProvider.notifier).state++;
      
      // يمكن هنا عرض Snackbar أو Dialog
      _showNotificationSnackbar(message);
    });

    // استقبال النقر على الإشعار (background / terminated)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("🖱️ نقر على إشعار: ${message.notification?.title}");
      // إعادة تعيين العداد عند فتح الإشعار
      ref.read(notificationCountProvider.notifier).state = 0;
      _handleMessageNavigation(message);
    });

    // الحصول على الرسالة الأولية عند فتح التطبيق من إشعار
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        print("🚀 رسالة أولية: ${message.notification?.title}");
        // إعادة تعيين العداد عند فتح التطبيق من إشعار
        ref.read(notificationCountProvider.notifier).state = 0;
        _handleMessageNavigation(message);
      }
    });
  }

  void _showNotificationSnackbar(RemoteMessage message) {
    final notification = message.notification;
    if (notification != null && navigatorKey.currentContext != null) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (notification.title != null)
                Text(
                  notification.title!,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              if (notification.body != null)
                Text(
                  notification.body!,
                  style: const TextStyle(fontSize: 14),
                ),
            ],
          ),
          backgroundColor: Colors.deepOrange,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'View',
            textColor: Colors.white,
            onPressed: () {
              // إعادة تعيين العداد عند الضغط على View
              ref.read(notificationCountProvider.notifier).state = 0;
              _handleMessageNavigation(message);
            },
          ),
        ),
      );
    }
  }

  void _handleMessageNavigation(RemoteMessage message) {
    final data = message.data;
    final notification = message.notification;
    
    print("🧭 معالجة التنقل: $data");
    
    if (data['screen'] == 'checkout' && data['order_id'] != null) {
      // الانتقال إلى CheckoutPage
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => CheckoutPage(),
        ),
      );
    } else if (data['screen'] == 'order_status' && data['order_id'] != null) {
      // الانتقال إلى صفحة حالة الطلب
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => ClientHomePage(initialTab: 1),
        ),
        (route) => false,
      );
    } else if (data['screen'] == 'delivery' && data['order_id'] != null) {
      // الانتقال إلى صفحة Delivery للطلبات الجديدة
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => DeliveryHomePage(),
        ),
        (route) => false,
      );
    } else {
      // إذا لم تكن هناك شاشة محددة، انتقل إلى الصفحة الرئيسية
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => ClientHomePage(initialTab: 0),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo or Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.deepOrange.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.restaurant,
                    size: 40,
                    color: Colors.deepOrange,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Delivery App',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepOrange,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.deepOrange),
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Loading...',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Delivery App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      home: LocationServiceWidget(
        child: _initialPage,
        showLocationRequest: true,
      ),
    );
  }
}