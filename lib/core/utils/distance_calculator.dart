import 'package:latlong2/latlong.dart';

class AEDDistanceCalculator {
  static final Distance _distance = const Distance();

  /// Calculates straight-line distance in meters between two lat/lng points
  static double calculateDistanceInMeters(LatLng point1, LatLng point2) {
    return _distance.as(LengthUnit.Meter, point1, point2);
  }

  /// Calculates estimated walking time in minutes (average walking speed = 80m/min)
  static double calculateWalkingTimeMinutes(double distanceInMeters) {
    return distanceInMeters / 80.0;
  }
}