import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La colonne des élèves de la carte de chaleur : le rang et le nom.
class ClassHeatNames extends StatelessWidget {
  final List<ClassResultsStudent> rows;
  final ValueListenable<(int, int)?> hover;
  final double rowHeight;
  final double headHeight;

  /// Nom et prénom seulement (téléphone).
  final bool short;
  final ValueChanged<String> onStudent;

  const ClassHeatNames({
    super.key,
    required this.rows,
    required this.hover,
    required this.rowHeight,
    required this.headHeight,
    required this.short,
    required this.onStudent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.labelMedium.copyWith(
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: headHeight,
          color: AppColors.terreCuite,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.rclColStudent,
            style: style.copyWith(
              color: AppColors.surfaceRaised,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final (i, s) in rows.indexed)
          ValueListenableBuilder<(int, int)?>(
            valueListenable: hover,
            builder: (context, at, child) => Material(
              color: at?.$1 == i
                  ? AppColors.rcvHeatBand
                  : AppColors.surfaceRaised,
              shape: const Border(
                bottom: BorderSide(color: AppColors.rdRowLine),
              ),
              child: child,
            ),
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: () => onStudent(s.studentId),
                child: Container(
                  height: rowHeight,
                  alignment: AlignmentDirectional.centerStart,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${s.place ?? '—'}  ',
                          style: const TextStyle(
                            color: AppColors.textMutedAa,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        TextSpan(
                          text: short
                              ? [
                                  s.identite.nom,
                                  s.identite.prenom ?? s.identite.postnom,
                                ].nonNulls.join(' ')
                              : s.identite.fullName,
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style.copyWith(color: AppColors.bleuProfond),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
