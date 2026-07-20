import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:park_me/position.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, required this.carPosition, required this.userPosition});

  final PositionDto carPosition;
  final PositionDto userPosition;

  @override
  State createState() => MapPageState();
}

class MapPageState extends State<MapPage> {
  final MapController mapController = MapController();

  @override
  Widget build(BuildContext context) {
    final car = LatLng(
      widget.carPosition.latitude,
      widget.carPosition.longitude,
    );
    final user = LatLng(
      widget.userPosition.latitude,
      widget.userPosition.longitude,
    );

    final bounds = LatLngBounds.fromPoints([car, user]);

    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        maxZoom: 17,
        initialCameraFit: CameraFit.bounds(
          bounds: bounds,
          padding: EdgeInsets.all(50),
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          userAgentPackageName: "com.example.park_me",
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: car,
              width: 60,
              height: 60,
              child: const Icon(
                Icons.directions_car,
                size: 40,
                color: Colors.red,
              ),
            ),
            Marker(
              point: user,
              width: 60,
              height: 60,
              child: const Icon(
                Icons.directions_walk,
                size: 40,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
