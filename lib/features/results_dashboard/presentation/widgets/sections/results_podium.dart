import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_best_row.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_podium_step.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les meilleurs élèves (spec §4.6) : podium 2-1-3 pour les trois premiers
/// (empilé 1-2-3 sur téléphone), puis la suite du classement sur deux
/// colonnes. Même moyenne, même rang : la liste peut dépasser dix.
class ResultsPodium extends StatelessWidget {
  final List<ResultsStudent> students;
  final bool showClass;

  /// Le seuil de réussite : la teinte des pourcentages de la liste.
  final int seuil;

  /// Les pourcentages du podium comptent jusqu'à leur valeur (palmarès).
  /// Désactivé par défaut.
  final bool countUp;

  const ResultsPodium({
    super.key,
    required this.students,
    required this.showClass,
    required this.seuil,
    this.countUp = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (students.isEmpty) {
      return Text(
        l10n.rtbBestEmpty,
        style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
      );
    }
    final top = students.take(3).toList();
    final rest = students.skip(3).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        final podium = compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, s) in top.indexed)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppDimensions.spacingS,
                      ),
                      child: ResultsPodiumStep(
                        countUp: countUp,
                        student: s,
                        medal: i,
                        showClass: showClass,
                        compact: true,
                      ),
                    ),
                ],
              )
            // Trois marches de même hauteur, alignées en haut (maquette).
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final i in [1, 0, 2])
                      if (i < top.length)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.spacingXS,
                            ),
                            child: EteeloEntrance(
                              index: i,
                              child: ResultsPodiumStep(
                                countUp: countUp,
                                student: top[i],
                                medal: i,
                                showClass: showClass,
                                compact: false,
                              ),
                            ),
                          ),
                        )
                      else
                        const Spacer(),
                  ],
                ),
              );
        final columns = compact ? 1 : 2;
        final perColumn = (rest.length / columns).ceil();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            podium,
            if (rest.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spacingM),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < columns; c++) ...[
                    if (c > 0) const SizedBox(width: AppDimensions.spacingL),
                    Expanded(
                      child: Column(
                        children: [
                          for (final s
                              in rest.skip(c * perColumn).take(perColumn))
                            ResultsBestRow(
                              student: s,
                              seuil: seuil,
                              showClass: showClass,
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
