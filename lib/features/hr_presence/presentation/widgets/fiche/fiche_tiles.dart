import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_profile_tone.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/fiche/fiche_rate_ring.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Tout le personnel, puis une tuile par profil : toucher filtre, retoucher
/// retire. Sous 900, la rangée défile.
class FicheTiles extends StatelessWidget {
  final HrPresenceProfilesState state;
  final bool narrow;

  const FicheTiles({super.key, required this.state, required this.narrow});

  static const _order = [
    PresenceProfile.exemplary,
    PresenceProfile.regular,
    PresenceProfile.late,
    PresenceProfile.absentee,
    PresenceProfile.notEvaluated,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<HrPresenceProfilesCubit>();
    final counts = state.profileCounts;
    final tiles = [
      _FicheTile(
        medallion: FicheRateRing(
          percent: state.data?.presenceRatePct,
          size: AppDimensions.hrPresFileTileMedallion,
        ),
        title: narrow ? l10n.hrPresFileTileAllShort : l10n.hrPresFileTileAll,
        detail: l10n.hrPresFileTileAllDetail(state.staff.length),
        tint: AppColors.bleuArdoise,
        ink: AppColors.financeInk,
        selected: state.profile == null,
        onTap: () => cubit.toggleProfile(null),
      ),
      for (final profile in _order)
        // Les deux premières semaines, presque tout le monde est là : la
        // tuile n'existe que s'il y a quelqu'un dedans.
        if (profile != PresenceProfile.notEvaluated ||
            counts[profile]! > 0 ||
            state.profile == profile)
          _profile(l10n, cubit, profile, counts[profile]!),
    ];
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (final (index, tile) in tiles.indexed)
          narrow
              ? SizedBox(
                  width: AppDimensions.hrPresFileTile,
                  child: DashboardArrival(index: index, child: tile),
                )
              : Expanded(
                  child: DashboardArrival(index: index, child: tile),
                ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.hrPresFileTilesA11y,
      child: narrow
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: IntrinsicHeight(child: row),
            )
          : IntrinsicHeight(child: row),
    );
  }

  Widget _profile(
    AppLocalizations l10n,
    HrPresenceProfilesCubit cubit,
    PresenceProfile profile,
    int count,
  ) {
    final tone = PresenceProfileTone.of(profile);
    return _FicheTile(
      medallion: Container(
        width: AppDimensions.hrPresFileTileMedallion,
        height: AppDimensions.hrPresFileTileMedallion,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tone.soft,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: tone.border),
        ),
        child: FittedBox(
          child: ResultsCount(
            value: count.toDouble(),
            format: (value) => '${value.round()}',
            style: AppTypography.titleLarge.copyWith(
              color: tone.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      title: switch (profile) {
        PresenceProfile.exemplary => l10n.hrPresFileTileExemplary(count),
        PresenceProfile.regular => l10n.hrPresFileTileRegular(count),
        PresenceProfile.late => l10n.hrPresFileTileLate(count),
        PresenceProfile.absentee => l10n.hrPresFileTileAbsentee(count),
        PresenceProfile.notEvaluated => l10n.hrPresFileTileNotEvaluated(count),
      },
      detail: HrPresenceFileLabels.rule(l10n, profile),
      tint: tone.color,
      ink: AppColors.financeInk,
      selected: state.profile == profile,
      empty: count == 0,
      onTap: () => cubit.toggleProfile(profile),
    );
  }
}

class _FicheTile extends StatelessWidget {
  final Widget medallion;
  final String title;
  final String detail;
  final Color tint;
  final Color ink;
  final bool selected;
  final bool empty;
  final VoidCallback onTap;

  const _FicheTile({
    required this.medallion,
    required this.title,
    required this.detail,
    required this.tint,
    required this.ink,
    required this.selected,
    required this.onTap,
    this.empty = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    child: EtHoverLift(
      borderRadius: AppRadius.brLg,
      lift: AppDimensions.hrPresFileTileLift,
      builder: (context, _) => Material(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        child: InkWell(
          onTap: onTap,
          // L'ombre et la montée disent le survol, le contour or le focus.
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          borderRadius: AppRadius.brLg,
          child: AnimatedContainer(
            duration: etDuration(context, AppMotion.standard),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              // Opaque : le halo ne doit pas passer sous la tuile.
              color: selected
                  ? Color.alphaBlend(
                      tint.withValues(alpha: 0.06),
                      AppColors.surfaceRaised,
                    )
                  : AppColors.surfaceRaised,
              borderRadius: AppRadius.brLg,
              border: Border.all(color: selected ? tint : AppColors.border),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: tint.withValues(alpha: 0.18),
                        spreadRadius: AppSpacing.xs - 1,
                      ),
                    ]
                  : null,
            ),
            child: Opacity(
              opacity: empty && !selected
                  ? AppDimensions.hrPresFileTileZero
                  : 1,
              child: Row(
                children: [
                  medallion,
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.labelLarge.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          detail,
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
