import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Un bloc blanc d'un écran RH · Paie v2 : sa tête (pastille, titre, phrase,
/// action), un filet, son contenu.
class PayrollSectionCard extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final String title;
  final String? subtitle;

  /// À droite du titre ; dessous quand la carte est étroite.
  final Widget? trailing;
  final Widget child;

  const PayrollSectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.tone = AppColors.bleuArdoise,
    this.subtitle,
    this.trailing,
  });

  static const int _softPercent = 10;

  static BoxDecoration get decoration => BoxDecoration(
    color: AppColors.surfaceRaised,
    borderRadius: AppRadius.brCard,
    border: Border.all(color: AppColors.border),
    boxShadow: AppElevation.shadowCard,
  );

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: decoration,
    child: LayoutBuilder(
      builder: (context, box) {
        final narrow = box.maxWidth < AppBreakpoints.dataTableCardsMax;
        final trailing = this.trailing;
        return Padding(
          padding: EdgeInsets.all(narrow ? AppSpacing.md : AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EteeloSectionHead(
                icon: icon,
                tone: tone,
                soft: DashboardTones.teinte(tone, _softPercent),
                title: title,
                subtitle: subtitle,
                trailing: narrow ? null : trailing,
              ),
              if (narrow && trailing != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: trailing,
                ),
              ],
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1, color: AppColors.border),
              ],
              const SizedBox(height: AppSpacing.md),
              child,
            ],
          ),
        );
      },
    ),
  );
}
