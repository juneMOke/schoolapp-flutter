import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachment_section.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachments_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/attachments/assistant_attachment_parts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/attachments/assistant_file_chip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les pièces selon la maquette (§ Pièces) : acte de naissance, une carte
/// « Bulletins des classes passées » avec une ligne par classe, autre pièce ;
/// les gestes sur la droite de chaque ligne.
class AssistantAttachmentsLayout extends StatelessWidget {
  final StudentDocumentsState state;
  final AttachmentsActions actions;

  /// « 6ème primaire » : la classe demandée, citée sous les bulletins.
  final String targetLevelName;

  /// « 2026-2027 » : l'année demandée, d'où se déduit celle de chaque classe.
  final String? academicYearName;
  final String? academicYearId;

  /// La note sous les cartes.
  final String note;

  /// Dossier déjà enregistré : dire ce qui attend encore l'envoi.
  final bool showPending;

  const AssistantAttachmentsLayout({
    super.key,
    required this.state,
    required this.actions,
    required this.targetLevelName,
    required this.academicYearName,
    required this.academicYearId,
    required this.note,
    this.showPending = false,
  });

  /// L'année d'une classe passée : la dernière classe est l'an dernier.
  String? _yearOf(int index, int count) {
    final start = int.tryParse((academicYearName ?? '').split('-').first);
    if (start == null) return null;
    final from = start - (count - index);
    return '$from-${from + 1}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levels = state.reportCardLevels;
    final filled = levels.where((l) => state.reportCardsOf(l).isNotEmpty);
    Widget single(StudentDocumentKind kind, String hint) {
      final docs = state.of(kind);
      final canAdd = actions.canWrite && !(kind.single && docs.isNotEmpty);
      return AssistantDocCard(
        icon: AttachmentSection.iconOf(kind),
        title: AttachmentSection.titleOf(l10n, kind),
        subtitle: hint,
        trailing: canAdd
            ? (inline) => AssistantDocButtons(
                busy: state.busy,
                fileLabel: inline ? l10n.asstDocsPickFile : l10n.asstDocsFile,
                onAdd: (camera) => actions.add(kind, camera: camera),
              )
            : null,
        children: [
          if (docs.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              children: [for (final d in docs) _tile(d)],
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EteeloEntrance(
          index: 0,
          child: single(
            StudentDocumentKind.birthCertificate,
            l10n.asstDocsBirthHint,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        EteeloEntrance(
          index: 1,
          child: AssistantDocCard(
            icon: AttachmentSection.iconOf(StudentDocumentKind.reportCard),
            title: l10n.asstDocsReportsTitle,
            subtitle: levels.isEmpty
                ? l10n.asstDocsReportsNone
                : l10n.asstDocsReportsHint(targetLevelName),
            trailing: levels.isEmpty
                ? null
                : (_) => AssistantDocCount(
                    text: l10n.attachmentsFileCountOf(
                      filled.length,
                      levels.length,
                    ),
                    done: filled.length == levels.length,
                  ),
            children: [
              if (levels.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: AppRadius.brMd,
                    border: Border.all(color: AppColors.asstDocBorder),
                  ),
                  child: Column(
                    children: [
                      for (final (i, level) in levels.indexed)
                        AssistantReportCardRow(
                          level: level,
                          year: _yearOf(i, levels.length),
                          documents: state.reportCardsOf(level),
                          last: i == levels.length - 1,
                          buttons:
                              actions.canWrite &&
                                  state.reportCardsOf(level).length <
                                      ReportCardLevel.maxReportCards
                              ? AssistantDocButtons(
                                  busy: state.busy,
                                  fileLabel: l10n.asstDocsFile,
                                  onAdd: (camera) => actions.add(
                                    StudentDocumentKind.reportCard,
                                    camera: camera,
                                    level: level,
                                  ),
                                )
                              : null,
                          tileOf: _tile,
                        ),
                    ],
                  ),
                ),
              for (final d in state.otherReportCards) _tile(d),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        EteeloEntrance(
          index: 2,
          child: single(StudentDocumentKind.other, l10n.asstDocsOtherHint),
        ),
        if (actions.canWrite) ...[
          const SizedBox(height: AppSpacing.md),
          AssistantDocNote(text: note),
        ],
      ],
    );
  }

  // M7 : une pièce ajoutée monte en apparaissant.
  Widget _tile(StudentDocument d) => AssistantRise(
    key: ValueKey(d.id),
    child: AssistantFileChip(
      showPending: showPending,
      document: d,
      alreadyOnFile:
          d.state == StudentDocumentState.synced &&
          d.academicYearId != null &&
          d.academicYearId != academicYearId,
      onRemove: actions.canWrite && !state.busy
          ? () => actions.remove(d)
          : null,
    ),
  );
}
