import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:park_me/position.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import '../services/location_service.dart';
import '../services/parking_location.dart';
import '../services/storage_service.dart';

class Map extends StatefulWidget {
  const Map({super.key});

  @override
  State createState() => MapState();
}

class MapState extends State<Map> {
  final locationService = LocationService();
  final storageService = StorageService();

  final MapController mapController = MapController();

  ParkingLocation? carPosition;
  PositionDto? userPosition;
  double? distanceUserCar = 0;

  StreamSubscription<Position>? positionSubscription;

  @override
  initState() {
    super.initState();
    loadParkingLocation();
    positionSubscription = locationService.startLocationTracking().listen((
      onData,
    ) {
      setState(() {
        userPosition = PositionDto(
          longitude: onData.longitude,
          latitude: onData.latitude,
        );

        if (carPosition != null) {
          distanceUserCar = Geolocator.distanceBetween(
            carPosition!.latitude,
            carPosition!.longitude,
            onData.latitude,
            onData.longitude,
          );
        }
      });
    });
  }

  @override
  void dispose() {
    super.dispose();
    positionSubscription?.cancel();
  }

  Future<void> loadParkingLocation() async {
    final carPosition = await locationService.getParkingLocationStorage();

    if (carPosition == null) {
      return;
    }

    setState(() {
      this.carPosition = carPosition;
    });

    await refreshDistance();
  }

  Future<void> refreshDistance() async {
    Position? currentPosition = await locationService.getCurrentLocation();

    if (carPosition == null || currentPosition == null) {
      return;
    }

    setState(() {
      distanceUserCar = Geolocator.distanceBetween(
        carPosition!.latitude,
        carPosition!.longitude,
        currentPosition.latitude,
        currentPosition.longitude,
      );
    });
  }

  Future<void> saveParkingLocation() async {
    Position? result = await locationService.getCurrentLocation();
    if (result == null) {
      return;
    }

    ParkingLocation parkingLocation = ParkingLocation(
      latitude: result.latitude,
      longitude: result.longitude,
      date: DateTime.now(),
    );

    storageService.writeData(
      locationService.parkingLocationKey,
      parkingLocation.toJson(),
    );

    setState(() {
      carPosition = parkingLocation;
    });

    await refreshDistance();
  }

  @override
  Widget build(BuildContext context) {
    if (carPosition == null || userPosition == null) {
      return Scaffold(
        appBar: AppBar(title: Text("Carte")),
        body: Center(
          child: LoadingAnimationWidget.threeRotatingDots(
            color: const Color(0xFF1A1A3F),
            size: 75,
          ),
        ),
      );
    }

    final car = LatLng(carPosition!.latitude, carPosition!.longitude);
    final user = LatLng(userPosition!.latitude, userPosition!.longitude);
    final bounds = LatLngBounds.fromPoints([car, user]);

    return Scaffold(
      appBar: AppBar(title: Text("Carte")),
      body: FlutterMap(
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
      ),
    );
  }
}
