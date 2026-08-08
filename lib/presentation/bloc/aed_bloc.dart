import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/aed_entity.dart';
import '../../domain/usecases/get_all_aeds_usecase.dart';
import '../../domain/usecases/rank_aeds_usecase.dart';
import 'aed_event.dart';
import 'aed_state.dart';

class AEDBloc extends Bloc<AEDEvent, AEDState> {
  final GetAllAEDsUseCase getAllAEDsUseCase;
  final RankAEDsUseCase rankAEDsUseCase;

  List<AEDEntity> _rawAedsCache = [];
  LatLng _currentUserLocation = AppConstants.singaporeCenter;
  DateTime _currentSimTime = AppConstants.syntheticDemoDateTime; // Fixed synthetic date (Sat 2024-01-06 10:00) — NOT DateTime.now()
  bool _isSmartMode = true;
  AEDEntity? _manualSelectedAED;

  AEDBloc({
    required this.getAllAEDsUseCase,
    required this.rankAEDsUseCase,
  }) : super(AEDInitialState()) {
    on<LoadAEDsEvent>(_onLoadAEDs);
    on<ToggleModeEvent>(_onToggleMode);
    on<UpdateUserLocationEvent>(_onUpdateUserLocation);
    on<UpdateSimulationTimeEvent>(_onUpdateSimulationTime);
    on<SelectAEDEvent>(_onSelectAED);
  }

  Future<void> _onLoadAEDs(LoadAEDsEvent event, Emitter<AEDState> emit) async {
    emit(AEDLoadingState());
    try {
      _rawAedsCache = await getAllAEDsUseCase.execute();
      _processAndEmitState(emit);
    } catch (e) {
      emit(AEDErrorState('Failed to load dataset: ${e.toString()}'));
    }
  }

  void _onToggleMode(ToggleModeEvent event, Emitter<AEDState> emit) {
    _isSmartMode = event.isSmartMode;
    _manualSelectedAED = null; // Reset manual selection so mode picks top #1 AED
    _processAndEmitState(emit);
  }

  void _onUpdateUserLocation(UpdateUserLocationEvent event, Emitter<AEDState> emit) {
    _currentUserLocation = event.newLocation;
    _manualSelectedAED = null;
    _processAndEmitState(emit);
  }

  void _onUpdateSimulationTime(UpdateSimulationTimeEvent event, Emitter<AEDState> emit) {
    _currentSimTime = event.newTime;
    _manualSelectedAED = null;
    _processAndEmitState(emit);
  }

  void _onSelectAED(SelectAEDEvent event, Emitter<AEDState> emit) {
    _manualSelectedAED = event.selectedAED;
    if (state is AEDLoadedState) {
      final currentState = state as AEDLoadedState;
      emit(currentState.copyWith(
        selectedAED: _manualSelectedAED,
        clearSelectedAED: _manualSelectedAED == null,
      ));
    }
  }

  void _processAndEmitState(Emitter<AEDState> emit) {
    if (_rawAedsCache.isEmpty) {
      emit(const AEDAbstainState('No AED data available in registry.'));
      return;
    }

    // Execute Ranking Logic
    final rankedList = rankAEDsUseCase.execute(
      aeds: _rawAedsCache,
      userLocation: _currentUserLocation,
      simulationTime: _currentSimTime,
      isSmartMode: _isSmartMode,
    );

    // Pick manually selected AED or default to Top #1 Ranked AED for this mode
    final activeAED = _manualSelectedAED ?? (rankedList.isNotEmpty ? rankedList.first : null);

    emit(AEDLoadedState(
      aeds: rankedList,
      selectedAED: activeAED,
      userLocation: _currentUserLocation,
      simulationTime: _currentSimTime,
      isSmartMode: _isSmartMode,
    ));
  }
}