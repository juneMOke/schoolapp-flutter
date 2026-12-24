import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_ceremony_script.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony_choice.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les réglages avant de commencer (R9) : l'ordre, le déroulé, les élèves
/// sous le seuil, « Commencer ».
class PalmaresCeremonySettingsView extends StatelessWidget {
  final PalmaresClassBlock block;
  final String period;
  final PalmaresCeremonySettings settings;
  final ValueChanged<PalmaresCeremonySettings> onChanged;
  final VoidCallback onStart;

  const PalmaresCeremonySettingsView({
    super.key,
    required this.block,
    required this.period,
    required this.settings,
    required this.onChanged,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact =
        MediaQuery.sizeOf(context).width < AppBreakpoints.palmaresCompactMax;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.workspace_premium_outlined,
              size: AppDimensions.rpvCeremonyIcon,
              color: AppColors.orDoux,
            ),
            const SizedBox(height: AppDimensions.rdTilePad),
            Semantics(
              header: true,
              child: Text(
                l10n.rpvListTitle(block.classe),
                textAlign: TextAlign.center,
                style: AppTypography.rpvCeremonyName.copyWith(
                  fontSize: compact
                      ? AppTypography.serifTitle.fontSize! - 2
                      : AppTypography.rdRateFigure.fontSize! - 2,
                  color: AppColors.kubaBannerOn,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.rpvCeremonyText(
                [?block.niveau, period].join(' · '),
                block.elevesClasses,
              ),
              textAlign: TextAlign.center,
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.w400,
                letterSpacing: 0,
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.xl + AppSpacing.tight),
            PalmaresCeremonyChoice(
              value: settings.firstToLast,
              yes: l10n.rplCeremonyFirstToLast,
              no: l10n.rplCeremonyLastToFirst,
              onChanged: (v) => onChanged(settings.copyWith(firstToLast: v)),
            ),
            const SizedBox(height: AppDimensions.rdTilePad),
            PalmaresCeremonyChoice(
              value: settings.perStudent,
              yes: l10n.rplCeremonyPerStudent,
              no: l10n.rplCeremonyPerMention,
              onChanged: (v) => onChanged(settings.copyWith(perStudent: v)),
            ),
            const SizedBox(height: AppSpacing.xs),
            _below(l10n),
            const SizedBox(height: AppDimensions.rdTabPad),
            FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(
                Icons.campaign_outlined,
                size: AppDimensions.rpvMedallionIcon,
              ),
              label: Text(l10n.rplCeremonyStart),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, AppDimensions.rpvCeremonyStart),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl + AppSpacing.xs,
                ),
                shape: const StadiumBorder(),
                backgroundColor: AppColors.orDoux,
                foregroundColor: AppColors.bleuProfond,
                textStyle: AppTypography.titleMedium.copyWith(letterSpacing: 0),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.rplCeremonyKeys,
              textAlign: TextAlign.center,
              style: AppTypography.finance.copyWith(
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _below(AppLocalizations l10n) {
    void toggle() =>
        onChanged(settings.copyWith(includeBelow: !settings.includeBelow));
    return MergeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppRadius.brMd,
          onTap: toggle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Checkbox(
                value: settings.includeBelow,
                onChanged: (_) => toggle(),
                checkColor: AppColors.bleuProfond,
                fillColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? AppColors.orDoux
                      : AppColors.surfaceRaised,
                ),
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                  child: Text(
                    l10n.rplCeremonyIncludeBelow,
                    style: AppTypography.labelLarge.copyWith(
                      letterSpacing: 0,
                      color: AppColors.kubaBannerOn,
                    ),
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
