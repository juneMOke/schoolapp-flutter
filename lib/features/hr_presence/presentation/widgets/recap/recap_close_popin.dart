import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/recap/hr_recap_closing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_close_strip.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/recap/recap_text.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/staff_attendance_notices.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum _Phase { asking, locking, done }

/// « Transmettre septembre 2026 à la Paie ? » : ce que le mois coûte, ce qui
/// s'y retient. S'il reste des jours non pointés, leur nombre se confirme —
/// la case n'est jamais cochée d'avance. Rend `true` une fois le mois clos.
class RecapClosePopin extends StatefulWidget {
  final HrAttendanceRecap recap;

  /// Le jour où l'on clôt, `AAAA-MM-JJ`.
  final String today;
  final Future<StaffAttendanceNotice?> Function() onClose;

  const RecapClosePopin({
    super.key,
    required this.recap,
    required this.today,
    required this.onClose,
  });

  @override
  State<RecapClosePopin> createState() => _RecapClosePopinState();
}

class _RecapClosePopinState extends State<RecapClosePopin> {
  _Phase _phase = _Phase.asking;
  bool _confirmed = false;

  bool get _ready =>
      _phase == _Phase.asking && (widget.recap.unscored == 0 || _confirmed);

  Future<void> _close() async {
    if (!_ready) return;
    setState(() => _phase = _Phase.locking);
    // L'écriture locale est instantanée : on laisse lire « Verrouillage… ».
    final hold = Future<void>.delayed(etDuration(context, AppMotion.savePulse));
    final notice = await widget.onClose();
    await hold;
    if (!mounted) return;
    if (notice?.kind != StaffAttendanceNoticeKind.monthClosed) {
      if (notice != null) showStaffAttendanceNotice(context, notice);
      Navigator.of(context).pop(false);
      return;
    }
    setState(() => _phase = _Phase.done);
    await Future<void>.delayed(AppMotion.confirm);
    // Refermée entre-temps, elle emporterait la page du dessous.
    if (mounted && (ModalRoute.of(context)?.isActive ?? false)) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final recap = widget.recap;
    final asking = _phase == _Phase.asking;
    return KubaPopin(
      overtitle: l10n.hrPresRecapDialogOvertitle.toUpperCase(),
      title: l10n.hrPresRecapDialogTitle(RecapText.month(context, recap.month)),
      width: AppDimensions.hrPresRecapDialog,
      locked: !asking,
      onSubmit: _ready ? () => unawaited(_close()) : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (recap.hasPay) RecapCloseStrip(recap: recap),
          ..._facts(l10n),
          ?_hourlyWarning(l10n),
          if (recap.unscored > 0) _confirmation(l10n, asking),
        ],
      ),
      actions: [
        if (asking)
          KubaButton(
            label: l10n.hrPresRecapDialogCancel,
            tone: KubaButtonTone.outline,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        Semantics(
          liveRegion: true,
          child: _phase == _Phase.done
              ? _Done(label: l10n.hrPresRecapDialogDone)
              : KubaButton(
                  label: asking
                      ? l10n.hrPresRecapDialogClose
                      : l10n.hrPresRecapDialogBusy,
                  icon: Icons.lock_outline,
                  busy: !asking,
                  onPressed: _ready ? () => unawaited(_close()) : null,
                ),
        ),
      ],
    );
  }

  List<Widget> _facts(AppLocalizations l10n) {
    final recap = widget.recap;
    final hours = recap.totals.hourAmounts ?? const [];
    // Les heures de vacation : celles des agents payés à l'heure seulement.
    final minutes = recap.staff
        .where((row) => row.agent.isHourly)
        .fold(0, (sum, row) => sum + row.workedMinutes);
    final kept = recap.staff.where(
      (row) => (row.pay?.absenceDeductionInCents ?? 0) > 0,
    );
    return [
      if (minutes > 0)
        RecapFact(
          icon: Icons.payments_outlined,
          title: [
            l10n.hrPresRecapDialogHours(PresenceLabels.hours(l10n, minutes)),
            if (hours.isNotEmpty)
              hours
                  .map((m) => RecapText.money(m.amountInCents, m.currency))
                  .join(' + '),
          ].join(' · '),
          detail: l10n.hrPresRecapDialogHoursBody,
        ),
      RecapFact(
        icon: Icons.highlight_off,
        title: l10n.hrPresRecapDialogAbsences(recap.totals.unjustifiedAbsences),
        detail: !recap.hasPay
            ? l10n.hrPresRecapDialogAbsencesPlain
            : recap.absenceDeductionEnabled
            ? l10n.hrPresRecapDialogAbsencesKept(kept.length)
            : l10n.hrPresRecapDialogAbsencesOff,
      ),
      RecapFact(
        icon: Icons.schedule,
        title: l10n.hrPresRecapDialogLates(recap.totals.lateMinutes),
        detail: l10n.hrPresRecapDialogLatesBody,
      ),
    ];
  }

  /// Clore avant la fin du mois civil ferme aussi les jours restants, où un
  /// vacataire à l'heure peut encore prester.
  Widget? _hourlyWarning(AppLocalizations l10n) {
    final count = HrRecapClosing.hourlyCutShort(widget.recap, widget.today);
    if (count == 0) return null;
    final today = DateTime.parse(widget.today);
    return EteeloNotice.tinted(
      message: l10n.hrPresRecapDialogHourly(
        count,
        l10n.hrPresRecapWeekday('${today.weekday}', today.day),
      ),
      icon: Icons.schedule,
      ink: AppColors.presenceMarkLateInk,
      background: AppColors.presenceMarkLateSoft,
    );
  }

  Widget _confirmation(AppLocalizations l10n, bool asking) => Material(
    color: AppColors.presenceMarkLateSoft,
    shape: const RoundedRectangleBorder(
      borderRadius: AppRadius.brMd,
      side: BorderSide(color: AppColors.presenceMarkLateBorder),
    ),
    clipBehavior: Clip.antiAlias,
    child: CheckboxListTile(
      value: _confirmed,
      onChanged: asking
          ? (value) => setState(() => _confirmed = value ?? false)
          : null,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppColors.terreCuite,
      title: Text(
        l10n.hrPresRecapDialogUnscored(widget.recap.unscored),
        style: AppTypography.labelLarge.copyWith(color: AppColors.financeInk),
      ),
      subtitle: Text(
        l10n.hrPresRecapDialogUnscoredHint,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    ),
  );
}

/// Le bouton devenu vert : le mois est clos.
class _Done extends StatelessWidget {
  final String label;

  const _Done({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: AppDimensions.minTouchTarget),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    decoration: const BoxDecoration(
      color: AppColors.vertSavane,
      borderRadius: AppRadius.brPill,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        const Icon(Icons.check, color: AppColors.textOnDark),
        Flexible(
          child: Text(
            label,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textOnDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
