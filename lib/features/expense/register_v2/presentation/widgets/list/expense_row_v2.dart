import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_done_veil.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_status_visuals.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_type_tag.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_day.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_actions_v2.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_badges.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_scope.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_track.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une dépense (R5) : colonnes dès 760, carte en dessous. Toute la ligne
/// ouvre la fiche.
class ExpenseRowV2 extends StatefulWidget {
  final Expense expense;
  final ExpenseRowScope scope;
  final bool wide;

  const ExpenseRowV2({
    super.key,
    required this.expense,
    required this.scope,
    required this.wide,
  });

  /// Le liseré : or en attente, or clair à viser, rouge signalée, bleu
  /// approuvée ; rien sinon.
  static Color edgeOf(Expense e) {
    if (e.isWithdrawn) return Colors.transparent;
    if (e.isRejected) return AppColors.feeStatusDue;
    return switch ((e.status, e.visaStatus)) {
      (ExpenseStatus.pending, _) => AppColors.orDoux,
      (ExpenseStatus.approved, _) => AppColors.bleuArdoise,
      (ExpenseStatus.paid, ExpenseVisaStatus.pending) =>
        AppColors.depTileToVisa,
      (ExpenseStatus.paid, ExpenseVisaStatus.flagged) => AppColors.feeStatusDue,
      _ => Colors.transparent,
    };
  }

  @override
  State<ExpenseRowV2> createState() => _ExpenseRowV2State();
}

class _ExpenseRowV2State extends State<ExpenseRowV2> {
  bool _hover = false;

  Expense get _e => widget.expense;

  @override
  Widget build(BuildContext context) {
    final flash = widget.scope.flashId == _e.id;
    final done = flash && !MediaQuery.disableAnimationsOf(context)
        ? widget.scope.flashDone
        : null;
    // L'arbre garde sa forme : la ligne ne perd pas son état.
    return Stack(
      fit: StackFit.passthrough,
      children: [
        EteeloRowFlash(
          color: flash ? expenseStatusVisuals(_e.status).color : null,
          trigger: widget.scope.flashTrigger,
          child: Material(
            color: AppColors.surfaceRaised,
            child: InkWell(
              onTap: () => widget.scope.onOpen(_e),
              onHover: (v) => setState(() => _hover = v),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: BorderDirectional(
                    start: BorderSide(
                      color: ExpenseRowV2.edgeOf(_e),
                      width: AppDimensions.depRowEdge,
                    ),
                    bottom: const BorderSide(color: AppColors.border),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: widget.wide ? _columns(context) : _card(context),
                ),
              ),
            ),
          ),
        ),
        if (done != null)
          Positioned.fill(
            child: ExpenseDoneFlash(
              key: ValueKey(widget.scope.flashTrigger),
              gesture: done,
            ),
          ),
      ],
    );
  }

  Widget _columns(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = widget.scope.typeOf(_e);
    final mouse = RendererBinding.instance.mouseTracker.mouseIsConnected;
    return Row(
      children: [
        Expanded(
          flex: AppDimensions.depColExpense,
          child: Row(
            children: [
              ExpenseTypeMedallion(
                type: type,
                size: AppDimensions.depRowMedallion,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _identity(context, maxLines: 1)),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: AppDimensions.depColType,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExpenseTypeTag(type: type, small: true),
              const SizedBox(height: AppSpacing.xs / 2),
              Text(
                expenseFundingLabel(l10n, _e.fundingSource),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: AppDimensions.depColAmount,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FittedBox(fit: BoxFit.scaleDown, child: _amount()),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: AppDimensions.depColCircuit,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExpenseTrack(expense: _e),
              const SizedBox(height: AppSpacing.xs),
              ExpenseRowBadges(expense: _e, scope: widget.scope),
            ],
          ),
        ),
        Expanded(
          flex: AppDimensions.depColActions,
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            // À la souris, les actions s'éclairent au survol ; au doigt,
            // elles sont pleines en permanence.
            child: AnimatedOpacity(
              opacity: mouse && !_hover ? AppDimensions.depRowIdleActions : 1,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMotion.fast,
              child: ExpenseRowActionsV2(expense: _e, scope: widget.scope),
            ),
          ),
        ),
      ],
    );
  }

  Widget _card(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExpenseTypeMedallion(
            type: widget.scope.typeOf(_e),
            size: AppDimensions.depRowMedallion,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: _identity(context, maxLines: 2)),
          const SizedBox(width: AppSpacing.sm),
          _amount(),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ExpenseTrack(expense: _e),
          ExpenseRowBadges(expense: _e, scope: widget.scope),
        ],
      ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: ExpenseRowActionsV2(
          expense: _e,
          scope: widget.scope,
          compact: true,
        ),
      ),
    ],
  );

  bool get _struck =>
      _e.isWithdrawn ||
      _e.status == ExpenseStatus.refused ||
      _e.status == ExpenseStatus.retracted;

  Widget _amount() => Text(
    ExpenseRegisterLabels.amount(_e.amountInCents, _e.currency),
    style: AppTypography.titleSmall.copyWith(
      color: _struck
          ? AppColors.textMutedAa
          : expenseStatusVisuals(_e.status).color,
      fontWeight: FontWeight.w700,
      decoration: _struck ? TextDecoration.lineThrough : null,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

  static Color _slipInk(Expense e) => switch (ExpenseSlipState.of(e)) {
    ExpenseSlipState.toApprove => AppColors.feeStatusPartialInk,
    ExpenseSlipState.toPay => AppColors.bleuArdoise,
    ExpenseSlipState.paid => AppColors.feeStatusPaid,
    ExpenseSlipState.cancelled => AppColors.textMutedAa,
  };

  Widget _identity(BuildContext context, {required int maxLines}) {
    final l10n = AppLocalizations.of(context)!;
    final by = _e.recordedByName;
    final meta = AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _e.title,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.financeInk,
            decoration: _e.isWithdrawn ? TextDecoration.lineThrough : null,
          ),
        ),
        const SizedBox(height: AppSpacing.xs / 2),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: _e.number ?? l10n.expenseNumberPending),
              const TextSpan(text: ' · '),
              TextSpan(
                text: _e.slipNumber ?? l10n.depRegSlipComing,
                style: TextStyle(
                  color: _slipInk(_e),
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (by != null)
                TextSpan(
                  text:
                      ' · ${_e.isDeclaration ? l10n.depRegDeclaredBy(by) : by}',
                ),
              if (_e.supplier case final supplier?)
                TextSpan(text: ' · $supplier'),
              if (widget.scope.messageCounts[_e.id] case final count?
                  when count > 0)
                TextSpan(text: ' · ${l10n.depRowMessages(count)}'),
            ],
          ),
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: meta,
        ),
      ],
    );
  }
}
