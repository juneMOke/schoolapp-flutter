import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_overflow_text.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';

/// Qui : l'avatar, « NOM POST-NOM Prénom » et la fonction.
class PayrollDashName extends StatelessWidget {
  final String staffMemberId;
  final String fullName;
  final String? detail;

  const PayrollDashName({
    super.key,
    required this.staffMemberId,
    required this.fullName,
    this.detail,
  });

  /// L'avatar d'un nom servi en une chaîne.
  static Widget avatar(String id, String fullName, double size) {
    final name = PayrollDashboardLabels.name(fullName);
    final family = name.family.split(' ');
    return PersonAvatar(
      lastName: family.first,
      firstName: name.given.isNotEmpty
          ? name.given
          : family.length > 1
          ? family[1]
          : '',
      personId: id,
      size: size,
    );
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      avatar(staffMemberId, fullName, AppDimensions.hrPresDashAvatar),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EteeloOverflowText(
              fullName,
              // En carte, la place manque en largeur, pas en hauteur.
              maxLines: PayrollWindow.isNarrow(context) ? 2 : 1,
              style: AppTypography.finance.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (detail case final text? when text.isNotEmpty)
              EteeloOverflowText(
                text,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

/// Une jauge et son pourcentage.
class PayrollDashGauge extends StatelessWidget {
  final int percent;

  /// La longueur de la jauge ; [percent] quand elle ne se règle pas
  /// autrement (la plus grande part d'une liste la remplit).
  final int? fill;
  final Color color;

  const PayrollDashGauge({
    super.key,
    required this.percent,
    required this.color,
    this.fill,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: DashBar(value: fill ?? percent, color: color),
      ),
      const SizedBox(width: AppSpacing.sm),
      Text(
        '$percent %',
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}

/// Une petite pastille teintée, avec ou sans icône.
class PayrollDashPill extends StatelessWidget {
  final String label;
  final Color ink;
  final Color soft;
  final IconData? icon;

  /// Cernée de sa propre encre, atténuée.
  final bool outlined;

  const PayrollDashPill({
    super.key,
    required this.label,
    required this.ink,
    required this.soft,
    this.icon,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: soft,
      borderRadius: AppRadius.brPill,
      border: outlined ? Border.all(color: ink.withValues(alpha: 0.3)) : null,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon case final icon?) ...[
          Icon(icon, size: AppSpacing.md, color: ink),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
