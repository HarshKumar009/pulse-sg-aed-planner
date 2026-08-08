import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_styles.dart';
import '../../domain/entities/aed_entity.dart';

class AEDInspectionDialog extends StatelessWidget {
  final AEDEntity aed;

  const AEDInspectionDialog({super.key, required this.aed});

  @override
  Widget build(BuildContext context) {
    // Dialog theme (dark+gold) is set globally in AppTheme.dialogTheme.
    return Dialog(
      // shape + backgroundColor from theme — no per-widget override needed.
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_outlined, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text('Registry Metadata', style: AppStyles.titleLarge),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(color: AppColors.divider),
            const SizedBox(height: 10),

            // Metadata rows
            _buildRow('AED Registry ID:', aed.aedId),
            _buildRow('Object Record ID:', aed.objectId.toString()),
            _buildRow('Building:', aed.buildingName),
            _buildRow('Floor Level:', aed.floorLevel),
            _buildRow('Address:', aed.houseNumber.isNotEmpty
                ? '${aed.houseNumber} ${aed.roadName}'
                : aed.roadName),
            _buildRow('Raw Operating Hours:', aed.operatingHours),
            _buildRow('GPS Coordinates:',
                '${aed.latitude.toStringAsFixed(6)}, ${aed.longitude.toStringAsFixed(6)}'),

            const SizedBox(height: 16),

            // Dataset notice — uses statusAmbiguous amber tint (info, not error)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.statusAmbiguous.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.statusAmbiguous.withAlpha(100)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Source Data: SCDF Public Access AED Registry Snapshot '
                      '(data.gov.sg, Feb 2020). Simulated status — not live availability.',
                      style: AppStyles.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: AppStyles.dialogLabel),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'N/A',
              style: AppStyles.dialogValue,
            ),
          ),
        ],
      ),
    );
  }
}