import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/layout/leading_trailing_row.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/helpers/bulletins_format.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_cloture_outcome.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/bulletins_cloture_progress.dart';
import 'package:school_app_flutter/features/bulletins/presentation/widgets/cloture_confirm_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous les cartes : la génération en cours, ou ce qui peut se clôturer avec
/// le bouton (direction), ou la note du compte de saisie ; puis l'issue de la
/// dernière clôture.
class BulletinsCloseBanner extends StatelessWidget {
  final List<BulletinUnite> unites;
  final String? selectedId;
  final int effectif;
  final String classe;

  const BulletinsCloseBanner({
    super.key,
    required this.unites,
    required this.selectedId,
    required this.effectif,
    required this.classe,
  });

  @override
  Widget build(BuildContext context) {
    final canClose = PermissionGate.allowsAccess(
      context,
      kBulletinsClotureAccess,
    );
    final target = unites.aCloturer(selectedId);
    return BlocBuilder<ClotureCubit, ClotureState>(
      builder: (context, cloture) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cloture.busy) ...[
              const SizedBox(height: AppSpacing.md),
              BulletinsClotureProgress(state: cloture),
            ] else if (target != null && canClose) ...[
              const SizedBox(height: AppSpacing.md),
              _banner(context, target),
            ],
            if (!canClose &&
                !cloture.busy &&
                unites.any((u) => !u.scellement.scelle)) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                AppLocalizations.of(context)!.bulletinsClerkNote,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (cloture.status == ClotureStatus.done ||
                cloture.status == ClotureStatus.failure) ...[
              const SizedBox(height: AppSpacing.md),
              BulletinsClotureOutcome(state: cloture, unites: unites),
            ],
          ],
        );
      },
    );
  }

  Widget _banner(BuildContext context, BulletinUnite target) {
    final l10n = AppLocalizations.of(context)!;
    final label = BulletinsFormat.unite(l10n, target);
    final resume = target.scellement == Scellement.partiel;
    final line = resume
        ? l10n.bulletinsResumeLine(label, target.bulletinsScelles, effectif)
        : target.etape
        ? l10n.bulletinsNextLine(label)
        : l10n.bulletinsPeriodNextLine(label);
    final action = resume
        ? l10n.bulletinsResumeAction
        : target.etape
        ? l10n.bulletinsCloseStage(target.numero)
        : l10n.bulletinsClosePeriod(label);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.bulletinNextSoft,
        borderRadius: AppRadius.brLg,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final text = Text(
              line,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.bulletinNextInk,
                fontWeight: FontWeight.w600,
              ),
            );
            Widget button({required bool full}) => EteeloButton.primary(
              label: action,
              icon: Icons.lock_outline,
              fullWidth: full,
              onPressed: () => _confirm(context, target, resume),
            );
            // Sur téléphone, le bouton passe sous la phrase, de toute la
            // largeur : à côté, son libellé s'abrégeait.
            if (constraints.maxWidth < AppBreakpoints.dataTableCardsMax) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  text,
                  const SizedBox(height: AppSpacing.sm),
                  button(full: true),
                ],
              );
            }
            return LeadingTrailingRow(
              gap: AppSpacing.md,
              leading: text,
              trailing: button(full: false),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context,
    BulletinUnite target,
    bool resume,
  ) async {
    final cubit = context.read<ClotureCubit>();
    final classroomId = context.read<BulletinsCubit>().state.classroomId;
    if (classroomId == null) return;
    final confirmed = await showClotureConfirmDialog(
      context,
      unite: target,
      classe: classe,
      effectif: effectif,
      resume: resume,
    );
    if (confirmed != true) return;
    await cubit.cloturer(target.cibleDe(classroomId));
  }
}
