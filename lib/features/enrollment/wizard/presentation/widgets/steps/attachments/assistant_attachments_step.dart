import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachments_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';

/// Étape 6 · Pièces (facultative, R12) : l'étape v1 — acte de naissance, un
/// bulletin par classe passée, « Photographier » / « Fichier ». Les pièces
/// partent après le dossier, sans le bloquer (INS-11). Leur nombre décide
/// de « Passer cette étape ».
class AssistantAttachmentsStep extends StatefulWidget {
  const AssistantAttachmentsStep({super.key});

  @override
  State<AssistantAttachmentsStep> createState() =>
      _AssistantAttachmentsStepState();
}

class _AssistantAttachmentsStepState extends State<AssistantAttachmentsStep> {
  late final AssistantCubit _cubit;
  late final StudentDocumentsCubit _documents;
  StreamSubscription<StudentDocumentsState>? _count;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<AssistantCubit>();
    _documents = getIt<StudentDocumentsCubit>();
    _count = _documents.stream.listen(
      (s) => _cubit.attachmentsCounted(s.documents.length),
    );
  }

  @override
  void dispose() {
    _count?.cancel();
    _documents.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = _cubit.state;
    return AttachmentsStep(
      studentId: s.studentId,
      academicYearId: s.academicYearId,
      targetLevelId: s.form.target.levelId,
      editable: true,
      cubit: _documents,
    );
  }
}
