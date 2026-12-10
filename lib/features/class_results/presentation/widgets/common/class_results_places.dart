import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « ⌃ 1 place », « ⌄ 2 places », « = rang » ; rien sans étape précédente.
class ClassResultsPlaces extends StatelessWidget {
  final ClassResultsEvolution? evolution;

  const ClassResultsPlaces({super.key, required this.evolution});

  @override
  Widget build(BuildContext context) {
    final delta = evolution?.deltaPlaces;
    if (delta == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final style = AppTextStyles.caption;
    if (delta == 0) {
      return Text(
        l10n.rclSameRank,
        style: style.copyWith(color: AppColors.textMuted),
      );
    }
    final up = delta > 0;
    final ink = up ? AppColors.rtbUpInk : AppColors.rtbDownInk;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          up ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
          size: style.fontSize! + 4,
          color: ink,
        ),
        Flexible(
          child: Text(
            l10n.rclPlaces(delta.abs()),
            style: style.copyWith(color: ink, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
