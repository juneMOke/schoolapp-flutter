import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/components/capture/document_capture_flow.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_content.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_type.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_dossier.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_state.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_scan_page.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/documents/staff_document_row.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/documents/staff_document_viewer.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/documents/staff_dossier_banner.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 4 · les pièces du dossier : celles que le contrat exige d'abord,
/// puis celles versées en plus.
///
/// Une pièce ne passe jamais par la fiche : elle est scellée sur la tablette
/// et part par sa propre file, en consultation comme en saisie. Prise pendant
/// une création, elle attend en mémoire que la fiche existe.
class StaffDossierPanel extends StatelessWidget {
  final StaffAgentState state;
  final String today;

  const StaffDossierPanel({
    super.key,
    required this.state,
    required this.today,
  });

  Future<void> _keep(
    StaffDossierCubit cubit,
    StaffDocumentType type,
    CapturedDocument? captured,
  ) async {
    if (captured == null || cubit.isClosed) return;
    final member = state.member;
    if (member == null) return cubit.hold(type.rawCode, captured);
    await cubit.add(member.id, type.rawCode, captured);
  }

  Future<void> _import(BuildContext context, StaffDocumentType type) async {
    final cubit = context.read<StaffDossierCubit>();
    final captured = await getIt<DocumentCaptureFlow>().run(
      context,
      title: type.label,
      policy: DocumentCapturePolicy.staffDocument,
      directMode: DocumentCaptureMode.importPdf,
    );
    await _keep(cubit, type, captured);
  }

  Future<void> _scan(BuildContext context, StaffDocumentType type) async {
    final cubit = context.read<StaffDossierCubit>();
    await _keep(cubit, type, await StaffScanPage.open(context, type.label));
  }

  Future<void> _view(
    BuildContext context,
    StaffDocumentType type,
    StaffDocument? document,
    CapturedDocument? held,
  ) async {
    final content = held != null
        ? StaffDocumentContent(
            bytes: held.bytes,
            mimeType: held.mimeType.value,
            fileName: held.fileName ?? type.label,
          )
        : await context.read<StaffDossierCubit>().open(document!);
    if (content == null || !context.mounted) return;
    await showStaffDocumentViewer(context, title: type.label, content: content);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canRead = PermissionGate.allows(context, const [Perm.hrDocumentRead]);
    final canWrite = PermissionGate.allows(context, const [
      Perm.hrDocumentWrite,
    ]);
    if (!canRead && !canWrite) return const SizedBox.shrink();
    return BlocBuilder<StaffDossierCubit, StaffDossierState>(
      buildWhen: (previous, current) =>
          previous.dossier != current.dossier ||
          previous.loaded != current.loaded ||
          previous.held != current.held ||
          previous.busy != current.busy,
      builder: (context, dossierState) => Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sectionGap),
        child: StaffFormBlock(
          title: l10n.hrAgentDocuments,
          subtitle: l10n.hrAgentDocumentsHint,
          icon: Icons.file_copy_outlined,
          style: StaffStepStyle.of(3),
          children: _content(
            context,
            l10n,
            dossierState,
            canRead: canRead,
            canWrite: canWrite,
          ),
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    AppLocalizations l10n,
    StaffDossierState dossierState, {
    required bool canRead,
    required bool canWrite,
  }) {
    final snapshot = dossierState.dossier;
    final kind = state.kindAt(today);
    if (!dossierState.loaded) {
      return [
        EteeloListSkeleton(
          rowCount: 3,
          pillCount: 1,
          showAvatar: false,
          semanticsLabel: l10n.staffDossierLoading,
        ),
      ];
    }
    // Sans statut choisi, la liste des pièces exigées serait fausse.
    if (state.isCreating && state.contract != null && kind == null) {
      return [_note(l10n.hrAgentPickContractFirst)];
    }
    final dossier = StaffDossier.of(
      kind: kind,
      types: snapshot.types,
      documents: snapshot.documents,
      held: dossierState.held.keys.toSet(),
    );
    final required = {for (final type in dossier.required) type.rawCode};
    final types = [
      ...dossier.required,
      for (final type in snapshot.types)
        if (!required.contains(type.rawCode) &&
            (snapshot.currentOf(type.rawCode) != null ||
                dossierState.held.containsKey(type.rawCode)))
          type,
    ];
    if (types.isEmpty) return [_note(l10n.staffDossierUnknown)];
    final writes = canWrite && !dossierState.busy;
    return [
      // Un versement ou un téléchargement peut prendre du temps : les boutons
      // se taisent, la barre dit que quelque chose se passe.
      if (dossierState.busy)
        const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.sm),
          child: LinearProgressIndicator(),
        ),
      if (dossier.isKnown) StaffDossierBanner(dossier: dossier, kind: kind),
      for (final type in types)
        _row(context, dossierState, type, canRead: canRead, writes: writes),
    ];
  }

  Widget _row(
    BuildContext context,
    StaffDossierState dossierState,
    StaffDocumentType type, {
    required bool canRead,
    required bool writes,
  }) {
    final document = dossierState.dossier.currentOf(type.rawCode);
    final held = dossierState.held[type.rawCode];
    final seen = canRead && !dossierState.busy;
    return StaffDocumentRow(
      type: type,
      document: document,
      held: held != null,
      memberPending:
          state.member != null &&
          state.member!.syncState != RecordSyncState.synced,
      onView: seen && (document != null || held != null)
          ? () => unawaited(_view(context, type, document, held))
          : null,
      onImport: writes ? () => unawaited(_import(context, type)) : null,
      onScan: writes ? () => unawaited(_scan(context, type)) : null,
      onRetry: writes && document?.syncState == RecordSyncState.failed
          ? () => unawaited(context.read<StaffDossierCubit>().retry(document!))
          : null,
    );
  }

  Widget _note(String text) => Text(
    text,
    style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
  );
}
