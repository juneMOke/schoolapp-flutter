import 'package:school_app_flutter/features/palmares/presentation/widgets/proclamation/palmares_proclamation_head.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/proclamation/palmares_watermark.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_text.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/proclamation/palmares_line_row.dart';
import 'package:school_app_flutter/features/palmares/presentation/widgets/proclamation/palmares_ribbon.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste telle qu'on la lit au micro (R5) : par mention, de la plus haute
/// à la plus basse ; « Sous le seuil » replié, les non classés en pied.
class PalmaresProclamationCard extends StatefulWidget {
  final PalmaresClassBlock block;
  final String step;
  final int seuil;
  final bool provisional;
  final ValueChanged<String> onStudent;

  const PalmaresProclamationCard({
    super.key,
    required this.block,
    required this.step,
    required this.seuil,
    required this.provisional,
    required this.onStudent,
  });

  @override
  State<PalmaresProclamationCard> createState() =>
      _PalmaresProclamationCardState();
}

class _PalmaresProclamationCardState extends State<PalmaresProclamationCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = PalmaresText.groups(widget.block.classes);
    final cited = [
      for (final g in groups)
        if (g.mention != null) g,
    ];
    final below = groups.where((g) => g.mention == null).firstOrNull;
    var order = 0;
    Widget row(PalmaresLine line, int order) => PalmaresLineRow(
      key: ValueKey(line.eleve.studentId),
      line: line,
      order: order,
      seuil: widget.seuil,
      onOpen: () => widget.onStudent(line.eleve.studentId),
    );
    return ResultsBoardCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: ResultsBoardCard.innerRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PalmaresProclamationHead(block: widget.block, step: widget.step),
            Stack(
              children: [
                if (widget.provisional) const PalmaresWatermark(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final g in cited) ...[
                      _inset(
                        context,
                        PalmaresRibbon(
                          mention: g.mention,
                          detail: l10n.rplCeremonyStudents(g.lines.length),
                        ),
                      ),
                      for (final line in g.lines) row(line, order++),
                    ],
                  ],
                ),
              ],
            ),
            if (below != null) ...[
              _belowHead(context, l10n, below.lines.length),
              EteeloDisclosure(
                open: _open,
                child: ColoredBox(
                  color: AppColors.rcvUnderWash,
                  child: Column(
                    children: [
                      for (final (i, line) in below.lines.indexed) row(line, i),
                    ],
                  ),
                ),
              ),
            ],
            if (widget.block.unranked case final lines when lines.isNotEmpty)
              _Unranked(lines: lines),
          ],
        ),
      ),
    );
  }

  static double _side(BuildContext context) =>
      ResultsHeroFrame.isNarrow(context)
      ? AppSpacing.md
      : AppDimensions.rdTabPad;

  static Widget _inset(BuildContext context, Widget child) => Padding(
    padding: EdgeInsets.fromLTRB(
      _side(context),
      AppDimensions.rdTilePad,
      _side(context),
      AppSpacing.sm,
    ),
    child: child,
  );

  Widget _belowHead(BuildContext context, AppLocalizations l10n, int count) {
    final motion = resultsMotion(context);
    return Semantics(
      button: true,
      expanded: _open,
      child: Material(
        color: AppColors.rcvUnderWash,
        shape: const Border(top: BorderSide(color: AppColors.rdNeutralCell)),
        child: InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _side(context),
              vertical: AppSpacing.md + 1,
            ),
            child: PalmaresRibbon(
              mention: null,
              detail: l10n.rpvBelowText(l10n.rplCeremonyStudents(count)),
              trailing: AnimatedRotation(
                turns: _open ? 0.5 : 0,
                duration: motion ? AppMotion.modeSwitch : Duration.zero,
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: AppDimensions.rdMedallionIcon,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// « Non classés (aucune note) : TSHIMANGA ILUNGA Bénédicte ».
class _Unranked extends StatelessWidget {
  final List<PalmaresLine> lines;

  const _Unranked({required this.lines});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.rdNeutralCell)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _PalmaresProclamationCardState._side(context),
          vertical: AppDimensions.rdFriseGap,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.person_off_outlined,
              size: AppDimensions.rdTabIcon - 2,
              color: AppColors.textMutedAa,
            ),
            const SizedBox(width: AppSpacing.sm - 1),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: l10n.rpvUnranked,
                  children: [
                    const TextSpan(text: '  '),
                    TextSpan(
                      text: [
                        for (final l in lines) l.eleve.fullName,
                      ].join(', '),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                style: AppTypography.rdCardNote.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
