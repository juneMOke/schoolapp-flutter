import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_age.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_env.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où mène la fiche.
enum StudentWay { classroom, distribution, file }

/// La fiche résumée d'un élève. Rend le chemin choisi, ou rien.
class StudentPopin extends StatelessWidget {
  final StudentHit hit;
  final ListsEnv env;

  /// Depuis la recherche, elle mène à la classe ; depuis la classe, on y est.
  final bool fromSearch;

  const StudentPopin({
    super.key,
    required this.hit,
    required this.env,
    required this.fromSearch,
  });

  static Future<StudentWay?> open(
    BuildContext context, {
    required StudentHit hit,
    required ListsEnv env,
    bool fromSearch = false,
  }) => showKubaPopin<StudentWay>(
    context,
    StudentPopin(hit: hit, env: env, fromSearch: fromSearch),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = hit.student;
    final name = ListsText.student(student);
    void go(StudentWay way) => Navigator.of(context).pop(way);
    return KubaPopin(
      overtitle: (hit.classroom?.name ?? l10n.clsListWaiting).toUpperCase(),
      title: name,
      width: AppDimensions.clsListPopinStudent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [_identity(l10n), _facts(l10n)],
      ),
      actions: [
        KubaButton(
          label: l10n.clsListClose,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
        // Le dossier est celui des Inscriptions : à qui les lit.
        if (env.personal && student.enrollmentId != null)
          KubaButton(
            label: l10n.clsListSeeFile,
            icon: Icons.folder_open_outlined,
            tone: KubaButtonTone.outline,
            onPressed: () => go(StudentWay.file),
          ),
        if (hit.classroom == null)
          KubaButton(
            label: l10n.clsListPlaceStudent,
            icon: Icons.arrow_forward,
            onPressed: () => go(StudentWay.distribution),
          )
        else if (fromSearch)
          KubaButton(
            label: l10n.clsListSeeClass,
            icon: Icons.arrow_forward,
            onPressed: () => go(StudentWay.classroom),
          ),
      ],
    );
  }

  Widget _identity(AppLocalizations l10n) {
    final student = hit.student;
    final look = CycleLook.of(hit.cycle.family);
    return Row(
      children: [
        PersonAvatar(
          firstName: student.firstName,
          lastName: student.lastName,
          personId: student.id,
          size: AppDimensions.clsListPopinAvatar,
          studentPhotoOf: student.id,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Wrap(
            spacing: AppSpacing.tight,
            runSpacing: AppSpacing.tight,
            children: [
              ListsPill(
                label: ListsText.cycle(l10n, hit.cycle),
                ink: look.ink,
                fill: look.soft,
                icon: look.icon,
              ),
              if (hit.classroom == null)
                ListsPill(
                  label: l10n.clsListNoClass,
                  ink: AppColors.clsListWaitingInk,
                  fill: AppColors.clsListWaitingSoft,
                ),
              ListsPill.status(
                l10n,
                suspended: student.isSuspended,
                dot: false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _facts(AppLocalizations l10n) {
    final student = hit.student;
    final birth = student.birthDate;
    final age = StudentAge.at(birth, env.today);
    final guardian = student.guardian;
    final facts = [
      _Fact(l10n.clsListFieldMatricule, student.matricule),
      _Fact(l10n.clsListColGender, ListsText.gender(l10n, student.gender)),
      if (env.personal)
        _Fact(
          l10n.clsListFieldBirth,
          birth == null
              ? null
              : [
                  ListsText.longDay(l10n, birth),
                  if (age != null) l10n.clsListAge(age),
                ].join(' · '),
        ),
      _Fact(l10n.clsListLevel, hit.level.name),
      if (env.personal) ...[
        _Fact(
          l10n.clsListColGuardian,
          guardian == null
              ? null
              : [
                  ListsText.guardian(guardian),
                  ?ListsText.relationship(l10n, guardian),
                ].join(' · '),
        ),
        _Fact(l10n.clsListFieldPhone, ListsText.phone(guardian)),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        for (var i = 0; i < facts.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: facts[i]),
                Expanded(
                  child: i + 1 < facts.length
                      ? facts[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  final String label;
  final String? value;

  const _Fact(this.label, this.value);

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brSm,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTypography.labelCaps.copyWith(color: AppColors.textMuted),
          ),
          Text(
            value ?? AppLocalizations.of(context)!.clsListUnknown,
            style: value == null
                ? AppTypography.bodyMedium.copyWith(color: AppColors.textMuted)
                : AppTypography.labelLarge.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
          ),
        ],
      ),
    ),
  );
}
