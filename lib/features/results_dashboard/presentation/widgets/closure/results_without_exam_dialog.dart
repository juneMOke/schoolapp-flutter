import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_close_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Dessin sans examen » : ce que la déclaration change, avant de la faire.
///
/// Rend le motif, vide s'il n'est pas donné ; `null` si on renonce.
class ResultsWithoutExamDialog extends StatefulWidget {
  final String classe;
  final ResultsMissingExam exam;

  const ResultsWithoutExamDialog({
    super.key,
    required this.classe,
    required this.exam,
  });

  static Future<String?> show(
    BuildContext context,
    ResultsWithoutExamDialog dialog,
  ) => ResultsBoardDialog.show<String>(context, (_) => dialog);

  /// Pourquoi la déclaration n'a pas été enregistrée.
  static String message(
    AppLocalizations l10n,
    Failure failure, {
    required String unit,
  }) => switch (failure) {
    ApiValidationFailure(detailCode: 'EXAM_HAS_NOTES') => l10n.rdNoExamHasNotes,
    ApiValidationFailure(detailCode: 'PERIODE_CLOSE') => l10n.rdNoExamClosed(
      unit,
    ),
    ApiValidationFailure(detailCode: 'NO_EXAM') => l10n.rdNoExamNone,
    ApiValidationFailure(detailCode: 'CLASS_CLOSURE_RUNNING') =>
      l10n.rdNoExamRunning,
    UnauthorizedFailure() => l10n.rdNoExamForbidden,
    NetworkFailure() => l10n.rdNoExamNetwork,
    _ => l10n.rdNoExamFailed,
  };

  @override
  State<ResultsWithoutExamDialog> createState() =>
      _ResultsWithoutExamDialogState();
}

class _ResultsWithoutExamDialogState extends State<ResultsWithoutExamDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final course = widget.exam.libelle;
    return ResultsBoardDialog(
      gesture: true,
      width: AppDimensions.rdReopenDialog,
      eyebrow: widget.classe,
      title: l10n.rdNoExamTitle(course),
      child: ResultsGestureBody(
        actions: [
          ResultsGestureCancel(label: l10n.rtbCancel),
          ResultsBoardButton(
            primary: true,
            icon: Icons.event_busy_outlined,
            label: l10n.rdNoExamConfirm,
            onPressed: () => Navigator.of(context).pop(_reason.text.trim()),
          ),
        ],
        children: [
          Text(
            l10n.rdNoExamText(course, widget.classe),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          EteeloTextInput(
            controller: _reason,
            label: l10n.rdNoExamReason,
            placeholder: l10n.rdNoExamHint(ResultsUnitScope.of(context)),
            keyboardType: EteeloTextInputType.multiline,
            minLines: 2,
            maxLines: 4,
            inputFormatters: [
              LengthLimitingTextInputFormatter(
                AppConstants.resultsDashboardReopenMotifMax,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
