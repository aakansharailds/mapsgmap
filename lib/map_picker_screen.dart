import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'location_service.dart';

class MapPickerScreen extends StatefulWidget {
  final double initialLat;
  final double initialLng;
  final String? initialAddress;

  const MapPickerScreen({
    super.key,
    required this.initialLat,
    required this.initialLng,
    this.initialAddress,
  });

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  late LatLng _currentPosition;
  String _currentAddress = "Fetching address...";
  bool _isLoading = false;
  final LocationService _locationService = LocationService();
  bool _locationPermissionGranted = false;

  @override
  void initState() {
    super.initState();
    // Default to New Delhi if 0,0 passed
    if (widget.initialLat == 0 && widget.initialLng == 0) {
      _currentPosition = const LatLng(28.6139, 77.2090);
      _checkPermissionAndLocate();
    } else {
      _currentPosition = LatLng(widget.initialLat, widget.initialLng);
      if (widget.initialAddress != null && widget.initialAddress!.isNotEmpty) {
        _currentAddress = widget.initialAddress!;
      } else {
        _getAddressFromLatLng(_currentPosition);
      }
    }
  }

  Future<void> _checkPermissionAndLocate() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      setState(() {
        _locationPermissionGranted = true;
      });
      // Start with default, but if we had Geolocation package we could seek here.
      // relying on MyLocationButton for now or initial center.
    }
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    setState(() {
      _isLoading = true;
      _currentAddress = "Fetching location...";
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        setState(() {
          _currentAddress =
              "${place.street}, ${place.subLocality}, ${place.locality}, ${place.postalCode}, ${place.country}";
        });
      }
    } catch (e) {
      setState(() {
        _currentAddress = "Could not fetch address";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onCameraIdle() async {
    final GoogleMapController controller = await _controller.future;
    // We can get the camera position from controller, or track it via onCameraMove
    // But getting it directly is safer for the idle state.
    // However, google_maps_flutter controller doesn't easily expose current target without creating tracking variables or asking for it.
    // Usually we track in onCameraMove, but fetching it might be better.
    // Actually, simple way: track in onCameraMove and use that in onIdle.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: CameraPosition(
              target: _currentPosition,
              zoom: 15,
            ),
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
            onCameraMove: (CameraPosition position) {
              _currentPosition = position.target;
            },
            onCameraIdle: () {
              _getAddressFromLatLng(_currentPosition);
            },
            myLocationEnabled: _locationPermissionGranted,
            myLocationButtonEnabled: true,
            padding: const EdgeInsets.only(bottom: 150), // Move google logo up
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(
                bottom: 40.0,
              ), // Adjust to make the pin's bottom touch the center
              child: Icon(
                Icons.location_on,
                size: 50,
                color: Colors.red.shade700,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Select Location",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _currentAddress,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            overflow: TextOverflow.ellipsis,
                          ),
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () async {
                              await _locationService.saveLocation(
                                _currentAddress,
                                _currentPosition.latitude,
                                _currentPosition.longitude,
                              );
                              if (context.mounted) {
                                Navigator.pop(context, _currentAddress);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "Confirm Location",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 50,
            left: 16,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
