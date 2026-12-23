import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/route_on_top.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_document_type.dart';
import 'package:school_app_flutter/features/documents/presentation/widgets/editique_document_dialog.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/collect_receipt_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_buttons.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_done_receipt.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_done_seal.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_ticket_print_row.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/ticket_preview/show_ticket_preview.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le versement qui vient d'être écrit.
typedef CollectedPayment = ({
  String paymentId,
  String studentId,
  String? academicYearId,
  MoneyBag amounts,
  DateTime at,
});

/// « Paiement encaissé » (M10) : le sceau, le reçu et l'heure, le montant,
/// les papiers. L'aperçu du ticket s'ouvre seul 520 ms après — jamais
/// l'impression elle-même, qui reste un geste.
class CollectDoneView extends StatefulWidget {
  final CollectedPayment payment;
  final VoidCallback onBack;

  /// Le versement en remplace un autre : « Versement corrigé ».
  final bool corrected;

  /// Remplace l'ouverture de l'aperçu (tests).
  final Future<void> Function(String paymentId)? openTicket;

  const CollectDoneView({
    super.key,
    required this.payment,
    required this.onBack,
    this.corrected = false,
    this.openTicket,
  });

  @override
  State<CollectDoneView> createState() => _CollectDoneViewState();
}

class _CollectDoneViewState extends State<CollectDoneView>
    with TicketPrintGesture {
  Timer? _timer;
  bool _arrived = false;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AppMotion.finCollectTicketDelay, () {
      _arrived = true;
      _autoOpen();
    });
    context.read<CollectReceiptCubit>().watch(widget.payment.paymentId);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _canPrint =>
      PermissionGate.allowsAccess(context, kTicketPrintAccess);

  /// Une seule fois, avec un numéro, et seulement si rien d'autre n'est
  /// ouvert : l'agent a pu prendre les devants.
  void _autoOpen() {
    if (!mounted || !_arrived || _opened || printing || !_canPrint) return;
    if (!context.read<CollectReceiptCubit>().state.isPrintable) return;
    if (!isRouteOnTop(context)) return;
    _ticket();
  }

  void _ticket() {
    // Appuyé avant le numéro, rien ne s'ouvre encore : l'ouverture seule
    // reste due à son arrivée.
    _opened = context.read<CollectReceiptCubit>().state.isPrintable;
    final id = widget.payment.paymentId;
    final open = widget.openTicket;
    unawaited(
      open != null ? open(id) : printTicket(id, openPreview: showTicketPreview),
    );
  }

  /// Le reçu A4 : la pièce déjà émise se restitue ; sinon, avec le droit
  /// d'émettre, elle s'émet (la règle de la fiche du reçu).
  VoidCallback? _a4(PaymentReceiptReference receipt, AppLocalizations l10n) {
    final id = receipt.cacheEntry?.documentId ?? receipt.documentId;
    if (id != null && id.trim().isNotEmpty) {
      return () => showEditiqueRestitutionDialog(
        context,
        type: EditiqueDocumentType.paymentReceipt,
        title: l10n.editiqueViewerReceiptTitle,
        documentId: id,
        documentNumber: receipt.cacheEntry?.documentNumber ?? receipt.number,
        reader: true,
      );
    }
    if (receipt.isCancelled ||
        !PermissionGate.allows(context, const [Perm.editiqueWrite])) {
      return null;
    }
    return () => showEditiquePaymentReceiptDialog(
      context,
      paymentId: widget.payment.paymentId,
      studentId: widget.payment.studentId,
      academicYearId: widget.payment.academicYearId,
      reader: true,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<CollectReceiptCubit, PaymentReceiptReference>(
        listener: (_, _) => _autoOpen(),
        builder: (context, receipt) => EtRiseIn(
          offset: const Offset(AppDimensions.finBillAccountSlideWide, 0),
          duration: AppMotion.stepIn,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.finCollectDoneWidth,
              ),
              child: _card(context, receipt),
            ),
          ),
        ),
      );

  Widget _card(BuildContext context, PaymentReceiptReference receipt) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.finCollectDoneWash, AppColors.surfaceRaised],
          stops: [0, AppDimensions.finCollectGradientStop],
        ),
        borderRadius: BorderRadius.circular(AppDimensions.rtbPanelRadius),
        border: Border.all(color: AppColors.border),
        boxShadow: AppElevation.shadowCard,
      ),
      child: Column(
        children: [
          const CollectDoneSeal(),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              widget.corrected
                  ? l10n.paymentCorrectionCorrectedDone
                  : l10n.finCollectDone,
              textAlign: TextAlign.center,
              style: CollectLook.serif(
                AppColors.financeInk,
                AppDimensions.finCollectDoneTitle,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          CollectDoneReceipt(receipt: receipt, at: widget.payment.at),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: AppRadius.brMd,
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              CollectLook.sum(widget.payment.amounts.entries),
              textAlign: TextAlign.center,
              style: AppTypography.titleLarge.copyWith(
                color: AppColors.bleuArdoise,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (_canPrint)
                CollectButton(
                  label: l10n.finDashPrintTicket,
                  icon: Icons.print_outlined,
                  busy: printing,
                  onPressed: _ticket,
                ),
              CollectButton(
                label: l10n.finDashPrintA4,
                icon: Icons.description_outlined,
                tone: CollectButtonTone.outline,
                onPressed: _a4(receipt, l10n),
              ),
              CollectButton(
                label: l10n.finCollectBackToAccount,
                icon: Icons.arrow_back,
                tone: CollectButtonTone.outline,
                onPressed: widget.onBack,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
