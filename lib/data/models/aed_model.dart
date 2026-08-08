import '../../domain/entities/aed_entity.dart';

class AEDModel extends AEDEntity {
  const AEDModel({
    required super.objectId,
    required super.aedId,
    required super.buildingName,
    required super.roadName,
    required super.houseNumber,
    required super.floorLevel,
    required super.locationDescription,
    required super.operatingHours,
    required super.latitude,
    required super.longitude,
  });

  /// GeoJSON Feature object parsing logic
  factory AEDModel.fromJson(Map<String, dynamic> json) {
    final properties = json['properties'] as Map<String, dynamic>? ?? {};
    final geometry = json['geometry'] as Map<String, dynamic>? ?? {};
    final coordinates = geometry['coordinates'] as List<dynamic>? ?? [0.0, 0.0];

    // Safe extraction of Latitude & Longitude from Properties or Geometry fallback
    double lat = (properties['LATITUDE'] as num?)?.toDouble() ??
        (coordinates.length > 1 ? (coordinates[1] as num).toDouble() : 0.0);
    double lng = (properties['LONGITUDE'] as num?)?.toDouble() ??
        (coordinates.length > 0 ? (coordinates[0] as num).toDouble() : 0.0);

    return AEDModel(
      objectId: (properties['OBJECTID'] as num?)?.toInt() ?? 0,
      aedId: properties['AED_ID']?.toString() ?? 'N/A',
      buildingName: properties['BUILDING_NAME']?.toString().trim() ?? 'Unknown Building',
      roadName: properties['ROAD_NAME']?.toString().trim() ?? '',
      houseNumber: properties['HOUSE_NUMBER']?.toString().trim() ?? '',
      floorLevel: properties['AED_LOCATION_FLOOR_LEVEL']?.toString().trim() ?? 'Ground',
      locationDescription: properties['AED_LOCATION_DESCRIPTION']?.toString().trim() ?? 'No specific description provided.',
      operatingHours: properties['OPERATING_HOURS']?.toString().trim() ?? 'Mon - Sun 00:00-23:59;',
      latitude: lat,
      longitude: lng,
    );
  }
}