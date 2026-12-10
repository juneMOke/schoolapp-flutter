import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_mention.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_rankings.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le classement d'une branche dépliée (maquette v-branche) : deux colonnes
/// au-delà de 700, une en deçà ; chaque ligne porte la place (les trois
/// premières en terre cuite), le nom, et le % (rouge sous le seuil).
class PalmaresBranchRanking extends StatelessWidget {
  final List<PalmaresRankedStudent> students;
  final int seuil;
  final bool showClass;

  const PalmaresBranchRanking({
    super.key,
    required this.students,
    required this.seuil,
    required this.showClass,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth < AppBreakpoints.palmaresCompactMax
          ? 1
          : 2;
      final rows = (students.length / columns).ceil();
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var c = 0; c < columns; c++) ...[
            if (c > 0) const SizedBox(width: AppDimensions.spacingL),
            Expanded(
              child: Column(
                children: [
                  // Lecture en colonnes : la colonne de gauche porte les
                  // places impaires (1er, 3e…), comme la maquette.
                  for (var r = 0; r < rows; r++)
                    if (r * columns + c < students.length)
                      _RankLine(
                        student: students[r * columns + c],
                        seuil: seuil,
                        showClass: showClass,
                      ),
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

class _RankLine extends StatelessWidget {
  final PalmaresRankedStudent student;
  final int seuil;
  final bool showClass;

  const _RankLine({
    required this.student,
    required this.seuil,
    required this.showClass,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = student;
    final place = s.place;
    final podium = place != null && place <= 3;
    final pct = s.pourcentage;
    final below = pct != null && pct < seuil;
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spacingXS),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppDimensions.rclPlaceColumn,
            child: Text(
              PalmaresText.place(l10n, place, false),
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
                color: podium
                    ? AppColors.terreCuiteInk
                    : AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              [
                PalmaresText.name(s.eleve.nom, s.eleve.postnom, s.eleve.prenom),
                if (showClass && s.classe != null) s.classe!,
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(width: AppDimensions.spacingS),
          Text(
            PalmaresText.percent(l10n, pct),
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w700,
              color: below
                  ? ResultsMentionLook.ink(null)
                  : AppColors.bleuProfond,
            ),
          ),
        ],
      ),
    );
  }
}
