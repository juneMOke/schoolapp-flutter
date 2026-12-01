import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_source.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_intent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_origin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// R19 — un élève qui revient ne devient jamais un deuxième élève :
/// - désactivé **cette année** : son dossier s'ouvre, la réactivation y est
///   offerte (matricule, historique, notes et paiements conservés) ;
/// - de **l'an dernier**, pas réinscrit : il revient par la réinscription
///   (décision du 2026-11-30).
///
/// Chaque geste ferme la popin (« corriger », l'inscription nouvelle ne part
/// pas) puis ouvre la bonne porte.
abstract final class EnrollmentReturnHints {
  static List<Widget> of(
    BuildContext context,
    EnrollmentDuplicateCandidate candidate,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final text = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final suspendedAt = candidate.suspendedAt;
    if (suspendedAt != null && candidate.enrollmentId != null) {
      final classroom = candidate.classroomName;
      return [
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.returnDeactivatedLine(
            formatLongDay(suspendedAt, l10n),
            classroom == null ? '' : l10n.returnDeactivatedClassroom(classroom),
          ),
          style: text,
        ),
        _Go(
          label: l10n.returnOpenRecord,
          intent: EnrollmentDetailIntent(
            origin: EnrollmentDetailOrigin.firstRegistration,
            enrollmentId: candidate.enrollmentId!,
            studentId: candidate.studentId,
          ),
        ),
      ];
    }
    if (candidate.source == EnrollmentDuplicateSource.previousYearCohort) {
      return [
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.returnFormerStudentLine, style: text),
        _Go(
          label: l10n.returnOpenReenrollment,
          intent: EnrollmentDetailIntent.reRegistration(
            enrollmentId: '',
            studentId: candidate.studentId,
          ),
        ),
      ];
    }
    return const [];
  }
}

class _Go extends StatelessWidget {
  final String label;
  final EnrollmentDetailIntent intent;

  const _Go({required this.label, required this.intent});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
      label: Text(label),
      onPressed: () {
        final router = GoRouter.of(context);
        Navigator.of(context).pop(false);
        router.go(intent.toLocation(), extra: intent);
      },
    ),
  );
}
