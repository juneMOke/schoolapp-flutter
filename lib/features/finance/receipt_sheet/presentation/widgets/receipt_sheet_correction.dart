import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/helpers/receipt_reason_labels.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le geste ouvert dans la zone « Une erreur sur ce versement ? ».
enum ReceiptGesture { none, cancel, correct }

/// « Une erreur sur ce versement ? » (R10, R11) : les deux gestes, puis la
/// liste unique de motifs qui descend sous eux (M7). « Autre » exige une
/// précision. Le geste n'est offert que si le versement est sur la tablette
/// ([available]) ; sinon l'indice dit de synchroniser.
class ReceiptSheetCorrection extends StatefulWidget {
  final bool available;
  final bool canCorrect;
  final bool mobileMoney;

  /// Un versement converti ne se ressaisit pas d'ici : la page de correction
  /// ne connaît ni l'arrondi ni le rendu, la caisse en serait faussée.
  final bool converted;
  final bool submitting;
  final String? error;
  final void Function(PaymentCorrectionReason reason, String? detail) onCancel;

  /// « Annuler et ressaisir » : le motif choisi part avec la correction.
  final void Function(PaymentCorrectionReason reason, String? detail) onCorrect;

  const ReceiptSheetCorrection({
    super.key,
    required this.available,
    required this.canCorrect,
    required this.mobileMoney,
    this.converted = false,
    required this.submitting,
    required this.onCancel,
    required this.onCorrect,
    this.error,
  });

  @override
  State<ReceiptSheetCorrection> createState() => _ReceiptSheetCorrectionState();
}

class _ReceiptSheetCorrectionState extends State<ReceiptSheetCorrection> {
  ReceiptGesture _gesture = ReceiptGesture.none;
  PaymentCorrectionReason? _reason;
  final _detail = TextEditingController();

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  bool get _ready =>
      _reason != null &&
      (!_reason!.requiresDetail || _detail.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final still = MediaQuery.disableAnimationsOf(context);
    final open = _gesture != ReceiptGesture.none;
    return ReceiptSheetCard(
      color: AppColors.finDashPartialFill,
      border: AppColors.finDashPartialFill,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.finDashErrorQuestion, style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.finDashErrorExplain,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (!widget.available)
            Row(
              children: [
                const Icon(
                  Icons.sync_problem_rounded,
                  size: AppDimensions.detailMiniIconSize,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.finDashSyncToCorrect,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          if (widget.available && !open && widget.converted) ...[
            Text(
              l10n.finDashCorrectConverted,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (widget.available && !open)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _gesture = ReceiptGesture.cancel),
                  icon: const Icon(Icons.cancel_outlined),
                  label: Text(l10n.finDashCancelPayment),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.finDashCancel,
                    backgroundColor: AppColors.surfaceRaised,
                    minimumSize: const Size(0, AppDimensions.minTouchTarget),
                    side: const BorderSide(color: AppColors.finDashCancelSoft),
                  ),
                ),
                if (widget.canCorrect)
                  OutlinedButton.icon(
                    onPressed: () =>
                        setState(() => _gesture = ReceiptGesture.correct),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(l10n.finDashCorrect),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surfaceRaised,
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                    ),
                  ),
              ],
            ),
          // M7 : la zone des motifs descend de 6 px en apparaissant.
          if (open)
            TweenAnimationBuilder<double>(
              key: ValueKey(_gesture),
              tween: Tween(begin: 0, end: 1),
              duration: still ? Duration.zero : AppMotion.layout,
              curve: AppMotion.easeOut,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, -AppSpacing.tight * (1 - t)),
                  child: child,
                ),
              ),
              child: _reasons(l10n),
            ),
        ],
      ),
    );
  }

  Widget _reasons(AppLocalizations l10n) {
    final cancel = _gesture == ReceiptGesture.cancel;
    final error = widget.error;
    return ReceiptSheetCard(
      border: cancel ? AppColors.finDashCancelSoft : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              text: cancel ? l10n.finDashWhyCancel : l10n.finDashWhatIsWrong,
              children: const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.finDashCancel),
                ),
              ],
            ),
            style: AppTypography.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label: l10n.finDashReasonsA11y,
            container: true,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final r in PaymentCorrectionReason.unified)
                  ChoiceChip(
                    label: Text(receiptReasonLabel(r, l10n)),
                    selected: _reason == r,
                    showCheckmark: false,
                    selectedColor: AppColors.finDashCancel,
                    labelStyle: AppTypography.labelLarge.copyWith(
                      color: _reason == r
                          ? AppColors.blancCasse
                          : AppColors.textPrimary,
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    shape: const StadiumBorder(),
                    onSelected: widget.submitting
                        ? null
                        : (_) => setState(() => _reason = r),
                  ),
              ],
            ),
          ),
          if (_reason?.requiresDetail ?? false) ...[
            const SizedBox(height: AppSpacing.md),
            EteeloTextInput(
              controller: _detail,
              label: l10n.finDashReasonDetail,
              placeholder: l10n.finDashReasonDetailHint,
              required: true,
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            cancel
                ? (widget.mobileMoney
                      ? l10n.finDashCancelEffectMm
                      : l10n.finDashCancelEffect)
                : l10n.finDashCorrectEffect,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              error,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.finDashCancel,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              TextButton(
                onPressed: widget.submitting
                    ? null
                    : () => setState(() {
                        _gesture = ReceiptGesture.none;
                        _reason = null;
                      }),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                ),
                child: Text(l10n.finDashBack),
              ),
              FilledButton.icon(
                onPressed: !_ready || widget.submitting
                    ? null
                    : cancel
                    ? () => widget.onCancel(_reason!, _detail.text.trim())
                    : () => widget.onCorrect(_reason!, _detail.text.trim()),
                style: FilledButton.styleFrom(
                  backgroundColor: cancel
                      ? AppColors.finDashCancel
                      : AppColors.bleuProfond,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brMd,
                  ),
                ),
                icon: widget.submitting
                    ? const SizedBox.square(
                        dimension: AppDimensions.detailMiniIconSize,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.blancCasse,
                        ),
                      )
                    : Icon(
                        cancel ? Icons.cancel_outlined : Icons.edit_outlined,
                      ),
                label: Text(
                  widget.submitting
                      ? l10n.finDashSaving
                      : cancel
                      ? l10n.finDashCancelPayment
                      : l10n.finDashCancelAndRetype,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
