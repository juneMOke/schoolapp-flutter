import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/dashboard/issue_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « À traiter dans vos écoles » : tous les points, du plus urgent au moins
/// urgent, par thème.
class IssuesPanel extends StatefulWidget {
  final SchoolsDashboard dashboard;
  final Map<String, SchoolLook> looks;

  /// `null` = tous les thèmes.
  final IssueTheme? theme;
  final ValueChanged<IssueTheme?> onTheme;
  final ValueChanged<String> onSheet;

  /// `null` pendant qu'une école s'ouvre.
  final void Function(String schoolId, String landing)? onOpen;

  const IssuesPanel({
    super.key,
    required this.dashboard,
    required this.looks,
    required this.theme,
    required this.onTheme,
    required this.onSheet,
    required this.onOpen,
  });

  @override
  State<IssuesPanel> createState() => _IssuesPanelState();
}

class _IssuesPanelState extends State<IssuesPanel> {
  static const int _shown = 7;

  bool _all = false;

  /// Le plus grave d'abord ; à gravité égale, l'ordre du serveur.
  List<(SchoolLook, SchoolIssue)> get _points {
    final points = [
      for (final school in widget.dashboard.schools)
        if (widget.looks[school.id] case final look?)
          for (final issue in school.issues) (look, issue),
    ];
    return [
      for (final severity in IssueSeverity.values)
        ...points.where((p) => p.$2.severity == severity),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = _points;
    final themes = {for (final (_, issue) in points) issue.theme};
    // Un thème resté dans l'adresse alors que ses points sont réglés garde son
    // onglet, à zéro : la liste vide s'explique.
    if (widget.theme case final theme?) themes.add(theme);
    final filtered = [
      for (final point in points)
        if (widget.theme == null || point.$2.theme == widget.theme) point,
    ];
    final visible = _all ? filtered : filtered.take(_shown).toList();
    final hidden = filtered.length - visible.length;
    final hasUrgent = points.any((p) => p.$2.severity == IssueSeverity.urgent);
    final tone = points.isEmpty
        ? SchoolTone.good
        : hasUrgent
        ? SchoolTone.alert
        : SchoolTone.watch;
    final schools = {for (final (look, _) in points) look.school.id}.length;
    return ResultsPanel(
      icon: Icons.checklist_rounded,
      tone: tone.ink,
      toneSoft: tone.soft,
      wash: points.isEmpty ? null : tone.soft.withValues(alpha: 0.5),
      title: l10n.msTodoTitle,
      subtitle: points.isEmpty
          ? l10n.msTodoNone
          : l10n.msTodoLead(
              l10n.msPoints(points.length),
              l10n.msSchoolCount(schools),
            ),
      child: points.isEmpty
          ? const SizedBox.shrink()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.tight,
                  runSpacing: AppSpacing.tight,
                  children: [
                    _chip(null, points.length, l10n),
                    for (final theme in IssueTheme.values)
                      if (themes.contains(theme))
                        _chip(
                          theme,
                          points.where((p) => p.$2.theme == theme).length,
                          l10n,
                        ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (filtered.isEmpty)
                  Text(
                    l10n.msTodoNoneHere,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                for (final (index, (look, issue)) in visible.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: index == 0 ? 0 : 7),
                    child: IssueRow(
                      look: look,
                      issue: issue,
                      dashboard: widget.dashboard,
                      onSheet: () => widget.onSheet(look.school.id),
                      onOpen: widget.onOpen == null
                          ? null
                          : (landing) =>
                                widget.onOpen!(look.school.id, landing),
                    ),
                  ),
                if (hidden > 0 || _all && filtered.length > _shown)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => setState(() => _all = !_all),
                      child: Text(
                        _all ? l10n.msSeeLess : l10n.msSeeMore(hidden),
                        style: AppTextStyles.action.copyWith(
                          fontFamily: AppTextStyles.moneyTabular.fontFamily,
                          color: AppColors.bleuArdoise,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _chip(IssueTheme? theme, int count, AppLocalizations l10n) {
    final selected = widget.theme == theme;
    final label = switch (theme) {
      null => l10n.msThemeAll,
      IssueTheme.money => l10n.msThemeMoney,
      IssueTheme.pedagogy => l10n.msThemePedagogy,
      IssueTheme.usage => l10n.msThemeUsage,
    };
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$label, $count',
      excludeSemantics: true,
      onTap: () => _choose(theme),
      child: Material(
        color: selected ? AppColors.bleuArdoiseSoft : AppColors.surfaceRaised,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected
                ? AppColors.bleuArdoise
                : AppColors.finCollectFieldBorder,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => _choose(theme),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: pointerTarget(context, 34),
              minWidth: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected
                          ? AppColors.bleuProfond
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 7),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.surfaceRaised
                          : AppColors.surfaceAlt,
                      borderRadius: AppRadius.brPill,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      child: Text(
                        '$count',
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  void _choose(IssueTheme? theme) {
    setState(() => _all = false);
    widget.onTheme(theme);
  }
}
