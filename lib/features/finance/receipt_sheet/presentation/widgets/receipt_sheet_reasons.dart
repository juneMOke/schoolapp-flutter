import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/helpers/receipt_reason_labels.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_button.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_choice_chip.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_refund.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Pourquoi annuler ce versement ? » / « Qu'est-ce qui est faux ? » : la
/// liste unique de motifs, l'argent rendu ou non (annulation), l'effet du geste, puis sa confirmation.
class ReceiptSheetReasons extends StatefulWidget {
  final bool cancel;
  final bool mobileMoney;

  /// Versement en espèces : l'annuler demande si l'argent est rendu.
  final bool cash;
  final bool submitting;
  final String? error;
  final VoidCallback onBack;

  /// `refunded` : l'argent est rendu au parent ; toujours `false` hors
  /// annulation d'un versement en espèces.
  final void Function(
    PaymentCorrectionReason reason,
    String? detail,
    bool refunded,
  )
  onConfirm;

  const ReceiptSheetReasons({
    super.key,
    required this.cancel,
    required this.mobileMoney,
    required this.cash,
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
  bool? _refunded;
  final _detail = TextEditingController();

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  bool get _asksRefund => widget.cancel && widget.cash;

  bool get _ready =>
      _reason != null &&
      (!_asksRefund || _refunded != null) &&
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
              runSpacing: isMousePlatform(context) ? AppSpacing.tight : 0,
              children: [
                for (final r in PaymentCorrectionReason.unified)
                  ReceiptChoiceChip(
                    label: receiptReasonLabel(r, l10n),
                    selected: _reason == r,
                    tone: cancel
                        ? AppColors.finDashCancel
                        : AppColors.bleuProfond,
                    onSelected: widget.submitting
                        ? null
                        : () => setState(() => _reason = r),
                  ),
              ],
            ),
          ),
          if (_reason?.requiresDetail ?? false) ...[
            const SizedBox(height: AppSpacing.sm),
            EteeloTextInput(
              controller: _detail,
              label: l10n.finDashReasonDetail,
              placeholder: l10n.finDashReasonDetailHint,
              // Une phrase, pas un nom propre.
              capitalization: EteeloTextCapitalization.sentence,
              required: true,
              onChanged: (_) => setState(() {}),
            ),
          ],
          if (_asksRefund) ...[
            const SizedBox(height: AppSpacing.sm),
            ReceiptSheetRefund(
              refunded: _refunded,
              enabled: !widget.submitting,
              onChanged: (value) => setState(() => _refunded = value),
            ),
          ],
          const SizedBox(height: AppSpacing.tight),
          Text(
            _effect(l10n),
            style: small.copyWith(color: AppColors.textSecondary),
          ),
          if (widget.error case final error?)
            Text(error, style: small.copyWith(color: AppColors.finDashCancel)),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            children: [
              ReaderButton(
                label: l10n.finDashBack,
                height: AppDimensions.finReceiptSmallButton,
                onPressed: widget.submitting ? null : widget.onBack,
              ),
              ReaderButton(
                label: widget.submitting
                    ? l10n.finDashSaving
                    : cancel
                    ? l10n.finDashCancelPayment
                    : l10n.finDashCancelAndRetype,
                icon: cancel ? Icons.cancel_outlined : Icons.edit_outlined,
                busy: widget.submitting,
                tone: cancel ? ReaderButtonTone.danger : ReaderButtonTone.blue,
                height: AppDimensions.finReceiptSmallButton,
                onPressed: !_ready || widget.submitting
                    ? null
                    : () => widget.onConfirm(
                        _reason!,
                        _detail.text.trim(),
                        _asksRefund && _refunded!,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Ce que le geste fait au compte de l'élève, puis à la caisse.
  String _effect(AppLocalizations l10n) {
    if (!widget.cancel) return l10n.finDashCorrectEffect;
    if (widget.mobileMoney) return l10n.finDashCancelEffectMm;
    final cash = widget.cash
        ? switch (_refunded) {
            true => l10n.finDashRefundYesEffect,
            false => l10n.finDashRefundNoEffect,
            null => null,
          }
        : l10n.paymentCorrectionCashEffectNotCash;
    return [?cash, l10n.finDashCancelEffect].join(' ');
  }
}
