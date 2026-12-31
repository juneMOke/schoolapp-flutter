import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/book/payroll_book_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_links.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/manual_arrears/payroll_manual_arrear_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/manual_arrears/payroll_manual_arrears_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_list_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_section_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Où en est un arriéré créé à la main, pour le filtre du bloc.
enum PayrollManualStage {
  all,
  toDecide,
  due,
  closed;

  bool keeps(ManualArrear arrear) => this == all || this == of(arrear);

  /// Une déclaration à vérifier attend la direction, même déjà due.
  static PayrollManualStage of(ManualArrear arrear) {
    final waits =
        arrear.isDeclaration &&
        (arrear.reviewStatus == PayrollReviewStatus.toReview ||
            arrear.reviewStatus == PayrollReviewStatus.flagged);
    return switch (arrear.status) {
      ManualArrearStatus.submitted || null => toDecide,
      ManualArrearStatus.approved => waits ? toDecide : due,
      ManualArrearStatus.settled => waits ? toDecide : closed,
      _ => closed,
    };
  }
}

/// Le bloc « Arriérés créés à la main », de toute l'école ou d'un agent.
class PayrollManualArrearsCard extends StatefulWidget {
  final PayrollPaymentContext payments;

  /// Le dossier d'un agent : ses arriérés seulement, et « Créer un arriéré »
  /// l'a déjà choisi. `null` : toute l'école.
  final String? staffMemberId;

  const PayrollManualArrearsCard({
    super.key,
    required this.payments,
    this.staffMemberId,
  });

  @override
  State<PayrollManualArrearsCard> createState() =>
      _PayrollManualArrearsCardState();
}

class _PayrollManualArrearsCardState extends State<PayrollManualArrearsCard> {
  PayrollManualStage _stage = PayrollManualStage.all;
  PayrollRowFlash? _flash;

  List<ManualArrear> get _arrears {
    final wanted = widget.staffMemberId?.toLowerCase();
    return [
      for (final arrear in widget.payments.ledger.book.manualArrears)
        if (!arrear.isDeleted &&
            (wanted == null ||
                arrear.staffMemberIds.any((id) => id.toLowerCase() == wanted)))
          arrear,
    ];
  }

  Future<void> _open(ManualArrear arrear) async {
    final done = await showKubaPopin<Color>(
      context,
      BlocProvider.value(
        value: context.read<PayrollBookCubit>(),
        child: PayrollManualArrearDialog(
          arrearId: arrear.id,
          payments: widget.payments,
        ),
      ),
    );
    if (done == null || !mounted) return;
    setState(() => _flash = PayrollRowFlash(arrear.id, done));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final own = widget.staffMemberId;
    final rights = widget.payments.rights;
    final all = _arrears;
    final shown = [
      for (final arrear in all)
        if (_stage.keeps(arrear)) arrear,
    ];
    return PayrollSectionCard(
      icon: Icons.history_rounded,
      tone: AppColors.finDashMm,
      title: l10n.payrollManualTitle,
      subtitle: own == null
          ? l10n.payrollManualSubtitle
          : l10n.payrollManualSubtitleAgent,
      // Dans la page des Arriérés, le bandeau porte déjà ce bouton.
      trailing: own == null || !(rights.canWrite || rights.canDeclare)
          ? null
          : KubaButton(
              label: l10n.payrollDebtCreate,
              icon: Icons.add,
              height: AppDimensions.minTouchTarget,
              onPressed: () => PayrollLinks.go(
                context,
                PayrollLinks.createArrear(staffMemberId: own),
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (all.isEmpty)
            _note(
              own == null
                  ? l10n.payrollManualEmpty
                  : l10n.payrollManualEmptyAgent,
            )
          else ...[
            if (own == null) _stages(l10n, all),
            if (shown.isEmpty) ...[
              _note(l10n.payrollDebtNoMatch),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: EteeloButton.secondary(
                  label: l10n.payrollShowAll,
                  onPressed: () =>
                      setState(() => _stage = PayrollManualStage.all),
                  fullWidth: false,
                ),
              ),
            ] else
              PayrollManualArrearsTable(
                arrears: shown,
                snapshot: widget.payments.ledger.snapshot,
                question: _stage,
                flash: _flash,
                onOpen: _open,
              ),
          ],
        ],
      ),
    );
  }

  Widget _note(String text) => Text(
    text,
    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
  );

  Widget _stages(AppLocalizations l10n, List<ManualArrear> all) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: HrSegments<PayrollManualStage>(
      semanticsLabel: l10n.payrollManualFilter,
      selected: _stage,
      onSelected: (stage) => setState(() => _stage = stage),
      options: [
        for (final (stage, label, dot) in [
          (PayrollManualStage.all, l10n.payrollFilterAll, null),
          (
            PayrollManualStage.toDecide,
            l10n.payrollManualStageDecide,
            AppColors.gestureWarn,
          ),
          (PayrollManualStage.due, l10n.payrollManualStageDue, AppColors.error),
          (
            PayrollManualStage.closed,
            l10n.payrollManualStageClosed,
            AppColors.gestureOk,
          ),
        ])
          (
            value: stage,
            label: label,
            dot: dot,
            count: all.where(stage.keeps).length,
          ),
      ],
    ),
  );
}
