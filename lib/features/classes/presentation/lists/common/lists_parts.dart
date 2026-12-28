import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte blanche de l'écran.
class ListsCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const ListsCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brCard,
      border: Border.all(color: AppColors.border),
      boxShadow: AppElevation.shadowCard,
    ),
    child: child,
  );
}

/// Une petite pastille : statut, classe, cycle.
class ListsPill extends StatelessWidget {
  final String label;
  final Color ink;
  final Color fill;
  final IconData? icon;
  final bool dot;

  const ListsPill({
    super.key,
    required this.label,
    required this.ink,
    required this.fill,
    this.icon,
    this.dot = false,
  });

  /// « ● Actif » ou « ● Désactivé ».
  factory ListsPill.status(
    AppLocalizations l10n, {
    required bool suspended,
    bool dot = true,
  }) => suspended
      ? ListsPill(
          label: l10n.clsListSuspendedStatus,
          ink: AppColors.textSecondary,
          fill: AppColors.clsListTrack,
          dot: dot,
        )
      : ListsPill(
          label: l10n.clsListActive,
          ink: AppColors.success,
          fill: AppColors.clsListPrimaireSoft,
          dot: dot,
        );

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.tight,
      children: [
        if (dot)
          Container(
            width: AppSpacing.tight,
            height: AppSpacing.tight,
            decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
          ),
        if (icon case final icon?) Icon(icon, size: AppSpacing.md, color: ink),
        Flexible(
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// ♀ terre cuite, ♂ bleu ; rien quand le sexe n'est pas connu.
class GenderMark extends StatelessWidget {
  final ClassGender gender;

  const GenderMark(this.gender, {super.key});

  @override
  Widget build(BuildContext context) {
    final label = ListsText.gender(AppLocalizations.of(context)!, gender);
    if (label == null) return const SizedBox.shrink();
    final girl = gender == ClassGender.female;
    return Tooltip(
      message: label,
      child: Container(
        width: AppDimensions.clsListGenderMark,
        height: AppDimensions.clsListGenderMark,
        decoration: BoxDecoration(
          color: girl ? AppColors.clsListGirlsSoft : AppColors.bleuArdoiseSoft,
          borderRadius: AppRadius.brSm,
        ),
        child: Icon(
          girl ? Icons.female : Icons.male,
          size: AppDimensions.detailMiniIconSize,
          color: girl ? AppColors.terreCuite : AppColors.bleuArdoise,
          semanticLabel: label,
        ),
      ),
    );
  }
}

/// « **BANZA NTUMBA** Judith », les lettres cherchées surlignées.
class StudentName extends StatelessWidget {
  final BoardStudent student;
  final String match;
  final int maxLines;

  const StudentName({
    super.key,
    required this.student,
    this.match = '',
    this.maxLines = 2,
  });

  @override
  Widget build(BuildContext context) {
    final family = PersonNameFormat.family(
      lastName: student.lastName,
      surname: student.surname,
    );
    final given = PersonNameFormat.given(student.firstName);
    final base = AppTypography.labelLarge.copyWith(
      color: student.isSuspended
          ? AppColors.textSecondary
          : AppColors.financeInk,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          ...marked(
            family,
            match,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          if (family.isNotEmpty && given.isNotEmpty) const TextSpan(text: ' '),
          ...marked(
            given,
            match,
            style: const TextStyle(fontWeight: FontWeight.w400),
          ),
        ],
      ),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }

  static List<TextSpan> marked(String text, String match, {TextStyle? style}) {
    final spans = <TextSpan>[];
    var from = 0;
    for (final (start, end) in StudentSearch.highlights(text, match)) {
      if (start > from) {
        spans.add(TextSpan(text: text.substring(from, start), style: style));
      }
      spans.add(
        TextSpan(
          text: text.substring(start, end),
          style: (style ?? const TextStyle()).copyWith(
            backgroundColor: AppColors.clsListMatch,
          ),
        ),
      );
      from = end;
    }
    if (from < text.length) {
      spans.add(TextSpan(text: text.substring(from), style: style));
    }
    return spans;
  }
}
