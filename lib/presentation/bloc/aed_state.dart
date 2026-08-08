import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/aed_entity.dart';

abstract class AEDState extends Equatable {
  const AEDState();

  @override
  List<Object?> get props => [];
}

/// Initial State
class AEDInitialState extends AEDState {}

/// Loading State
class AEDLoadingState extends AEDState {}

/// Success State (Holds all UI Data)
class AEDLoadedState extends AEDState {
  final List<AEDEntity> aeds;
  final AEDEntity? selectedAED;
  final LatLng userLocation;
  final DateTime simulationTime;
  final bool isSmartMode;

  const AEDLoadedState({
    required this.aeds,
    this.selectedAED,
    required this.userLocation,
    required this.simulationTime,
    required this.isSmartMode,
  });

  AEDLoadedState copyWith({
    List<AEDEntity>? aeds,
    AEDEntity? selectedAED,
    bool clearSelectedAED = false,
    LatLng? userLocation,
    DateTime? simulationTime,
    bool? isSmartMode,
  }) {
    return AEDLoadedState(
      aeds: aeds ?? this.aeds,
      selectedAED: clearSelectedAED ? null : (selectedAED ?? this.selectedAED),
      userLocation: userLocation ?? this.userLocation,
      simulationTime: simulationTime ?? this.simulationTime,
      isSmartMode: isSmartMode ?? this.isSmartMode,
    );
  }

  @override
  List<Object?> get props => [
    aeds,
    selectedAED,
    userLocation,
    simulationTime,
    isSmartMode,
  ];
}

/// Safe Abstain State (Brief Requirement: when no safe/accessible AED is found)
class AEDAbstainState extends AEDState {
  final String message;

  const AEDAbstainState(this.message);

  @override
  List<Object?> get props => [message];
}

/// Error State
class AEDErrorState extends AEDState {
  final String errorMessage;

  const AEDErrorState(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}