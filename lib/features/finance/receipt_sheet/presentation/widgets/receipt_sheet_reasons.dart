import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/helpers/receipt_reason_labels.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_button.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Pourquoi annuler ce versement ? » / « Qu'est-ce qui est faux ? » : la
/// liste unique de motifs, l'effet du geste, puis sa confirmation.
class ReceiptSheetReasons extends StatefulWidget {
  final bool cancel;
  final bool mobileMoney;
  final bool submitting;
  final String? error;
  final VoidCallback onBack;
  final void Function(PaymentCorrectionReason reason, String? detail) onConfirm;

  const ReceiptSheetReasons({
    super.key,
    required this.cancel,
    required this.mobileMoney,
    required this.submitting,
    required this.onBack,
    required this.onConfirm,
    this.error,
  });

  @override
  State<ReceiptSheetReasons> createState() => _ReceiptSheetReasonsState();
}

class _ReceiptSheetReasonsState extends State<ReceiptSheetReasons> {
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
    final cancel = widget.cancel;
    final small = AppTypography.labelSmall.copyWith(
      fontWeight: FontWeight.w400,
      height: 1.5,
    );
    return ReceiptSheetCard(
      border: cancel
          ? AppColors.finReceiptCancelBorder
          : AppColors.finReceiptCorrectBorder,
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
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.financeInk,
            ),
          ),
          Semantics(
            label: l10n.finDashReasonsA11y,
            container: true,
            child: Wrap(
              spacing: AppSpacing.tight,
              runSpacing: _touch ? 0 : AppSpacing.tight,
              children: [
                for (final r in PaymentCorrectionReason.unified) _chip(r, l10n),
              ],
            ),
          ),
          if (_reason?.requiresDetail ?? false) ...[
            const SizedBox(height: AppSpacing.sm),
            EteeloTextInput(
              controller: _detail,
              label: l10n.finDashReasonDetail,
              placeholder: l10n.finDashReasonDetailHint,
              required: true,
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: AppSpacing.tight),
          Text(
            cancel
                ? (widget.mobileMoney
                      ? l10n.finDashCancelEffectMm
                      : l10n.finDashCancelEffect)
                : l10n.finDashCorrectEffect,
            style: small.copyWith(color: AppColors.textSecondary),
          ),
          if (widget.error case final error?)
            Text(error, style: small.copyWith(color: AppColors.finDashCancel)),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            children: [
              ReceiptButton(
                label: l10n.finDashBack,
                height: AppDimensions.finReceiptSmallButton,
                onPressed: widget.submitting ? null : widget.onBack,
              ),
              ReceiptButton(
                label: widget.submitting
                    ? l10n.finDashSaving
                    : cancel
                    ? l10n.finDashCancelPayment
                    : l10n.finDashCancelAndRetype,
                icon: cancel ? Icons.cancel_outlined : Icons.edit_outlined,
                busy: widget.submitting,
                tone: cancel
                    ? ReceiptButtonTone.danger
                    : ReceiptButtonTone.blue,
                height: AppDimensions.finReceiptSmallButton,
                onPressed: !_ready || widget.submitting
                    ? null
                    : () => widget.onConfirm(_reason!, _detail.text.trim()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Au doigt, une puce réserve 48 dp ; à la souris, les rangées se serrent.
  bool get _touch => !isMousePlatform(context);

  Widget _chip(PaymentCorrectionReason r, AppLocalizations l10n) {
    final selected = _reason == r;
    final tone = widget.cancel
        ? AppColors.finDashCancel
        : AppColors.bleuProfond;
    return ChoiceChip(
      label: Text(receiptReasonLabel(r, l10n)),
      selected: selected,
      showCheckmark: false,
      selectedColor: tone,
      backgroundColor: AppColors.surfaceRaised,
      side: BorderSide(color: selected ? tone : AppColors.finReceiptBorder),
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      labelStyle: AppTypography.labelSmall.copyWith(
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected ? AppColors.blancCasse : AppColors.financeBodyInk,
      ),
      materialTapTargetSize: _touch
          ? MaterialTapTargetSize.padded
          : MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.standard,
      shape: const StadiumBorder(),
      onSelected: widget.submitting ? null : (_) => setState(() => _reason = r),
    );
  }
}
