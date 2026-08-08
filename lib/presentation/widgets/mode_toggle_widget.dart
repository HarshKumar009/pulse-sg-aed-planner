import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_styles.dart';
import '../../core/utils/responsive.dart';

class ModeToggleWidget extends StatelessWidget {
  final bool isSmartMode;
  final ValueChanged<bool> onModeChanged;

  const ModeToggleWidget({
    super.key,
    required this.isSmartMode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Responsive.w(context, 88),
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Animated Background Pill
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: isSmartMode ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: isSmartMode ? AppColors.primary : AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),

          // Options Row
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onModeChanged(false),
                  child: Center(
                    child: Text(
                      '⬤  Baseline',
                      style: AppStyles.labelBold.copyWith(
                        fontSize: Responsive.sp(context, 11.5),
                        color: !isSmartMode ? AppColors.textPrimary : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onModeChanged(true),
                  child: Center(
                    child: Text(
                      '✦  Smart AI',
                      style: AppStyles.labelBold.copyWith(
                        fontSize: Responsive.sp(context, 11.5),
                        color: isSmartMode ? AppColors.onPrimary : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}