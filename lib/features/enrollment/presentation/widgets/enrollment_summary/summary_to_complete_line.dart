import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Ligne « À compléter — … » d'une section du résumé dont l'étape facultative
/// est restée vide (D7, D8, D10).
class SummaryToCompleteLine extends StatelessWidget {
  final String text;

  const SummaryToCompleteLine(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTypography.bodySmall.copyWith(
      color: AppColors.warningInk,
      fontWeight: FontWeight.w600,
    ),
  );
}
