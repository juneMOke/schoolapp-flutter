import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/usecases/student_document_use_cases.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/attachments/attachments_step.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _Load extends Mock implements LoadStudentDocumentsUseCase {}

class _Add extends Mock implements AddStudentDocumentUseCase {}

class _Remove extends Mock implements RemoveStudentDocumentUseCase {}

StudentDocument _doc(
  String id,
  StudentDocumentKind kind, {
  StudentDocumentState state = StudentDocumentState.synced,
  String? refusalCode,
}) => StudentDocument(
  id: id,
  studentId: 'stu-1',
  kind: kind,
  fileName: '$id.pdf',
  mimeType: 'application/pdf',
  sizeBytes: 320 * 1024,
  capturedAt: DateTime.utc(2026, 11, 30, 9),
  state: state,
  refusalCode: refusalCode,
);

class _Levels extends Mock implements LoadReportCardLevelsUseCase {}

void main() {
  late _Load load;
  late StudentDocumentsCubit cubit;

  setUp(() {
    load = _Load();
    final levels = _Levels();
    when(() => levels(any())).thenAnswer(
      (_) async => const [
        ReportCardLevel(schoolLevelId: 'p3', levelKey: 'P3', levelName: '3ème'),
      ],
    );
    cubit = StudentDocumentsCubit(
      load: load,
      add: _Add(),
      remove: _Remove(),
      levels: levels,
    );
  });
  tearDown(() => cubit.close());

  Future<void> pump(WidgetTester tester, {bool editable = true}) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: AttachmentsStep(
              studentId: 'stu-1',
              academicYearId: 'ay-1',
              targetLevelId: 'p4',
              editable: editable,
              cubit: cubit,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('trois rubriques vides, chacune avec ses deux gestes', (
    tester,
  ) async {
    when(() => load('stu-1')).thenAnswer((_) async => const Right([]));
    await pump(tester);
    expect(find.text('Acte de naissance'), findsOneWidget);
    // Un bulletin par classe précédente du cycle (v2).
    expect(find.text('Bulletin · 3ème'), findsOneWidget);
    expect(find.text('Autre pièce'), findsOneWidget);
    expect(find.text('Aucun fichier'), findsNWidgets(3));
    expect(find.text('Photographier'), findsNWidgets(3));
    expect(find.text('Choisir un fichier (PDF ou image)'), findsNWidgets(3));
  });

  testWidgets('l\'acte rempli masque ses gestes ; les bulletins s\'ajoutent', (
    tester,
  ) async {
    when(() => load('stu-1')).thenAnswer(
      (_) async => Right([
        _doc('acte', StudentDocumentKind.birthCertificate),
        _doc('b1', StudentDocumentKind.reportCard),
        _doc('b2', StudentDocumentKind.reportCard),
      ]),
    );
    await pump(tester);
    expect(find.text('1 fichier'), findsOneWidget);
    expect(find.text('2 fichiers'), findsOneWidget);
    // Acte rempli : seuls bulletins et autre pièce proposent l'ajout.
    expect(find.text('Photographier'), findsNWidgets(2));
    expect(find.text('Retirer'), findsNWidgets(3));
  });

  testWidgets('une pièce refusée pour quota le dit ; en attente aussi', (
    tester,
  ) async {
    when(() => load('stu-1')).thenAnswer(
      (_) async => Right([
        _doc(
          'x',
          StudentDocumentKind.other,
          state: StudentDocumentState.refused,
          refusalCode: 'STUDENT_DOCUMENTS_QUOTA_EXCEEDED',
        ),
        _doc(
          'y',
          StudentDocumentKind.other,
          state: StudentDocumentState.pending,
        ),
      ]),
    );
    await pump(tester);
    expect(find.textContaining('Plafond atteint'), findsOneWidget);
    expect(find.text('En attente d\'envoi'), findsOneWidget);
  });

  testWidgets('en consultation, ni ajout ni retrait', (tester) async {
    when(() => load('stu-1')).thenAnswer(
      (_) async => Right([_doc('b1', StudentDocumentKind.reportCard)]),
    );
    await pump(tester, editable: false);
    expect(find.text('Photographier'), findsNothing);
    expect(find.text('Retirer'), findsNothing);
  });
}
