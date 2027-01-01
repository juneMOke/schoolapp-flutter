import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/core/components/documents/reader/reader_button.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_card.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_reasons.dart';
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

  /// Versement en espèces : l'annuler demande si l'argent est rendu.
  final bool cash;

  /// Un versement hors espèces ne se ressaisit pas d'ici : le guichet n'encaisse
  /// que des espèces, le remplaçant entrerait dans la caisse.
  final bool notCash;
  final bool submitting;
  final String? error;

  /// `refunded` : l'argent est rendu au parent.
  final void Function(
    PaymentCorrectionReason reason,
    String? detail,
    bool refunded,
  )
  onCancel;

  /// « Annuler et ressaisir » : le motif choisi part avec la correction.
  final void Function(PaymentCorrectionReason reason, String? detail) onCorrect;

  const ReceiptSheetCorrection({
    super.key,
    required this.available,
    required this.canCorrect,
    required this.mobileMoney,
    required this.cash,
    this.notCash = false,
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

  void _open(ReceiptGesture gesture) => setState(() => _gesture = gesture);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final open = _gesture != ReceiptGesture.none;
    final small = AppTypography.labelSmall.copyWith(
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
      height: 1.5,
    );
    return ReceiptSheetCard(
      color: AppColors.finReceiptErrorWash,
      border: AppColors.finReceiptAllocRule,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.finDashErrorQuestion,
            style: AppTypography.finance.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.financeInk,
            ),
          ),
          Text(l10n.finDashErrorExplain, style: small),
          const SizedBox(height: AppSpacing.tight),
          if (!widget.available)
            _SyncHint(text: l10n.finDashSyncToCorrect)
          else if (!open) ...[
            if (widget.notCash) Text(l10n.finDashCorrectNotCash, style: small),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ReaderButton(
                  label: l10n.finDashCancelPayment,
                  icon: Icons.cancel_outlined,
                  tone: ReaderButtonTone.dangerOutline,
                  height: AppDimensions.finReceiptSmallButton,
                  onPressed: () => _open(ReceiptGesture.cancel),
                ),
                if (widget.canCorrect)
                  ReaderButton(
                    label: l10n.finDashCorrect,
                    icon: Icons.edit_outlined,
                    tone: ReaderButtonTone.blueOutline,
                    height: AppDimensions.finReceiptSmallButton,
                    onPressed: () => _open(ReceiptGesture.correct),
                  ),
              ],
            ),
          ] else
            // M7 : la zone des motifs descend de 6 px en apparaissant.
            TweenAnimationBuilder<double>(
              key: ValueKey(_gesture),
              tween: Tween(begin: 0, end: 1),
              duration: etDuration(context, AppMotion.layout),
              curve: AppMotion.easeOut,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, -AppSpacing.tight * (1 - t)),
                  child: child,
                ),
              ),
              child: ReceiptSheetReasons(
                cancel: _gesture == ReceiptGesture.cancel,
                mobileMoney: widget.mobileMoney,
                cash: widget.cash,
                submitting: widget.submitting,
                error: widget.error,
                onBack: () => _open(ReceiptGesture.none),
                onConfirm: _gesture == ReceiptGesture.cancel
                    ? widget.onCancel
                    : (reason, detail, _) => widget.onCorrect(reason, detail),
              ),
            ),
        ],
      ),
    );
  }
}

class _SyncHint extends StatelessWidget {
  final String text;

  const _SyncHint({required this.text});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(
        Icons.sync_problem_rounded,
        size: AppDimensions.detailMiniIconSize,
        color: AppColors.textMuted,
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(
          text,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
        ),
      ),
    ],
  );
}
