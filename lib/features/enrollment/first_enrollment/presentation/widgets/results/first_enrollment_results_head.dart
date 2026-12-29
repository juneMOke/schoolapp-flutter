import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_view_data.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_section_head.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/results/fe_hide_deactivated_toggle.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D : pastille et titre de la liste active, « {n} élèves sur
/// {total} » ; à droite « Liste | Par classe » (dès 820), Excel et PDF.
/// Dessous « Trier par » : segmenté dès 820, menu en deçà.
class FirstEnrollmentResultsHead extends StatelessWidget {
  final FirstEnrollmentQuery query;

  /// `null` pendant le premier chargement : « Recherche… ».
  final FirstEnrollmentViewData? view;
  final bool wide;
  final ValueChanged<FirstEnrollmentQuery> onQuery;
  final VoidCallback? onExcel;
  final VoidCallback? onPdf;

  /// Pourquoi Excel et PDF sont grisés (hors ligne).
  final String? exportHint;

  const FirstEnrollmentResultsHead({
    super.key,
    required this.query,
    required this.view,
    required this.wide,
    required this.onQuery,
    this.onExcel,
    this.onPdf,
    this.exportHint,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = FirstEnrollmentListLook.of(query.list, l10n);
    final sortHint = query.sort == FirstEnrollmentSort.newest && !wide
        ? l10n.feNewestFirst
        : null;
    // Le menu « Liste » porte le titre de la liste ; la tête dit le compte
    // (img12, img04).
    final head = EteeloSectionHead(
      icon: look.icon,
      tone: look.tone,
      soft: look.soft,
      title: _count(l10n),
      subtitle: [?_hint(l10n), ?sortHint].join(' · '),
    );
    final exports = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        EteeloExportButton.excel(
          onPressed: onExcel,
          tooltip: exportHint,
          plain: true,
        ),
        const SizedBox(width: AppSpacing.sm),
        EteeloExportButton.pdf(
          onPressed: onPdf,
          tooltip: exportHint,
          plain: true,
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final oneRow = box.maxWidth >= AppBreakpoints.feHeadOneRowMin;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (oneRow)
              Row(
                children: [
                  Expanded(child: head),
                  if (wide) ...[
                    _viewSwitch(l10n),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  if (query.list != FirstEnrollmentList.drafts) exports,
                ],
              )
            else ...[
              head,
              // Pas d'export des brouillons (contrat §3) : ni ligne ni
              // boutons.
              if (query.list != FirstEnrollmentList.drafts) ...[
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: exports,
                ),
              ],
            ],
            const Divider(height: AppSpacing.xl),
            _sort(l10n),
          ],
        );
      },
    );
  }

  /// « 478 élèves » sur la liste entière ; « 10 élèves sur 478 » dès qu'une
  /// liste ou un critère restreint (D9).
  String _count(AppLocalizations l10n) {
    final view = this.view;
    if (view == null) return l10n.feSearching;
    final hidden = view.hiddenDeactivated;
    if (query.list == FirstEnrollmentList.all &&
        !query.hasCriteria &&
        hidden == 0) {
      return l10n.feStudents(view.counts.of(FirstEnrollmentList.all));
    }
    // « 34 élèves sur 478 » : le total est toute l'année, quels que soient les
    // critères, désactivés masqués compris (R16).
    return l10n.feMatchCount(view.matchCount, formatCount(view.perimeterCount));
  }

  String? _hint(AppLocalizations l10n) => switch (query.list) {
    FirstEnrollmentList.drafts => l10n.feListDraftsHint,
    FirstEnrollmentList.incomplete => l10n.feListIncompleteHint,
    _ => null,
  };

  Widget _viewSwitch(AppLocalizations l10n) =>
      SegmentedTabFilter<FirstEnrollmentView>(
        style: SegmentedTabFilterStyle.light,
        selected: query.view,
        onSelected: (v) => onQuery(query.copyWith(view: v)),
        options: [
          SegmentedTabOption(
            value: FirstEnrollmentView.list,
            label: l10n.feViewList,
          ),
          SegmentedTabOption(
            value: FirstEnrollmentView.byLevel,
            label: l10n.feViewByLevel,
          ),
        ],
      );

  List<FirstEnrollmentSort> get _sorts => FirstEnrollmentSort.values;

  /// R16 : l'interrupteur n'existe que s'il y a des désactivés, et jamais
  /// sur les listes Désactivés et Brouillons.
  Widget? _toggle({required bool expand}) {
    final view = this.view;
    final deactivated = view?.counts.of(FirstEnrollmentList.deactivated) ?? 0;
    if (deactivated == 0 ||
        query.list == FirstEnrollmentList.deactivated ||
        query.list == FirstEnrollmentList.drafts) {
      return null;
    }
    return FeHideDeactivatedToggle(
      value: query.hideDeactivated,
      count: deactivated,
      expand: expand,
      onChanged: (v) => onQuery(query.copyWith(hideDeactivated: v)),
    );
  }

  Widget _sort(AppLocalizations l10n) {
    final label = Text(
      l10n.feSortBy,
      style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
    );
    if (!wide) {
      final toggle = _toggle(expand: true);
      final sortRow = Row(
        children: [
          label,
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: EteeloSelectInput<FirstEnrollmentSort>(
              label: l10n.feSortBy,
              hideLabel: true,
              value: query.sort,
              searchable: false,
              items: [
                for (final s in _sorts)
                  EteeloSelectItem(
                    value: s,
                    label: s == FirstEnrollmentSort.newest
                        ? l10n.feNewestFirst
                        : FirstEnrollmentListLook.sortLabel(s, l10n),
                  ),
              ],
              onChanged: (s) {
                if (s != null) onQuery(query.copyWith(sort: s));
              },
            ),
          ),
        ],
      );
      if (toggle == null) return sortRow;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          sortRow,
          const SizedBox(height: AppSpacing.sm),
          toggle,
        ],
      );
    }
    final toggle = _toggle(expand: false);
    final sortRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        label,
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: SegmentedTabFilter<FirstEnrollmentSort>(
            style: SegmentedTabFilterStyle.light,
            selected: query.sort,
            onSelected: (s) => onQuery(query.copyWith(sort: s)),
            options: [
              for (final s in _sorts)
                SegmentedTabOption(
                  value: s,
                  label: FirstEnrollmentListLook.sortLabel(s, l10n),
                ),
            ],
          ),
        ),
      ],
    );
    if (toggle == null) return sortRow;
    // Le tri à gauche, l'interrupteur à droite (img20) ; il passe dessous,
    // à droite, quand la ligne ne les tient pas.
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= AppBreakpoints.feSortToggleOneRowMin) {
          return Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: sortRow,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              toggle,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: AlignmentDirectional.centerStart, child: sortRow),
            const SizedBox(height: AppSpacing.sm),
            Align(alignment: AlignmentDirectional.centerEnd, child: toggle),
          ],
        );
      },
    );
  }
}
