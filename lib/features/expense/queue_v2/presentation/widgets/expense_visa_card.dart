import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dashed_line.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_card_edge.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_voucher_image.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_voucher_panel.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_scope.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_visa_card_parts.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_visa_thumb.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_actions_v2.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet_reason.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:dartz/dartz.dart' show Either;

typedef ExpenseVoucherReader =
    Future<Either<Failure, ExpenseVoucherImage?>> Function(Expense expense);

/// Une déclaration (R9) : le bon, qui l'a déclarée et quand, puis Signaler et
/// Viser — ou ce qui a été dit d'elle. On ne vise pas un bon qu'on n'a pas vu.
class ExpenseVisaCard extends StatefulWidget {
  final Expense expense;
  final ExpenseQueueScope scope;

  /// `null` : aucun lecteur de photo sur ce poste.
  final ExpenseVoucherReader? loadVoucher;

  const ExpenseVisaCard({
    super.key,
    required this.expense,
    required this.scope,
    required this.loadVoucher,
  });

  @override
  State<ExpenseVisaCard> createState() => _ExpenseVisaCardState();
}

class _ExpenseVisaCardState extends State<ExpenseVisaCard> {
  ExpenseVoucherLoad _voucher = const ExpenseVoucherLoading();
  bool _broken = false;
  bool _flagging = false;

  Expense get _e => widget.expense;
  ExpenseQueueScope get _scope => widget.scope;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final read = widget.loadVoucher;
    final result = await read?.call(_e);
    if (!mounted) return;
    setState(
      () => _voucher = result == null
          ? const ExpenseVoucherLoaded(null)
          : result.fold(ExpenseVoucherFailed.new, ExpenseVoucherLoaded.new),
    );
  }

  bool get _seen => switch (_voucher) {
    // Un PDF ne se voit pas dans une vignette : il se lit dans la fiche.
    ExpenseVoucherLoaded(:final image?) => !image.isPdf && !_broken,
    _ => false,
  };

  bool get _isPdf => switch (_voucher) {
    ExpenseVoucherLoaded(:final image?) => image.isPdf,
    _ => false,
  };

  bool get _missing => switch (_voucher) {
    ExpenseVoucherLoaded(:final image) => image == null,
    _ => false,
  };

  void _onBroken() {
    if (_broken) return;
    // Signalé pendant la construction de l'image : on attend la fin du cadre.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _broken = true);
    });
  }

  Color get _edge => switch (_e.visaStatus) {
    ExpenseVisaStatus.visaed => AppColors.feeStatusPaid,
    ExpenseVisaStatus.flagged => AppColors.feeStatusDue,
    _ => AppColors.feeStatusPartial,
  };

  @override
  Widget build(BuildContext context) => EtHoverLift(
    borderRadius: AppRadius.brCard,
    builder: (context, _) => CustomPaint(
      foregroundPainter: ExpenseCardEdge(
        color: _edge,
        radius: AppRadius.brCard,
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brCard,
          border: Border.all(
            color: _flagging ? AppColors.feeStatusDueBorder : AppColors.border,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _scope.onOpen(_e),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.gridGap,
                AppSpacing.lg,
                AppSpacing.gridGap,
              ),
              child: _content(context),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _content(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExpenseVisaThumb(
            load: _voucher,
            onTap: () => _scope.onOpen(_e),
            onBroken: _onBroken,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: ExpenseVisaIdentity(
              expense: _e,
              type: _scope.types[_e.typeId],
              missing: _missing,
              note: _scope.notes[_e.id],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          ExpenseVisaAmount(
            expense: _e,
            age: _e.visaStatus == ExpenseVisaStatus.pending
                ? _scope.ageOf(_e)
                : null,
          ),
        ],
      ),
      const ExpenseDashedLine(),
      _footer(context),
      if (_flagging) _reason(context),
    ],
  );

  Widget _footer(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final offline = _scope.online ? null : l10n.depRegNeedsNetwork;
    final open = ExpenseRowButton(
      face: AppDimensions.depRowButton,
      icon: Icons.visibility_outlined,
      color: AppColors.bleuArdoise,
      fill: AppColors.depFilterOn,
      tooltip: l10n.depRegOpen,
      onPressed: () => _scope.onOpen(_e),
    );
    if (_e.visaStatus != ExpenseVisaStatus.pending) {
      return Row(
        children: [
          Expanded(child: ExpenseVisaVerdict(expense: _e)),
          const SizedBox(width: AppSpacing.sm),
          open,
        ],
      );
    }
    final onFlag = _scope.online
        ? () => setState(() => _flagging = !_flagging)
        : null;
    // Toucher un bouton grisé n'ouvre pas la fiche derrière lui.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: LayoutBuilder(
        builder: (context, box) {
          final narrow = box.maxWidth < AppDimensions.depVisaActionsMin;
          return SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (_scope.canDecide) ...[
                  if (narrow)
                    ExpenseRowButton(
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.feeStatusDue,
                      tooltip: offline ?? l10n.expenseGestureFlag,
                      onPressed: onFlag,
                    )
                  else
                    ExpensePillButton.row(
                      ink: AppColors.feeStatusDue,
                      label: l10n.expenseGestureFlag,
                      icon: Icons.warning_amber_rounded,
                      tooltip: offline,
                      onPressed: onFlag,
                    ),
                  ExpensePillButton.row(
                    primary: true,
                    label: l10n.expenseGestureVisa,
                    icon: Icons.approval_outlined,
                    tooltip:
                        offline ??
                        (_seen
                            ? null
                            : _isPdf
                            ? l10n.depValPdfOpen
                            : l10n.depValPhotoWait),
                    onPressed: _scope.online && _seen
                        ? () => _scope.onGesture(_e, ExpenseGesture.visa)
                        : null,
                  ),
                ],
                open,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _reason(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EtRiseIn(
      offset: const Offset(0, AppDimensions.finBillRise),
      duration: AppMotion.emphasis,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md),
        child: ExpenseSheetReason(
          gesture: ExpenseGesture.flag,
          missing: l10n.depValFlagMissing,
          confirm: l10n.depValFlagConfirm,
          initial: _missing ? l10n.depValFlagReceipt : '',
          suggestions: [
            l10n.depValFlagReceipt,
            l10n.depValFlagAmount,
            l10n.depValFlagUnagreed,
            l10n.depValFlagSupplier,
          ],
          onCancel: () => setState(() => _flagging = false),
          onConfirm: (reason) {
            if (!_scope.online) return;
            setState(() => _flagging = false);
            _scope.onGesture(_e, ExpenseGesture.flag, note: reason);
          },
        ),
      ),
    );
  }
}
