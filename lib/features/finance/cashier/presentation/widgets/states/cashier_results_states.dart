import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/core/components/buttons/primary_button.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/widgets/common/cashier_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le fantôme de la liste au premier chargement (§5).
class CashierLoadingState extends StatelessWidget {
  const CashierLoadingState({super.key});

  @override
  Widget build(BuildContext context) => CashierPanel(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: EteeloListSkeleton(
        rowCount: 6,
        semanticsLabel: AppLocalizations.of(context)!.finBillLoading,
      ),
    ),
  );
}

/// « Aucun élève ne correspond » (R1) ; dans une classe ou un cycle, « Personne
/// de ce nom ici. Cherchez dans toute l'école ? » et le bouton qui le fait.
class CashierEmptyState extends StatelessWidget {
  final VoidCallback? onSearchSchool;

  const CashierEmptyState({super.key, this.onSearchSchool});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final widen = onSearchSchool;
    return EteeloEmptyResult(
      label: l10n.finBillEmptyTitle,
      description: widen == null
          ? l10n.finBillEmptyHint
          : l10n.finBillEmptyInScope,
      fullWidthCard: true,
      accentColor: AppColors.terreCuite,
      primaryAction: widen == null
          ? null
          : PrimaryButton(
              label: l10n.finBillSearchWholeSchool,
              icon: Icons.travel_explore_outlined,
              onPressed: widen,
            ),
    );
  }
}

/// L'état vide dans son panneau, sous « 0 élève » (maquette 14).
class CashierEmptyPanel extends StatelessWidget {
  final VoidCallback? onSearchSchool;

  const CashierEmptyPanel({super.key, this.onSearchSchool});

  @override
  Widget build(BuildContext context) => CashierPanel(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EteeloSectionHead(
            compact: true,
            icon: Icons.groups_outlined,
            tone: AppColors.terreCuite,
            soft: AppColors.rowHoverWarm,
            title: AppLocalizations.of(context)!.finBillStudents(0),
          ),
          CashierEmptyState(onSearchSchool: onSearchSchool),
        ],
      ),
    ),
  );
}

/// La lecture locale a échoué (§5) : la base de la tablette, jamais le
/// réseau ; « Réessayer » relit.
class CashierErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const CashierErrorState({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloErrorResult(
      type: EteeloErrorType.server,
      title: l10n.finBillErrorTitle,
      message: l10n.finBillErrorBody,
      primaryAction: PrimaryButton(
        label: l10n.finBillRetry,
        icon: Icons.refresh_rounded,
        onPressed: onRetry,
      ),
    );
  }
}
