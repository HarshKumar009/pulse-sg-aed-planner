import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_styles.dart';
import '../../core/utils/responsive.dart';

class SafetyBannerWidget extends StatelessWidget {
  const SafetyBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.safetyBannerBg,
          borderRadius: BorderRadius.circular(16), // chip tier
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(40),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.safetyBannerText,
                size: 18,
              ),
            ),
            SizedBox(width: Responsive.w(context, 2.5)),
            Expanded(
              child: Text(
                AppConstants.safetyDisclaimer,
                style: AppStyles.safetyDisclaimerText.copyWith(
                  fontSize: Responsive.sp(context, 9.2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}