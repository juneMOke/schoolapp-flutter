import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le nombre de jours écoulés depuis [moment], jamais négatif.
int daysSince(DateTime moment, DateTime today) => CalendarDays.between(
  CalendarDays.of(moment.toLocal()),
  today,
).clamp(0, 1 << 20);

/// Le menu « ⋮ » d'un calendrier : « Dupliquer pour … », « Supprimer le
/// brouillon ». Rien si aucun des deux n'est permis.
class CalendarMenu extends StatelessWidget {
  final Color color;
  final String? duplicateYear;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;

  const CalendarMenu({
    super.key,
    this.color = AppColors.textMuted,
    this.duplicateYear,
    this.onDuplicate,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final year = duplicateYear;
    if (year == null && onDelete == null) return const SizedBox.shrink();
    return PopupMenuButton<void>(
      tooltip: l10n.schoolCalendarMoreActions,
      icon: Icon(Icons.more_vert_rounded, color: color),
      itemBuilder: (_) => [
        if (year != null)
          _item(
            Icons.copy_rounded,
            l10n.schoolCalendarDuplicateFor(year),
            AppColors.bleuArdoise,
            onDuplicate,
          ),
        if (onDelete != null)
          _item(
            Icons.delete_outline_rounded,
            l10n.agdCalDeleteDraft,
            AppColors.error,
            onDelete,
          ),
      ],
    );
  }

  PopupMenuItem<void> _item(
    IconData icon,
    String label,
    Color ink,
    VoidCallback? onTap,
  ) => PopupMenuItem<void>(
    onTap: onTap,
    child: Row(
      spacing: AppSpacing.sm,
      children: [
        Icon(icon, size: AppDimensions.detailMiniIconSize, color: ink),
        Flexible(child: Text(label)),
      ],
    ),
  );
}
