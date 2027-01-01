import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/stats/results_class_row.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_segments.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Les classes qui réussissent le mieux » (R13) : cinq lignes, puis toutes.
class ResultsClassesPanel extends StatefulWidget {
  final ResultsDashboard dashboard;

  const ResultsClassesPanel({super.key, required this.dashboard});

  @override
  State<ResultsClassesPanel> createState() => _ResultsClassesPanelState();
}

class _ResultsClassesPanelState extends State<ResultsClassesPanel> {
  static const _shown = 5;

  bool _worst = false;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dashboard = widget.dashboard;
    // Le rang est celui du classement, quel que soit l'ordre montré.
    final ranked = [
      for (final (i, c) in dashboard.classement.indexed) (i + 1, c),
    ];
    final order = _worst ? ranked.reversed.toList() : ranked;
    final code = dashboard.chiffresCles.comparaison?.code;
    final seuil = dashboard.entete.seuil;
    Widget row(int i) => ResultsCascade.drop(
      key: ValueKey((_worst, order[i].$2.classroomId)),
      index: i < _shown ? i : i - _shown,
      child: Column(
        children: [
          if (i > 0)
            const Divider(
              height: 1,
              thickness: 1,
              indent: AppSpacing.sm,
              endIndent: AppSpacing.sm,
              color: AppColors.rdRowLine,
            ),
          ResultsClassRow(
            place: order[i].$1,
            classe: order[i].$2,
            seuil: seuil,
            onTap: () => openResultsClass(context, dashboard, order[i].$2),
          ),
        ],
      ),
    );
    final more = order.length > _shown;
    return ResultsBoardCard(
      large: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            large: true,
            icon: Icons.apartment_outlined,
            ink: AppColors.bleuArdoise,
            soft: AppColors.rdNeutralSoft,
            title: l10n.rdClassesTitle,
            subtitle: l10n.rdClassesSubtitle,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ResultsBoardSegments<bool>(
              value: _worst,
              items: [(false, l10n.rdBest), (true, l10n.rdWorst)],
              onChanged: (v) => setState(() => _worst = v),
            ),
          ),
          const SizedBox(height: AppDimensions.rdFriseGap),
          for (var i = 0; i < order.length && i < _shown; i++) row(i),
          if (more) ...[
            EteeloDisclosure(
              open: _all,
              child: Column(
                children: [for (var i = _shown; i < order.length; i++) row(i)],
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _all = !_all),
                iconAlignment: IconAlignment.end,
                icon: Icon(
                  _all ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  size: AppDimensions.rdTabIcon,
                ),
                label: Text(
                  _all ? l10n.rdSeeLess : l10n.rdSeeClasses(order.length),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.bleuArdoise,
                  textStyle: AppTypography.resultsBannerControl,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.tight,
                  ),
                  minimumSize: Size(
                    0,
                    pointerTarget(context, AppDimensions.rdRowEye),
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ] else
            const SizedBox(height: AppSpacing.sm),
          Text(
            code == null
                ? l10n.rdClassesNoteBare(seuil)
                : '▲▼ ${l10n.rdClassesNote(code, seuil)}',
            style: AppTypography.rdMicro.copyWith(color: AppColors.textMutedAa),
          ),
        ],
      ),
    );
  }
}
