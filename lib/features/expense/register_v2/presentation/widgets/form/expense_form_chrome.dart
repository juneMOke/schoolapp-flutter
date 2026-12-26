import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_dialog_dark_header.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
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
    return EteeloDialogDarkHeader(
      colors: declaring
          ? const [AppColors.terreCuiteDark, AppColors.terreCuite]
          : null,
      eyebrow: resending
          ? l10n.depFormResend
          : edit
          ? l10n.depFormEdit
          : l10n.depFormNew,
      uppercaseEyebrow: false,
      title: edit
          ? seed.title
          : declaring
          ? l10n.depFormDeclareTitle
          : l10n.depFormRequestTitle,
      titleMaxLines: 3,
      onClose: () => Navigator.of(context).pop(),
      bottom: Text(
        edit
            ? l10n.expenseFormEditSubtitle(
                seed.number ?? l10n.expenseNumberPending,
              )
            : declaring
            ? l10n.depFormDeclareHint
            : l10n.depFormRequestHint,
        style: AppTypography.bodySmall.copyWith(
          color: AppColors.textOnDark.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

/// Le pied : annuler, ou envoyer sous le nom de ce qu'on fait.
class ExpenseFormFooter extends StatelessWidget {
  final bool edit;
  final bool declaring;
  final bool resending;
  final VoidCallback? onSubmit;

  const ExpenseFormFooter({
    super.key,
    required this.edit,
    required this.declaring,
    required this.resending,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            EteeloButton.ghost(
              label: l10n.expenseFormCancel,
              onPressed: () => Navigator.of(context).maybePop(),
              fullWidth: false,
            ),
            EteeloButton.primary(
              label: resending
                  ? l10n.depFormResendSubmit
                  : edit
                  ? l10n.expenseFormSaveEdit
                  : declaring
                  ? l10n.depFormDeclare
                  : l10n.depFormSubmit,
              icon: edit && !resending ? Icons.check : Icons.send_outlined,
              onPressed: onSubmit,
              fullWidth: false,
            ),
          ],
        ),
      ),
    );
  }
}
