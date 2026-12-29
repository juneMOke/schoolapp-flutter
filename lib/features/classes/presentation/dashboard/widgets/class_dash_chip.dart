import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_cycle_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'étiquette du cycle d'une classe ; [short] : « PRIM ».
class ClassDashCycleChip extends StatelessWidget {
  final ClassDashRow row;
  final bool short;

  const ClassDashCycleChip({super.key, required this.row, this.short = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = ClassDashCycleStyle.of(row.family);
    final name = row.level.cycleName;
    final full = ClassDashCycleStyle.nameOf(row.family, name, l10n);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.soft,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppDimensions.clsDashSplitGap,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Icon(style.icon, size: AppSpacing.md, color: style.ink),
            Flexible(
              child: Text(
                short
                    ? ClassDashCycleStyle.codeOf(row.family, name, l10n)
                    : full,
                semanticsLabel: full,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(
                  color: style.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
