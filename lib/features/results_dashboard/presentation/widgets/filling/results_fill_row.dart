import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_fill_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe (R7) : son état, sa jauge et ce qui manque en clair. Toute la
/// ligne ouvre « Ce qui manque ».
class ResultsFillRow extends StatefulWidget {
  final ResultsClassFill classe;
  final VoidCallback onOpen;

  const ResultsFillRow({super.key, required this.classe, required this.onOpen});

  @override
  State<ResultsFillRow> createState() => _ResultsFillRowState();
}

class _ResultsFillRowState extends State<ResultsFillRow> {
  bool _hover = false;
  bool _focus = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = widget.classe;
    final look = ResultsFillLook.of(l10n, c.state);
    final motion = resultsMotion(context);
    final percent = c.counts.percent;
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          c.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.rdClassName.copyWith(
            color: AppColors.bleuProfond,
          ),
        ),
        Text(
          l10n.rdClassSize(c.students, c.courses),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMutedAa,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
    final gauge = ResultsGauge(
      percent: percent?.toDouble(),
      color: look.color,
      track: AppColors.rdNeutralSoft,
      height: AppDimensions.rdRowGaugeHeight,
    );
    final figure = Text(
      percent == null ? '—' : '$percent %',
      textAlign: TextAlign.end,
      maxLines: 1,
      style: AppTypography.resultsBannerControl.copyWith(
        color: look.ink,
        fontWeight: FontWeight.w700,
      ),
    );
    final eye = AnimatedScale(
      scale: _hover && motion ? 1.06 : 1,
      duration: motion ? AppMotion.medium : Duration.zero,
      child: AnimatedContainer(
        duration: motion ? AppMotion.medium : Duration.zero,
        width: AppDimensions.rdRowEye,
        height: AppDimensions.rdRowEye,
        decoration: BoxDecoration(
          color: _hover ? AppColors.bleuArdoise : AppColors.rdEye,
          borderRadius: BorderRadius.circular(AppDimensions.rdRowEyeRadius),
        ),
        child: Icon(
          Icons.visibility_outlined,
          size: AppDimensions.rdRowEyeIcon,
          color: _hover ? AppColors.surfaceRaised : AppColors.bleuArdoise,
        ),
      ),
    );
    return Semantics(
      button: true,
      excludeSemantics: true,
      onTap: widget.onOpen,
      label: l10n.rdRowSemantics(
        c.name,
        percent == null ? l10n.rdNoPercent : l10n.rdPercentEntered(percent),
        look.label,
      ),
      child: AnimatedScale(
        scale: _down && motion ? 0.995 : 1,
        duration: motion ? AppMotion.micro : Duration.zero,
        child: Material(
          color: _hover ? AppColors.rdHeadOpen : AppColors.surfaceRaised,
          child: InkWell(
            onTap: widget.onOpen,
            onHover: (v) => setState(() => _hover = v),
            onHighlightChanged: (v) => setState(() => _down = v),
            onFocusChange: (v) => setState(() => _focus = v),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: _focus
                    ? Border.all(
                        color: AppColors.orDoux,
                        width: AppDimensions.motionFocusRing,
                      )
                    : Border(
                        left: BorderSide(
                          color: _hover ? look.color : Colors.transparent,
                          width: AppDimensions.rdRowEdge,
                        ),
                      ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) =>
                    constraints.maxWidth >= AppBreakpoints.resultsFillRowMin
                    ? _wide(name, gauge, figure, eye)
                    : _stacked(name, gauge, figure, eye),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _wide(Widget name, Widget gauge, Widget figure, Widget eye) =>
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppDimensions.rdRowHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.rdTabPad,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              SizedBox(width: AppDimensions.rdRowName, child: name),
              SizedBox(
                width: AppDimensions.rdRowState,
                child: ResultsFillPill(state: widget.classe.state),
              ),
              const SizedBox(width: AppSpacing.lg),
              SizedBox(width: AppDimensions.rdRowGauge, child: gauge),
              SizedBox(width: AppDimensions.rdRowPercent, child: figure),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: ResultsFillMissing(classe: widget.classe)),
              const SizedBox(width: AppSpacing.md),
              eye,
            ],
          ),
        ),
      );

  Widget _stacked(Widget name, Widget gauge, Widget figure, Widget eye) =>
      Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: name),
                const SizedBox(width: AppSpacing.sm),
                ResultsFillPill(state: widget.classe.state, short: true),
                const SizedBox(width: AppSpacing.sm),
                eye,
              ],
            ),
            const SizedBox(height: AppSpacing.tight),
            Row(
              children: [
                Expanded(child: gauge),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: AppDimensions.rdRowPercent,
                  ),
                  child: figure,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.tight),
            ResultsFillMissing(classe: widget.classe, maxLines: 2),
          ],
        ),
      );
}

/// Deux manques au plus, les cours sans aucune note d'abord et en rouge, puis
/// « +3 » ; et la dernière relance.
class ResultsFillMissing extends StatelessWidget {
  final ResultsClassFill classe;
  final int maxLines;

  const ResultsFillMissing({
    super.key,
    required this.classe,
    this.maxLines = 1,
  });

  static const _shown = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final base = AppTypography.resultsBannerText.copyWith(
      color: AppColors.textMutedAa,
    );
    final missing = classe.missing;
    if (missing.isEmpty) {
      final ready = classe.state == ResultsFillState.ready;
      return Text(
        ready
            ? l10n.rdAllEntered
            : l10n.rdNothingExpected(ResultsUnitScope.of(context)),
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: base.copyWith(color: ready ? AppColors.rdReadyInk : null),
      );
    }
    final reminded = classe.reminder?.at;
    const strong = TextStyle(fontWeight: FontWeight.w600);
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, m) in missing.take(_shown).indexed) ...[
            if (i > 0) const TextSpan(text: ' · '),
            TextSpan(
              text: m.label,
              style: strong.copyWith(
                color: m.empty ? AppColors.rdLateInk : AppColors.bleuProfond,
              ),
            ),
            TextSpan(
              text:
                  ' ${m.empty ? l10n.rdNoMark : l10n.rdStudentsParen(m.students)}',
              style: m.empty
                  ? const TextStyle(color: AppColors.rdLateInk)
                  : null,
            ),
          ],
          if (missing.length > _shown)
            TextSpan(
              text: ' ${l10n.rdMore(missing.length - _shown)}',
              style: strong.copyWith(color: AppColors.bleuArdoise),
            ),
          if (reminded != null)
            TextSpan(
              text:
                  ' · ${l10n.rdReminded(ResultsFormat.instant(context, reminded))}',
            ),
        ],
      ),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: base,
    );
  }
}
