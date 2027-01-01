import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/note_eleve.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/mark_band.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/saisie_draft_controller.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Rebâtit son contenu quand la saisie de cet élève change, et elle seule : le
/// brouillon prévient à chaque frappe, une classe a soixante lignes.
class MarkEntryBuilder extends StatefulWidget {
  final SaisieDraftController draft;
  final String studentId;
  final Widget Function(BuildContext context, DraftEntry entry) builder;

  const MarkEntryBuilder({
    super.key,
    required this.draft,
    required this.studentId,
    required this.builder,
  });

  @override
  State<MarkEntryBuilder> createState() => _MarkEntryBuilderState();
}

class _MarkEntryBuilderState extends State<MarkEntryBuilder> {
  late DraftEntry _shown = widget.draft.entryFor(widget.studentId);

  @override
  void initState() {
    super.initState();
    widget.draft.addListener(_follow);
  }

  @override
  void dispose() {
    widget.draft.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    final entry = widget.draft.entryFor(widget.studentId);
    if (entry.raw == _shown.raw && entry.absence == _shown.absence) return;
    setState(() => _shown = entry);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _shown);
}

/// « 9,5 / 10 » : la note d'un élève, rouge sous 50 %.
class MarkField extends StatefulWidget {
  final SaisieDraftController draft;
  final NoteEleve student;
  final FocusNode focusNode;
  final bool enabled;
  final VoidCallback onNext;

  const MarkField({
    super.key,
    required this.draft,
    required this.student,
    required this.focusNode,
    required this.enabled,
    required this.onNext,
  });

  @override
  State<MarkField> createState() => _MarkFieldState();
}

class _MarkFieldState extends State<MarkField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.draft.rawOf(widget.student.studentId),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MarkEntryBuilder(
    draft: widget.draft,
    studentId: widget.student.studentId,
    builder: _field,
  );

  Widget _field(BuildContext context, DraftEntry entry) {
    final l10n = AppLocalizations.of(context)!;
    final draft = widget.draft;
    final id = widget.student.studentId;
    if (_text.text != entry.raw) {
      _text.value = TextEditingValue(
        text: entry.raw,
        selection: TextSelection.collapsed(offset: entry.raw.length),
      );
    }
    final enabled = widget.enabled && entry.absence == null;
    final error = draft.hasErrorFor(id);
    final points = draft.pointsFor(id);
    final low =
        points != null &&
        draft.maxPoints > 0 &&
        MarkBand.of(points / draft.maxPoints * 100) == MarkBand.low;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.brMd,
          borderSide: BorderSide(color: color, width: width),
        );
    return Semantics(
      label: l10n.crsEdMarkOf(markName(widget.student)),
      child: TextField(
        controller: _text,
        focusNode: widget.focusNode,
        enabled: enabled,
        textAlign: TextAlign.right,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          LengthLimitingTextInputFormatter(5),
        ],
        textInputAction: TextInputAction.next,
        onChanged: (v) => draft.setRaw(id, v),
        onSubmitted: (_) => widget.onNext(),
        style: AppTypography.titleSmall.copyWith(
          color: low || error ? AppColors.error : AppColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: enabled ? AppColors.surfaceRaised : AppColors.surfaceAlt,
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          suffixText: ' / ${SuiviLabels.points(context, draft.maxPoints)}',
          suffixStyle: AppTypography.bodySmall.copyWith(
            color: AppColors.textMutedAa,
          ),
          enabledBorder: border(error ? AppColors.error : AppColors.border),
          focusedBorder: border(
            error ? AppColors.error : AppColors.bleuArdoise,
            2,
          ),
          disabledBorder: border(AppColors.border),
        ),
      ),
    );
  }
}

/// « Justifiée » et « Non justifiée » ; re-toucher retire l'absence. [compact]
/// n'en garde que l'icône.
class AbsenceChoice extends StatelessWidget {
  final SaisieDraftController draft;
  final String studentId;
  final bool enabled;
  final bool compact;

  const AbsenceChoice({
    super.key,
    required this.draft,
    required this.studentId,
    required this.enabled,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MarkEntryBuilder(
      draft: draft,
      studentId: studentId,
      builder: (context, entry) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          for (final (statut, icon, label, spoken) in [
            (
              StatutNote.absentJustifie,
              Icons.event_available_outlined,
              l10n.crsEdExcused,
              l10n.evalAbsenceJustifieTooltip,
            ),
            (
              StatutNote.absentNonJustifie,
              Icons.block_rounded,
              l10n.crsEdUnexcused,
              l10n.evalAbsenceNonJustifieTooltip,
            ),
          ])
            // Des libellés longs se tronquent : la phrase entière reste dite.
            if (compact)
              _button(statut, icon, label, spoken, entry.absence == statut)
            else
              Flexible(
                child: _button(
                  statut,
                  icon,
                  label,
                  spoken,
                  entry.absence == statut,
                ),
              ),
        ],
      ),
    );
  }

  Widget _button(
    StatutNote statut,
    IconData icon,
    String label,
    String spoken,
    bool on,
  ) {
    final (ink, soft) = statut == StatutNote.absentJustifie
        ? (AppColors.warningInk, AppColors.crsTodoSoft)
        : (AppColors.error, AppColors.crsLowSoft);
    final color = on ? ink : AppColors.textSecondary;
    final onTap = enabled ? () => draft.toggleAbsence(studentId, statut) : null;
    return Tooltip(
      message: spoken,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        toggled: on,
        enabled: enabled,
        label: spoken,
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          color: on ? soft : AppColors.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.brMd,
            side: BorderSide(color: on ? ink : AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppDimensions.minTouchTarget,
                minHeight: AppDimensions.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.tight,
                  children: [
                    Icon(
                      icon,
                      size: AppDimensions.agendaActionIcon,
                      color: color,
                    ),
                    if (!compact)
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMedium.copyWith(
                            color: color,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// L'élève d'une ligne : photo, nom, prénom et son absence.
class MarkStudent extends StatelessWidget {
  final SaisieDraftController draft;
  final NoteEleve student;

  const MarkStudent({super.key, required this.draft, required this.student});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      spacing: AppSpacing.md,
      children: [
        PersonAvatar(
          firstName: student.firstName,
          lastName: student.lastName,
          personId: student.studentId,
          studentPhotoOf: student.studentId,
          size: AppDimensions.crsAvatar,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                [
                  student.lastName,
                  student.middleName ?? '',
                ].where((s) => s.trim().isNotEmpty).join(' '),
                style: AppTypography.titleSmall,
              ),
              MarkEntryBuilder(
                draft: draft,
                studentId: student.studentId,
                builder: (context, entry) => Text(
                  switch (entry.absence) {
                    StatutNote.absentJustifie => l10n.crsEdAbsentExcused(
                      student.firstName,
                    ),
                    StatutNote.absentNonJustifie => l10n.crsEdAbsentUnexcused(
                      student.firstName,
                    ),
                    _ => student.firstName,
                  },
                  style: AppTypography.bodySmall.copyWith(
                    color: switch (entry.absence) {
                      StatutNote.absentJustifie => AppColors.warningInk,
                      StatutNote.absentNonJustifie => AppColors.error,
                      _ => AppColors.textMutedAa,
                    },
                  ),
                ),
              ),
              // Écrit, pas en infobulle : une tablette n'a pas de survol.
              if (student.rejectionReason case final reason?)
                Text(
                  switch (student.pointsObtenus) {
                    final points? when student.toRetype =>
                      l10n.crsEdMarkToRetype(
                        SuiviLabels.points(context, points),
                      ),
                    _ => noteRejectionLabel(l10n, reason),
                  },
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// « Bazola Kazadi Précieux ».
String markName(NoteEleve s) => [
  s.lastName,
  s.middleName ?? '',
  s.firstName,
].where((part) => part.trim().isNotEmpty).join(' ');
