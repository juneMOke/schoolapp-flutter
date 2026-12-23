import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_line_body.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/widgets/collect_line_head.dart';

/// Un frais ouvert (R5, R6) : case, libellé, échéance ; à droite « réglé
/// en entier » / « acompte » (cochée) ou « reste à payer ». Cochée, elle
/// s'ouvre sur « Il paie en », le montant et sa répartition (M8).
class CollectLineCard extends StatelessWidget {
  final CollectLine line;
  final CollectOutcome? outcome;
  final Color edge;
  final DateTime today;
  final int? rateMicros;

  /// Carte étroite (téléphone, texte agrandi) : les champs s'empilent.
  final bool stacked;
  final VoidCallback onToggle;
  final ValueChanged<String> onPayIn;
  final void Function(int? cents, CollectDriver driver) onTyped;

  const CollectLineCard({
    super.key,
    required this.line,
    required this.outcome,
    required this.edge,
    required this.today,
    required this.rateMicros,
    required this.stacked,
    required this.onToggle,
    required this.onPayIn,
    required this.onTyped,
  });

  @override
  Widget build(BuildContext context) => EtHoverLift(
    borderRadius: AppRadius.brMd,
    lift: AppDimensions.finCollectHoverLift,
    builder: (context, hovered) => _card(context, hovered),
  );

  Widget _card(BuildContext context, bool hovered) {
    final checked = line.checked;
    return AnimatedContainer(
      duration: etDuration(context, AppMotion.standard),
      curve: AppMotion.outCurve,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: checked || hovered
              ? edge.withValues(alpha: 0.6)
              : AppColors.border,
        ),
        // M8 : la ligne cochée prend une ombre.
        boxShadow: [
          if (checked)
            const BoxShadow(
              color: AppColors.rtbPanelShadow,
              blurRadius: AppSpacing.md,
              offset: Offset(0, AppSpacing.xs),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brMd,
        child: Stack(
          children: [
            // La couleur du frais, de la gauche vers le blanc.
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: checked ? 1 : 0,
                duration: etDuration(context, AppMotion.standard),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        edge.withValues(alpha: 0.1),
                        edge.withValues(alpha: 0),
                      ],
                      stops: const [0, AppDimensions.finCollectGradientStop],
                    ),
                  ),
                ),
              ),
            ),
            // M8 : la bande du frais s'élargit de 4 à 6.
            AnimatedPositioned(
              duration: etDuration(context, AppMotion.entrance),
              curve: AppMotion.outCurve,
              left: 0,
              top: 0,
              bottom: 0,
              width: checked
                  ? AppDimensions.finCollectEdgeChecked
                  : AppDimensions.finBillAccountEdge,
              child: ColoredBox(color: edge),
            ),
            Material(
              type: MaterialType.transparency,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CollectLineHead(
                    line: line,
                    outcome: outcome,
                    edge: edge,
                    today: today,
                    onToggle: onToggle,
                  ),
                  EteeloDisclosure(
                    open: checked,
                    child: CollectLineBody(
                      line: line,
                      outcome: outcome,
                      rateMicros: rateMicros,
                      stacked: stacked,
                      onPayIn: onPayIn,
                      onTyped: onTyped,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
