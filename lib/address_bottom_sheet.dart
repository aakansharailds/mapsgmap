import 'package:flutter/material.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'map_picker_screen.dart';

class AddressBottomSheet extends StatefulWidget {
  final Function(String) onLocationSelected;

  const AddressBottomSheet({super.key, required this.onLocationSelected});

  @override
  State<AddressBottomSheet> createState() => _AddressBottomSheetState();
}

class _AddressBottomSheetState extends State<AddressBottomSheet> {
  final TextEditingController _controller = TextEditingController();

  // REPLACE WITH YOUR API KEY
  final String _googleApikey = "AIzaSyD7KZ3dujsZuhVn8E0uagRyQ65_YvpGJcM";

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Search for your delivery location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GooglePlaceAutoCompleteTextField(
            textEditingController: _controller,
            googleAPIKey: _googleApikey,
            inputDecoration: InputDecoration(
              hintText: "Search for area, street name...",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.search),
            ),
            debounceTime: 800,
            countries: const ["in"], // Optional: limit to India or others
            isLatLngRequired: true,
            getPlaceDetailWithLatLng: (Prediction prediction) {
              if (prediction.lat != null && prediction.lng != null) {
                _navigateToMap(
                  double.parse(prediction.lat!),
                  double.parse(prediction.lng!),
                  prediction.description ?? "",
                );
              }
            },
            itemClick: (Prediction prediction) {
              _controller.text = prediction.description ?? "";
              _controller.selection = TextSelection.fromPosition(
                TextPosition(offset: _controller.text.length),
              );
            },
            itemBuilder: (context, index, Prediction prediction) {
              return Container(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: Colors.grey),
                    const SizedBox(width: 7),
                    Expanded(child: Text(prediction.description ?? "")),
                  ],
                ),
              );
            },
            // if we want to customize the separator
            seperatedBuilder: const Divider(),
            isCrossBtnShown: true,
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.my_location, color: Colors.green),
            title: const Text(
              "Use current location",
              style: TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () async {
              // Handle current location permission and fetching
              // For simplicity, we can navigate to map with a default or 0,0 and let map handle it
              // Or use permission handler here.
              // Sending 0,0 signals to use current location in MapPicker
              _navigateToMap(0, 0, "");
            },
          ),
        ],
      ),
    );
  }

  void _navigateToMap(double lat, double lng, String address) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapPickerScreen(
          initialLat: lat,
          initialLng: lng,
          initialAddress: address,
        ),
      ),
    );

    if (result != null && result is String) {
      widget.onLocationSelected(result);
      if (mounted) Navigator.pop(context);
    }
  }
}
