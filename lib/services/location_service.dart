import 'dart:async';
import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:park_me/services/parking_location.dart';
import 'package:park_me/services/storage_service.dart';

class LocationService {
  LocationService();

  final storageService = StorageService();
  final parkingLocationKey = "parking_location";

  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;

    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<ParkingLocation?> getParkingLocationStorage() async {
    String? parkingLocationStr = await storageService.readData(
      parkingLocationKey,
    );
    if (parkingLocationStr == null) {
      return null;
    }
    final Map<String, dynamic> json = jsonDecode(parkingLocationStr);

    return ParkingLocation.fromJson(json);
  }

  Stream<Position> startLocationTracking() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    );
  }
}
