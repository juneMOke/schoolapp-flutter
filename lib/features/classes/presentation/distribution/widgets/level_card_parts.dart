import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';

/// Une classe : sa lettre, sa barre filles / garçons, son effectif.
class LevelClassLine extends StatelessWidget {
  final BoardClass classroom;
  final Color tone;

  const LevelClassLine(this.classroom, this.tone, {super.key});

  @override
  Widget build(BuildContext context) {
    final load = classroom.load;
    final bold = AppTypography.labelMedium.copyWith(
      fontWeight: FontWeight.w700,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.clsRepBarLetterWidth,
            ),
            child: Text(
              classroom.letter,
              semanticsLabel: classroom.name,
              style: bold.copyWith(color: tone),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ClassSplitBar(load, height: AppDimensions.clsRepBarThin),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.clsRepBarTotalWidth,
            ),
            child: Text(
              '${load.total}',
              textAlign: TextAlign.end,
              style: bold.copyWith(color: AppColors.financeInk),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cinq visages qui se chevauchent, et combien attendent.
class WaitingFaces extends StatelessWidget {
  static const _shown = 5;

  final List<BoardStudent> students;
  final String label;

  const WaitingFaces({super.key, required this.students, required this.label});

  @override
  Widget build(BuildContext context) {
    final faces = students.take(_shown).toList(growable: false);
    const ring = AppSpacing.xs / 2;
    const size = AppDimensions.clsRepAvatarSmall;
    return Row(
      children: [
        ExcludeSemantics(
          child: SizedBox(
            width:
                size +
                2 * ring +
                AppDimensions.clsRepAvatarStep *
                    (faces.isEmpty ? 0 : faces.length - 1),
            height: size + 2 * ring,
            child: Stack(
              children: [
                for (final (i, s) in faces.indexed)
                  PositionedDirectional(
                    start: AppDimensions.clsRepAvatarStep * i,
                    child: Container(
                      padding: const EdgeInsets.all(ring),
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceRaised,
                        shape: BoxShape.circle,
                      ),
                      child: PersonAvatar(
                        firstName: s.firstName,
                        lastName: s.lastName,
                        personId: s.id,
                        size: size,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.terreCuite,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
