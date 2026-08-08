import 'package:latlong2/latlong.dart';

class AppConstants {
  // Exact Mandatory Safety Gate Disclaimer (Mandatory Brief Rule)
  static const String safetyDisclaimer =
      "Prototype for planning and simulation only—not for emergency use. "
      "In an emergency in Singapore, call 995 immediately and follow SCDF instructions. "
      "Use official SCDF/myResponder channels. Do not delay emergency action to use this prototype.";

  // Default Map Coordinates (Singapore City Center)
  static final LatLng singaporeCenter = LatLng(1.3521, 103.8198);
  static const double defaultZoom = 12.5;

  // Path to local GeoJSON asset
  static const String geoJsonAssetPath = 'assets/data/aed_locations.geojson';

  // Floor penalties (in minutes) for AI ranking
  static const double groundFloorPenaltyMinutes = 0.0;
  static const double upperFloorPenaltyMinutes = 2.0;
  static const double basementFloorPenaltyMinutes = 1.5;

  // Fixed Synthetic Demo Date: Saturday 2024-01-06 at 10:00
  // This is a REPRODUCIBLE default for judging — never reads DateTime.now().
  // Day = Saturday (weekday == 6 in Dart) at 10:00 AM.
  static final DateTime syntheticDemoDateTime = DateTime(2024, 1, 6, 10, 0);
}