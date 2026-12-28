import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le chargement : la barre d'outils, l'en-tête de la semaine et ses lignes.
/// [picker] : le choix de la classe se dessine aussi (première arrivée).
class TimetableSkeleton extends StatelessWidget {
  final bool picker;

  const TimetableSkeleton({super.key, this.picker = false});

  static const _rows = 6;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)!.classTimetableLoading,
    liveRegion: true,
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (picker)
            const TimetableCard(
              child: _Lines(count: 3, height: AppDimensions.agdTtChipHeight),
            ),
          const TimetableCard(
            child: _Lines(count: 1, height: AppDimensions.agdTtBarButton),
          ),
          const TimetableCard(
            child: _Lines(
              count: _rows,
              height: AppDimensions.timetableGridRowMinHeight,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Lines extends StatelessWidget {
  final int count;
  final double height;

  const _Lines({required this.count, required this.height});

  @override
  Widget build(BuildContext context) => Column(
    spacing: AppSpacing.sm,
    children: [
      for (var i = 0; i < count; i++)
        EteeloSkeletonBox(
          width: double.infinity,
          height: height,
          borderRadius: AppRadius.brMd,
        ),
    ],
  );
}
