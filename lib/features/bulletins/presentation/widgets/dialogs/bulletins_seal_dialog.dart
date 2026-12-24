import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/common/bulletins_rich_text.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/panels/bulletins_prep_missing.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_close_dialog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Sceller les bulletins · 2ème trimestre » (R9) : ce que le scellement
/// fige, ce qui manque encore, et la case à cocher d'abord s'il manque
/// quelque chose. Rend `true` pour sceller.
class BulletinsSealDialog extends StatefulWidget {
  final String classe;
  final String etape;
  final int total;
  final BulletinsPreparation? preparation;

  const BulletinsSealDialog({
    super.key,
    required this.classe,
    required this.etape,
    required this.total,
    required this.preparation,
  });

  static Future<bool?> show(BuildContext context, BulletinsSealDialog dialog) =>
      ResultsBoardDialog.show<bool>(context, (_) => dialog);

  @override
  State<BulletinsSealDialog> createState() => _BulletinsSealDialogState();
}

class _BulletinsSealDialogState extends State<BulletinsSealDialog> {
  bool _acknowledged = false;

  /// Sans préparation lue, on ne sait pas s'il manque des notes : on le fait
  /// confirmer aussi.
  bool get _needsAck => (widget.preparation?.bulletinsIncomplets ?? 1) > 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = AppTypography.bodyMedium.copyWith(
      color: AppColors.textPrimary,
      height: 1.6,
      letterSpacing: 0,
    );
    final numbered = widget.preparation?.numerotes ?? widget.total;
    final exams = widget.preparation?.examensManquants ?? const [];
    Widget bullet(String value) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: AppDimensions.rdStatColumnGap - AppSpacing.tight,
          child: Text('•', textAlign: TextAlign.center, style: text),
        ),
        Expanded(child: BulletinsRichText(value, style: text)),
      ],
    );
    return ResultsBoardDialog(
      gesture: true,
      width: AppDimensions.buSealDialog,
      eyebrow: l10n.bulletinsSealEyebrow(widget.classe),
      title: l10n.bulletinsSealTitle(widget.etape),
      child: ResultsGestureBody(
        actions: [
          ResultsGestureCancel(label: l10n.rtbCancel),
          ResultsBoardButton(
            primary: true,
            icon: Icons.lock_outline_rounded,
            label: l10n.bulletinsSealConfirm(widget.total),
            onPressed: _needsAck && !_acknowledged
                ? null
                : () => Navigator.of(context).pop(true),
          ),
        ],
        children: [
          Text(
            l10n.bulletinsSealAfter,
            style: text.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          bullet(l10n.bulletinsSealFrozen(widget.classe, widget.etape)),
          bullet(
            numbered == 0
                ? l10n.bulletinsSealKeepNumbers
                : l10n.bulletinsSealNumbered(numbered),
          ),
          bullet(l10n.bulletinsSealReopen),
          const SizedBox(height: AppSpacing.md),
          if (exams.isNotEmpty) ...[
            Text(
              l10n.bulletinsSealExams(exams.map((e) => e.libelle).join(', ')),
              style: AppTypography.resultsBannerText.copyWith(
                color: AppColors.rdLateInk,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_needsAck) _warning(l10n) else if (exams.isEmpty) _ready(l10n),
        ],
      ),
    );
  }

  Widget _ready(AppLocalizations l10n) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.rdRateWash,
      borderRadius: AppRadius.brMd,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppDimensions.rdTilePad),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: AppSpacing.lg,
            color: AppColors.rdReadyInk,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.bulletinsSealReadyNote,
              style: AppTypography.resultsBannerText.copyWith(
                color: AppColors.rdReadyInk,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _warning(AppLocalizations l10n) {
    final p = widget.preparation;
    final note = AppTypography.rdCardNote.copyWith(
      color: AppColors.rdAlmostInk,
    );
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
            if (p != null) ...[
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
                      l10n.bulletinsSealIncomplete(p.bulletinsIncomplets),
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.rdAlmostInk,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.tight),
              Text(
                [
                  for (final c in p.parCours)
                    BulletinsPrepMissing.coursLabel(l10n, c),
                  if (p.elevesSansNote > 0)
                    l10n.bulletinsPrepNoGrade(p.elevesSansNote),
                ].join(' ; '),
                style: note,
              ),
              if (p.notesAZero > 0)
                Text(l10n.bulletinsSealZeros(p.notesAZero), style: note),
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
                        child: BulletinsRichText(
                          l10n.bulletinsSealAck,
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
