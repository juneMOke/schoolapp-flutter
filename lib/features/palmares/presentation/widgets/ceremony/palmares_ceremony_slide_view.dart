import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_ceremony_script.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/ceremony/palmares_ceremony_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le contenu d'un écran de cérémonie, en grand sur fond bleu profond. Les
/// places 1 à 3 sont en or.
class PalmaresCeremonySlideView extends StatelessWidget {
  final PalmaresSlide slide;
  final PalmaresClassBlock block;

  const PalmaresCeremonySlideView({
    super.key,
    required this.slide,
    required this.block,
  });

  static const _ink = AppColors.textOnDark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final children = switch (slide) {
      PalmaresTitleSlide() => [
        _eyebrow(l10n.rplCeremonyProclamation),
        _big(palmaresClassTitle(l10n, block)),
      ],
      PalmaresMentionSlide(:final mention, :final count) => [
        _big(
          ResultsMentionLook.label(l10n, mention),
          color: _mentionInk(mention),
        ),
        _medium(l10n.rplCeremonyStudents(count)),
      ],
      PalmaresStudentSlide(:final line) => _student(l10n, line),
      PalmaresGroupSlide(:final mention, :final lines) => [
        _big(
          ResultsMentionLook.label(l10n, mention),
          color: _mentionInk(mention),
        ),
        const SizedBox(height: AppDimensions.spacingL),
        for (final line in lines)
          _medium(
            '${PalmaresText.place(l10n, line.place, line.exAequo)} · '
            '${_name(line)} · ${PalmaresText.percent(l10n, line.pourcentage)}',
          ),
      ],
      PalmaresEndSlide() => [
        _big(l10n.rplCeremonyCongratulations, color: AppColors.orDoux),
        _medium(l10n.rplCeremonyEnd),
      ],
    };
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.rplCeremonyMaxWidth,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, c) in children.indexed)
                PalmaresCeremonyRise(
                  index: i,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spacingS,
                    ),
                    child: c,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _student(AppLocalizations l10n, PalmaresLine line) {
    final podium = (line.place ?? 99) <= 3;
    final place = PalmaresText.place(l10n, line.place, line.exAequo);
    final placeStyle = AppTypography.displayLarge.copyWith(
      fontSize: AppDimensions.rplCeremonyPlace,
      color: podium ? AppColors.orDoux : _ink,
    );
    return [
      if (podium)
        // Les places 1 à 3, en or, luisent doucement (spec §4.10).
        PalmaresCeremonyGlow(text: place, style: placeStyle)
      else
        Text(place, textAlign: TextAlign.center, style: placeStyle),
      _big(_name(line)),
      _medium(
        '${PalmaresText.percent(l10n, line.pourcentage)} · '
        '${ResultsMentionLook.label(l10n, line.mention)}',
        color: _mentionInk(line.mention),
      ),
    ];
  }

  static String _name(PalmaresLine l) =>
      PalmaresText.name(l.eleve.nom, l.eleve.postnom, l.eleve.prenom);

  /// Les encres des mentions sont pensées pour le blanc : sur le bleu
  /// profond, l'or des plus hautes, le blanc pour les autres.
  static Color _mentionInk(ResultsMention? m) => switch (m) {
    ResultsMention.plusGrandeDistinction ||
    ResultsMention.grandeDistinction => AppColors.orDoux,
    _ => _ink,
  };

  static Widget _eyebrow(String text) => Text(
    text.toUpperCase(),
    textAlign: TextAlign.center,
    style: AppTypography.eyebrow.copyWith(color: AppColors.orDoux),
  );

  static Widget _big(String text, {Color color = _ink}) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppTypography.displayMedium.copyWith(color: color),
  );

  static Widget _medium(String text, {Color color = _ink}) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppTypography.headlineMedium.copyWith(color: color),
  );
}
