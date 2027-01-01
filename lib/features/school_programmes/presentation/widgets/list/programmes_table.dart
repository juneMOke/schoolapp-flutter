import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les programmes d'un niveau : la part vue par chaque classe.
class ProgrammesTable extends StatelessWidget {
  final ProgrammesOverview overview;
  final List<ProgrammeSummary> programmes;
  final ValueChanged<ProgrammeSummary> onOpen;
  final ValueChanged<int> onPreview;

  const ProgrammesTable({
    super.key,
    required this.overview,
    required this.programmes,
    required this.onOpen,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final l10n = AppLocalizations.of(context)!;
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final classes = overview.classes;
      final compact =
          box.maxWidth <
          AppDimensions.opgLeadMin +
              classes.length * AppDimensions.opgColClass +
              AppDimensions.opgColActions;
      final classWidth =
          (compact
              ? AppDimensions.opgColClassCompact
              : AppDimensions.opgColClass) *
          scale;
      final actions = compact
          ? AppDimensions.opgColActionsCompact
          : AppDimensions.opgColActions * scale;
      return SuiviTable(
        minWidth:
            AppDimensions.opgLeadMin * scale +
            classes.length * classWidth +
            actions,
        widths: [null, for (final _ in classes) classWidth, actions],
        headers: [
          l10n.opgColProgramme,
          for (final c in classes)
            compact ? ClassroomIdentity.inText(c.name) : c.name,
          l10n.opgColActions,
        ],
        count: programmes.length,
        onOpen: onPreview,
        cells: (context, i) => [
          _lead(l10n, programmes[i]),
          for (final c in classes)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
              child: ProgressCell(programmes[i].of(c.id)),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppSpacing.xs,
            children: [
              compact
                  ? _openIcon(l10n, programmes[i])
                  : Flexible(child: _open(l10n, programmes[i])),
              _eye(l10n, i),
            ],
          ),
        ],
        card: (context, i) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            _lead(l10n, programmes[i]),
            _cardClasses(context, programmes[i]),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: _open(l10n, programmes[i])),
                _eye(l10n, i),
              ],
            ),
          ],
        ),
      );
    },
  );

  /// Trois classes par rangée au téléphone.
  Widget _cardClasses(
    BuildContext context,
    ProgrammeSummary programme,
  ) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final perRow = box.maxWidth >= AppBreakpoints.classCourseRowMin * scale
          ? 4
          : scale > 1.15
          ? 2
          : 3;
      final columns = overview.classes.length.clamp(1, perRow);
      final width = (box.maxWidth - AppSpacing.md * (columns - 1)) / columns;
      return Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          for (final c in overview.classes)
            SizedBox(
              width: width.floorToDouble(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs / 2,
                children: [
                  Text(
                    ClassroomIdentity.inText(c.name),
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
                  ProgressCell(programme.of(c.id)),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _lead(AppLocalizations l10n, ProgrammeSummary p) => SuiviLead(
    tile: ProgrammeTile(color: ProgrammeLabels.domain(overview.domainIndex(p))),
    title: p.subject,
    subtitle: [
      l10n.opgChapters(p.chapters),
      if (p.chapters > 0) l10n.opgLessons(p.lessons),
    ].join(', '),
    pills: p.untreated == 0
        ? null
        : EteeloTonePill(
            icon: Icons.block_rounded,
            label: l10n.opgUntreatedCount(p.untreated),
            ink: AppColors.warningInk,
            soft: AppColors.crsTodoSoft,
            maxLines: 2,
          ),
  );

  Widget _open(AppLocalizations l10n, ProgrammeSummary p) => KubaButton(
    label: l10n.opgOpen,
    icon: Icons.menu_book_outlined,
    tone: KubaButtonTone.secondary,
    squared: true,
    dense: true,
    onPressed: () => onOpen(p),
  );

  Widget _openIcon(AppLocalizations l10n, ProgrammeSummary p) => IconButton(
    tooltip: l10n.opgOpenProgramme,
    onPressed: () => onOpen(p),
    icon: const Icon(
      Icons.menu_book_outlined,
      size: AppDimensions.agendaActionIcon,
    ),
    style: IconButton.styleFrom(
      backgroundColor: AppColors.bleuArdoise,
      foregroundColor: AppColors.textOnDark,
      fixedSize: const Size.square(AppDimensions.minTouchTarget),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
    ),
  );

  Widget _eye(AppLocalizations l10n, int i) => EteeloRowEyeButton(
    tooltip: l10n.opgPreview(programmes[i].subject),
    onPressed: () => onPreview(i),
  );
}
