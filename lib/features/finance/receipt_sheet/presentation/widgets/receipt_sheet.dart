import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/domain/receipt_sheet_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/bloc/receipt_presence_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_body.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_correction.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_header.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_sheet_print.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La fiche d'un reçu (FtbRecu) : popin dès 760, feuille depuis le bas en
/// dessous (A8). Elle lit un [ReceiptSheetModel] neutre ; annuler s'écrit en
/// local (outbox `PAYMENT_CORRECTION`), corriger passe la main à
/// l'Encaissement ([onCorrect]).
class ReceiptSheet extends StatefulWidget {
  final ReceiptSheetModel model;
  final ReceiptCorrect? onCorrect;
  final VoidCallback? onStudentAccount;

  /// Le versement vient d'être annulé depuis la fiche.
  final VoidCallback? onCancelled;

  const ReceiptSheet({
    super.key,
    required this.model,
    this.onCorrect,
    this.onStudentAccount,
    this.onCancelled,
  });

  @override
  State<ReceiptSheet> createState() => _ReceiptSheetState();
}

class _ReceiptSheetState extends State<ReceiptSheet> {
  late ReceiptSheetModel _model = widget.model;
  PaymentCorrectionReason? _reason;
  String? _detail;
  bool _stamp = false;

  /// « Enregistrement… » : le geste est écrit, le tampon arrive.
  bool _saving = false;
  DateTime? _submittedAt;

  void _close() => Navigator.of(context).maybePop();

  void _cancel(PaymentCorrectionReason reason, String? detail, bool refunded) {
    _reason = reason;
    _detail = detail == null || detail.isEmpty ? null : detail;
    _submittedAt = DateTime.now();
    context.read<PaymentCorrectionCubit>().submit(
      PaymentCorrectionDraft(
        paymentId: _model.paymentId,
        reason: reason,
        reasonDetail: _detail,
        // La caissière l'a dit : rendu ⇒ sortie de caisse aujourd'hui ; sinon
        // l'entrée est défaite, si sa journée n'est pas close.
        cashMoved: refunded,
      ),
    );
  }

  Future<void> _correct(PaymentCorrectionReason reason, String? detail) async {
    final m = _model;
    final onCorrect = widget.onCorrect;
    final student = m.studentId;
    final year = m.academicYearId;
    if (onCorrect == null || student == null || year == null) return;
    final navigator = Navigator.of(context);
    await navigator.maybePop();
    await onCorrect(
      m.paymentId,
      student,
      year,
      reason,
      detail == null || detail.isEmpty ? null : detail,
    );
  }

  /// Ce qui reste des 500 ms de « Enregistrement… » (M8) : l'écriture locale
  /// est instantanée, et le tampon tomberait avant que l'œil ait suivi.
  Duration _leftToShow(BuildContext context) {
    final since = _submittedAt;
    if (since == null || etReduceMotion(context)) return Duration.zero;
    return AppMotion.finReceiptSaving - DateTime.now().difference(since);
  }

  Future<void> _onCorrection(
    BuildContext context,
    PaymentCorrectionState state,
  ) async {
    if (state.phase != PaymentCorrectionPhase.succeeded) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final reason = _reason;
    // L'annulation est écrite : l'appelant le sait même si la fiche se ferme
    // pendant l'animation.
    widget.onCancelled?.call();
    final wait = _leftToShow(context);
    if (wait > Duration.zero) {
      setState(() => _saving = true);
      await Future<void>.delayed(wait);
      if (!mounted) return;
    }
    setState(() {
      _saving = false;
      _stamp = true;
      _model = _model.cancelled(
        ReceiptCancellation(
          at: DateTime.now(),
          reasonCode: reason?.code,
          reason: _detail,
        ),
      );
    });
    if (state.outcome?.localOnly == false) {
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.finDashCancelQueued)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final narrow = size.width < AppBreakpoints.detailCompactMax;
    final m = _model;
    final canCancel = PermissionGate.allows(context, const [
      Perm.financePaymentCancel,
      Perm.editiqueCancel,
    ], requiresAll: true);
    final canWrite = PermissionGate.allows(context, const [
      Perm.financePaymentWrite,
      Perm.editiqueWrite,
    ], requiresAll: true);
    final presence = context.watch<ReceiptPresenceCubit>().state;
    final correction = context.watch<PaymentCorrectionCubit>().state;

    final scroll = SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.finReceiptInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReceiptSheetBody(model: m, onStudentAccount: widget.onStudentAccount),
          const SizedBox(height: AppDimensions.finReceiptGap),
          const ReceiptPrintStatus(),
          // Sans le droit d'annuler (403), la zone n'existe pas (§5).
          if (canCancel && !m.isCancelled) ...[
            const SizedBox(height: AppDimensions.finReceiptGap),
            ReceiptSheetCorrection(
              available: presence == ReceiptPresence.present,
              canCorrect:
                  canWrite &&
                  widget.onCorrect != null &&
                  m.method == ReceiptMethod.cash &&
                  m.studentId != null &&
                  m.academicYearId != null,
              notCash:
                  m.method != ReceiptMethod.cash && widget.onCorrect != null,
              mobileMoney: m.method == ReceiptMethod.mobileMoney,
              cash: m.method == ReceiptMethod.cash,
              submitting: correction.isSubmitting || _saving,
              error: correction.phase == PaymentCorrectionPhase.failed
                  ? l10n.finDashCancelFailed(correction.failure?.message ?? '')
                  : null,
              onCancel: _cancel,
              onCorrect: _correct,
            ),
          ],
        ],
      ),
    );

    final card = Material(
      color: AppColors.surfaceRaised,
      clipBehavior: Clip.antiAlias,
      borderRadius: narrow
          ? const BorderRadius.vertical(top: AppRadius.card)
          : AppRadius.brCard,
      child: Stack(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReceiptSheetHeader(model: m, onClose: _close),
              Flexible(
                child: ColoredBox(
                  color: AppColors.finReceiptBody,
                  child: scroll,
                ),
              ),
              const Divider(height: 1, color: AppColors.finReceiptBorder),
              ReceiptSheetFooter(model: m),
            ],
          ),
          if (_stamp)
            Positioned.fill(
              child: EtConfirmOverlay(
                label: l10n.finDashCancelledDone,
                sub: l10n.finDashNoLongerCounted,
                tone: EtTone.danger,
                cross: true,
                onDone: () {
                  if (mounted) setState(() => _stamp = false);
                },
              ),
            ),
        ],
      ),
    );

    return BlocListener<PaymentCorrectionCubit, PaymentCorrectionState>(
      listenWhen: (p, c) => p.phase != c.phase,
      listener: _onCorrection,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: narrow ? Alignment.bottomCenter : Alignment.center,
          child: Padding(
            padding: narrow
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: narrow
                    ? double.infinity
                    : AppDimensions.finReceiptWidth,
                maxHeight: narrow
                    ? size.height * AppDimensions.finReceiptMaxPart
                    : math.min(
                        size.height * AppDimensions.finReceiptMaxPart,
                        AppDimensions.finReceiptMaxHeight,
                      ),
              ),
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}
