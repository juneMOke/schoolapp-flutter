import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_close_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Rouvrir P4 » (R18) : ce que cela défait, et le motif, obligatoire.
///
/// Rend le motif.
class ResultsReopenDialog extends StatefulWidget {
  final ResultsReopenable target;

  const ResultsReopenDialog({super.key, required this.target});

  static Future<String?> show(BuildContext context, ResultsReopenable target) =>
      ResultsBoardDialog.show<String>(
        context,
        (_) => ResultsReopenDialog(target: target),
      );

  @override
  State<ResultsReopenDialog> createState() => _ResultsReopenDialogState();
}

class _ResultsReopenDialogState extends State<ResultsReopenDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final target = widget.target;
    const min = AppConstants.resultsDashboardReopenMotifMin;
    return ResultsBoardDialog(
      gesture: true,
      width: AppDimensions.rdReopenDialog,
      eyebrow: l10n.rdReopenEyebrow(target.code),
      title: l10n.rtbReopenTitle(target.code),
      child: ValueListenableBuilder(
        valueListenable: _reason,
        builder: (context, value, _) {
          final reason = value.text.trim();
          return ResultsGestureBody(
            actions: [
              ResultsGestureCancel(label: l10n.rtbCancel),
              ResultsBoardButton(
                primary: true,
                icon: Icons.replay_rounded,
                label: l10n.rtbReopenCode(target.code),
                onPressed: reason.length < min
                    ? null
                    : () => Navigator.of(context).pop(reason),
              ),
            ],
            children: [
              Text(
                [
                  l10n.rdReopenText(target.code),
                  if (target.bulletinsRemis > 0)
                    l10n.rtbReopenDelivered(target.bulletinsRemis),
                ].join(' '),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              EteeloTextInput(
                controller: _reason,
                label: l10n.rtbReopenMotif,
                placeholder: l10n.rdReopenHint,
                keyboardType: EteeloTextInputType.multiline,
                minLines: 3,
                maxLines: 4,
                required: true,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    AppConstants.resultsDashboardReopenMotifMax,
                  ),
                ],
                errorText: reason.isNotEmpty && reason.length < min
                    ? l10n.rtbReopenMotifShort(min)
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }
}
