import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_age.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le numéro, l'avatar, le nom et le matricule.
class RosterIdentity extends StatelessWidget {
  final RosterRow row;
  final String match;

  const RosterIdentity({super.key, required this.row, required this.match});

  @override
  Widget build(BuildContext context) {
    final student = row.student;
    return Row(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppDimensions.clsListNumber,
          ),
          child: Text(
            '${row.number}',
            textAlign: TextAlign.end,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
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
            mainAxisSize: MainAxisSize.min,
            children: [
              StudentName(student: student, match: match),
              Text.rich(
                TextSpan(
                  children: StudentName.marked(
                    student.matricule ??
                        AppLocalizations.of(context)!.clsListUnknown,
                    match,
                  ),
                ),
                style: _small,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final _small = AppTypography.bodySmall.copyWith(color: AppColors.textMuted);

/// Deux lignes : la valeur, puis sa précision.
class RosterPair extends StatelessWidget {
  final String? value;
  final String? detail;

  const RosterPair({super.key, required this.value, this.detail});

  factory RosterPair.birth(
    AppLocalizations l10n,
    BoardStudent student,
    DateTime today,
  ) {
    final birth = student.birthDate;
    final age = StudentAge.at(birth, today);
    return RosterPair(
      value: birth == null ? null : ListsText.day(birth),
      detail: age == null ? null : l10n.clsListAge(age),
    );
  }

  factory RosterPair.guardian(AppLocalizations l10n, BoardStudent student) {
    final guardian = student.guardian;
    return RosterPair(
      value: guardian == null ? null : ListsText.guardian(guardian),
      detail: guardian == null
          ? null
          : [
              ?ListsText.relationship(l10n, guardian),
              ?ListsText.phone(guardian),
            ].join(' · '),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = this.detail ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value ?? AppLocalizations.of(context)!.clsListUnknown,
          style: value == null
              ? _small
              : AppTypography.labelMedium.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w600,
                ),
        ),
        if (detail.isNotEmpty) Text(detail, style: _small),
      ],
    );
  }
}
