import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « ou niveau… » : seulement les niveaux que la grille de l'article tarife.
class PosLevelPicker extends StatelessWidget {
  final CartLine line;
  final Map<String, String> levelLabels;
  final ValueChanged<String?> onLevel;

  const PosLevelPicker({
    super.key,
    required this.line,
    required this.levelLabels,
    required this.onLevel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levels = [
      for (final MapEntry(key: id, value: name) in levelLabels.entries)
        if (line.article.levelPrices.containsKey(id)) (id, name),
    ];
    final current = line.declaredLevelId;
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.minTouchTarget,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.finCollectFieldBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: levels.any((level) => level.$1 == current) ? current : null,
          hint: Text(l10n.boutiquePosOrLevel),
          style: AppTypography.bodySmall.copyWith(color: AppColors.financeInk),
          items: [
            if (current != null)
              DropdownMenuItem(child: Text(l10n.boutiquePosNoLevel)),
            for (final (id, name) in levels)
              DropdownMenuItem(value: id, child: Text(name)),
          ],
          onChanged: onLevel,
        ),
      ),
    );
  }
}
