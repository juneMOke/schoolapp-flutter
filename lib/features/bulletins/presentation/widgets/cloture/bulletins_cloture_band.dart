import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/cloture/bulletins_cloture_outcome.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/cloture/bulletins_cloture_progress.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_missing_exams_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_without_exam_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La clôture en cours ou son issue, au-dessus des panneaux. Refusée parce
/// que personne n'a l'examen d'un cours, elle le nomme et laisse le déclarer
/// « sans examen ».
class BulletinsClotureBand extends StatelessWidget {
  final List<BulletinUnite> unites;
  final String classe;
  final bool canDeclare;

  const BulletinsClotureBand({
    super.key,
    required this.unites,
    required this.classe,
    required this.canDeclare,
  });

  Future<void> _declare(BuildContext context, ResultsMissingExam exam) async {
    final cloture = context.read<ClotureCubit>();
    final cible = context.read<BulletinsCibleCubit>();
    final motif = await ResultsWithoutExamDialog.show(
      context,
      ResultsWithoutExamDialog(classe: classe, exam: exam),
    );
    if (motif == null || !context.mounted) return;
    final failure = await cloture.declarerSansExamen(
      BulletinExamenManquant(
        coursId: exam.coursId,
        libelle: exam.libelle,
        periodeScolaireId: exam.periodeScolaireId,
      ),
      motif: motif,
    );
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (failure == null) {
      AppSnackBar.showSuccess(context, l10n.rdNoExamDone(exam.libelle));
      unawaited(cible.reload());
    } else {
      AppSnackBar.showError(
        context,
        ResultsWithoutExamDialog.message(
          l10n,
          failure,
          unit: ResultsUnitScope.of(context),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ClotureCubit, ClotureState>(
    builder: (context, cloture) {
      final band = cloture.busy
          ? BulletinsClotureProgress(state: cloture)
          : switch (cloture.status) {
              ClotureStatus.done || ClotureStatus.failure =>
                BulletinsClotureOutcome(state: cloture, unites: unites),
              _ => null,
            };
      if (band == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.rdTabPad),
        child: EtRiseIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              band,
              if (cloture.examens.isNotEmpty)
                ResultsMissingExamsPanel(
                  classes: [
                    ResultsMissingExams(
                      classroomId: cloture.cible?.classroomId ?? '',
                      classe: classe,
                      cours: [
                        for (final e in cloture.examens)
                          ResultsMissingExam(
                            coursId: e.coursId,
                            libelle: e.libelle,
                            periodeScolaireId: e.periodeScolaireId,
                          ),
                      ],
                    ),
                  ],
                  onDeclare: canDeclare
                      ? (_, exam) => unawaited(_declare(context, exam))
                      : null,
                ),
            ],
          ),
        ),
      );
    },
  );
}
