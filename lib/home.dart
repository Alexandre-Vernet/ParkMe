import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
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
  Position? position;
  double? distance;

  @override
  Widget build(BuildContext context) {
    saveParkingLocation() async {
      Position? result = await locationService.getCurrentLocation();
      if (result == null) {
        return;
      }

      ParkingLocation parkingLocation = ParkingLocation(
        latitude: position!.latitude,
        longitude: position!.longitude,
        date: DateTime.now(),
      );

      storageService.writeData(
        parkingLocation.parkingLocationKey,
        jsonEncode(parkingLocation.toJson()),
      );

      setState(() {
        position = result;
        distance = Geolocator.distanceBetween(
          parkingLocation.latitude,
          parkingLocation.longitude,
          result.latitude,
          result.longitude,
        );
      });
    }

    return Center(
      child: Column(
        children: [
          TextButton(
            onPressed: saveParkingLocation,
            child: Text("Récupérer ma position"),
          ),
          Text(
            position == null
                ? "Aucune position"
                :  "${position!.latitude} ${position!.longitude}",
          ),
          Text(
            distance == null
                ? "Impossible d'afficher la distance"
                : distance.toString(),
          ),
        ],
      ),
    );
  }
}
