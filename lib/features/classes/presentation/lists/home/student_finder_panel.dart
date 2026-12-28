import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste sous le champ : le compte, puis les premiers élèves et leur
/// classe. Le compte est dit aux lecteurs d'écran à chaque frappe (Q12).
class StudentFinderPanel extends StatelessWidget {
  final List<StudentHit> hits;
  final int shown;
  final String text;

  /// La ligne choisie au clavier ; -1 : aucune.
  final int active;
  final bool personal;
  final ValueChanged<StudentHit> onOpen;

  const StudentFinderPanel({
    super.key,
    required this.hits,
    required this.shown,
    required this.text,
    required this.active,
    required this.personal,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (hits.isEmpty) {
      return ListsCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Semantics(
          liveRegion: true,
          child: Text(
            l10n.clsListSearchNone(text),
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      );
    }
    final count = [
      l10n.clsListSearchFound(hits.length),
      if (hits.length > shown) l10n.clsListSearchFirst(shown),
    ].join(' · ');
    return ListsCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            child: Semantics(
              liveRegion: true,
              label: count,
              excludeSemantics: true,
              child: Text(
                count.toUpperCase(),
                style: AppTypography.labelCaps.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
          for (final (i, hit) in hits.take(shown).indexed)
            _HitRow(
              hit: hit,
              text: text,
              active: i == active,
              personal: personal,
              onTap: () => onOpen(hit),
            ),
        ],
      ),
    );
  }
}

class _HitRow extends StatelessWidget {
  final StudentHit hit;
  final String text;
  final bool active;
  final bool personal;
  final VoidCallback onTap;

  const _HitRow({
    required this.hit,
    required this.text,
    required this.active,
    required this.personal,
    required this.onTap,
  });

  /// Trouvé par son téléphone, l'élève le montre : sinon rien ne dirait
  /// pourquoi il est là.
  String? get _phone {
    if (!personal) return null;
    final byName = StudentSearch.matches(hit.student, text, withPhone: false);
    return byName ? null : ListsText.phone(hit.student.guardian);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final student = hit.student;
    final look = CycleLook.of(hit.cycle.family);
    final phone = _phone;
    if (active) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Scrollable.ensureVisible(
            context,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          );
        }
      });
    }
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? AppColors.rowHoverWarm : AppColors.surfaceRaised,
        child: InkWell(
          onTap: onTap,
          hoverColor: AppColors.rowHoverWarm,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                PersonAvatar(
                  firstName: student.firstName,
                  lastName: student.lastName,
                  personId: student.id,
                  size: AppDimensions.clsListFinderAvatar,
                  studentPhotoOf: student.id,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StudentName(student: student, match: text),
                      Text.rich(
                        TextSpan(
                          children: [
                            ...StudentName.marked(
                              student.matricule ?? l10n.clsListUnknown,
                              text,
                            ),
                            if (phone != null) TextSpan(text: ' · $phone'),
                          ],
                        ),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: hit.classroom == null
                        ? ListsPill(
                            label: l10n.clsListNoClass,
                            ink: AppColors.clsListWaitingInk,
                            fill: AppColors.clsListWaitingSoft,
                          )
                        : ListsPill(
                            label: hit.classroom!.name,
                            ink: look.ink,
                            fill: look.soft,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
