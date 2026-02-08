import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

// Map layer configuration
class MapLayerConfig {
  final String name;
  final String urlTemplate;
  final List<String> subdomains;

  const MapLayerConfig({
    required this.name,
    required this.urlTemplate,
    this.subdomains = const ['a', 'b', 'c'],
  });
}

class _MainAppState extends State<MainApp> {
  LatLng userLocation = LatLng(0, 0);
  double userAccuracy = 0.0; // Store accuracy in meters
  MapController mapController = MapController();
  int currentMapLayerIndex = 0;

  // Available map layers
  final List<MapLayerConfig> mapLayers = [
    const MapLayerConfig(
      name: 'CartoDB Voyager',
      urlTemplate:
          'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
      subdomains: ['a', 'b', 'c', 'd'],
    ),
    const MapLayerConfig(
      name: 'CartoDB Positron',
      urlTemplate:
          'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
      subdomains: ['a', 'b', 'c', 'd'],
    ),
    const MapLayerConfig(
      name: 'CartoDB Dark',
      urlTemplate:
          'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
      subdomains: ['a', 'b', 'c', 'd'],
    ),
  ];

  // Get user location with accuracy
  Future<void> getUserLocation() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    Position position = await Geolocator.getCurrentPosition();
    print(
      'User location: ${position.latitude}, ${position.longitude}, Accuracy: ${position.accuracy}m',
    );
    setState(() {
      userLocation = LatLng(position.latitude, position.longitude);
      userAccuracy = position.accuracy; // Store accuracy value
    });
    // Move map to user location
    mapController.move(userLocation, mapController.camera.zoom);
  }

  // Set specific map layer
  void setMapLayer(BuildContext ctx, int index) {
    setState(() {
      currentMapLayerIndex = index;
    });
    Navigator.pop(ctx); // Close bottom sheet
  }

  // Show map layer selection bottom sheet
  void showMapLayerSelector(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'เลือก Map Layer',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...mapLayers.asMap().entries.map((entry) {
                final index = entry.key;
                final layer = entry.value;
                final isSelected = index == currentMapLayerIndex;
                return ListTile(
                  leading: Icon(
                    _getLayerIcon(index),
                    color: isSelected ? Colors.blue : Colors.grey,
                  ),
                  title: Text(
                    layer.name,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? Colors.blue : Colors.black,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () => setMapLayer(context, index),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  // Get icon for each layer type
  IconData _getLayerIcon(int index) {
    switch (index) {
      case 0:
        return Icons.map;
      case 1:
        return Icons.volunteer_activism;
      case 2:
        return Icons.terrain;
      case 3:
        return Icons.dark_mode;
      default:
        return Icons.layers;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLayer = mapLayers[currentMapLayerIndex];
    final bool hasValidLocation =
        userLocation.latitude != 0 || userLocation.longitude != 0;

    return MaterialApp(
      home: Builder(
        builder: (BuildContext materialContext) {
          return Scaffold(
            body: FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: const LatLng(17.80316, 102.74811),
                initialZoom: 14.0,
              ),
              children: [
                // Current map tile layer
                TileLayer(
                  urlTemplate: currentLayer.urlTemplate,
                  subdomains: currentLayer.subdomains,
                  userAgentPackageName: 'com.example.maplocation',
                ),
                // Accuracy circle layer
                if (hasValidLocation && userAccuracy > 0)
                  CircleLayer(
                    circles: [
                      CircleMarker(
                        point: userLocation,
                        radius: userAccuracy, // Radius in meters
                        useRadiusInMeter: true,
                        color: Colors.blue.withOpacity(0.2),
                        borderColor: Colors.blue.withOpacity(0.7),
                        borderStrokeWidth: 2,
                      ),
                    ],
                  ),
                // User marker layer
                MarkerLayer(
                  markers: [
                    if (hasValidLocation)
                      Marker(
                        width: 40.0,
                        height: 40.0,
                        point: userLocation,
                        child: const Icon(
                          Icons.person_pin,
                          color: Colors.blueAccent,
                          size: 40,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            floatingActionButton: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Map layer selection button
                FloatingActionButton(
                  heroTag: 'layerBtn',
                  onPressed: () => showMapLayerSelector(materialContext),
                  tooltip: 'เลือก Map Layer',
                  child: const Icon(Icons.layers),
                ),
                const SizedBox(height: 16),
                // Get location button
                FloatingActionButton(
                  heroTag: 'locationBtn',
                  onPressed: getUserLocation,
                  tooltip: 'ค้นหาตำแหน่งของฉัน',
                  child: const Icon(Icons.my_location),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
