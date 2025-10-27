import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocationManager {
  static final LocationManager _instance = LocationManager._internal();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  // Callback to notify when location is updated
  Function(String city, String street)? onLocationUpdated;

  LocationManager._internal();

  factory LocationManager() {
    return _instance;
  }

  Future<void> updateLocation(String city, String street) async {
    await _storage.write(key: 'user_city', value: city);
    await _storage.write(key: 'user_street', value: street);
    
    // Notify listeners
    if (onLocationUpdated != null) {
      onLocationUpdated!(city, street);
    }
  }

  Future<Map<String, String?>> getStoredLocation() async {
    return {
      'city': await _storage.read(key: 'user_city'),
      'street': await _storage.read(key: 'user_street'),
    };
  }
}