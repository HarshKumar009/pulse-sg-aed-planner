import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/aed_entity.dart';

abstract class AEDEvent extends Equatable {
  const AEDEvent();

  @override
  List<Object?> get props => [];
}

/// Event 1: App launch par dataset load karna
class LoadAEDsEvent extends AEDEvent {}

/// Event 2: Baseline vs Smart AI Mode Switch Toggle karna
class ToggleModeEvent extends AEDEvent {
  final bool isSmartMode;

  const ToggleModeEvent(this.isSmartMode);

  @override
  List<Object?> get props => [isSmartMode];
}

/// Event 3: User ki simulation start location change karna
class UpdateUserLocationEvent extends AEDEvent {
  final LatLng newLocation;

  const UpdateUserLocationEvent(this.newLocation);

  @override
  List<Object?> get props => [newLocation];
}

/// Event 4: Custom date/time picker se simulation time change karna
class UpdateSimulationTimeEvent extends AEDEvent {
  final DateTime newTime;

  const UpdateSimulationTimeEvent(this.newTime);

  @override
  List<Object?> get props => [newTime];
}

/// Event 5: Map marker click par AED select karna (Bottom Sheet display)
class SelectAEDEvent extends AEDEvent {
  final AEDEntity? selectedAED;

  const SelectAEDEvent(this.selectedAED);

  @override
  List<Object?> get props => [selectedAED];
}