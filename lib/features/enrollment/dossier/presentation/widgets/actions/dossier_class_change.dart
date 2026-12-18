import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_actions.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/domain/entities/level_correction_options.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/domain/entities/level_correction_subject.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/presentation/bloc/level_correction_status_cubit.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/presentation/level_correction_flow.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// G3 : ce que change « Changer de classe » — l'inscription, sa classe
/// actuelle et les classes de l'année. Q7 : toujours possible, même après un
/// paiement ; le serveur recalcule les frais.
class DossierClassChange {
  final LevelCorrectionSubject subject;
  final List<LevelOption> levels;

  const DossierClassChange({required this.subject, required this.levels});
}

/// « Changer de classe », dans l'encadré « Classe demandée ». Éteint tant
/// qu'une correction attend le serveur ou n'est pas encore descendue
/// (`blocksNewCorrection`) ; une fois réglée, la page se relit
/// (`LevelCorrectionScope.onSettled`, historique « Classe changée »).
class DossierClassChangeButton extends StatelessWidget {
  final DossierClassChange change;

  const DossierClassChangeButton({super.key, required this.change});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pending = context.select<LevelCorrectionStatusCubit, bool>(
      (cubit) => cubit.state.blocksNewCorrection,
    );
    return DossierOutlineButton(
      icon: Icons.swap_vert_rounded,
      label: l10n.pdChangeClass,
      semanticLabel: l10n.pdChangeClass,
      onTap: pending
          ? null
          : () => LevelCorrectionFlow.open(
              context,
              subject: change.subject,
              levels: change.levels,
            ),
    );
  }
}
