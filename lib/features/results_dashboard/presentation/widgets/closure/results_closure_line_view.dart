import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_closing_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_prep.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_progress.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/closure/results_closure_track.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne de clôture (une par rythme) : la frise des périodes, la
/// préparation, la tâche qui tourne, puis les gestes — Rouvrir la dernière
/// close, Clôturer la suivante.
class ResultsClosureLineView extends StatelessWidget {
  final ResultsClosureLine line;
  final List<ResultsFriseCase> cases;
  final SchoolClosingState closing;

  /// Le libellé du rythme, en rythme mixte (« Primaire »).
  final String? caption;
  final VoidCallback? onClose;
  final VoidCallback? onReopen;

  const ResultsClosureLineView({
    super.key,
    required this.line,
    required this.cases,
    required this.closing,
    this.caption,
    this.onClose,
    this.onReopen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mine = closing.cibleKey != null && closing.cibleKey == line.cibleKey;
    final running = mine && closing.busy;
    final reopenable = line.rouvrable;
    final String footer;
    if (line.allClosed) {
      footer = l10n.rtbClosureNothing;
    } else if (line.refusCloture != null) {
      footer = line.refusCloture!.message ?? l10n.rtbClosureRefused;
    } else if (line.elevesSansNote > 0) {
      footer = l10n.rtbClosureCanCloseAnyway(line.code ?? '');
    } else {
      footer = l10n.rtbClosureAllReady;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (caption != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.spacingS),
            child: Text(
              caption!,
              style: AppTextStyles.bodyStrong.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        if (cases.isNotEmpty) ...[
          ResultsClosureTrack(cases: cases, currentKey: line.cibleKey),
          const SizedBox(height: AppDimensions.spacingM),
        ],
        if (!line.allClosed) ResultsClosurePrep(line: line),
        if (mine && closing.status != SchoolClosingStatus.idle) ...[
          const SizedBox(height: AppDimensions.spacingM),
          ResultsClosureProgress(state: closing),
        ],
        const Divider(height: AppDimensions.spacingXL),
        // Le message à gauche, les gestes à droite (maquette) ; en deçà, les
        // gestes passent sous le message.
        LayoutBuilder(
          builder: (context, constraints) {
            final message = Text(
              footer,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            );
            final actions = <Widget>[
              if (reopenable != null && onReopen != null)
                Tooltip(
                  message: reopenable.possible
                      ? ''
                      : reopenable.refus?.message ?? l10n.rtbReopenImpossible,
                  child: EteeloButton.ghost(
                    label: l10n.rtbReopenCode(reopenable.code),
                    icon: Icons.replay,
                    onPressed: reopenable.possible && !running
                        ? onReopen
                        : null,
                    fullWidth: false,
                  ),
                ),
              if (!line.allClosed && onClose != null)
                EteeloButton.primary(
                  label: l10n.rtbCloseCode(line.code ?? ''),
                  icon: Icons.lock_outline,
                  onPressed: line.peutCloturer && !running ? onClose : null,
                  fullWidth: false,
                ),
            ];
            if (constraints.maxWidth < AppDimensions.rtbWatchInlineMin) {
              return Wrap(
                spacing: AppDimensions.spacingS,
                runSpacing: AppDimensions.spacingS,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [message, ...actions],
              );
            }
            return Row(
              children: [
                Expanded(child: message),
                for (final a in actions) ...[
                  const SizedBox(width: AppDimensions.spacingS),
                  a,
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
