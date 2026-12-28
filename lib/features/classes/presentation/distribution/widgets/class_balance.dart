import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_labels.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/helpers/distribution_tones.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/widgets/class_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 14 F 12 G », et l'écart à une répartition égale quand il compte.
class ClassBalance extends StatelessWidget {
  final BoardLevel level;
  final ClassLoad load;

  /// Faux : les autres classes ne se voient pas, l'écart ne dirait rien.
  final bool compare;

  const ClassBalance({
    super.key,
    required this.level,
    required this.load,
    this.compare = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final placed = level.placedLoad;
    Widget count(ClassGender gender, String text) => Text(
      text,
      style: AppTypography.labelMedium.copyWith(
        color: gender.color,
        fontWeight: FontWeight.w700,
      ),
    );
    Widget? gap(ClassGender gender) {
      if (!compare) return null;
      final label = deviationLabel(
        load.of(gender),
        placed.of(gender),
        level.classes.length,
      );
      return label == null
          ? null
          : Tooltip(
              message: l10n.clsRepDeviation(label),
              child: TonedPill(
                text: label,
                ink: AppColors.gestureWarn,
                fill: AppColors.gestureWarnSoft,
              ),
            );
    }

    return Wrap(
      spacing: AppSpacing.tight,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        count(ClassGender.female, l10n.clsRepGirlsShort(load.girls)),
        ?gap(ClassGender.female),
        count(ClassGender.male, l10n.clsRepBoysShort(load.boys)),
        ?gap(ClassGender.male),
        if (load.others > 0)
          count(ClassGender.other, l10n.clsRepOthersShort(load.others)),
      ],
    );
  }
}
