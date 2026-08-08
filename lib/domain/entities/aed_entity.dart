import 'package:equatable/equatable.dart';

class AEDEntity extends Equatable {
  final int objectId;
  final String aedId;
  final String buildingName;
  final String roadName;
  final String houseNumber;
  final String floorLevel;
  final String locationDescription;
  final String operatingHours;
  final double latitude;
  final double longitude;

  // AI & Ranking Computation Fields
  final double distanceMeters;
  final double walkingTimeMinutes;
  final bool isOpenNow;
  final double totalScoreMinutes;
  final String rankReason;
  final int rankNumber; // 👈 Permanent Rank Position (#1, #2, #3)

  const AEDEntity({
    required this.objectId,
    required this.aedId,
    required this.buildingName,
    required this.roadName,
    required this.houseNumber,
    required this.floorLevel,
    required this.locationDescription,
    required this.operatingHours,
    required this.latitude,
    required this.longitude,
    this.distanceMeters = 0.0,
    this.walkingTimeMinutes = 0.0,
    this.isOpenNow = true,
    this.totalScoreMinutes = 0.0,
    this.rankReason = '',
    this.rankNumber = 1, // Default Rank #1
  });

  AEDEntity copyWith({
    double? distanceMeters,
    double? walkingTimeMinutes,
    bool? isOpenNow,
    double? totalScoreMinutes,
    String? rankReason,
    int? rankNumber,
  }) {
    return AEDEntity(
      objectId: objectId,
      aedId: aedId,
      buildingName: buildingName,
      roadName: roadName,
      houseNumber: houseNumber,
      floorLevel: floorLevel,
      locationDescription: locationDescription,
      operatingHours: operatingHours,
      latitude: latitude,
      longitude: longitude,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      walkingTimeMinutes: walkingTimeMinutes ?? this.walkingTimeMinutes,
      isOpenNow: isOpenNow ?? this.isOpenNow,
      totalScoreMinutes: totalScoreMinutes ?? this.totalScoreMinutes,
      rankReason: rankReason ?? this.rankReason,
      rankNumber: rankNumber ?? this.rankNumber,
    );
  }

  @override
  List<Object?> get props => [
    objectId,
    aedId,
    distanceMeters,
    isOpenNow,
    totalScoreMinutes,
    rankNumber,
  ];
}