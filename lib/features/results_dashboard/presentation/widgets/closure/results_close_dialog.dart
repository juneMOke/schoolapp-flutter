import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Clôturer la 5ème période » (R17) : ce que la clôture fige, les classes
/// incomplètes, et la case « Je clôture quand même » à cocher d'abord.
///
/// Rend `true` pour clôturer.
class ResultsCloseDialog extends StatefulWidget {
  final ResultsClosureLine line;
  final String title;

  const ResultsCloseDialog({
    super.key,
    required this.line,
    required this.title,
  });

  static Future<bool?> show(BuildContext context, ResultsCloseDialog dialog) =>
      ResultsBoardDialog.show<bool>(context, (_) => dialog);

  @override
  State<ResultsCloseDialog> createState() => _ResultsCloseDialogState();
}

class _ResultsCloseDialogState extends State<ResultsCloseDialog> {
  bool _acknowledged = false;

  bool get _needsAck =>
      widget.line.lateClasses.isNotEmpty || widget.line.elevesSansNote > 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = widget.line;
    final code = line.code ?? '';
    final text = AppTypography.bodyMedium.copyWith(
      color: AppColors.textPrimary,
      height: 1.55,
    );
    Widget bullet(String value) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: AppDimensions.rdStatColumnGap - AppSpacing.tight,
          child: Text('•', textAlign: TextAlign.center, style: text),
        ),
        Expanded(child: Text(value, style: text)),
      ],
    );
    return ResultsBoardDialog(
      gesture: true,
      width: AppDimensions.rdCloseDialog,
      eyebrow: l10n.rdCloseEyebrow(line.libelle ?? code),
      title: line.libelle == null ? widget.title : '${widget.title} ($code)',
      child: ResultsGestureBody(
        actions: [
          ResultsGestureCancel(label: l10n.rtbCancel),
          ResultsBoardButton(
            primary: true,
            icon: Icons.lock_outline_rounded,
            label: l10n.rtbCloseCode(code),
            onPressed: _needsAck && !_acknowledged
                ? null
                : () => Navigator.of(context).pop(true),
          ),
        ],
        children: [
          Text(
            l10n.rtbCloseDialogAfter,
            style: text.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          bullet(l10n.rdCloseLocked(code)),
          bullet(l10n.rdCloseFrozen(code)),
          bullet(l10n.rdCloseUnlock(ResultsUnitScope.of(context))),
          const SizedBox(height: AppDimensions.rdTilePad),
          if (_needsAck)
            _warning(l10n, line, code)
          else
            Text(
              l10n.rtbCloseDialogReady(ResultsUnitScope.of(context)),
              style: text.copyWith(color: AppColors.rdReadyInk),
            ),
        ],
      ),
    );
  }

  Widget _warning(AppLocalizations l10n, ResultsClosureLine line, String code) {
    final late = line.lateClasses;
    final note = AppTypography.rdCardNote.copyWith(
      color: AppColors.rdAlmostInk,
    );
    final ack = [
      l10n.rdCloseAck(line.partialStudents, code),
      if (line.elevesSansNote > 0) l10n.rdCloseAckUnranked(line.elevesSansNote),
    ].join(' ');
    void toggle() => setState(() => _acknowledged = !_acknowledged);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.rdWarnSurface,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.rdWarnLine),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.rdTilePad,
          AppDimensions.rdTilePad,
          AppDimensions.rdTilePad,
          AppSpacing.tight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (late.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: AppSpacing.lg,
                    color: AppColors.rdAlmostInk,
                  ),
                  const SizedBox(width: AppSpacing.tight),
                  Expanded(
                    child: Text(
                      l10n.rdCloseIncomplete(late.length),
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.rdAlmostInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.tight),
              Text(
                [
                  for (final c in late)
                    l10n.rdCloseClass(
                      c.classe,
                      ResultsFormat.whole(c.saisiePercent),
                      c.coursVides + c.coursIncomplets,
                    ),
                ].join(' · '),
                style: note,
              ),
            ],
            MergeSemantics(
              child: InkWell(
                onTap: toggle,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.minTouchTarget,
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _acknowledged,
                        activeColor: AppColors.bleuArdoise,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        onChanged: (_) => toggle(),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          ack,
                          style: note.copyWith(color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Le corps d'une fenêtre de geste : le texte, puis les deux boutons.
class ResultsGestureBody extends StatelessWidget {
  final List<Widget> children;
  final List<Widget> actions;

  const ResultsGestureBody({
    super.key,
    required this.children,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final sheet =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    return ColoredBox(
      color: AppColors.surfaceRaised,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(
          sheet ? AppDimensions.rdPanelPad : 2 * AppDimensions.rdPanelPad,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ...children,
            const SizedBox(height: AppDimensions.rdTabPad),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppDimensions.rdFriseGap,
              runSpacing: AppSpacing.sm,
              children: actions,
            ),
          ],
        ),
      ),
    );
  }
}

/// « Annuler ».
class ResultsGestureCancel extends StatelessWidget {
  final String label;

  const ResultsGestureCancel({super.key, required this.label});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => Navigator.of(context).pop(),
    style: TextButton.styleFrom(
      foregroundColor: AppColors.bleuArdoise,
      textStyle: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w600),
      minimumSize: Size(
        0,
        pointerTarget(context, AppDimensions.minTouchTarget),
      ),
    ),
    child: Text(label),
  );
}
