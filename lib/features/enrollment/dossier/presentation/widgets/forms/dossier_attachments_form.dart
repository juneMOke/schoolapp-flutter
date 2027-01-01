import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachments_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/attachments/assistant_attachments_layout.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 5 en modification (« Ajouter », R11) : l'étape Pièces de
/// l'assistant — acte de naissance, un bulletin par classe passée, autre
/// pièce, « Photographier » / « Choisir un fichier ». Chaque pièce part
/// aussitôt par la file des pièces, comme dans l'assistant : la section n'a
/// rien à garder en attente.
class DossierAttachmentsForm extends StatefulWidget {
  final DossierFacts facts;

  /// Le cubit des pièces (tests) ; sinon celui du conteneur.
  final StudentDocumentsCubit? cubit;

  const DossierAttachmentsForm({super.key, required this.facts, this.cubit});

  @override
  State<DossierAttachmentsForm> createState() => _DossierAttachmentsFormState();
}

class _DossierAttachmentsFormState extends State<DossierAttachmentsForm> {
  late final StudentDocumentsCubit _documents =
      widget.cubit ?? getIt<StudentDocumentsCubit>();

  @override
  void dispose() {
    if (widget.cubit == null) _documents.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.facts.view.detail.enrollment;
    final yearName = context
        .watch<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .name;
    return AttachmentsStep(
      studentId: e.studentId,
      academicYearId: e.academicYearId,
      targetLevelId: e.schoolLevelId,
      editable: true,
      cubit: _documents,
      layout: (context, docs, actions) => AssistantAttachmentsLayout(
        state: docs,
        actions: actions,
        targetLevelName: widget.facts.levelName ?? '',
        academicYearName: yearName,
        academicYearId: e.academicYearId,
        note: AppLocalizations.of(context)!.attachmentsTabletHint,
        showPending: true,
      ),
    );
  }
}
