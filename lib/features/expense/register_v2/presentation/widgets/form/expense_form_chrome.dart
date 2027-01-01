import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dialog_header.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_seed.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le haut du formulaire : ce qu'on fait, et sur quelle dépense.
class ExpenseFormHeader extends StatelessWidget {
  final ExpenseFormSeed seed;
  final bool declaring;
  final bool resending;

  const ExpenseFormHeader({
    super.key,
    required this.seed,
    required this.declaring,
    required this.resending,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final edit = seed.isEdit;
    return ExpenseDialogHeader(
      glow: declaring ? AppColors.terreCuite : null,
      eyebrow: resending
          ? l10n.depFormResend
          : edit
          ? l10n.depFormEdit
          : l10n.depFormNew,
      title: edit
          ? seed.title
          : declaring
          ? l10n.depFormDeclareTitle
          : l10n.depFormRequestTitle,
      onClose: () => Navigator.of(context).pop(),
      hint: edit
          ? l10n.expenseFormEditSubtitle(
              seed.number ?? l10n.expenseNumberPending,
            )
          : declaring
          ? l10n.depFormDeclareHint
          : l10n.depFormRequestHint,
    );
  }
}

/// Le pied : annuler, ou envoyer sous le nom de ce qu'on fait.
abstract final class ExpenseFormFooter {
  static List<Widget> actions(
    BuildContext context, {
    required bool edit,
    required bool declaring,
    required bool resending,
    required VoidCallback? onSubmit,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return [
      ExpenseDialogCancel(onPressed: () => Navigator.of(context).maybePop()),
      ExpensePillButton.dialog(
        label: resending
            ? l10n.depFormResendSubmit
            : edit
            ? l10n.expenseFormSaveEdit
            : declaring
            ? l10n.depFormDeclare
            : l10n.depFormSubmit,
        icon: edit && !resending
            ? Icons.check
            : declaring
            ? Icons.receipt_long_outlined
            : Icons.send_outlined,
        primary: true,
        height: AppDimensions.minTouchTarget,
        onPressed: onSubmit,
      ),
    ];
  }
}
