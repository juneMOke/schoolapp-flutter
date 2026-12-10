import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_provisional_banner.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';

/// Le bandeau provisoire d'une classe : le bandeau partagé, sur l'en-tête.
class ClassResultsProvisionalBanner extends StatelessWidget {
  final ClassResultsHeader header;
  final VoidCallback? onOpenEntry;

  const ClassResultsProvisionalBanner({
    super.key,
    required this.header,
    this.onOpenEntry,
  });

  static bool shows(ClassResultsHeader header) =>
      ResultsProvisionalBanner.shows(
        motifs: header.motifs,
        provisional: header.provisoire,
      );

  @override
  Widget build(BuildContext context) => ResultsProvisionalBanner(
    motifs: header.motifs,
    provisional: header.provisoire,
    onOpenEntry: onOpenEntry,
  );
}
