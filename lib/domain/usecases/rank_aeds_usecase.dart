import 'package:latlong2/latlong.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/distance_calculator.dart';
import '../entities/aed_entity.dart';

class RankAEDsUseCase {
  List<AEDEntity> execute({
    required List<AEDEntity> aeds,
    required LatLng userLocation,
    required DateTime simulationTime,
    required bool isSmartMode,
  }) {
    List<AEDEntity> processedList = [];

    for (var aed in aeds) {
      final aedLocation = LatLng(aed.latitude, aed.longitude);
      final distMeters = AEDDistanceCalculator.calculateDistanceInMeters(userLocation, aedLocation);
      final baseWalkingMinutes = AEDDistanceCalculator.calculateWalkingTimeMinutes(distMeters);

      if (!isSmartMode) {
        // --- BASELINE MODE LOGIC ---
        processedList.add(aed.copyWith(
          distanceMeters: distMeters,
          walkingTimeMinutes: baseWalkingMinutes,
          isOpenNow: true,
          totalScoreMinutes: baseWalkingMinutes,
          rankReason: 'Baseline: Straight-line Euclidean distance (${distMeters.toInt()}m). Ignored operating hours.',
        ));
      } else {
        // --- SMART AI MODE LOGIC ---
        final parseResult = _parseOperatingHoursWithConfidence(aed.operatingHours, simulationTime);
        final isOpen = parseResult.isOpen;
        final confidence = parseResult.confidence;
        final floorPenalty = _calculateFloorPenalty(aed.floorLevel);

        double totalScore = baseWalkingMinutes + floorPenalty;

        if (!isOpen || confidence < 0.6) {
          totalScore += 9999.0;
        }

        processedList.add(aed.copyWith(
          distanceMeters: distMeters,
          walkingTimeMinutes: baseWalkingMinutes,
          isOpenNow: isOpen && confidence >= 0.6,
          totalScoreMinutes: totalScore,
        ));
      }
    }

    // Sort by Total Score (Lowest time/penalty first)
    processedList.sort((a, b) => a.totalScoreMinutes.compareTo(b.totalScoreMinutes));

    // Assign Permanent Rank Positions & Clean Rationale Text (#1, #2, #3...)
    List<AEDEntity> rankedListWithNumbers = [];
    for (int i = 0; i < processedList.length; i++) {
      final rankNum = i + 1;
      final aed = processedList[i];
      final parseResult = _parseOperatingHoursWithConfidence(aed.operatingHours, simulationTime);
      final floorPenalty = _calculateFloorPenalty(aed.floorLevel);

      String reason = 'AI Rank: ';
      if (!isSmartMode) {
        reason = 'Baseline: Straight-line distance (${aed.distanceMeters.toInt()}m). Ignored hours & floor penalties.';
      } else if (parseResult.confidence < 0.6) {
        reason += 'ABSTAINED (Ambiguous Hours). Human field verification required.';
      } else if (!parseResult.isOpen) {
        reason += 'STATED CLOSED at simulated time per registry record.';
      } else {
        reason += 'STATED OPEN. Walking: ${aed.walkingTimeMinutes.toStringAsFixed(1)}m + Floor Penalty: ${floorPenalty.toStringAsFixed(1)}m (Floor ${aed.floorLevel}). [Rank #$rankNum]';
      }

      rankedListWithNumbers.add(aed.copyWith(
        rankNumber: rankNum,
        rankReason: reason,
      ));
    }

    return rankedListWithNumbers;
  }

  _ParseResult _parseOperatingHoursWithConfidence(String hoursText, DateTime simTime) {
    if (hoursText.isEmpty) {
      return _ParseResult(isOpen: true, confidence: 0.5);
    }

    final text = hoursText.toLowerCase().trim();

    // --- 24-hour / always-open variants ---
    if (text.contains('24 hours') || text.contains('24-hour') ||
        text.contains('whole day') || text.contains('00:00-23:59')) {
      return _ParseResult(isOpen: true, confidence: 1.0);
    }

    // --- Split into segments by ';' to handle multi-day rules ---
    final segments = text.split(';').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

    // Day name → Dart weekday (Mon=1 … Sun=7)
    const Map<String, int> _dayMap = {
      'mon': 1, 'tue': 2, 'wed': 3, 'thu': 4, 'fri': 5, 'sat': 6, 'sun': 7,
    };

    // Check whether any segment contains a day keyword at all.
    bool hasAnyDayQualifier = segments.any((seg) =>
        _dayMap.keys.any((d) => seg.contains(d)));

    if (hasAnyDayQualifier) {
      // --- Day-qualified parsing path ---
      // Expand each segment into the weekdays it covers and find the one
      // matching simTime.weekday.
      _ParseResult? matchedResult;

      for (final seg in segments) {
        // Find all day-name tokens in this segment
        final dayTokens = _dayMap.keys.where((d) => seg.contains(d)).toList();
        if (dayTokens.isEmpty) continue;

        // Determine the weekday range covered by this segment.
        // Pattern: "mon - fri …" means days 1-5; "sat …" means day 6 only.
        int? rangeStart, rangeEnd;
        final dayRangeRegex = RegExp(r'(mon|tue|wed|thu|fri|sat|sun)\s*[-–]\s*(mon|tue|wed|thu|fri|sat|sun)');
        final dayRangeMatch = dayRangeRegex.firstMatch(seg);

        if (dayRangeMatch != null) {
          rangeStart = _dayMap[dayRangeMatch.group(1)];
          rangeEnd = _dayMap[dayRangeMatch.group(2)];
        } else if (dayTokens.length == 1) {
          rangeStart = rangeEnd = _dayMap[dayTokens.first];
        }

        if (rangeStart == null || rangeEnd == null) continue;

        // Does this segment cover the simulated weekday?
        final simWeekday = simTime.weekday; // Mon=1 … Sun=7
        bool covers;
        if (rangeStart <= rangeEnd) {
          covers = simWeekday >= rangeStart && simWeekday <= rangeEnd;
        } else {
          // Wrapping range (e.g. Fri-Mon)
          covers = simWeekday >= rangeStart || simWeekday <= rangeEnd;
        }

        if (!covers) continue;

        // This segment covers the simulated day — evaluate the time part.
        if (seg.contains('closed')) {
          matchedResult = _ParseResult(isOpen: false, confidence: 0.95);
          break;
        }

        final timeRange = RegExp(r'(\d{1,2}):(\d{2})\s*-\s*(\d{1,2}):(\d{2})').firstMatch(seg);
        if (timeRange != null) {
          final startHour = int.parse(timeRange.group(1)!);
          final startMin  = int.parse(timeRange.group(2)!);
          final endHour   = int.parse(timeRange.group(3)!);
          final endMin    = int.parse(timeRange.group(4)!);

          final currentMins = simTime.hour * 60 + simTime.minute;
          final openMins    = startHour * 60 + startMin;
          final closeMins   = endHour   * 60 + endMin;

          bool open;
          if (openMins <= closeMins) {
            open = currentMins >= openMins && currentMins <= closeMins;
          } else {
            // Midnight-crossing range
            open = currentMins >= openMins || currentMins <= closeMins;
          }
          matchedResult = _ParseResult(isOpen: open, confidence: 0.9);
          break;
        }
      }

      if (matchedResult != null) return matchedResult;

      // No segment matched the simulated day → abstain (no rule for that day).
      return _ParseResult(isOpen: false, confidence: 0.45);
    }

    // --- Day-free time-only parsing path ---
    if (text.contains('closed')) {
      return _ParseResult(isOpen: false, confidence: 0.95);
    }

    final timeRangeRegex = RegExp(r'(\d{1,2}):(\d{2})\s*-\s*(\d{1,2}):(\d{2})');
    final match = timeRangeRegex.firstMatch(text);

    if (match != null) {
      final startHour = int.parse(match.group(1)!);
      final startMin  = int.parse(match.group(2)!);
      final endHour   = int.parse(match.group(3)!);
      final endMin    = int.parse(match.group(4)!);

      final currentMins = simTime.hour * 60 + simTime.minute;
      final openMins    = startHour * 60 + startMin;
      final closeMins   = endHour   * 60 + endMin;

      bool open;
      if (openMins <= closeMins) {
        open = currentMins >= openMins && currentMins <= closeMins;
      } else {
        open = currentMins >= openMins || currentMins <= closeMins;
      }
      return _ParseResult(isOpen: open, confidence: 0.90);
    }

    // Unknown format → abstain
    return _ParseResult(isOpen: false, confidence: 0.4);
  }

  double _calculateFloorPenalty(String floorText) {
    final floor = floorText.toUpperCase().trim();
    if (floor == '1' || floor == 'L1' || floor == 'G') {
      return AppConstants.groundFloorPenaltyMinutes;
    } else if (floor.startsWith('B')) {
      return AppConstants.basementFloorPenaltyMinutes;
    } else {
      return AppConstants.upperFloorPenaltyMinutes;
    }
  }
}

class _ParseResult {
  final bool isOpen;
  final double confidence;
  _ParseResult({required this.isOpen, required this.confidence});
}