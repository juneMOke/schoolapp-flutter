import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_level.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_source.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_duplicate_port.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_compare.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_correction.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/identity/duplicates/assistant_duplicate_decision.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un élève retrouvé (R5) : en-tête toujours visible, puis la comparaison
/// « Dossier existant / Votre saisie » et ses gestes une fois déplié (R6).
class AssistantDuplicateCard extends StatefulWidget {
  final EnrollmentDuplicateCandidate candidate;
  final AssistantIdentity typed;
  final bool initiallyOpen;
  final ValueChanged<DuplicateDecision> onDecide;
  final AssistantDuplicateCorrect onCorrect;

  const AssistantDuplicateCard({
    super.key,
    required this.candidate,
    required this.typed,
    required this.initiallyOpen,
    required this.onDecide,
    required this.onCorrect,
  });

  @override
  State<AssistantDuplicateCard> createState() => _AssistantDuplicateCardState();
}

class _AssistantDuplicateCardState extends State<AssistantDuplicateCard> {
  late bool _open = widget.initiallyOpen;
  bool _correcting = false;
  late EnrollmentDuplicateCandidate _shown = widget.candidate;

  EnrollmentDuplicateCandidate get c => _shown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(l10n),
          AnimatedSize(
            duration: reduce ? Duration.zero : AppMotion.standard,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: _correcting
                        ? AssistantDuplicateCorrection(
                            candidate: c,
                            onCancel: () => setState(() => _correcting = false),
                            onSave: (identity) async {
                              final ok = await widget.onCorrect(c, identity);
                              if (!mounted || !ok) return ok;
                              setState(() {
                                _correcting = false;
                                _shown = EnrollmentDuplicateCandidate(
                                  studentId: c.studentId,
                                  enrollmentId: c.enrollmentId,
                                  identity: assistantTypedIdentity(identity),
                                  source: c.source,
                                  level: c.level,
                                  suspendedAt: c.suspendedAt,
                                  classroomName: c.classroomName,
                                  details: c.details,
                                );
                              });
                              return ok;
                            },
                          )
                        : _compare(l10n),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _header(AppLocalizations l10n) {
    final id = c.identity;
    final details = c.details;
    final status = switch (c) {
      _ when c.source == EnrollmentDuplicateSource.previousYearCohort =>
        l10n.asstDupStatusLastYear,
      _ when c.suspendedAt != null => l10n.asstDupStatusSuspended,
      _ when details?.isDraft ?? false => l10n.asstDupStatusDraft,
      _ => l10n.asstDupStatusEnrolled,
    };
    final level = details?.levelName;
    final match = switch (c.level) {
      EnrollmentDuplicateLevel.certain => l10n.asstDupMatchCertain,
      EnrollmentDuplicateLevel.probable => l10n.asstDupMatchProbable,
      EnrollmentDuplicateLevel.possible => l10n.asstDupMatchPossible,
    };
    final initials = [id.lastName, id.firstName]
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase())
        .join();
    return InkWell(
      onTap: () => setState(() => _open = !_open),
      borderRadius: AppRadius.brLg,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: AppDimensions.asstSectionTile / 2,
              backgroundColor: AppColors.bleuArdoise,
              child: Text(
                initials,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.textOnDark,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AssistantDuplicateCompare.nameOf(
                      id.lastName,
                      id.surname,
                      id.firstName,
                    ),
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Wrap(
                    spacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children:
                        [
                              ?details?.matriculationNumber,
                              level == null ? status : '$status · $level',
                              match,
                            ]
                            .map(
                              (t) => Text(
                                t,
                                style: AssistantDuplicateCompare.meta,
                              ),
                            )
                            .toList(),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: () => setState(() => _open = !_open),
              iconAlignment: IconAlignment.end,
              icon: Icon(
                _open
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
              ),
              label: Text(_open ? l10n.asstDupHide : l10n.asstDupShow),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compare(AppLocalizations l10n) {
    final d = c.details;
    final enrollmentId = c.enrollmentId;
    final enrolled =
        c.source == EnrollmentDuplicateSource.currentYearDossier &&
        enrollmentId != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AssistantDuplicateCompare(candidate: c, typed: widget.typed),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (enrolled && !(d?.isDraft ?? false) && c.suspendedAt == null)
              EteeloButton.secondary(
                label: l10n.asstDupCorrect,
                icon: Icons.edit_outlined,
                fullWidth: false,
                onPressed: () => setState(() => _correcting = true),
              ),
            EteeloButton.primary(
              label: switch (c) {
                _ when !enrolled => l10n.asstDupAttach,
                _ when c.suspendedAt != null => l10n.asstDupAttach,
                _ when d?.isDraft ?? false => l10n.asstDupResume,
                _ => l10n.asstDupOpen,
              },
              icon: Icons.description_outlined,
              fullWidth: false,
              onPressed: () => widget.onDecide(DuplicateDecision.itsThem(c)),
            ),
          ],
        ),
      ],
    );
  }
}
