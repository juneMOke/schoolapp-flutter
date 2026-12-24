import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_look.dart';

/// L'envol d'un document généré : son icône part de l'aperçu et se pose sur
/// l'onglet « Déjà générés » (M4). Rien en « réduire les animations ».
void flyDocument(
  BuildContext context, {
  required ResultDocumentKind kind,
  required GlobalKey from,
  required GlobalKey to,
}) {
  if (!resultsMotion(context)) return;
  final overlay = Overlay.maybeOf(context);
  final area = overlay?.context.findRenderObject();
  final start = from.currentContext?.findRenderObject();
  final end = to.currentContext?.findRenderObject();
  if (overlay == null ||
      area is! RenderBox ||
      start is! RenderBox ||
      end is! RenderBox ||
      !start.hasSize ||
      !end.hasSize) {
    return;
  }
  final a = start.localToGlobal(start.size.center(Offset.zero), ancestor: area);
  // Le second des deux onglets.
  final b = end.localToGlobal(
    Offset(
      math.min(end.size.width, AppDimensions.docPreviewWidth) * 0.7,
      end.size.height / 2,
    ),
    ancestor: area,
  );
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => IgnorePointer(
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: AppMotion.docFlight,
          curve: AppMotion.travelCurve,
          onEnd: entry.remove,
          builder: (_, t, child) => Stack(
            children: [
              Positioned(
                left:
                    a.dx + (b.dx - a.dx) * t - AppDimensions.docFlightSize / 2,
                top:
                    a.dy +
                    (b.dy - a.dy) * t -
                    AppDimensions.docFlightSize / 2 -
                    math.sin(t * math.pi) * AppDimensions.docFlightSize,
                child: Opacity(
                  opacity: t > 0.85 ? (1 - t) / 0.15 : 1,
                  child: Transform.scale(scale: 1 - 0.45 * t, child: child),
                ),
              ),
            ],
          ),
          child: Container(
            width: AppDimensions.docFlightSize,
            height: AppDimensions.docFlightSize,
            decoration: BoxDecoration(
              color: DocumentsLook.ink(kind),
              borderRadius: AppRadius.brMd,
              boxShadow: AppElevation.shadowRaised,
            ),
            child: Icon(
              DocumentsLook.icon(kind),
              size: AppSpacing.sectionGap,
              color: AppColors.surfaceRaised,
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
}
