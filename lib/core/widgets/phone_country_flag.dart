import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Drapeau d'un pays du champ téléphone, en image (`assets/flags/<iso>.svg`).
///
/// L'emoji régional n'est pas rendu partout : le bureau Linux l'affichait
/// en lettres « CD ». Un pays sans image retombe sur son code ISO.
class PhoneCountryFlag extends StatelessWidget {
  final PhoneCountry country;

  const PhoneCountryFlag({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.brSm,
      child: SvgPicture.asset(
        'assets/flags/${country.isoCode.toLowerCase()}.svg',
        width: AppDimensions.phoneFlagWidth,
        height: AppDimensions.phoneFlagHeight,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) => Text(
          country.isoCode,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
