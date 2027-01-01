import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le menu des rubriques : une colonne quand la page est large, des puces
/// défilantes sinon. Il dit où l'on est, et ce qui y est modifié.
class PayrollConfigMenu extends StatefulWidget {
  final List<PayrollSettingsSection> sections;
  final PayrollSettingsSection current;
  final int Function(PayrollSettingsSection section) countOf;
  final ValueChanged<PayrollSettingsSection> onGo;

  /// En puces, sur une ligne.
  final bool chips;

  const PayrollConfigMenu({
    super.key,
    required this.sections,
    required this.current,
    required this.countOf,
    required this.onGo,
    required this.chips,
  });

  @override
  State<PayrollConfigMenu> createState() => _PayrollConfigMenuState();
}

class _PayrollConfigMenuState extends State<PayrollConfigMenu> {
  final _keys = {
    for (final section in PayrollSettingsSection.values) section: GlobalKey(),
  };
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(covariant PayrollConfigMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.chips || oldWidget.current == widget.current) return;
    // La puce courante reste visible, sans bouger la page.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _keys[widget.current]!.currentContext?.findRenderObject();
      if (!mounted || chip == null || !_scroll.hasClients) return;
      _scroll.position.ensureVisible(
        chip,
        alignment: 0.5,
        duration: resultsMotion(context) ? AppMotion.standard : Duration.zero,
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  static String _group(AppLocalizations l10n, PayrollSettingsSection section) =>
      switch (section) {
        PayrollSettingsSection.attendance ||
        PayrollSettingsSection.ipr ||
        PayrollSettingsSection.cnss ||
        PayrollSettingsSection.internal => l10n.payrollCfgGroupSalary,
        PayrollSettingsSection.payments ||
        PayrollSettingsSection.arrears ||
        PayrollSettingsSection.advances => l10n.payrollCfgGroupPayment,
        PayrollSettingsSection.payslip ||
        PayrollSettingsSection.history => l10n.payrollCfgGroupDocuments,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.payrollCfgMenuA11y,
      child: widget.chips ? _chips(l10n) : _column(l10n),
    );
  }

  Widget _column(AppLocalizations l10n) {
    final children = <Widget>[];
    String? group;
    for (final section in widget.sections) {
      final name = _group(l10n, section);
      if (name != group) {
        group = name;
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.xs,
            ),
            child: Text(
              name.toUpperCase(),
              style: AppTypography.eyebrow.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ),
        );
      }
      children.add(_entry(l10n, section));
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        0,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Widget _entry(AppLocalizations l10n, PayrollSettingsSection section) {
    final look = PayrollConfigTexts.section(l10n, section);
    final selected = section == widget.current;
    return _target(
      section,
      selected: selected,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      color: selected ? AppColors.finFeesIconBlueSoft : Colors.transparent,
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          AnimatedContainer(
            duration: resultsMotion(context)
                ? AppMotion.standard
                : Duration.zero,
            width: AppSpacing.xs / 2,
            height: selected ? AppSpacing.xl : 0,
            color: look.tone,
          ),
          Icon(
            look.icon,
            size: AppSpacing.lg,
            color: selected ? look.tone : AppColors.textMutedAa,
          ),
          Expanded(child: _name(look.menu, selected)),
          _count(section),
        ],
      ),
    );
  }

  Widget _chips(AppLocalizations l10n) => SingleChildScrollView(
    controller: _scroll,
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        for (final section in widget.sections)
          KeyedSubtree(
            key: _keys[section],
            child: DecoratedBox(
              decoration: const ShapeDecoration(
                shape: StadiumBorder(),
                shadows: AppElevation.shadowKpi,
              ),
              child: _target(
                section,
                selected: section == widget.current,
                shape: StadiumBorder(
                  side: BorderSide(
                    color: section == widget.current
                        ? AppColors.bleuProfond
                        : AppColors.border,
                  ),
                ),
                color: section == widget.current
                    ? AppColors.bleuArdoiseSoft
                    : AppColors.surfaceRaised,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.sm,
                  children: [
                    Icon(
                      PayrollConfigTexts.section(l10n, section).icon,
                      size: AppSpacing.lg,
                      color: PayrollConfigTexts.section(l10n, section).tone,
                    ),
                    _name(
                      PayrollConfigTexts.section(l10n, section).menu,
                      section == widget.current,
                    ),
                    _count(section),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _target(
    PayrollSettingsSection section, {
    required bool selected,
    required ShapeBorder shape,
    required Color color,
    required Widget child,
  }) => MergeSemantics(
    child: Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: color,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => widget.onGo(section),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.chips ? AppSpacing.lg : AppSpacing.xs,
              ),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );

  Text _name(String text, bool selected) => Text(
    text,
    style: AppTypography.labelLarge.copyWith(
      color: selected ? AppColors.financeInk : AppColors.textSecondary,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
    ),
  );

  Widget _count(PayrollSettingsSection section) {
    final count = widget.countOf(section);
    if (count == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.orDoux,
        borderRadius: AppRadius.brPill,
      ),
      child: Text(
        '$count',
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
