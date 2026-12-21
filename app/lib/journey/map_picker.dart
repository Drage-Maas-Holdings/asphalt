import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../device.dart';

/// A full-screen map with a pin fixed in the centre. The driver moves the map under the pin
/// and "Use this location" pops the centre point. It opens where the phone is, or at the
/// default centre when the phone cannot say.
class MapPicker extends StatefulWidget {
  const MapPicker({super.key, required this.device});

  final Device device;

  @override
  State<MapPicker> createState() => _MapPickerState();
}

class _MapPickerState extends State<MapPicker> {
  final _controller = MapController();
  LatLng? _center;

  @override
  void initState() {
    super.initState();
    _openAtPhone();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openAtPhone() async {
    LatLng center;
    try {
      center = await widget.device.locate();
    } catch (_) {
      center = mapDefaultCenter;
    }
    if (mounted) setState(() => _center = center);
  }

  @override
  Widget build(BuildContext context) {
    final center = _center;
    if (center == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(initialCenter: center, initialZoom: 16),
            children: [
              TileLayer(
                urlTemplate: mapTileUrl,
                userAgentPackageName: mapUserAgent,
              ),
              const RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          const IgnorePointer(
            child: Center(child: Icon(Icons.place, size: 40)),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: FilledButton(
                key: const Key('use-this-location-button'),
                onPressed: () =>
                    Navigator.of(context).pop(_controller.camera.center),
                child: const Text('Use this location'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
