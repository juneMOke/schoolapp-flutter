import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau ocre (R3) : pourquoi rangs et moyennes bougeront encore. Sur
/// une étape scellée dont un examen n'a pas été rendu, il dit seulement que
/// ces cours comptent 0.
class ClassProvisionalNote extends StatelessWidget {
  final ClassResultsHeader header;

  /// `null` : sans droit de voir le remplissage.
  final VoidCallback? onFilling;

  const ClassProvisionalNote({super.key, required this.header, this.onFilling});

  static bool shows(ClassResultsHeader header) =>
      header.provisoire || header.unreturnedExam != null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final exam = _of(ResultsMotifCode.examenIncomplet);
    final open = _of(ResultsMotifCode.caseNonCloturee);
    final ahead = _of(ResultsMotifCode.etapesAVenir);
    final unreturned = header.unreturnedExam;
    final lines = [
      if (open != null) l10n.rcvOngoing(open.libelle ?? header.cibleLibelle),
      if (exam != null)
        l10n.rcvExamPartial(
          exam.saisis ?? 0,
          exam.total ?? 0,
          ResultsUnitScope.of(context),
        ),
      if (ahead != null) l10n.rclMotifStepsAhead(ahead.nombre ?? 0),
      if (unreturned != null)
        l10n.rclMotifUnreturned(
          unreturned.libelle ?? '',
          (unreturned.total ?? 0) - (unreturned.saisis ?? 0),
        ),
    ];
    if (lines.isEmpty) lines.add(l10n.rcvProvisionalPlain);
    final link = open == null || onFilling == null
        ? null
        : TextButton(
            onPressed: onFilling,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.rdAlmostInk,
              minimumSize: Size(0, pointerTarget(context, AppSpacing.xl)),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: AppTypography.resultsBannerControl,
            ),
            child: Text(l10n.rcvSeeFilling),
          );
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.rdWarnSurface,
          borderRadius: BorderRadius.circular(AppDimensions.rdFilterRadius),
          border: Border.all(color: AppColors.rdWarnLine),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.rdTilePad,
            vertical: AppDimensions.rdFriseGap,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: AppDimensions.rdMedallionIcon,
                color: AppColors.rdAlmostInk,
              ),
              const SizedBox(width: AppDimensions.rdTabGap),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      lines.join(' '),
                      style: AppTypography.resultsBannerText.copyWith(
                        color: AppColors.rdMedalGoldInk,
                      ),
                    ),
                    ?link,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ResultsMotif? _of(ResultsMotifCode code) =>
      header.motifs.where((m) => m.code == code).firstOrNull;
}
