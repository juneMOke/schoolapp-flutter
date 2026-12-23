import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/class_results_documents.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Évolution » et « Bulletin » : deux pièces composées par le serveur. Un
/// refus se dit ici, au-dessus des boutons.
class ClassSheetFooter extends StatelessWidget {
  final ClassResultsSheet sheet;

  const ClassSheetFooter({super.key, required this.sheet});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ClassResultsDocumentsCubit, ClassResultsDocumentsState>(
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;
          final documents = context.read<ClassResultsDocumentsCubit>();
          final header = sheet.entete;
          final student = sheet.eleve.identite;
          final busy = state.busy;
          String label(ClassResultsDocumentKind kind, String text) =>
              busy == kind ? l10n.rclDocumentPreparing : text;
          return DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surfaceRaised,
              border: Border(top: BorderSide(color: AppColors.rdNeutralCell)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.failure case final failure?) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        classDocumentFailure(l10n, failure),
                        textAlign: TextAlign.end,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.rdLateInk,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ResultsBoardButton(
                        icon: Icons.trending_up_rounded,
                        label: label(
                          ClassResultsDocumentKind.evolution,
                          l10n.rcvSheetEvolution,
                        ),
                        onPressed: busy != null
                            ? null
                            : () => unawaited(
                                documents.evolution(
                                  header.classroomId,
                                  student.studentId,
                                  studentName: student.fullName,
                                ),
                              ),
                      ),
                      ResultsBoardButton(
                        primary: true,
                        icon: Icons.description_outlined,
                        label: label(
                          ClassResultsDocumentKind.bulletin,
                          l10n.rclSheetBulletin,
                        ),
                        onPressed: busy != null
                            ? null
                            : () => unawaited(
                                documents.bulletin(
                                  header.classroomId,
                                  student.studentId,
                                  header.cibleKey,
                                  studentName: student.fullName,
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
}
