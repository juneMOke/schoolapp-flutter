import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le refus du dernier envoi, au-dessus de l'étape ; rien sans refus.
class WizardProblem extends StatelessWidget {
  final String? problem;
  final Widget child;

  const WizardProblem({super.key, required this.problem, required this.child});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (problem case final problem?)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Semantics(
            liveRegion: true,
            child: EteeloNotice.error(problem),
          ),
        ),
      child,
    ],
  );
}
