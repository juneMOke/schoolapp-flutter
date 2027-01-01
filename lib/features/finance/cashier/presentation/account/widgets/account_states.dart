import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/primary_button.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le compte en fantôme à l'ouverture (§5, Q4 : ceux du §5).
class AccountLoadingState extends StatelessWidget {
  const AccountLoadingState({super.key});

  @override
  Widget build(BuildContext context) => CashierPanel(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: EteeloListSkeleton(
        rowCount: 8,
        semanticsLabel: AppLocalizations.of(context)!.finBillLoading,
      ),
    ),
  );
}

/// La lecture du compte a échoué. Un élève absent de l'année se dit tel
/// quel, avec le retour à la liste ; une base illisible propose de relire.
class AccountErrorState extends StatelessWidget {
  final Failure? failure;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const AccountErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (failure is NotFoundFailure) {
      return EteeloEmptyResult(
        label: l10n.finBillAccountErrorTitle,
        description: l10n.finBillAccountNotEnrolled,
        fullWidthCard: true,
        accentColor: AppColors.terreCuite,
        primaryAction: PrimaryButton(
          label: l10n.finBillAccountBack,
          icon: Icons.arrow_back,
          onPressed: onBack,
        ),
      );
    }
    return EteeloErrorResult(
      type: EteeloErrorType.server,
      title: l10n.finBillAccountErrorTitle,
      message: l10n.finBillErrorBody,
      primaryAction: PrimaryButton(
        label: l10n.finBillRetry,
        icon: Icons.refresh_rounded,
        onPressed: onRetry,
      ),
    );
  }
}
