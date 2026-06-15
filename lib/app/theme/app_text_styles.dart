import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  static const TextStyle qrTitleMobile = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.titleText,
  );

  static const TextStyle qrTitleTablet = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    color: AppColors.titleText,
  );

  static const TextStyle qrInstructionMobile = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.bodyText,
  );

  static const TextStyle qrInstructionTablet = TextStyle(
    fontSize: 25,
    fontWeight: FontWeight.w500,
    color: AppColors.bodyText,
  );

  static const TextStyle buttonTextMobile = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  static const TextStyle buttonTextTablet = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  static const TextStyle passcodeTextMobile = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.passcodeText,
  );

  static const TextStyle passcodeTextTablet = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    color: AppColors.passcodeText,
  );

  static const TextStyle confirmationTitleTextMobile = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.confirmationTitleText,
  );

  static const TextStyle confirmationTitleTextTablet = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w400,
    color: AppColors.confirmationTitleText,
  );

  static TextStyle passTicketTitleTextMobile = GoogleFonts.playfairDisplay(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.05,
    color: const Color(0xFF0E3E60),
  );

  static TextStyle passTicketTitleTextTablet = GoogleFonts.playfairDisplay(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.05,
    color: const Color(0xFF0E3E60),
  );

  static const TextStyle passCheckedInBadge = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    height: 1,
    color: AppColors.passCheckedInBadgeText,
  );

  static TextStyle groupTypeTextMobile = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w300,
    color: AppColors.passcodeText,
  );

  static const TextStyle groupTypeTextTablet = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w300,
    color: AppColors.passcodeText,
  );

  static TextStyle totalLabelTextMobile = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.passcodeText,
  );

  static TextStyle totalLabelTextTablet = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.passcodeText,
  );

  /// Login screen typography (mobile / tablet).
  static const TextStyle loginTitleMobile = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.black,
    height: 1.2,
  );

  static const TextStyle loginTitleTablet = TextStyle(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    color: AppColors.black,
    height: 1.2,
  );

  static const TextStyle loginSubtitleMobile = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.bodyText,
    height: 1.4,
  );

  static const TextStyle loginSubtitleTablet = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.bodyText,
    height: 1.4,
  );

  static const TextStyle loginFieldLabelMobile = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.confirmationTitleText,
  );

  static const TextStyle loginFieldLabelTablet = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.confirmationTitleText,
  );

  static const TextStyle loginFieldInputMobile = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.black,
  );

  static const TextStyle loginFieldInputTablet = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    color: AppColors.black,
  );

  static const TextStyle loginButtonTextMobile = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );

  static const TextStyle loginButtonTextTablet = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );
}
