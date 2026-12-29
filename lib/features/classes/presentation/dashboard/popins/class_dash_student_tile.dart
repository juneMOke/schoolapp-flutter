import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un élève d'une fenêtre : photo, NOM POST-NOM Prénom, motif et date s'il
/// est inactif, puis ce que la fenêtre pose à droite.
class ClassDashStudentTile extends StatelessWidget {
  final BoardStudent student;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// Posé sous le nom plutôt qu'à droite (téléphone).
  final Widget? below;

  const ClassDashStudentTile({
    super.key,
    required this.student,
    this.onTap,
    this.trailing,
    this.below,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final suspension = student.suspension;
    final name = AppTypography.finance.copyWith(color: AppColors.financeInk);
    return InkWell(
      onTap: onTap,
      hoverColor: AppColors.rowHoverWarm,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            spacing: AppDimensions.clsDashRowPadV,
            children: [
              PersonAvatar(
                firstName: student.firstName,
                lastName: student.lastName,
                personId: student.id,
                studentPhotoOf: student.id,
                size: AppDimensions.clsDashAvatar,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        style: name,
                        children: [
                          TextSpan(
                            text: PersonNameFormat.family(
                              lastName: student.lastName,
                              surname: student.surname,
                            ),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text:
                                ' ${PersonNameFormat.given(student.firstName)}',
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (suspension != null)
                      Text(
                        ClassDashTexts.suspension(suspension, l10n),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.warningInk,
                        ),
                      ),
                    if (below case final widget?)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: widget,
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// « F » ou « G » ; rien pour un élève dont le sexe n'est pas connu.
class ClassDashGenderBadge extends StatelessWidget {
  final ClassGender gender;

  const ClassDashGenderBadge({super.key, required this.gender});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (letter, name, ink, soft) = switch (gender) {
      ClassGender.female => (
        l10n.clsDashGirlLetter,
        l10n.clsDashGirls,
        AppColors.clsDashGirls,
        AppColors.clsDashGirlsSoft,
      ),
      ClassGender.male => (
        l10n.clsDashBoyLetter,
        l10n.clsDashBoys,
        AppColors.clsDashBoys,
        AppColors.clsDashBoysSoft,
      ),
      ClassGender.other => (null, null, null, null),
    };
    if (letter == null) return const SizedBox.shrink();
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppDimensions.clsDashGenderBadge,
        minHeight: AppDimensions.clsDashGenderBadge,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
      child: Text(
        letter,
        semanticsLabel: name,
        style: AppTypography.labelSmall.copyWith(
          color: ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// La liste encadrée d'une fenêtre. Elle défile dans son cadre quand l'écran
/// est assez haut ; sinon toute la fenêtre défile, sans double défilement.
class ClassDashStudentList extends StatelessWidget {
  final List<BoardStudent> students;
  final String emptyLabel;
  final double maxHeight;
  final Widget Function(BoardStudent student) tile;

  const ClassDashStudentList({
    super.key,
    required this.students,
    required this.emptyLabel,
    required this.tile,
    this.maxHeight = AppDimensions.clsDashListMax,
  });

  @override
  Widget build(BuildContext context) {
    final tall =
        MediaQuery.sizeOf(context).height >= AppDimensions.clsDashListScrollMin;
    final Widget content = students.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(
              emptyLabel,
              textAlign: TextAlign.center,
              style: AppTypography.finance.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          )
        : ListView.separated(
            shrinkWrap: true,
            primary: false,
            padding: EdgeInsets.zero,
            physics: tall ? null : const NeverScrollableScrollPhysics(),
            itemCount: students.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: AppColors.finCollectSwitch),
            itemBuilder: (_, i) => tile(students[i]),
          );
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: tall ? maxHeight : double.infinity,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brLg,
        child: Material(color: AppColors.surface, child: content),
      ),
    );
  }
}
