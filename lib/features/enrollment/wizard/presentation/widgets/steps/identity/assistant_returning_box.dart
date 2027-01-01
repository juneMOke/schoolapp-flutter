import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';
import 'package:school_app_flutter/features/enrollment_suspension/presentation/widgets/suspension_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// R5 en tête de l'Identité : l'encadré « déjà un élève de l'école,
/// désactivé » (I5), puis, rattaché, la ligne verte qui le rappelle.
class AssistantReturningBox extends StatelessWidget {
  const AssistantReturningBox({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AssistantCubit, AssistantState>(
        buildWhen: (a, b) => a.returning != b.returning,
        builder: (context, state) {
          final r = state.returning;
          final attached = r.attached;
          final Widget? child = attached != null
              ? _Attached(attachment: attached, failure: r.failure)
              : r.candidate != null
              ? _Candidate(candidate: r.candidate!, returning: r)
              : null;
          if (child == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: child,
          );
        },
      );
}

class _Candidate extends StatelessWidget {
  final ReturningCandidate candidate;
  final AssistantReturning returning;

  const _Candidate({required this.candidate, required this.returning});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AssistantCubit>();
    final d = candidate.deactivation;
    final at = DateTime.tryParse(d.suspendedAt);
    final reason = SuspensionReason.fromWire(d.reason);
    final meta = [
      if (at != null)
        l10n.asstReturningDeactivatedOn(formatLongDay(at.toLocal(), l10n)),
      ?reason?.label(l10n),
      ?d.classroomName,
      if (candidate.path == ReturnPath.reenroll) ?d.academicYearName,
    ].join(' · ');
    final reactivate = candidate.path == ReturnPath.reactivate;
    // Sans `enrollment.suspend`, le serveur refuserait en 403 : on le dit
    // au lieu de proposer le geste (contrat §2.2).
    final allowed =
        !reactivate ||
        PermissionGate.allows(context, const [Perm.enrollmentSuspend]);
    final text = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return EteeloDashedContainer(
      backgroundColor: AppColors.surfaceAlt,
      borderColor: AppColors.border,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.person_remove_outlined,
            size: AppDimensions.asstStepGlyph,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.asstReturningTitle(candidate.displayName),
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  [
                    if (meta.isNotEmpty) '$meta.',
                    allowed
                        ? (reactivate
                              ? l10n.asstReturningReactivateHint
                              : l10n.asstReturningReenrollHint)
                        : l10n.asstReturningNeedsDirection,
                  ].join(' '),
                  style: text,
                ),
                if (returning.failure != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    returning.failure == AttachFailure.notOnTablet
                        ? l10n.asstReturningNotOnTablet
                        : l10n.asstReturningAttachFailed,
                    style: text.copyWith(color: AppColors.error),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (allowed)
                      EteeloButton.primary(
                        label: l10n.asstReturningAttach,
                        icon: Icons.link_rounded,
                        fullWidth: false,
                        isLoading: returning.busy,
                        onPressed: returning.busy
                            ? null
                            : cubit.attachReturning,
                      ),
                    TextButton(
                      onPressed: returning.busy ? null : cubit.dismissReturning,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          0,
                          AppDimensions.minTouchTarget,
                        ),
                      ),
                      child: Text(l10n.asstReturningNotSame),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Attached extends StatelessWidget {
  final AssistantAttachment attachment;
  final AttachFailure? failure;

  const _Attached({required this.attachment, required this.failure});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reactivate = attachment.path == ReturnPath.reactivate;
    final failed = failure != null;
    final tone = failed ? AppColors.error : AppColors.success;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.10),
        borderRadius: AppRadius.brMd,
      ),
      child: Row(
        children: [
          Icon(
            failed ? Icons.error_outline_rounded : Icons.link_rounded,
            size: AppDimensions.asstStepGlyph,
            color: tone,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              [
                failed
                    ? l10n.asstReturningReactivationFailed
                    : reactivate
                    ? l10n.asstReturningAttachedReactivate(
                        attachment.displayName,
                      )
                    : l10n.asstReturningAttachedReenroll(
                        attachment.displayName,
                      ),
                if (!failed && attachment.filesDropped)
                  l10n.asstAttachFilesDropped,
              ].join(' '),
              style: AppTypography.bodySmall.copyWith(color: tone),
            ),
          ),
        ],
      ),
    );
  }
}
