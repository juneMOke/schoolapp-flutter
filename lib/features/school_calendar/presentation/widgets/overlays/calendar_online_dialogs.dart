import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_dialog_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/calendar_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

export 'package:school_app_flutter/features/school_calendar/presentation/widgets/overlays/new_calendar_dialog.dart';

/// Dupliquer un calendrier publié vers l'année suivante. Le décalage de 52
/// semaines est calculé par le serveur ; rend le brouillon créé.
class DuplicateCalendarDialog extends StatefulWidget {
  final String sourceYear;
  final String targetYear;
  final int eventCount;
  final int windowCount;

  /// Le cadre national de l'année visée, s'il est connu.
  final FrameworkState? targetFramework;

  /// La source est l'année en vigueur : elle « reste en vigueur ».
  final bool sourceInForce;

  /// Des gestes de la source attendent encore : le serveur ne les reprendra pas.
  final bool pending;
  final Future<Either<Failure, SchoolCalendar>> Function(
    List<CalendarNature> natures,
  )
  duplicate;

  /// Combien d'éléments du brouillon rendu restent à vérifier.
  final int Function(SchoolCalendar created) toVerifyOf;

  const DuplicateCalendarDialog({
    super.key,
    required this.sourceYear,
    required this.targetYear,
    required this.eventCount,
    required this.windowCount,
    required this.duplicate,
    required this.toVerifyOf,
    this.targetFramework,
    this.sourceInForce = false,
    this.pending = false,
  });

  /// Les événements de l'école ; les interrogations ont leur propre case.
  static const eventNatures = [
    CalendarNature.exam,
    CalendarNature.holidayBreak,
    CalendarNature.schoolLife,
  ];

  /// Ce que le serveur reprendra vraiment : ni les remplacements d'une date
  /// nationale, ni un ajout qu'il a refusé.
  static int countOf(
    Iterable<SchoolEventRecord> events,
    Iterable<CalendarNature> natures,
  ) => events
      .where(
        (r) =>
            !r.deleted &&
            !r.isRejectedCreation &&
            !r.element.isReplacement &&
            natures.contains(r.element.nature),
      )
      .length;

  @override
  State<DuplicateCalendarDialog> createState() => _DuplicateState();
}

class _DuplicateState extends State<DuplicateCalendarDialog> {
  bool _events = true;
  bool _windows = true;
  bool _busy = false;
  Failure? _failure;
  SchoolCalendar? _created;

  List<CalendarNature> get _natures => [
    if (_events) ...DuplicateCalendarDialog.eventNatures,
    if (_windows) CalendarNature.assessment,
  ];

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final result = await widget.duplicate(_natures);
    if (!mounted) return;
    setState(() {
      _busy = false;
      result.fold((f) => _failure = f, (c) => _created = c);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Rien de coché : rien à dupliquer, le bouton s'éteint.
    final submit = _busy || _natures.isEmpty ? null : _submit;
    final created = _created;
    final toVerify = created == null ? 0 : widget.toVerifyOf(created);
    return CalendarPopin(
      eyebrow: l10n.schoolCalendarDuplicateEyebrow(widget.sourceYear),
      title: l10n.schoolCalendarDuplicateFor(widget.targetYear),
      maxWidth: AppDimensions.agdCalDuplicateWidth,
      busy: _busy,
      error: switch (_failure) {
        final f? => calendarGestureFailure(l10n, f),
        null => null,
      },
      onSubmit: submit,
      done: created == null
          ? null
          : EtConfirmOverlay(
              label: l10n.schoolCalendarSnackCreated(created.yearLabel),
              sub: toVerify == 0 ? null : l10n.agdCalCreatedToVerify(toVerify),
              onDone: () => Navigator.of(context).pop(created),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          CalendarCheckTile(
            value: _events,
            onChanged: (v) => setState(() => _events = v),
            title: l10n.schoolCalendarDuplicateEvents,
            detail: l10n.schoolCalendarDuplicateEventsCount(widget.eventCount),
          ),
          CalendarCheckTile(
            value: _windows,
            onChanged: (v) => setState(() => _windows = v),
            title: l10n.schoolCalendarDuplicateWindows,
            detail: l10n.schoolCalendarDuplicateWindowsCount(
              widget.windowCount,
            ),
          ),
          if (widget.pending)
            EteeloNotice.tinted(
              message: l10n.agdCalDuplicatePending,
              icon: Icons.sync_problem_outlined,
              ink: AppColors.staffPartialInk,
              background: AppColors.feeStatusPartialSoft,
            ),
          DuplicateCalendarNotice(
            sourceYear: widget.sourceYear,
            targetYear: widget.targetYear,
            targetFramework: widget.targetFramework,
            sourceInForce: widget.sourceInForce,
          ),
        ],
      ),
      actions: [
        CalendarPopinCancel(enabled: !_busy),
        EteeloButton.primary(
          label: l10n.schoolCalendarDuplicate,
          icon: Icons.copy_rounded,
          fullWidth: false,
          size: EteeloButtonSize.regular,
          isLoading: _busy,
          onPressed: submit,
        ),
      ],
    );
  }
}

/// Supprimer un brouillon jamais publié : ce qui part avec lui, puis le
/// geste. Rend `true` quand le serveur l'a supprimé.
class DeleteDraftDialog extends StatefulWidget {
  final String yearLabel;

  /// Relu à chaque affichage : après un refus, le brouillon a été relu.
  final int Function() eventCount;

  /// Des gestes de ce brouillon attendent encore d'être envoyés.
  final bool pending;
  final Future<Either<Failure, Unit>> Function() delete;

  const DeleteDraftDialog({
    super.key,
    required this.yearLabel,
    required this.eventCount,
    required this.pending,
    required this.delete,
  });

  @override
  State<DeleteDraftDialog> createState() => _DeleteDraftState();
}

class _DeleteDraftState extends State<DeleteDraftDialog> {
  bool _busy = false;
  Failure? _failure;

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final result = await widget.delete();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failure = result.fold((f) => f, (_) => null);
    });
    if (_failure == null) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CalendarPopin(
      eyebrow: l10n.agdCalDeleteEyebrow,
      title: l10n.agdCalDeleteTitle(widget.yearLabel),
      maxWidth: AppDimensions.agdCalDuplicateWidth,
      busy: _busy,
      error: switch (_failure) {
        final f? => calendarGestureFailure(l10n, f),
        null => null,
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(
            l10n.agdCalDeleteBody(widget.eventCount()),
            style: AppTypography.bodyMedium,
          ),
          if (widget.pending)
            EteeloNotice.tinted(
              message: l10n.agdCalDeletePending,
              icon: Icons.sync_problem_outlined,
              ink: AppColors.staffPartialInk,
              background: AppColors.feeStatusPartialSoft,
            ),
        ],
      ),
      actions: [
        CalendarPopinCancel(enabled: !_busy, label: l10n.agdCalDeleteKeep),
        EteeloButton.danger(
          label: l10n.agdCalDeleteDraft,
          icon: Icons.delete_outline_rounded,
          fullWidth: false,
          size: EteeloButtonSize.regular,
          isLoading: _busy,
          onPressed: _busy ? null : _submit,
        ),
      ],
    );
  }
}
