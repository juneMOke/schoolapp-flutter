import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_close_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Annuler un « sans examen » : ce que cela change, avant de le faire.
class ResultsRestoreExamDialog extends StatelessWidget {
  final String classe;
  final String course;

  const ResultsRestoreExamDialog({
    super.key,
    required this.classe,
    required this.course,
  });

  static Future<bool?> show(
    BuildContext context,
    ResultsRestoreExamDialog dialog,
  ) => ResultsBoardDialog.show<bool>(context, (_) => dialog);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsBoardDialog(
      gesture: true,
      width: AppDimensions.rdReopenDialog,
      eyebrow: classe,
      title: l10n.rdExamRestoreTitle(course),
      child: ResultsGestureBody(
        actions: [
          ResultsGestureCancel(label: l10n.rtbCancel),
          ResultsBoardButton(
            primary: true,
            icon: Icons.event_available_outlined,
            label: l10n.rdExamRestoreConfirm,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
        children: [
          Text(
            l10n.rdExamRestoreText(course, classe),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
