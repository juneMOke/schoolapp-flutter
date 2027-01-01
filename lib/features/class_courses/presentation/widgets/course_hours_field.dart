import 'dart:math';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les heures par semaine, pas à pas. Au-delà de [max], seule la valeur déjà
/// en place reste acceptée : on passe d'elle à [max] et retour.
class CourseHoursField extends StatelessWidget {
  static const max = 10;

  final int? hours;
  final int? initial;
  final bool enabled;
  final ValueChanged<int> onChanged;

  const CourseHoursField({
    super.key,
    required this.hours,
    required this.initial,
    required this.onChanged,
    this.enabled = true,
  });

  int? get _less {
    final hours = this.hours;
    return hours == null || hours <= 1 ? null : min(hours - 1, max);
  }

  int? get _more {
    final hours = this.hours ?? 0;
    if (hours < max) return hours + 1;
    final initial = this.initial ?? 0;
    return initial > hours ? initial : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget step(IconData icon, String tooltip, int? target) => IconButton(
      tooltip: tooltip,
      onPressed: target == null || !enabled ? null : () => onChanged(target),
      icon: Icon(icon),
      style: IconButton.styleFrom(
        foregroundColor: AppColors.bleuProfond,
        fixedSize: const Size.square(AppDimensions.minTouchTarget),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(color: AppColors.border),
        ),
      ),
    );
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.occWeekly, style: AppTypography.titleSmall),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            step(Icons.remove_rounded, l10n.occLess, _less),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppDimensions.occHoursWidth,
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  hours == null ? '—' : l10n.occHoursShort(hours!),
                  semanticsLabel: hours == null ? l10n.occHoursUnset : null,
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMedium,
                ),
              ),
            ),
            step(Icons.add_rounded, l10n.occMore, _more),
          ],
        ),
      ],
    );
  }
}
