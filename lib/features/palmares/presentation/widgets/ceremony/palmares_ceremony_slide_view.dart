import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_mention_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_ceremony_script.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony_motion.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un écran de la cérémonie, en très grand sur fond sombre : le titre, une
/// mention, un élève. Les places 1 à 3 sont en or.
class PalmaresCeremonySlideView extends StatelessWidget {
  final PalmaresSlide slide;
  final PalmaresClassBlock block;
  final String period;
  final ScrollController? controller;

  const PalmaresCeremonySlideView({
    super.key,
    required this.slide,
    required this.block,
    required this.period,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact =
        MediaQuery.sizeOf(context).width < AppBreakpoints.palmaresCompactMax;
    final factor = compact ? 0.45 : 1.0;
    final school =
        context.read<SchoolIdentityCubit?>()?.state.school?.name ?? '';
    final children = switch (slide) {
      PalmaresTitleSlide() => [
        if (school.isNotEmpty)
          Text(
            school.toUpperCase(),
            textAlign: TextAlign.center,
            style: AppTypography.titleMedium.copyWith(
              color: AppColors.orDoux,
              letterSpacing: AppSpacing.xs / 2,
            ),
          ),
        _name(l10n.palmaresTitle, factor * 1.16),
        _line(
          [l10n.rplClassTitle(block.classe), ?block.niveau, period].join(' · '),
          factor,
        ),
      ],
      PalmaresMentionSlide(:final mention, :final count) => [
        _name(ResultsMentionLook.label(l10n, mention), factor),
        _line(l10n.rplCeremonyStudents(count), factor),
      ],
      PalmaresStudentSlide(:final line) => _student(l10n, line, factor),
      PalmaresGroupSlide(:final mention, :final lines) => [
        _name(ResultsMentionLook.label(l10n, mention), factor * 0.8),
        for (final line in lines)
          _line(
            '${PalmaresText.place(l10n, line.place, line.exAequo)} · '
            '${line.eleve.fullName} · '
            '${PalmaresText.percent(l10n, line.pourcentage)}',
            factor * 0.85,
          ),
      ],
      PalmaresEndSlide() => [
        _name(l10n.rplCeremonyCongratulations, factor * 0.9),
        _line(l10n.rplCeremonyEnd, factor),
      ],
    };
    return Center(
      child: SingleChildScrollView(
        controller: controller,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.lg,
            children: [
              for (final (i, c) in children.indexed)
                PalmaresCeremonyRise(index: i, child: c),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _student(
    AppLocalizations l10n,
    PalmaresLine line,
    double factor,
  ) {
    final place = PalmaresText.place(l10n, line.place, line.exAequo);
    final podium = (line.place ?? 99) <= 3;
    final style = AppTypography.rpvCeremonyPlace;
    final sized = style.copyWith(
      fontSize: AppDimensions.rpvCeremonyFigure * factor,
      color: podium ? AppColors.orDoux : AppColors.kubaBannerOn,
    );
    final look = palmaresMentionLook(line.mention);
    return [
      Text(place, textAlign: TextAlign.center, style: sized),
      _name(line.eleve.fullName, factor),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.sm,
        children: [
          Text(
            PalmaresText.percent(l10n, line.pourcentage),
            style: AppTypography.rdRingFigure.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.kubaBannerOn,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: look.soft,
              borderRadius: AppRadius.brPill,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.tight,
              ),
              child: Text(
                ResultsMentionLook.label(l10n, line.mention),
                style: AppTypography.titleLarge.copyWith(
                  color: look.ink,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    ];
  }

  static Widget _name(String text, double factor) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppTypography.rpvCeremonyName.copyWith(
      fontSize: AppTypography.rpvCeremonyName.fontSize! * factor,
      color: AppColors.kubaBannerOn,
    ),
  );

  static Widget _line(String text, double factor) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppTypography.headlineLarge.copyWith(
      fontSize:
          (AppTypography.headlineLarge.fontSize! + 2) * (0.4 + 0.6 * factor),
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: AppColors.kubaBannerOnMuted,
    ),
  );
}
