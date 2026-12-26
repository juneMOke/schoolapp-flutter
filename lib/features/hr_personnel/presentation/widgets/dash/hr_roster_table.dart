import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_row_scope.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_column_table.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/listing_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_personnel_labels.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_agent_lines.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/common/staff_contract_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'éclat de la ligne d'un agent dont on vient de refermer la fiche : un
/// objet neuf à chaque retour rejoue l'éclat.
class HrRowFlash {
  final String agentId;

  HrRowFlash(this.agentId);
}

/// Une page de la liste : un tableau, ou des fiches quand la place manque.
class HrRosterTable extends StatelessWidget {
  final List<HrStaffMemberRow> rows;
  final RecordSyncState? Function(String id) syncOf;
  final HrRowFlash? flash;
  final ValueChanged<HrStaffMemberRow> onOpen;

  const HrRosterTable({
    super.key,
    required this.rows,
    required this.syncOf,
    required this.onOpen,
    this.flash,
  });

  /// Les lignes arrivent en cascade (M2). Un filtre ou un ordre neuf remonte
  /// le tableau, une autre page change les lignes : la cascade se rejoue seule.
  Widget _cascade(int index, HrStaffMemberRow row, Widget child) =>
      ResultsCascade(
        key: ValueKey(row.id),
        index: index,
        stagger: AppMotion.rowStagger,
        child: child,
      );

  /// La colonne n'existe que si l'on connaît au moins un dossier.
  bool get _withDossier => rows.any((row) => row.dossier != null);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        constraints.maxWidth < AppBreakpoints.dataTableCardsMax
        ? _cards(context)
        : _table(context),
  );

  EteeloColumnTableRow _row(
    HrStaffMemberRow row,
    List<double?> widths,
    List<Widget> cells,
  ) {
    final lit = flash?.agentId == row.id;
    return EteeloColumnTableRow(
      widths: widths,
      onTap: () => onOpen(row),
      accent: HrPersonnelLabels.categoryColor(row.category),
      hoverBackground: AppColors.rowHoverWarm,
      focusOutline: AppColors.orDoux,
      flash: lit ? AppColors.info : null,
      flashTrigger: lit ? flash : null,
      cells: cells,
    );
  }

  Widget _table(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dossier = _withDossier;
    final widths = <double?>[
      null,
      AppDimensions.hrRosterCategoryWidth,
      AppDimensions.hrRosterContractWidth,
      AppDimensions.hrRosterSeniorityWidth,
      if (dossier) AppDimensions.hrRosterDossierWidth,
      AppDimensions.minTouchTarget,
    ];
    return EteeloColumnTable(
      minWidth: AppDimensions.hrRosterMinWidth,
      widths: widths,
      tone: ListingTones.financeTable,
      headers: [
        l10n.hrRosterColumnAgent,
        l10n.hrRosterColumnCategory,
        l10n.hrRosterColumnContract,
        l10n.hrRosterColumnSeniority,
        if (dossier) l10n.hrRosterColumnDossier,
        '',
      ],
      rowCount: rows.length,
      row: (context, i) {
        final row = rows[i];
        return _cascade(
          i,
          row,
          _row(row, widths, [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: HrAgentLines(row: row, sync: syncOf(row.id)),
            ),
            HrCategoryDot(category: row.category),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StaffContractBadge(kind: row.contractKind),
            ),
            _seniority(row, l10n, stacked: true),
            if (dossier) HrDossierMark(count: row.dossier),
            _eye(row, l10n),
          ]),
        );
      },
    );
  }

  Widget _cards(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = ListingTones.financeTable;
    return DecoratedBox(
      decoration: tone.frame,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in rows.indexed)
            _cascade(
              i,
              row,
              EteeloColumnRowScope(
                zebra: i.isOdd ? tone.zebra : null,
                child: _row(row, const [null], [_card(row, l10n)]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(HrStaffMemberRow row, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      HrAgentLines(row: row, sync: syncOf(row.id)),
      const SizedBox(height: AppSpacing.xs),
      Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                HrCategoryDot(category: row.category),
                StaffContractBadge(kind: row.contractKind),
                _seniority(row, l10n, stacked: false),
                HrDossierMark(count: row.dossier),
              ],
            ),
          ),
          _eye(row, l10n),
        ],
      ),
    ],
  );

  Widget _seniority(
    HrStaffMemberRow row,
    AppLocalizations l10n, {
    required bool stacked,
  }) {
    final since = HrPersonnelLabels.monthYear(row.entryDate);
    final years = Text(
      HrPersonnelLabels.seniorityOf(l10n, row.seniorityYears),
      style: AppTypography.calendarRowTitleSmall.copyWith(
        color: AppColors.financeInk,
      ),
    );
    if (since == null) return years;
    final from = Text(
      l10n.hrRosterSince(since),
      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
    );
    return stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [years, from],
          )
        : Wrap(
            spacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [years, from],
          );
  }

  Widget _eye(HrStaffMemberRow row, AppLocalizations l10n) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: EteeloRowEyeButton(
      tooltip: l10n.hrJoin(l10n.hrRosterOpen, row.fullName),
      onPressed: () => onOpen(row),
    ),
  );
}

/// La catégorie d'un agent : son point de couleur et son nom.
class HrCategoryDot extends StatelessWidget {
  final HrCategoryKey category;

  const HrCategoryDot({super.key, required this.category});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: AppDimensions.hrDotSize,
        height: AppDimensions.hrDotSize,
        decoration: BoxDecoration(
          color: HrPersonnelLabels.categoryColor(category),
          shape: BoxShape.circle,
        ),
      ),
      const SizedBox(width: AppSpacing.tight),
      Flexible(
        child: Text(
          HrPersonnelLabels.category(AppLocalizations.of(context)!, category),
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmall.copyWith(
            color: HrPersonnelLabels.categoryInk(category),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ],
  );
}

/// « 4/4 » en vert, « 2/3 » en ambre ; rien quand on ne connaît pas le dossier
/// ou qu'aucune pièce n'est exigée.
class HrDossierMark extends StatelessWidget {
  final HrDossierCount? count;

  const HrDossierMark({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final dossier = count;
    if (dossier == null || dossier.required == 0) {
      return const SizedBox.shrink();
    }
    final complete = dossier.provided >= dossier.required;
    final ink = complete ? AppColors.vertSavane : AppColors.ambreInk;
    return Semantics(
      label: AppLocalizations.of(
        context,
      )!.hrRosterDossierTooltip(dossier.provided, dossier.required),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            complete ? Icons.task_outlined : Icons.description_outlined,
            size: AppDimensions.detailMiniIconSize,
            color: ink,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '${dossier.provided}/${dossier.required}',
            style: AppTypography.labelMedium.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
