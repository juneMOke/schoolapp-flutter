import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';

/// Une petite pastille pleine : « dollars », « échu », « prochaine échéance ».
class FinFeesPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color ink;

  const FinFeesPill({
    super.key,
    required this.label,
    required this.background,
    required this.ink,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppDimensions.finFeesPillPadV / 2,
    ),
    decoration: BoxDecoration(
      color: background,
      borderRadius: AppRadius.brPill,
    ),
    child: Text(label, style: FinFeesType.pill.copyWith(color: ink)),
  );
}
