import 'package:dartz/dartz.dart' show Either, Unit;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/publish_check.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/publish_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Publier : le résumé, ce qui retient la publication (conflit, hors programme,
/// case refusée, hors ligne, envoi en attente), et ce qui ne la retient pas —
/// des volumes incomplets. Publie sur place ; le tampon « Emploi du temps
/// publié » précède la fermeture. Rend le résultat, `null` si on renonce.
class PublishPopin extends StatefulWidget {
  final ClassTimetableView view;
  final bool online;
  final Future<Either<Failure, Unit>> Function() publish;

  const PublishPopin({
    super.key,
    required this.view,
    required this.online,
    required this.publish,
  });

  @override
  State<PublishPopin> createState() => _PublishPopinState();
}

class _PublishPopinState extends State<PublishPopin> {
  bool _busy = false;
  Either<Failure, Unit>? _done;

  /// Ce qu'on publie : la vue vivante perd son brouillon dès que c'est fait.
  ClassTimetableView? _sent;

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _sent = widget.view;
    });
    final result = await widget.publish();
    if (!mounted) return;
    result.fold(
      (_) => Navigator.of(context).pop(result),
      (_) => setState(() => _done = result),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final view = _sent ?? widget.view;
    final check = PublishCheck.of(view, online: widget.online);
    final done = _done;
    final submit = check.blocked || done != null ? null : _submit;
    return KubaPopin(
      width: AppDimensions.agdTtPopinWidth,
      overtitle: view.classroom.name.toUpperCase(),
      title: l10n.classTimetablePublishTitle,
      locked: _busy,
      onSubmit: submit,
      overlay: done == null
          ? null
          : EtConfirmOverlay(
              label: l10n.agdTtPublished,
              onDone: () => Navigator.of(context).pop(done),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          PublishSummary(view: view, check: check),
          if (check.sessions == 0)
            TimetableFinding.blocking(
              l10n.classTimetableRefusal('TIMETABLE_EMPTY'),
            )
          else if (!check.conflictsKnown)
            TimetableFinding.blocking(l10n.agdTtConflictsUnknown)
          else if (check.conflicts > 0)
            TimetableFinding.blocking(
              l10n.classTimetableConflictsBlocking(check.conflicts),
            )
          else
            TimetableFinding.good(l10n.classTimetableNoConflict),
          if (check.outOfProgramme > 0)
            TimetableFinding.blocking(
              l10n.classTimetablePublishOutOfProgramme(check.outOfProgramme),
            ),
          if (check.rejected > 0)
            TimetableFinding.blocking(
              l10n.classTimetablePublishRejected(check.rejected),
            ),
          if (!widget.online)
            TimetableFinding.blocking(l10n.classTimetablePublishOffline),
          if (check.pending)
            TimetableFinding.blocking(l10n.classTimetablePublishPending),
          if (check.nonConforming.isNotEmpty)
            PublishVolumes(lines: check.nonConforming),
          Text(
            l10n.classTimetablePublishConsequence,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.classTimetableCancel),
        ),
        KubaButton(
          label: l10n.classTimetablePublish,
          icon: Icons.send_outlined,
          busy: _busy,
          onPressed: submit,
        ),
      ],
    );
  }
}
