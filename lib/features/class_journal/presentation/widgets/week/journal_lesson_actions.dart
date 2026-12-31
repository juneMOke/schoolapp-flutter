import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/session_write_gate.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'une séance laisse faire, selon où elle en est.
class JournalLessonCalls {
  final VoidCallback onSee;

  /// `null` : le journal se lit seulement.
  final VoidCallback? onWrite;
  final VoidCallback? onFill;

  const JournalLessonCalls({required this.onSee, this.onWrite, this.onFill});
}

/// Les gestes d'une séance : « Remplir » ou « Préparer » d'un coup,
/// « Compléter » une séance commencée, écrire, voir.
class JournalLessonActions extends StatelessWidget {
  final JournalLine line;
  final bool due;
  final bool busy;
  final bool expand;
  final JournalLessonCalls calls;

  const JournalLessonActions({
    super.key,
    required this.line,
    required this.due,
    required this.busy,
    required this.calls,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onWrite = calls.onWrite;
    final eye = EteeloRowEyeButton(
      tooltip: l10n.crsJnSee,
      onPressed: calls.onSee,
    );
    if (onWrite == null) return _row([eye]);
    final main = line.isFilled
        ? null
        : KubaButton(
            label: !line.isBlank
                ? l10n.crsJnComplete
                : due
                ? l10n.crsJnFill
                : l10n.crsJnPrepare,
            icon: line.isBlank
                ? Icons.auto_awesome_outlined
                : Icons.edit_outlined,
            tone: KubaButtonTone.secondary,
            squared: true,
            dense: true,
            busy: busy,
            onPressed: line.isBlank ? calls.onFill ?? onWrite : onWrite,
          );
    return SessionWriteGate(
      child: _row([
        if (main != null) expand ? Expanded(child: main) : main,
        // « Compléter » ouvre déjà la saisie : pas de second crayon.
        if (main == null || line.isBlank && !expand)
          IconButton(
            tooltip: line.isBlank ? l10n.crsJnWrite : l10n.crsJnEdit,
            onPressed: onWrite,
            icon: const Icon(
              Icons.edit_outlined,
              size: AppDimensions.agendaActionIcon,
            ),
            style: IconButton.styleFrom(
              foregroundColor: AppColors.bleuProfond,
              fixedSize: const Size.square(AppDimensions.minTouchTarget),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.brMd,
                side: BorderSide(color: AppColors.border),
              ),
            ),
          ),
        eye,
      ]),
    );
  }

  Widget _row(List<Widget> children) => Row(
    mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.end,
    spacing: AppSpacing.sm,
    children: children,
  );
}
