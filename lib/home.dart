import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:park_me/services/location_service.dart';
import 'package:park_me/services/parking_location.dart';
import 'package:park_me/services/storage_service.dart';
import 'package:park_me/services/unit_convert_utils.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State createState() => HomeState();
}

class HomeState extends State<Home> {
  final locationService = LocationService();
  final storageService = StorageService();
  ParkingLocation? carPosition;
  double? distanceUserCar = 0;

  StreamSubscription<Position>? positionSubscription;

  @override
  initState() {
    super.initState();
    loadParkingLocation();
    startLocationTracking();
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

  void startLocationTracking() {
    positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen((position) {
          if (carPosition == null) {
            return;
          }

          setState(() {
            distanceUserCar = Geolocator.distanceBetween(
              carPosition!.latitude,
              carPosition!.longitude,
              position.latitude,
              position.longitude,
            );
          });
        });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          FilledButton(
            onPressed: saveParkingLocation,
            child: Text("Enregistrer la position de ma voiture"),
          ),
          if (carPosition != null) ...[
            Text("${carPosition!.latitude} ${carPosition!.longitude}"),
            Text(
              " ${UnitConvertUtils.convertMetersToKilometers(distanceUserCar!)}",
            ),
            FilledButton(onPressed: refreshDistance, child: Text("Actualiser")),
          ],
        ],
      ),
    );
  }
}
