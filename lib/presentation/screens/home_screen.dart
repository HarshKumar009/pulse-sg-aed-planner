import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_styles.dart';
import '../../core/utils/responsive.dart';
import '../bloc/aed_bloc.dart';
import '../bloc/aed_event.dart';
import '../bloc/aed_state.dart';
import '../widgets/aed_detail_sheet.dart';
import '../widgets/aed_map_widget.dart';
import '../widgets/mode_toggle_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AEDBloc>().add(LoadAEDsEvent());
  }


  static const List<String> _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  Future<void> _selectSimulationDateTime(BuildContext context, DateTime currentTime) async {
    int selectedWeekday = currentTime.weekday;
    TimeOfDay selectedTime = TimeOfDay.fromDateTime(currentTime);

    final bool? applied = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            // Dialog positioned slightly ABOVE center (not dead-center)
            return Align(
              alignment: const Alignment(0, -0.35),
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Material(
                    color: AppColors.surface,
                    elevation: 24,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Select Simulated Day & Time', style: AppStyles.titleMedium),
                          const SizedBox(height: 18),

                          Row(
                            children: [
                              // --- ANCHORED DAY DROPDOWN (opens directly below the box) ---
                              Expanded(
                                flex: 5,
                                child: _AnchoredDayDropdown(
                                  selectedWeekday: selectedWeekday,
                                  dayNames: _dayNames,
                                  onChanged: (v) => setState(() => selectedWeekday = v),
                                ),
                              ),
                              const SizedBox(width: 10),

                              // --- TIME BOX (opens native dial only when tapped) ---
                              Expanded(
                                flex: 6,
                                child: GestureDetector(
                                  onTap: () async {
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: selectedTime,
                                      cancelText: 'Cancel',
                                      confirmText: 'OK',
                                    );
                                    if (picked != null) {
                                      setState(() => selectedTime = picked);
                                    }
                                  },
                                  child: Container(
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceElevated,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          selectedTime.format(context),
                                          style: AppStyles.bodyLarge.copyWith(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const Icon(Icons.access_time_rounded,
                                            color: AppColors.textSecondary, size: 18),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 22),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(false),
                                child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () => Navigator.of(context).pop(true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.onPrimary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                ),
                                child: const Text('Apply', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (applied == true && context.mounted) {
      final base = DateTime(2024, 1, 1); // Anchor week starting on Mon
      final daysOffset = (selectedWeekday - 1) % 7;
      final newSimDate = base.add(Duration(days: daysOffset));
      final newSimTime = DateTime(
        newSimDate.year, newSimDate.month, newSimDate.day,
        selectedTime.hour, selectedTime.minute,
      );
      context.read<AEDBloc>().add(UpdateSimulationTimeEvent(newSimTime));
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Map & BLoC Consumer
          BlocBuilder<AEDBloc, AEDState>(
            builder: (context, state) {
              if (state is AEDLoadingState) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is AEDLoadedState) {
                return Stack(
                  children: [
                    // OpenStreetMap HD Layer
                    AEDMapWidget(
                      aeds: state.aeds,
                      userLocation: state.userLocation,
                      selectedAED: state.selectedAED,
                      onAEDSelected: (aed) {
                        context.read<AEDBloc>().add(SelectAEDEvent(aed));
                      },
                    ),

                    // Floating Controls Column Overlay
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // Floating Toggle Switch Card
                          Center(
                            child: ModeToggleWidget(
                              isSmartMode: state.isSmartMode,
                              onModeChanged: (isSmart) {
                                context.read<AEDBloc>().add(ToggleModeEvent(isSmart));
                              },
                            ),
                          ),

                          const SizedBox(height: 6),

                          // Glassmorphic Day + Time Chip (tokens from AppColors)
                          GestureDetector(
                            onTap: () => _selectSimulationDateTime(context, state.simulationTime),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.border, width: 1),
                                boxShadow: const [
                                  BoxShadow(color: AppColors.cardShadow, blurRadius: 6, offset: Offset(0, 2)),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 13),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Simulated: ${DateFormat('EEE, hh:mm a').format(state.simulationTime)}',
                                    style: AppStyles.chipLabel.copyWith(
                                      fontSize: Responsive.sp(context, 10.5),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.edit, color: AppColors.textSecondary, size: 11),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Draggable Collapsible Bottom Sheet
                    // Draggable Collapsible Bottom Sheet (Rank Number Fixed!)
                    if (state.selectedAED != null)
                      DraggableScrollableSheet(
                        initialChildSize: 0.38,
                        minChildSize: 0.15,
                        maxChildSize: 0.55,
                        builder: (context, scrollController) {
                          // Calculate exact rank index (#1, #2, #3, etc.)
                          final selectedIndex = state.aeds.indexWhere((a) =>
                          a.objectId == state.selectedAED!.objectId &&
                              a.aedId == state.selectedAED!.aedId);
                          final rankNum = selectedIndex != -1 ? selectedIndex + 1 : 1;

                          return AEDDetailSheet(
                            aed: state.selectedAED!,
                            scrollController: scrollController,
                            rankNumber: rankNum, // 👈 Rank Number Pass Kar Diya!
                          );
                        },
                      ),
                  ],
                );
              }

              if (state is AEDErrorState) {
                return Center(child: Text(state.errorMessage));
              }

              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}


// ============================================================
// A proper "opens right below the box" dropdown, using
// CompositedTransformTarget/Follower — this is the standard
// Flutter technique for a truly anchored dropdown, unlike the
// default DropdownButton which can position its menu oddly
// inside dialogs/overlays.
// ============================================================
class _AnchoredDayDropdown extends StatefulWidget {
  final int selectedWeekday;
  final List<String> dayNames;
  final ValueChanged<int> onChanged;

  const _AnchoredDayDropdown({
    required this.selectedWeekday,
    required this.dayNames,
    required this.onChanged,
  });

  @override
  State<_AnchoredDayDropdown> createState() => _AnchoredDayDropdownState();
}

class _AnchoredDayDropdownState extends State<_AnchoredDayDropdown> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  void _toggleDropdown() {
    if (_isOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Tap-outside-to-close barrier
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _closeDropdown,
            ),
          ),
          // Anchored menu — attaches directly below the box
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: Offset(0, size.height + 4),
            child: Material(
              color: AppColors.surfaceElevated,
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: size.width,
                constraints: const BoxConstraints(maxHeight: 260),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  shrinkWrap: true,
                  children: List.generate(widget.dayNames.length, (i) {
                    final wd = i + 1;
                    final bool isSelected = wd == widget.selectedWeekday;
                    return InkWell(
                      onTap: () {
                        widget.onChanged(wd);
                        _closeDropdown();
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        color: isSelected ? AppColors.primary.withOpacity(0.12) : Colors.transparent,
                        child: Text(
                          widget.dayNames[i],
                          style: AppStyles.bodyLarge.copyWith(
                            color: isSelected ? AppColors.primary : AppColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) setState(() => _isOpen = false);
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggleDropdown,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.dayNames[widget.selectedWeekday - 1],
                style: AppStyles.bodyLarge.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(
                _isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}