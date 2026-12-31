import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// D'où part une séance vide.
sealed class JournalStart {
  const JournalStart();
}

class JournalStartChapter extends JournalStart {
  const JournalStartChapter();
}

class JournalStartCopy extends JournalStart {
  final JournalLine from;

  const JournalStartCopy(this.from);
}

class JournalStartFree extends JournalStart {
  const JournalStartFree();
}

/// Les trois départs d'une séance vide : le chapitre au programme, la même
/// branche dans une autre classe ce jour-là, ou la page blanche.
class JournalSeanceStart extends StatelessWidget {
  final JournalLine line;
  final List<JournalLine> copies;

  /// `null` : un départ se prépare déjà.
  final ValueChanged<JournalStart>? onStart;

  const JournalSeanceStart({
    super.key,
    required this.line,
    required this.copies,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final planned = line.planned;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (planned != null)
          _choice(
            Icons.book_outlined,
            l10n.crsJnTake(planned.number, planned.title),
            l10n.crsJnTakeHint,
            const JournalStartChapter(),
            first: true,
          ),
        for (final from in copies)
          _choice(
            Icons.copy_rounded,
            l10n.crsJnCopy(from.classroomLabel),
            switch (JournalTexts.lesson(from)) {
              final lesson? => l10n.crsJnCopyHint(lesson),
              null => l10n.crsJnCopyBlank,
            },
            JournalStartCopy(from),
            warning: _differs(from)
                ? l10n.crsJnCopyOther(
                    from.chapter?.title ?? l10n.crsJnFreeChapter,
                  )
                : null,
          ),
        _choice(
          Icons.edit_outlined,
          l10n.crsJnFree,
          l10n.crsJnFreeHint,
          const JournalStartFree(),
          first: planned == null && copies.isEmpty,
        ),
      ],
    );
  }

  /// L'autre classe n'en est pas au chapitre au programme de celle-ci.
  bool _differs(JournalLine from) =>
      line.planned != null && from.chapter?.title != line.planned!.title;

  Widget _choice(
    IconData icon,
    String title,
    String hint,
    JournalStart start, {
    bool first = false,
    String? warning,
  }) => Material(
    color: first ? AppColors.crsNoticeTo : AppColors.surfaceRaised,
    shape: RoundedRectangleBorder(
      borderRadius: AppRadius.brLg,
      side: BorderSide(
        color: first ? AppColors.crsNoticeBorder : AppColors.border,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onStart == null ? null : () => onStart!(start),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Container(
              width: AppDimensions.crsTile,
              height: AppDimensions.crsTile,
              decoration: BoxDecoration(
                color: first ? AppColors.orDoux : AppColors.crsJnSoft,
                borderRadius: AppRadius.brMd,
              ),
              child: Icon(
                icon,
                size: AppDimensions.agendaActionIcon,
                color: AppColors.bleuProfond,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs / 2,
                children: [
                  Text(title, style: AppTypography.titleSmall),
                  Text(
                    hint,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (warning != null)
                    Text(
                      warning,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.warningInk,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    ),
  );
}
