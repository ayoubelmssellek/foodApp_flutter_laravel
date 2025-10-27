import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:food_app/services/location_manager.dart';

class LocationServiceWidget extends StatefulWidget {
  final Widget child;
  final bool showLocationRequest;

  const LocationServiceWidget({
    super.key,
    required this.child,
    this.showLocationRequest = true,
  });

  // ✅ Static method - call using LocationServiceWidget.getStoredLocation()
  static Future<Map<String, String?>> getStoredLocation() async {
    return LocationManager().getStoredLocation();
  }

  // ✅ Static method - call using LocationServiceWidget.hasStoredLocation()
  static Future<bool> hasStoredLocation() async {
    final location = await LocationManager().getStoredLocation();
    return location['city'] != null && location['street'] != null;
  }

  @override
  State<LocationServiceWidget> createState() => _LocationServiceWidgetState();
}

class _LocationServiceWidgetState extends State<LocationServiceWidget> {
  bool _hasShownLocationDialog = false;
  bool _isUpdatingLocation = false;

  @override
  void initState() {
    super.initState();
    // Set up the location update callback
    LocationManager().onLocationUpdated = _onLocationUpdated;
    
    // Always try to update location when widget initializes
    _updateLocationAutomatically();
    
    if (widget.showLocationRequest) {
      _checkLocationServices();
    }
  }

  void _onLocationUpdated(String city, String street) {
    print('Location updated via LocationManager: $city, $street');
  }

  // New method: Automatically update location on app start
  Future<void> _updateLocationAutomatically() async {
    if (_isUpdatingLocation) return;
    
    _isUpdatingLocation = true;
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();

      if (serviceEnabled && 
          (permission == LocationPermission.whileInUse || 
           permission == LocationPermission.always)) {
        await _getAndStoreLocation();
      }
    } catch (e) {
      print('Auto location update failed: $e');
    } finally {
      _isUpdatingLocation = false;
    }
  }

  Future<void> _checkLocationServices() async {
    if (_hasShownLocationDialog) return;

    // Check location service status
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    LocationPermission permission = await Geolocator.checkPermission();

    if (!serviceEnabled) {
      _showEnableLocationDialog();
    } else if (permission == LocationPermission.denied || 
               permission == LocationPermission.deniedForever) {
      _showLocationPermissionDialog();
    } else {
      // If we have permission and service is enabled, get location immediately
      await _getAndStoreLocation();
    }
    
    _hasShownLocationDialog = true;
  }

  Future<void> _getAndStoreLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best);

      List<Placemark> placemarks =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      
      if (placemarks.isEmpty) {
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

      // Store location using LocationManager (which will notify listeners)
      await LocationManager().updateLocation(city, displayStreet);

      print('Location updated automatically: $city, $displayStreet');
    } catch (e) {
      print('Failed to get location automatically: $e');
    }
  }

  void _showEnableLocationDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_off_rounded,
                  size: 40,
                  color: Colors.orange.shade600,
                ),
              ),
              const SizedBox(height: 20),
              
              // Title
              const Text(
                'Enable Location Services',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              
              // Description
              const Text(
                'We need your location to provide personalized food delivery services and find nearby restaurants.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Not Now',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await Geolocator.openLocationSettings();
                        await Future.delayed(const Duration(seconds: 2));
                        _checkLocationServices();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Enable Location',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLocationPermissionDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.location_on_rounded,
                  size: 40,
                  color: Colors.blue.shade600,
                ),
              ),
              const SizedBox(height: 20),
              
              // Title
              const Text(
                'Location Access',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              
              // Description
              const Text(
                'This app needs location access to show nearby restaurants, track deliveries, and provide accurate delivery times.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Deny',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await _requestLocationPermission();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Allow',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _requestLocationPermission() async {
    LocationPermission permission = await Geolocator.requestPermission();
    
    if (permission == LocationPermission.whileInUse || 
        permission == LocationPermission.always) {
      // Permission granted - get location immediately
      await _getAndStoreLocation();
    } else {
      // Permission denied
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location access is required for full app functionality'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}