import 'package:park_me/services/storage_service.dart';

class ParkingLocation {
  final double latitude;
  final double longitude;
  final DateTime date;

  final parkingLocationKey = "parking_location";

  final storageService = StorageService();

  ParkingLocation({
    required this.latitude,
    required this.longitude,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      "latitude": latitude,
      "longitude": longitude,
      "date": date.toIso8601String(),
    };
  }

  factory ParkingLocation.fromJson(Map<String, dynamic> json) {
    return ParkingLocation(
      latitude: json["latitude"],
      longitude: json["longitude"],
      date: DateTime.parse(json["date"]),
    );
  }

  Future<ParkingLocation> getParkingLocation() async {
    Future<String?> parkingLocationStr = storageService.readData(
      parkingLocationKey,
    );
    return ParkingLocation.fromJson(parkingLocationStr as Map<String, dynamic>);
  }
}
