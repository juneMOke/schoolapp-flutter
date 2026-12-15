import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/common/fe_section_head.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_chips.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/search/first_enrollment_criteria_bar.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/search/first_enrollment_more_criteria.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/search/first_enrollment_search_fields.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc B : « Rechercher un élève ». Repliée sous 820 de page ([foldable]),
/// dépliable au chevron. Cycle, Niveau, Dossier et Inscrits partent tout de
/// suite ; les noms à « Rechercher » ou Entrée ; le matricule dès qu'il est
/// complet (R7).
class FirstEnrollmentSearchCard extends StatefulWidget {
  final FirstEnrollmentQuery query;
  final List<SchoolLevelGroupBundle> groups;
  final FirstEnrollmentCounts? counts;
  final bool foldable;
  final FeSearchControllers controllers;
  final ValueChanged<FirstEnrollmentQuery> onQuery;

  const FirstEnrollmentSearchCard({
    super.key,
    required this.query,
    required this.groups,
    required this.counts,
    required this.foldable,
    required this.controllers,
    required this.onQuery,
  });

  @override
  State<FirstEnrollmentSearchCard> createState() =>
      _FirstEnrollmentSearchCardState();
}

class _FirstEnrollmentSearchCardState extends State<FirstEnrollmentSearchCard> {
  bool _unfolded = false;
  late bool _moreOpen = _moreActive(widget.query);

  static bool _moreActive(FirstEnrollmentQuery q) =>
      q.matricule.isNotEmpty || q.period != EnrolledPeriod.year;

  @override
  void initState() {
    super.initState();
    widget.controllers.sync(widget.query);
    widget.controllers.findRequests.addListener(_find);
  }

  @override
  void didUpdateWidget(covariant FirstEnrollmentSearchCard old) {
    super.didUpdateWidget(old);
    // L'adresse (Précédent, lien, puce effacée) remet d'accord les saisies
    // qu'elle a changées, et elles seules.
    if (old.query != widget.query) {
      widget.controllers.sync(widget.query, from: old.query);
    }
  }

  @override
  void dispose() {
    widget.controllers.findRequests.removeListener(_find);
    super.dispose();
  }

  /// Ctrl+F : la recherche se déplie, puis le Nom prend le focus une fois
  /// dans l'arbre.
  void _find() {
    final focus = widget.controllers.lastNameFocus;
    if (!widget.foldable || _unfolded) {
      focus.requestFocus();
      return;
    }
    setState(() => _unfolded = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) focus.requestFocus();
    });
  }

  void _submit() {
    final c = widget.controllers;
    widget.onQuery(
      widget.query.copyWith(
        lastName: c.lastName.text.trim(),
        surname: c.surname.text.trim(),
        firstName: c.firstName.text.trim(),
        matricule: c.matricule.text.trim().toUpperCase(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final folded = widget.foldable && !_unfolded;
    final chipList = firstEnrollmentChips(widget.query, widget.groups, l10n);
    final chips = FirstEnrollmentCriteriaBar(
      chips: chipList,
      query: widget.query,
      onQuery: widget.onQuery,
    );
    final head = FeSectionHead(
      icon: Icons.search,
      serif: true,
      title: l10n.feSearchTitle,
      subtitle: l10n.feSearchSubtitle,
      trailing: widget.foldable
          ? ExcludeSemantics(
              child: Icon(
                folded ? Icons.chevron_right : Icons.expand_less,
                color: AppColors.textSecondary,
              ),
            )
          : null,
    );
    return Container(
      decoration: ResultsPanel.decoration(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.foldable)
            Semantics(
              button: true,
              expanded: !folded,
              label: folded ? l10n.feSearchExpand : l10n.feSearchCollapse,
              child: InkWell(
                onTap: () => setState(() => _unfolded = !_unfolded),
                borderRadius: BorderRadius.circular(
                  AppDimensions.filterNavRowRadius,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.minTouchTarget,
                  ),
                  child: head,
                ),
              ),
            )
          else
            head,
          if (!folded) ...[
            const SizedBox(height: AppSpacing.lg),
            FirstEnrollmentSearchFields(
              query: widget.query,
              groups: widget.groups,
              counts: widget.counts,
              controllers: widget.controllers,
              onQuery: widget.onQuery,
              onSubmit: _submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            FirstEnrollmentMoreCriteria(
              query: widget.query,
              matricule: widget.controllers.matricule,
              open: _moreOpen,
              onToggle: () => setState(() => _moreOpen = !_moreOpen),
              onQuery: widget.onQuery,
              onSubmit: _submit,
            ),
          ],
          if (chipList.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            chips,
          ],
        ],
      ),
    );
  }
}
