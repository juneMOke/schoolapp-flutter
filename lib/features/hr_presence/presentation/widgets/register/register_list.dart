import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_page_size_picker.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_footer.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_row.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste détaillée : la légende, les incidents à justifier, une page
/// d'agents et le pied.
class RegisterList extends StatefulWidget {
  final StaffDayRegister register;
  final StaffDayQuery query;
  final double width;
  final bool canEdit;

  const RegisterList({
    super.key,
    required this.register,
    required this.query,
    required this.width,
    required this.canEdit,
  });

  @override
  State<RegisterList> createState() => _RegisterListState();
}

class _RegisterListState extends State<RegisterList> {
  int _page = 1;
  int _size = HrPageSizePicker.sizes.first;

  @override
  void didUpdateWidget(RegisterList old) {
    super.didUpdateWidget(old);
    // Un autre filtre ou un autre jour repart de la première page ; un
    // pointage, non : la ligne qu'on vient de toucher reste sous le doigt.
    if (old.query != widget.query || old.register.day != widget.register.day) {
      _page = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = widget.register.rows;
    final pages = (rows.length / _size).ceil().clamp(1, rows.length + 1);
    final page = _page.clamp(1, pages);
    final first = (page - 1) * _size;
    final shown = rows.skip(first).take(_size).toList();
    final stacked = widget.width < AppBreakpoints.hrRegisterPhoneMax;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Legend(
          toJustify: widget.register.toJustify,
          showGesture: widget.canEdit,
        ),
        const SizedBox(height: AppSpacing.md),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.border),
            boxShadow: AppElevation.shadowCard,
          ),
          child: ClipRRect(
            borderRadius: AppRadius.brCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!stacked) const _Header(),
                for (final (index, row) in shown.indexed) ...[
                  if (index > 0)
                    const Divider(height: 1, color: AppColors.border),
                  RegisterListRow(
                    key: ValueKey(row.member.id),
                    row: row,
                    frozen: widget.register.frozen,
                    stacked: stacked,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        RegisterListFooter(
          range: l10n.hrDashRange(first + 1, first + shown.length, rows.length),
          size: _size,
          page: page,
          pages: pages,
          onSize: (size) => setState(() {
            _size = size;
            _page = 1;
          }),
          onPage: (value) => setState(() => _page = value),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.labelMedium.copyWith(
      color: AppColors.textOnDark,
      fontWeight: FontWeight.w700,
    );
    return Container(
      color: AppColors.terreCuite,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text(l10n.hrPresRegColAgent, style: style)),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: AppDimensions.hrPresRegStatusColumn,
            child: Text(l10n.hrPresRegColStatus, style: style),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(flex: 4, child: Text(l10n.hrPresRegColLate, style: style)),
        ],
      ),
    );
  }
}

/// « Touchez un statut (retouchez-le pour l'effacer) », ses trois teintes, et
/// combien d'incidents attendent un motif.
class _Legend extends StatelessWidget {
  final int toJustify;

  /// Sans droit, ou sur un jour figé, le mode d'emploi n'a pas lieu d'être.
  final bool showGesture;

  const _Legend({required this.toJustify, required this.showGesture});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (showGesture) ...[
          Text(l10n.hrPresRegLegend, style: caption),
          for (final status in const [
            PresenceStatus.present,
            PresenceStatus.late,
            PresenceStatus.absent,
          ])
            _chip(PresenceTone.of(status), PresenceLabels.status(l10n, status)),
        ],
        if (toJustify > 0)
          Text(
            l10n.presenceMarkToJustify(toJustify),
            style: caption.copyWith(
              color: AppColors.presenceMarkLateInk,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _chip(PresenceTone tone, String label) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: tone.soft,
      borderRadius: AppRadius.brPill,
      border: Border.all(color: tone.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        Icon(tone.icon, size: AppSpacing.md, color: tone.ink),
        Text(label, style: AppTypography.labelSmall.copyWith(color: tone.ink)),
      ],
    ),
  );
}
