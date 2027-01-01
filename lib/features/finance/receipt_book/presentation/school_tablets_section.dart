import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_panel.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablet.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/revoke_tablet_dialog.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/school_tablet_row.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/school_tablets_cubit.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/school_tablets_error_state.dart';
import 'package:school_app_flutter/features/finance/receipt_book/presentation/tablet_enrollment_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Tablettes de l'école » (direction) : le registre du carnet de reçus,
/// et la révocation d'une tablette perdue, volée ou remplacée (S1 §1).
/// En ligne : rien n'est gardé sur l'appareil.
class SchoolTabletsSection extends StatelessWidget {
  const SchoolTabletsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FinFeesPanel(
      icon: Icons.tablet_android_outlined,
      title: l10n.schoolTabletsTitle,
      subtitle: l10n.finPrinterRegistryPanelHint,
      child: BlocBuilder<SchoolTabletsCubit, SchoolTabletsState>(
        builder: (context, state) {
          final cubit = context.read<SchoolTabletsCubit>();
          if (state.loading) {
            return EteeloListSkeleton(
              rowCount: 2,
              pillCount: 1,
              showAvatar: false,
              semanticsLabel: l10n.schoolTabletsLoading,
            );
          }
          if (state.failure case final failure?) {
            return SchoolTabletsErrorState(
              failure: failure,
              onRetry: cubit.load,
            );
          }
          if (state.tablets.isEmpty) {
            return EteeloEmptyResult(
              label: l10n.schoolTabletsEmpty,
              description: l10n.schoolTabletsEmptyHint,
              medallionIcon: Icons.tablet_android_outlined,
              minHeight: 0,
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.schoolTabletsHint,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final (i, tablet) in state.tablets.indexed) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                EtRiseIn(
                  key: ValueKey(tablet.id),
                  delay: etCascadeDelay(i),
                  child: EtFlash(
                    flashId: tablet.revokedAt,
                    tone: EtTone.danger,
                    borderRadius: AppRadius.brMd,
                    child: SchoolTabletRow(
                      tablet: tablet,
                      isOwn: tablet.id == state.ownId,
                      revoking: state.revokingId == tablet.id,
                      onRevoke: state.revokingId == null && tablet.isActive
                          ? () => _revoke(context, tablet, state.ownId)
                          : null,
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _revoke(
    BuildContext context,
    SchoolTablet tablet,
    String? ownId,
  ) async {
    final isOwn = tablet.id == ownId;
    final reason = await RevokeTabletDialog.show(context, tablet, isOwn: isOwn);
    if (reason == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final failure = await context.read<SchoolTabletsCubit>().revoke(
      tablet.id,
      reason,
    );
    if (!context.mounted) return;
    if (failure != null) {
      AppSnackBar.showError(context, l10n.schoolTabletRevokeFailed);
      return;
    }
    AppSnackBar.showSuccess(
      context,
      l10n.schoolTabletRevoked(tablet.code, tablet.label),
    );
    // Cette tablette-ci : la section du haut passe aussitôt « révoquée ».
    if (isOwn) {
      try {
        await context.read<TabletEnrollmentCubit>().load();
      } on ProviderNotFoundException {
        // Page sans carnet : rien à rafraîchir.
      }
    }
  }
}
