import 'package:school_app_flutter/features/enrollment/presentation/widgets/dossier_review_badge.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/re_registration/reenrollment_badges.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dossier_incomplete_note.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_chip.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_result_card.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart'
    as core_avatar;
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/status/status_badge.dart';
import 'package:school_app_flutter/core/components/status/sync_state_icon.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_status.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_summary.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_status_badge.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/results/enrollment_suspension_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class EnrollmentResultCard extends StatelessWidget {
  final EnrollmentSummary enrollment;
  final VoidCallback onTap;

  const EnrollmentResultCard({
    super.key,
    required this.enrollment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = EnrollmentStatus.fromString(enrollment.status);
    final isReEnrollment = enrollment.isReEnrollment;
    // PRE n'a que 2 pastilles (En cours / Pré-inscrit) — pas de 3e état
    // "candidat non engagé" comme RE : un candidat brut affiche déjà « En
    // cours » comme un dossier fraîchement seedé. Testé AVANT `isReCandidate`
    // : ce dernier (`enrollmentId.isEmpty`) est type-agnostique et classerait
    // sinon à tort un candidat PRE brut comme « À réinscrire ».
    final isPreEnrollment = enrollment.isPreEnrollment;
    // Candidat du vivier N-1 pas encore réinscrit → « À réinscrire » plutôt que
    // le statut brut PENDING (« En attente »), scopé à la page Réinscriptions.
    final isReCandidate = enrollment.isReenrollmentCandidate;
    // R33 : Nom · Post-nom · Prénom, comme le tableau (la carte omettait le
    // post-nom).
    final fullName = PersonNameFormat.full(
      lastName: enrollment.student.lastName,
      surname: enrollment.student.surname,
      firstName: enrollment.student.firstName,
    );
    final familyName = PersonNameFormat.full(
      lastName: enrollment.student.lastName,
      surname: enrollment.student.surname,
    );
    // Pastille : un dossier RE distingue « En cours » (brouillon local pas
    // encore finalisé) de « Réinscrit » (finalisé/synchronisé) — axe
    // syncState, indépendant du statut métier ; PRE lit directement le statut
    // métier (IN_PROGRESS/COMPLETED, écrit explicitement à la finalisation) ;
    // « À réinscrire » pour un candidat RE ; sinon statut métier générique.
    final pillLabel = isReEnrollment
        ? (enrollment.isLocalDraft
              ? l10n.enrollmentStatusInProgress
              : l10n.enrollmentReRegisteredBadge)
        : isPreEnrollment
        ? (status == EnrollmentStatus.completed
              ? l10n.enrollmentStatusPreRegistered
              : l10n.enrollmentStatusInProgress)
        : isReCandidate
        ? l10n.enrollmentReenrollmentCandidateBadge
        : _statusLabel(status, l10n);

    return EteeloResultCard(
      onTap: onTap,
      accentColor: isReEnrollment
          ? AppColors.enrollmentStatsRe
          : _statusColor(status),
      semanticLabel: l10n.enrollmentResultCardOpenLabel(fullName, pillLabel),
      avatar: core_avatar.PersonAvatar(
        firstName: enrollment.student.firstName,
        lastName: enrollment.student.lastName,
        personId: enrollment.student.id,
        studentPhotoOf: enrollment.student.id,
        size: core_avatar.AvatarSize.lg,
        variant: _avatarVariantForStatus(status),
      ),
      title: Text(
        familyName,
        style: AppTypography.titleSmall.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: Text(
          enrollment.student.firstName,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      statusPill: _withSyncIcon(
        enrollment,
        isReEnrollment
            ? StatusBadge.enrollmentReEnrollment(
                label: pillLabel,
                style: StatusBadgeStyle.filled,
              )
            : isPreEnrollment
            ? (status == EnrollmentStatus.completed
                  ? StatusBadge.enrollmentCompleted(
                      label: pillLabel,
                      style: StatusBadgeStyle.filled,
                    )
                  : StatusBadge.enrollmentInProgress(
                      label: pillLabel,
                      style: StatusBadgeStyle.filled,
                    ))
            : isReCandidate
            ? StatusBadge.enrollmentPending(
                label: l10n.enrollmentReenrollmentCandidateBadge,
                style: StatusBadgeStyle.filled,
              )
            : EnrollmentStatusBadge(
                status: status,
                style: StatusBadgeStyle.filled,
              ),
      ),
      chips: [
        if (enrollment.isSuspended)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: EnrollmentSuspensionMarks.badge(
              enrollment,
              l10n,
              size: StatusBadgeSize.small,
            ),
          ),
        // Brouillon local repris depuis le listing : badge « Brouillon » borné
        // (le Wrap des chips impose des contraintes non bornées → le `Flexible`
        // interne du badge casserait sinon).
        if (enrollment.isLocalDraft)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: StatusBadge.draft(
              label: l10n.enrollmentDraftBadge,
              size: StatusBadgeSize.small,
            ),
          ),
        if (enrollment.reenrollment case final info?) ...[
          if (info.batchStatus != null && enrollment.enrollmentId.isEmpty)
            ReenrollmentBatchBadge(info: info),
          if (info.adjourned && enrollment.enrollmentId.isEmpty)
            const AdjournedBadge(),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: ArrearsBadge(info: info),
          ),
        ],
        if (enrollment.reviewNote.isNotEmpty)
          DossierReviewBadge(items: enrollment.reviewNote),
        // R3 : « À compléter », les manques au survol.
        if (enrollment.isIncomplete && !enrollment.isSuspended)
          Tooltip(
            message: l10n.dossierMissingList(
              DossierGapLabels.join(l10n, enrollment.dossierGaps),
            ),
            child: const DossierIncompletePill(compact: true),
          ),
        if (enrollment.classroomName != null)
          EteeloChip(
            icon: Icons.meeting_room_outlined,
            label: enrollment.classroomName!,
          ),
        EteeloChip(
          icon: Icons.cake_outlined,
          label: _formatDate(enrollment.student.dateOfBirth),
        ),
      ],
    );
  }

  /// Accole le picto d'état de synchro à la pastille de statut métier — même
  /// grammaire que la vue tableau (statut métier d'abord, axe synchro ensuite).
  /// Renvoie la pastille telle quelle quand la ligne n'a pas d'axe synchro
  /// (brouillon, candidat du vivier) : pas de `Row` ni d'espacement inutiles.
  Widget _withSyncIcon(EnrollmentSummary enrollment, Widget pill) {
    if (!SyncStateIcon.isVisible(enrollment.syncState)) return pill;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: pill),
        const SizedBox(width: AppSpacing.xs),
        SyncStateIcon(state: enrollment.syncState),
      ],
    );
  }

  core_avatar.AvatarVariant _avatarVariantForStatus(EnrollmentStatus status) {
    return switch (status) {
      EnrollmentStatus.completed ||
      EnrollmentStatus.validated => core_avatar.AvatarVariant.solid,
      _ => core_avatar.AvatarVariant.outlined,
    };
  }

  Color _statusColor(EnrollmentStatus status) {
    return switch (status) {
      EnrollmentStatus.preRegistered => AppColors.warning,
      EnrollmentStatus.inProgress => AppColors.bleuArdoise,
      EnrollmentStatus.adminCompleted => AppColors.info,
      EnrollmentStatus.financialCompleted => AppColors.orDoux,
      EnrollmentStatus.completed ||
      EnrollmentStatus.validated => AppColors.success,
      EnrollmentStatus.cancelled ||
      EnrollmentStatus.pending => AppColors.textMuted,
      EnrollmentStatus.rejected => AppColors.error,
    };
  }

  String _statusLabel(EnrollmentStatus status, AppLocalizations l10n) {
    return switch (status) {
      EnrollmentStatus.preRegistered => l10n.enrollmentStatusPreRegistered,
      EnrollmentStatus.inProgress => l10n.enrollmentStatusInProgress,
      EnrollmentStatus.adminCompleted => l10n.enrollmentStatusAdminCompleted,
      EnrollmentStatus.financialCompleted =>
        l10n.enrollmentStatusFinancialCompleted,
      EnrollmentStatus.completed => l10n.enrollmentStatusCompleted,
      EnrollmentStatus.cancelled => l10n.enrollmentStatusCancelled,
      EnrollmentStatus.validated => l10n.enrollmentStatusValidated,
      EnrollmentStatus.rejected => l10n.enrollmentStatusRejected,
      EnrollmentStatus.pending => l10n.statusPending,
    };
  }

  String _formatDate(String raw) {
    final parts = raw.split('-');
    if (parts.length == 3) {
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    }
    return raw;
  }
}
