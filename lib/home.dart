import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:park_me/map_page.dart';
import 'package:park_me/position.dart';
import 'package:park_me/services/location_service.dart';
import 'package:park_me/services/parking_location.dart';
import 'package:park_me/services/storage_service.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State createState() => HomeState();
}

class HomeState extends State<Home> {
  final locationService = LocationService();
  final storageService = StorageService();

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
    return Column(
      children: [
        FilledButton(
          onPressed: saveParkingLocation,
          child: const Text("Enregistrer la position de ma voiture"),
        ),

        if (userPosition != null)
          Expanded(
            child: MapPage(
              carPosition: PositionDto(
                longitude: carPosition!.longitude,
                latitude: carPosition!.latitude,
              ),
              userPosition: PositionDto(
                longitude: userPosition!.longitude,
                latitude: userPosition!.latitude,
              ),
            ),
          ),
      ],
    );
  }
}
