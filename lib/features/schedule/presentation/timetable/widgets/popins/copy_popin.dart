import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/copy_source.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_copy_plan.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/copy_popin_parts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/copy_source_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Copier l'emploi du temps d'une autre classe de même grille : la source, puis
/// l'aperçu (reprises, conflits, sans équivalent) calculé par la fonction même
/// de la copie. Rend la source choisie ; la première est déjà choisie.
class CopyPopin extends StatefulWidget {
  final ClassTimetableView target;
  final List<CopySource> sources;

  const CopyPopin({super.key, required this.target, required this.sources});

  @override
  State<CopyPopin> createState() => _CopyPopinState();
}

class _CopyPopinState extends State<CopyPopin> {
  late CopySource? _source = widget.sources.firstOrNull;

  void _submit() => Navigator.of(context).pop(_source);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final target = widget.target;
    final source = _source;
    final result = source == null
        ? null
        : TimetableCopyPlan.of(target, source).result;
    // Rien de repris : copier viderait le brouillon sans rien poser.
    final canCopy = result != null && result.taken > 0;
    return KubaPopin(
      width: AppDimensions.agdTtPopinWidth,
      overtitle: l10n
          .classTimetableCopyEyebrow(target.classroom.name)
          .toUpperCase(),
      title: l10n.classTimetableCopyTitle,
      onSubmit: canCopy ? _submit : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(
            source == null ? l10n.classTimetableCopyNone : l10n.agdTtCopyHint,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          for (final s in widget.sources)
            CopySourceCard(
              source: s,
              target: target,
              selected: s == source,
              onTap: () => setState(() => _source = s),
            ),
          if (result != null) ...[
            CopyBalance(result: result),
            if (result.conflicts > 0)
              EteeloNotice.tinted(
                message: l10n.agdTtCopyWarning(result.conflicts),
                icon: Icons.block_rounded,
                ink: AppColors.error,
                background: AppColors.agdTtConflictSurface,
              ),
            EteeloNotice.tinted(
              message: l10n.classTimetableCopyNotice,
              icon: Icons.info_outline_rounded,
              ink: AppColors.timetableHintInk,
              background: AppColors.timetableHintSurface,
              border: AppColors.timetableHintBorder,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.classTimetableCancel),
        ),
        KubaButton(
          label: l10n.classTimetableCopySubmit,
          icon: Icons.copy_outlined,
          onPressed: canCopy ? _submit : null,
        ),
      ],
    );
  }
}
