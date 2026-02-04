import 'package:shared_preferences/shared_preferences.dart';

class LocationService {
  static const String _keyAddress = 'selected_address';
  static const String _keyLat = 'selected_lat';
  static const String _keyLng = 'selected_lng';

  Future<void> saveLocation(String address, double lat, double lng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAddress, address);
    await prefs.setDouble(_keyLat, lat);
    await prefs.setDouble(_keyLng, lng);
  }

  Future<Map<String, dynamic>?> getLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final address = prefs.getString(_keyAddress);
    final lat = prefs.getDouble(_keyLat);
    final lng = prefs.getDouble(_keyLng);

    if (address != null && lat != null && lng != null) {
      return {'address': address, 'lat': lat, 'lng': lng};
    }
    return null;
  }
}
