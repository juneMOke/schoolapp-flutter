import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/result_documents/presentation/widgets/generate/documents_grid.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_frame.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les sept documents : trois par rangée, deux au téléphone — où seule la
/// description du document choisi se lit, sous la grille.
class DocumentsKindGrid extends StatelessWidget {
  final List<ResultDocumentKind> kinds;
  final ResultDocumentKind selected;
  final ValueChanged<ResultDocumentKind> onPick;

  const DocumentsKindGrid({
    super.key,
    required this.kinds,
    required this.selected,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = ResultsHeroFrame.isNarrow(context);
      final columns = compact
          ? 2
          : DocumentsGrid.fit(
              context,
              constraints.maxWidth,
              AppBreakpoints.documentsKindMin,
              most: 4,
            );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.docCellGap,
        children: [
          DocumentsGrid(
            columns: columns,
            children: [
              for (final kind in kinds)
                DocumentsKindCard(
                  kind: kind,
                  selected: kind == selected,
                  compact: compact,
                  onTap: () => onPick(kind),
                ),
            ],
          ),
          if (compact)
            Text(
              DocumentsLook.note(
                AppLocalizations.of(context)!,
                selected,
                ResultsUnitScope.of(context),
              ),
              style: AppTypography.rdCardNote.copyWith(
                color: AppColors.textSecondary,
                height: 1.25,
              ),
            ),
        ],
      );
    },
  );
}

/// Une carte de document. Choisie, son icône rebondit et une coche surgit.
class DocumentsKindCard extends StatelessWidget {
  final ResultDocumentKind kind;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const DocumentsKindCard({
    super.key,
    required this.kind,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ink = DocumentsLook.ink(kind);
    final label = DocumentsLook.label(l10n, kind);
    final note = DocumentsLook.note(l10n, kind, ResultsUnitScope.of(context));
    const radius = BorderRadius.all(
      Radius.circular(AppDimensions.docKindRadius),
    );
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$label. $note',
      excludeSemantics: true,
      onTap: onTap,
      child: ResultsHover(
        builder: (context, hovered) => AnimatedContainer(
          duration: resultsMotion(context) ? AppMotion.medium : Duration.zero,
          decoration: BoxDecoration(
            color: selected
                ? DocumentsLook.wash(kind)
                : AppColors.surfaceRaised,
            borderRadius: radius,
            border: Border.all(
              color: selected || hovered ? ink : AppColors.docCardLine,
            ),
            boxShadow: selected ? AppElevation.shadowRaised : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DocumentsIconBounce(
                          active: selected,
                          child: Container(
                            width: AppDimensions.docKindIconBox,
                            height: AppDimensions.docKindIconBox,
                            decoration: BoxDecoration(
                              color: selected ? ink : DocumentsLook.soft(kind),
                              borderRadius: BorderRadius.circular(
                                AppDimensions.rdMedallionRadius,
                              ),
                            ),
                            child: Icon(
                              DocumentsLook.icon(kind),
                              size: AppDimensions.rdMedallionIcon,
                              color: selected ? AppColors.surfaceRaised : ink,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (selected)
                          Transform.translate(
                            offset: const Offset(
                              AppSpacing.xs / 2,
                              -AppSpacing.xs / 2,
                            ),
                            child: ResultsPop(
                              child: Container(
                                width: AppDimensions.docKindCheck,
                                height: AppDimensions.docKindCheck,
                                decoration: BoxDecoration(
                                  color: ink,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: AppDimensions.rdStateIcon,
                                  color: AppColors.surfaceRaised,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.tight),
                    Text(
                      label,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.bleuProfond,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                        letterSpacing: 0,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        note,
                        style: AppTypography.rdCardNote.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: AppTypography.bodySmall.fontSize,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Le rebond d'une icône qu'on choisit : grossit en penchant, puis se pose.
class DocumentsIconBounce extends StatefulWidget {
  final bool active;
  final Widget child;

  const DocumentsIconBounce({
    super.key,
    required this.active,
    required this.child,
  });

  @override
  State<DocumentsIconBounce> createState() => _DocumentsIconBounceState();
}

class _DocumentsIconBounceState extends State<DocumentsIconBounce>
    with SingleTickerProviderStateMixin {
  static const _tilt = 6 * math.pi / 180;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.entranceSlow,
    value: 1,
  );
  static final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.22), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.22, end: 0.94), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 0.94, end: 1), weight: 30),
  ]);
  static final _angle = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -_tilt), weight: 35),
    TweenSequenceItem(
      tween: Tween(begin: -_tilt, end: _tilt / 2),
      weight: 35,
    ),
    TweenSequenceItem(tween: Tween(begin: _tilt / 2, end: 0), weight: 30),
  ]);

  @override
  void didUpdateWidget(covariant DocumentsIconBounce oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && resultsMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) => Transform.rotate(
      angle: _angle.evaluate(_c),
      child: Transform.scale(scale: _scale.evaluate(_c), child: child),
    ),
  );
}
