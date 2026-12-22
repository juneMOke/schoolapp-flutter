import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachments_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/attachments/assistant_attachments_layout.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/attachments/assistant_file_chip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../assistant_harness.dart';

/// Étape Pièces, alignée sur la maquette v2.2 (recette du 22/12).
void main() {
  const p5 = ReportCardLevel(
    schoolLevelId: 'p5',
    levelKey: 'P5',
    levelName: '5ème primaire',
  );
  StudentDocument doc(
    String id,
    StudentDocumentKind kind, {
    ReportCardLevel? level,
    String name = 'acte-naissance.jpg',
  }) => StudentDocument(
    id: id,
    studentId: 's1',
    academicYearId: 'y26',
    kind: kind,
    level: level,
    fileName: name,
    mimeType: 'image/jpeg',
    sizeBytes: 56 * 1024,
    capturedAt: DateTime.utc(2026, 12, 22),
    state: StudentDocumentState.pending,
  );

  Future<void> open(
    WidgetTester tester, {
    List<StudentDocument> documents = const [],
  }) async {
    final h = AssistantHarness(documents: documents);
    addTearDown(h.cubit.close);
    await h.pump(tester, window: const Size(1280, 1000));
    h.cubit.updateIdentity(
      const AssistantIdentity(
        lastName: 'KABONGO',
        surname: 'MWAMBA',
        firstName: 'DANIEL',
        gender: 'MALE',
      ),
    );
    h.cubit.updateTarget(
      const AssistantTarget(
        academicYearId: 'y26',
        levelGroupId: 'pri',
        levelId: 'p6',
        manual: true,
      ),
    );
    h.cubit.next();
    h.cubit.next();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('« À apporter » : une seule colonne, gestes à droite', (
    tester,
  ) async {
    await open(tester);
    final toBring = find.text('À apporter');
    expect(toBring, findsNWidgets(2));
    expect(
      tester.getTopLeft(toBring.first).dx,
      tester.getTopLeft(toBring.last).dx,
    );
    expect(
      tester.getTopLeft(find.text('Fichier').first).dx,
      greaterThan(tester.getTopRight(toBring.first).dx),
    );
    expect(
      find.textContaining('ajoutées plus tard depuis le dossier'),
      findsOneWidget,
    );
  });

  testWidgets('un fichier ajouté : nom, taille, croix de 48, sans « en '
      'attente »', (tester) async {
    await open(
      tester,
      documents: [
        doc('d1', StudentDocumentKind.birthCertificate),
        doc('d2', StudentDocumentKind.reportCard, level: p5, name: 'b5.pdf'),
      ],
    );
    expect(find.byType(AssistantFileChip), findsNWidgets(2));
    expect(find.text('acte-naissance.jpg'), findsOneWidget);
    expect(find.text(' · 56 Ko'), findsNWidgets(2));
    expect(find.text('En attente d\'envoi'), findsNothing);
    expect(find.text('1 sur 2'), findsOneWidget);
    // L'acte est unique : ses boutons s'effacent, reste « Autre pièce ».
    expect(find.text('Choisir un fichier'), findsOneWidget);
    final close = tester.getSize(find.byTooltip('Retirer').first);
    expect(close.width, greaterThanOrEqualTo(AppDimensions.minTouchTarget));
    expect(close.height, greaterThanOrEqualTo(AppDimensions.minTouchTarget));
  });

  // L'étape seule, sur la largeur utile d'un téléphone de 360 : le pied de
  // l'assistant, lui, déborde avec la police de test (pas avec les vraies).
  for (final scale in [1.0, 1.3]) {
    testWidgets('téléphone, texte ×$scale : rien ne déborde', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            body: SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: 284,
                  child: AssistantAttachmentsLayout(
                    state: StudentDocumentsState(
                      documents: [
                        doc(
                          'd1',
                          StudentDocumentKind.birthCertificate,
                          name: 'acte-de-naissance-numerise-au-guichet.jpg',
                        ),
                        doc('d2', StudentDocumentKind.reportCard, level: p5),
                      ],
                      reportCardLevels: const [p5],
                    ),
                    actions: AttachmentsActions(
                      canWrite: true,
                      add: (_, {required camera, level}) {},
                      remove: (_) {},
                    ),
                    targetLevelName: '6ème primaire',
                    academicYearName: '2026-2027',
                    academicYearId: 'y26',
                    note: 'note',
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(AssistantFileChip), findsNWidgets(2));
    });
  }
}
