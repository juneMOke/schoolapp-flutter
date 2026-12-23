import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/helpers/collect_look.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_buttons.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_confirm_sections.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'écriture a donné : refusée, ou écrite (avec le n° de reçu s'il
/// est déjà connu).
typedef CollectWritten = ({bool ok, String? receiptNumber});

/// « Vérifiez avant d'encaisser » (R9, maquette 20) : frais réglés, espèces à
/// recevoir par devise, à rendre au parent ; « Modifier » ou « Encaisser
/// {montant} ». « Encaisser » écrit ([onCollect]) dans la fenêtre :
/// « Enregistrement… », puis le tampon « Paiement encaissé » tenu (M10).
/// Rend `true` une fois encaissé.
Future<bool> showCollectConfirmDialog(
  BuildContext context, {
  required String studentName,
  required CollectPlan plan,
  CollectCash? cash,
  required Color Function(String feeKey) edgeOf,
  required Future<CollectWritten> Function() onCollect,
  bool correcting = false,
}) async =>
    await showCollectPopin<bool>(
      context,
      _ConfirmDialog(
        studentName: studentName,
        plan: plan,
        cash: cash,
        edgeOf: edgeOf,
        onCollect: onCollect,
        correcting: correcting,
      ),
    ) ??
    false;

class _ConfirmDialog extends StatefulWidget {
  final String studentName;
  final CollectPlan plan;
  final CollectCash? cash;
  final Color Function(String feeKey) edgeOf;
  final Future<CollectWritten> Function() onCollect;
  final bool correcting;

  const _ConfirmDialog({
    required this.studentName,
    required this.plan,
    this.cash,
    required this.edgeOf,
    required this.onCollect,
    required this.correcting,
  });

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  bool _writing = false;
  CollectWritten? _written;

  MoneyBag get _receive => widget.cash?.collected ?? widget.plan.toReceive;
  int get _change => widget.cash == null
      ? widget.plan.changeCdfCents
      : widget.cash!.changeGiven?.amountInCents ?? 0;

  Future<void> _collect() async {
    if (_writing || _written != null) return;
    setState(() => _writing = true);
    final CollectWritten written;
    try {
      written = await widget.onCollect();
    } catch (_) {
      // Une erreur imprévue ne verrouille jamais la popin : elle se ferme et
      // la page garde la saisie. Le cubit, lui, refuse d'écrire deux fois.
      if (mounted) Navigator.of(context).pop(false);
      rethrow;
    }
    if (!mounted) return;
    if (!written.ok) {
      Navigator.of(context).pop(false);
      return;
    }
    setState(() {
      _writing = false;
      _written = written;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = CollectLook.sum(_receive.entries);
    final written = _written;
    final correcting = widget.correcting;
    final locked = _writing || written != null;
    return CollectPopin(
      overtitle: correcting
          ? l10n.paymentCorrectionCorrectEyebrow
          : l10n.finCollectConfirmOvertitle,
      title: correcting
          ? l10n.paymentCorrectionConfirmTitle(total)
          : l10n.finCollectConfirmTitle,
      locked: locked,
      onSubmit: _collect,
      head: [
        Text(
          widget.studentName,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.kubaBannerOnMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          total,
          style: CollectLook.text(
            AppColors.kubaBannerOn,
            weight: FontWeight.w700,
          ).copyWith(fontSize: AppDimensions.finCollectPopinAmount),
        ),
      ],
      body: CollectConfirmSections(
        plan: widget.plan,
        receive: _receive,
        changeCdfCents: _change,
        edgeOf: widget.edgeOf,
        correcting: correcting,
      ),
      overlay: written == null
          ? null
          : EtConfirmOverlay(
              label: correcting
                  ? l10n.paymentCorrectionCorrectedDone
                  : l10n.finCollectDone,
              sub: switch (written.receiptNumber) {
                final n? => l10n.finCollectDoneSub(total, n),
                null => total,
              },
              onDone: () => Navigator.of(context).pop(true),
            ),
      actions: [
        CollectButton(
          label: l10n.finCollectEdit,
          tone: CollectButtonTone.outline,
          onPressed: locked ? null : () => Navigator.of(context).pop(false),
        ),
        CollectButton(
          label: locked
              ? l10n.finDashSaving
              : correcting
              ? l10n.paymentCorrectionSubmit
              : l10n.finCollectSubmitAmount(total),
          icon: Icons.check_circle_outline,
          busy: locked,
          onPressed: _collect,
        ),
      ],
    );
  }
}
