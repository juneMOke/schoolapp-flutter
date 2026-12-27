import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

abstract final class SheetStyles {
  static final note = AppTextStyles.body.copyWith(
    fontSize: 12.5,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textMutedAa,
  );
}

class SheetSection extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final Widget child;

  const SheetSection({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppRadius.brSm,
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: AppTextStyles.sectionTitle.copyWith(
                  fontFamily: AppTypography.serifTitle.fontFamily,
                  fontSize: 15.5,
                  color: AppColors.bleuProfond,
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.tight),
      child,
    ],
  );
}

/// Des lignes séparées d'un filet, dans un cadre.
class SheetCard extends StatelessWidget {
  final List<Widget> children;

  const SheetCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surfaceRaised,
    shape: const RoundedRectangleBorder(
      borderRadius: AppRadius.brLg,
      side: BorderSide(color: AppColors.border),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const Divider(height: 1, color: AppColors.border),
            child,
          ],
        ],
      ),
    ),
  );
}

/// « ● Recouvré … 74 % › » : la ligne mène à la page, dans l'école.
class SheetRow extends StatelessWidget {
  final String label;
  final String? note;
  final String value;
  final FigureLevel? level;
  final VoidCallback? onTap;

  const SheetRow({
    super.key,
    required this.label,
    this.note,
    required this.value,
    this.level,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = SchoolTone.ofLevel(level);
    return Semantics(
      button: onTap != null,
      label: [
        label,
        value,
        ?note,
        ?switch (level) {
          FigureLevel.good => l10n.msLevelGood,
          FigureLevel.watch => l10n.msLevelWatch,
          FigureLevel.alert => l10n.msLevelAlert,
          null => null,
        },
      ].join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: pointerTarget(context, 40)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  const SizedBox(width: AppSpacing.tight),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: level == null
                          ? AppColors.finCollectFieldBorder
                          : tone.fill,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: AppTextStyles.body.copyWith(
                            letterSpacing: 0,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (note != null) Text(note!, style: SheetStyles.note),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth / 2,
                    ),
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: AppTextStyles.moneyTabular.copyWith(
                        letterSpacing: 0,
                        color: tone.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 20,
                    child: onTap == null
                        ? null
                        : const Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.textMutedAa,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Un grand chiffre : l'effectif, le personnel.
class SheetFigure extends StatelessWidget {
  final String label;
  final String value;
  final String? note;
  final FigureLevel? level;
  final VoidCallback? onTap;

  const SheetFigure({
    super.key,
    required this.label,
    required this.value,
    this.note,
    this.level,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Material(
      color: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.brLg,
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brLg,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: SheetStyles.note.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: AppTextStyles.moneyTabular.copyWith(
                  fontSize: 26,
                  height: 1.3,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w700,
                  color: AppColors.bleuProfond,
                ),
              ),
              if (note != null)
                Text(
                  note!,
                  style: SheetStyles.note.copyWith(
                    color: level == null
                        ? AppColors.textSecondary
                        : SchoolTone.ofLevel(level).ink,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
