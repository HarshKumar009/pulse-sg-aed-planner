import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/entities/aed_entity.dart';
import '../../services/osrm_routing_service.dart';

class AEDMapWidget extends StatefulWidget {
  final List<AEDEntity> aeds;
  final LatLng userLocation;
  final AEDEntity? selectedAED;
  final Function(AEDEntity) onAEDSelected;

  const AEDMapWidget({
    super.key,
    required this.aeds,
    required this.userLocation,
    required this.selectedAED,
    required this.onAEDSelected,
  });

  @override
  State<AEDMapWidget> createState() => _AEDMapWidgetState();
}

class _AEDMapWidgetState extends State<AEDMapWidget> {
  final MapController _mapController = MapController();
  List<LatLng> _roadRoutePoints = [];

  @override
  void initState() {
    super.initState();
    _fetchRoadRoute();
  }

  @override
  void didUpdateWidget(covariant AEDMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedAED?.objectId != widget.selectedAED?.objectId ||
        oldWidget.userLocation != widget.userLocation) {
      _fetchRoadRoute();
    }
  }

  Future<void> _fetchRoadRoute() async {
    final target = widget.selectedAED ?? (widget.aeds.isNotEmpty ? widget.aeds.first : null);
    if (target != null) {
      final route = await OSRMRoutingService.getWalkingRoute(
        widget.userLocation,
        LatLng(target.latitude, target.longitude),
      );

      final fullPath = [
        widget.userLocation,
        ...route,
        LatLng(target.latitude, target.longitude),
      ];

      if (mounted) setState(() => _roadRoutePoints = fullPath);
    }
  }

  void _zoomToUserLocation() => _mapController.move(widget.userLocation, 16.5);

  void _fitRouteBounds(LatLng aedLocation) {
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints([widget.userLocation, aedLocation]),
        padding: const EdgeInsets.only(top: 150, bottom: 240, left: 50, right: 50),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: widget.userLocation,
        initialZoom: 14.5,
      ),
      children: [
        // -- Base map tile --
        TileLayer(
          urlTemplate: 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
          userAgentPackageName: 'com.example.aed_pulse_sg',
          tileSize: 512,
          zoomOffset: -1,
        ),

        // -- Route polyline (SIGNATURE ELEMENT: dual-layer white+navy) --
        if (_roadRoutePoints.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: _roadRoutePoints,
                strokeWidth: 8.0,
                color: Colors.white.withAlpha(200), // Outer glow layer
              ),
              Polyline(
                points: _roadRoutePoints,
                strokeWidth: 4.5,
                color: AppColors.background, // Inner navy layer
              ),
            ],
          ),

        // -- Markers --
        MarkerLayer(
          markers: [
            // --- SYNTHETIC START POINT MARKER (Safety Gate #7) ---
            Marker(
              point: widget.userLocation,
              width: 120,
              height: 70,
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                onTap: _zoomToUserLocation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 4)],
                      ),
                      child: const Text(
                        'SYNTHETIC START POINT',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.person_pin_circle_sharp,
                      color: AppColors.primary,
                      size: 32,
                    ),
                  ],
                ),
              ),
            ),

            // --- AED DROP PINS ---
            ...widget.aeds.asMap().entries.map((entry) {
              final index = entry.key;
              final aed = entry.value;
              final isSelected = widget.selectedAED?.objectId == aed.objectId;
              final rankNumber = index + 1;
              final isTop3 = rankNumber <= 3;
              final aedPos = LatLng(aed.latitude, aed.longitude);

              // Pin color logic uses semantic tokens
              final Color pinColor = isTop3
                  ? (aed.isOpenNow ? AppColors.primary : AppColors.statusAmbiguous)
                  : (aed.isOpenNow ? AppColors.statusOpen : AppColors.statusClosed);

              return Marker(
                point: aedPos,
                width: isTop3 ? 42 : 32,
                height: isTop3 ? 50 : 38,
                alignment: Alignment.topCenter,
                child: GestureDetector(
                  onTap: () {
                    widget.onAEDSelected(aed);
                    _fitRouteBounds(aedPos);
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Icon(
                        Icons.location_on,
                        size: isTop3 ? 44 : 34,
                        color: pinColor,
                      ),
                      Positioned(
                        top: isTop3 ? 8 : 6,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: AppColors.background,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.medical_services_rounded,
                            size: isTop3 ? 14 : 10,
                            color: pinColor,
                          ),
                        ),
                      ),
                      if (isTop3)
                        Positioned(
                          top: -6,
                          right: -4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border, width: 1),
                            ),
                            child: Text(
                              '#$rankNumber',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ],
    );
  }
}