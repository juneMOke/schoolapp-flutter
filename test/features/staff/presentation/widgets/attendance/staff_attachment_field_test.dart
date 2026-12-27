import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/presence_justification.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_justification_dialog.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/justification/staff_attachment_draft.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/justification/staff_attachment_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../../../test_helpers/reference_formats.dart';

const _kept = StaffAttendanceDocument(
  id: 'd',
  attendanceId: 'r',
  fileName: 'certificat_medical_du_docteur_kabongo.pdf',
  mimeType: 'application/pdf',
  sizeBytes: 1468006,
  syncState: RecordSyncState.synced,
);

/// Le bloc « Pièce justificative » de la fenêtre de justification : rien n'est
/// écrit avant « Enregistrer ».
void main() {
  Future<void> open(WidgetTester tester, StaffAttachmentDraft draft) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  PresenceJustificationDialog.show<StaffAbsenceReason>(
                    context,
                    name: 'MBUYI KALOMBO Jean-Pierre',
                    status: PresenceStatus.late,
                    lateMinutes: 25,
                    day: '2026-09-04',
                    initial: PresenceJustification(
                      reason: StaffAbsenceReason.values.first,
                    ),
                    reasons: StaffAbsenceReason.values,
                    reasonLabel: (reason) => reason.name,
                    attachment: StaffAttachmentField(
                      draft: draft,
                      agentName: 'MBUYI',
                    ),
                  ),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  for (final format in kReferenceFormats) {
    testWidgets('$format : sans pièce puis avec', (tester) async {
      applyReferenceFormat(tester, format);
      final draft = StaffAttachmentDraft(null);
      await open(tester, draft);
      expect(find.text('Numériser'), findsOneWidget);
      expect(find.text('Importer'), findsOneWidget);

      draft.pick(
        CapturedDocument(
          bytes: Uint8List(2048),
          mimeType: DocumentMimeType.jpeg,
          source: DocumentCaptureSource.scan,
          sha256Hex: 'x',
          capturedAt: DateTime(2026, 9, 4),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pièce numérisée'), findsOneWidget);
      expect(find.text('2 Ko · Jointe à l’enregistrement'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('la pièce déjà jointe se lit et se retire', (tester) async {
    final draft = StaffAttachmentDraft(_kept);
    await open(tester, draft);
    expect(find.textContaining('certificat_medical'), findsOneWidget);
    expect(find.textContaining('1,4 Mo'), findsOneWidget);
    expect(draft.removesInitial, isFalse);

    await tester.ensureVisible(find.text('Retirer'));
    await tester.tap(find.text('Retirer'));
    await tester.pumpAndSettle();
    expect(find.text('Numériser'), findsOneWidget);
    expect(draft.removesInitial, isTrue);
  });
}
