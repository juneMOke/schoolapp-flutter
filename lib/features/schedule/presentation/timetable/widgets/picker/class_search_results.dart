import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/picker/class_status_dot.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les classes trouvées : point d'état, nom, « 8e CTEB · Publié ».
class ClassSearchResults extends StatelessWidget {
  final List<TimetableClassOption> options;
  final bool canWrite;
  final ValueChanged<TimetableClassOption> onPick;

  const ClassSearchResults({
    super.key,
    required this.options,
    required this.canWrite,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: AppRadius.brMd,
        boxShadow: AppElevation.shadowPop,
      ),
      child: Material(
        color: AppColors.surfaceRaised,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxHeight: AppDimensions.agdTtResultsMaxHeight,
          ),
          child: options.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    l10n.agdTtSearchNone,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  shrinkWrap: true,
                  children: [for (final o in options) _row(l10n, o)],
                ),
        ),
      ),
    );
  }

  Widget _row(AppLocalizations l10n, TimetableClassOption option) {
    final status = option.statusFor(canWrite: canWrite);
    return InkWell(
      onTap: () => onPick(option),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              ClassStatusDot(color: status.color),
              Expanded(
                child: Text(
                  option.name,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  '${option.levelName} · ${status.label(l10n)}',
                  textAlign: TextAlign.end,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
