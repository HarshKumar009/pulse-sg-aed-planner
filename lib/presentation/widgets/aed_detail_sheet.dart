import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_styles.dart';
import '../../core/utils/responsive.dart';
import '../../domain/entities/aed_entity.dart';
import 'aed_inspection_dialog.dart';

class AEDDetailSheet extends StatelessWidget {
  final AEDEntity aed;
  final ScrollController? scrollController;
  final int rankNumber;

  const AEDDetailSheet({
    super.key,
    required this.aed,
    this.scrollController,
    required this.rankNumber,
  });

  @override
  Widget build(BuildContext context) {
    final bool isBaseline = aed.rankReason.toLowerCase().contains('baseline');
    final bool isAbstained = aed.rankReason.toLowerCase().contains('abstain');
    final bool isClosedInSmartMode = !isBaseline && !aed.isOpenNow && !isAbstained;

    // -- Badge configuration (Safety Gate #4 compliant wording) --
    String badgeLabel;
    Color badgeStart, badgeEnd, badgeTextColor;
    IconData badgeIcon;

    if (isBaseline) {
      badgeLabel  = 'BASELINE';
      badgeStart  = AppColors.surfaceElevated;
      badgeEnd    = AppColors.surfaceElevated;
      badgeTextColor = AppColors.textPrimary;
      badgeIcon   = Icons.straighten;
    } else if (isAbstained) {
      badgeLabel  = 'AMBIGUOUS — VERIFY';
      badgeStart  = AppColors.statusAmbiguous;
      badgeEnd    = AppColors.statusAmbiguous;
      badgeTextColor = Colors.white;
      badgeIcon   = Icons.help_outline;
    } else if (isClosedInSmartMode) {
      badgeLabel  = 'STATED CLOSED';
      badgeStart  = AppColors.statusClosed;
      badgeEnd    = AppColors.statusClosed;
      badgeTextColor = Colors.white;
      badgeIcon   = Icons.lock_outline;
    } else {
      badgeLabel  = 'AI OPTIMAL MATCH';
      badgeStart  = AppColors.primary;
      badgeEnd    = AppColors.primaryDark;
      badgeTextColor = AppColors.onPrimary;
      badgeIcon   = Icons.auto_awesome;
    }

    // -- Status badge (Safety Gate #4) --
    final String statusLabel = aed.isOpenNow ? 'STATED OPEN (SIM)' : 'STATED CLOSED';
    final Color statusColor  = aed.isOpenNow ? AppColors.statusOpen : AppColors.statusClosed;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SingleChildScrollView(
        controller: scrollController,
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.w(context, 4),
          vertical: 12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Drag Handle
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // 2. Badge Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Mode / accessibility badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [badgeStart, badgeEnd]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badgeIcon, color: badgeTextColor, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        badgeLabel,
                        style: AppStyles.labelBold.copyWith(
                          fontSize: Responsive.sp(context, 8.5),
                          color: badgeTextColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Status badge (Safety Gate #4)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    statusLabel,
                    style: AppStyles.labelBold.copyWith(
                      fontSize: Responsive.sp(context, 9.0),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 3. AED Name
            Text(
              aed.buildingName,
              style: AppStyles.titleMedium.copyWith(
                fontSize: Responsive.sp(context, 15),
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),

            // 4. Address + Floor chip
            Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: AppColors.primary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    aed.roadName.isNotEmpty ? aed.roadName : 'Singapore',
                    style: AppStyles.bodySmall.copyWith(
                      fontSize: Responsive.sp(context, 11),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Floor: ${aed.floorLevel}',
                    style: AppStyles.labelBold.copyWith(fontSize: 10),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 5. Dual Metric Cards
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    context,
                    title: 'Distance',
                    value: '${aed.distanceMeters.toInt()} m',
                    icon: Icons.directions_walk_rounded,
                    iconColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricCard(
                    context,
                    title: 'Est. Walk',
                    value: '${aed.walkingTimeMinutes.toStringAsFixed(1)} min',
                    icon: Icons.timer_rounded,
                    iconColor: AppColors.statusOpen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // 6. Location Detail Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Exact Device Location:', style: AppStyles.metricLabel),
                  const SizedBox(height: 2),
                  Text(
                    aed.locationDescription.isNotEmpty
                        ? aed.locationDescription
                        : 'Location details in registry.',
                    style: AppStyles.bodyLarge.copyWith(
                      fontSize: Responsive.sp(context, 11),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // 7. Rationale / Rank Reason
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isAbstained
                    ? AppColors.statusAmbiguous.withAlpha(25)
                    : isClosedInSmartMode
                        ? AppColors.statusClosed.withAlpha(20)
                        : AppColors.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isAbstained
                      ? AppColors.statusAmbiguous.withAlpha(80)
                      : isClosedInSmartMode
                          ? AppColors.statusClosed.withAlpha(60)
                          : AppColors.primary.withAlpha(60),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isAbstained
                        ? Icons.help_outline
                        : isClosedInSmartMode
                            ? Icons.warning_amber_rounded
                            : Icons.auto_awesome,
                    color: isAbstained
                        ? AppColors.statusAmbiguous
                        : isClosedInSmartMode
                            ? AppColors.statusClosed
                            : AppColors.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      aed.rankReason,
                      style: AppStyles.rankReason.copyWith(
                        fontSize: Responsive.sp(context, 10.5),
                        color: isClosedInSmartMode
                            ? AppColors.statusClosed
                            : AppColors.textPrimary,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 8. Inspect Button
            SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AEDInspectionDialog(aed: aed),
                  );
                },
                icon: const Icon(Icons.description_outlined, size: 16),
                label: const Text('Inspect Full Registry Metadata'),
                // Style flows from app_theme.dart ElevatedButtonTheme
              ),
            ),
            const SizedBox(height: 10),

            // 9. Dataset Provenance Disclosure (Safety Gate #5)
            Center(
              child: Text(
                'Source: SCDF Public Access AED Registry Snapshot (data.gov.sg, Feb 2020). Simulated status — not live availability.',
                textAlign: TextAlign.center,
                style: AppStyles.caption.copyWith(
                  fontSize: Responsive.sp(context, 8.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppStyles.metricLabel),
              Text(
                value,
                style: AppStyles.metricValue.copyWith(
                  fontSize: Responsive.sp(context, 12.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}