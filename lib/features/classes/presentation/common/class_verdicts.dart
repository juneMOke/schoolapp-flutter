import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Dit ce que le serveur a changé à un mouvement envoyé d'ici : les classes
/// viennent d'être corrigées, sans quoi personne ne saurait pourquoi.
class ClassVerdicts extends StatefulWidget {
  final Widget child;

  const ClassVerdicts({super.key, required this.child});

  @override
  State<ClassVerdicts> createState() => _ClassVerdictsState();
}

class _ClassVerdictsState extends State<ClassVerdicts> {
  late final StreamSubscription<MovementVerdict> _verdicts;

  @override
  void initState() {
    super.initState();
    _verdicts = getIt<ClassroomMovementChangeBus>().verdicts.listen(_say);
  }

  @override
  void dispose() {
    unawaited(_verdicts.cancel());
    super.dispose();
  }

  void _say(MovementVerdict verdict) {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (verdict.refusal != null) {
      AppSnackBar.showWarning(context, l10n.clsListRefusedAll);
    } else if (verdict.enrollmentRefused > 0) {
      AppSnackBar.showWarning(
        context,
        l10n.clsListEnrollmentRefused(verdict.enrollmentRefused),
      );
    } else if (verdict.skipped > 0) {
      AppSnackBar.showWarning(context, l10n.clsListRefused(verdict.skipped));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
