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
  // final String _googleApikey = "AIzaSyD7KZ3dujsZuhVn8E0uagRyQ65_YvpGJcM";
  final String _googleApikey = "AIzaSyA_OGLbkpmvxMjjgie-FJMt4ikvJFlo2kI";

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Add Address',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          GooglePlaceAutoCompleteTextField(
            textEditingController: _controller,
            googleAPIKey: _googleApikey,
            inputDecoration: InputDecoration(
              hintText: "Search for area, street name...",
              hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 15),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.black87, width: 1.5),
              ),
              prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
            ),
            debounceTime: 800,
            countries: const ["in"],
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
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 4,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade100),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        color: Colors.black54,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prediction.description ?? "",
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
            seperatedBuilder: const SizedBox(),
            isCrossBtnShown: true,
          ),
          const SizedBox(height: 24),
          InkWell(
            onTap: () async {
              // Sending 0,0 signals to use current location logic in MapPicker
              _navigateToMap(0, 0, "");
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFFE23744).withOpacity(0.3),
                ), // Brand color border
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFFE23744).withOpacity(0.05),
              ),
              child: Row(
                children: [
                  const Icon(Icons.my_location, color: Color(0xFFE23744)),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Use current location",
                        style: TextStyle(
                          color: Color(0xFFE23744),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Using GPS",
                        style: TextStyle(
                          color: Color(0xFFE23744), // Slightly lighter?
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Color(0xFFE23744),
                  ),
                ],
              ),
            ),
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
