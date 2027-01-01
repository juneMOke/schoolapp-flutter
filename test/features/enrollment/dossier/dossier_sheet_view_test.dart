import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_document_bloc.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_error_type.dart';
import 'package:school_app_flutter/features/documents/domain/entities/editique_document_type.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sheet/dossier_sheet_dialog.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sheet/dossier_sheet_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'dossier_actions_harness.dart';

const _request = EditiqueEnrollmentSheetRequested(enrollmentId: 'e1');

/// Monte la fenêtre de la fiche, ouverte depuis un bouton, sur un BLoC
/// simulé qui répond [state].
Future<MockEditiqueBloc> _open(
  WidgetTester tester,
  EditiqueDocumentState state, {
  bool hasPhoto = false,
  VoidCallback? onAddPhoto,
  Size window = const Size(1280, 800),
}) async {
  final bloc = MockEditiqueBloc();
  whenListen(
    bloc,
    const Stream<EditiqueDocumentState>.empty(),
    initialState: state,
  );
  await tester.binding.setSurfaceSize(window);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  tester.view.physicalSize = window;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showDossierSheetDialog(
              context,
              request: _request,
              studentName: 'Tshala Nsimba Bénédicte',
              hasPhoto: hasPhoto,
              onAddPhoto: onAddPhoto,
              bloc: bloc,
              preview: (_, _) => const SizedBox(key: ValueKey('preview')),
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('ouvrir'));
  await tester.pump();
  await tester.pump();
  return bloc;
}

EditiqueDocumentState _failed(EditiqueErrorType type) => EditiqueDocumentState(
  status: EditiqueDocumentStatus.failure,
  type: EditiqueDocumentType.enrollmentSheet,
  errorType: type,
);

void main() {
  setUpAll(() => registerFallbackValue(_request));

  testWidgets('reçue sans photo : référence, aperçu, bandeau au-dessus et '
      '« Ajouter une photo » qui ferme puis ouvre la prise de vue', (
    tester,
  ) async {
    var added = 0;
    final bloc = await _open(
      tester,
      EditiqueDocumentState(
        status: EditiqueDocumentStatus.success,
        document: sheetDocument(),
      ),
      onAddPhoto: () => added++,
    );
    verify(() => bloc.add(_request)).called(1);
    expect(find.textContaining('ETL-FI-2627-063941'), findsOneWidget);
    expect(find.text('Tshala Nsimba Bénédicte'), findsOneWidget);
    final banner = find.byType(DossierSheetPhotoBanner);
    expect(banner, findsOneWidget);
    expect(
      tester.getBottomLeft(banner).dy,
      lessThanOrEqualTo(
        tester.getTopLeft(find.byKey(const ValueKey('preview'))).dy,
      ),
    );
    expect(find.text('Imprimer'), findsOneWidget);
    await tester.tap(find.text('Ajouter une photo'));
    await tester.pumpAndSettle();
    expect(added, 1);
    expect(find.byType(DossierSheetPhotoBanner), findsNothing);
  });

  testWidgets('avec photo : pas de bandeau', (tester) async {
    await _open(
      tester,
      EditiqueDocumentState(
        status: EditiqueDocumentStatus.success,
        document: sheetDocument(),
      ),
      hasPhoto: true,
    );
    expect(find.byType(DossierSheetPhotoBanner), findsNothing);
  });

  testWidgets('sans le droit photo : le bandeau se lit, sans bouton', (
    tester,
  ) async {
    await _open(
      tester,
      EditiqueDocumentState(
        status: EditiqueDocumentStatus.success,
        document: sheetDocument(),
      ),
    );
    expect(find.byType(DossierSheetPhotoBanner), findsOneWidget);
    expect(find.text('Ajouter une photo'), findsNothing);
  });

  testWidgets('chargement : page fantôme, Imprimer éteint', (tester) async {
    await _open(
      tester,
      const EditiqueDocumentState(status: EditiqueDocumentStatus.loading),
    );
    expect(find.byType(DossierSheetGhostPage), findsOneWidget);
    expect(find.byType(DossierSheetPhotoBanner), findsNothing);
  });

  testWidgets('réseau : « Pas de connexion », texte de la fiche, Réessayer '
      'rejoue la même demande', (tester) async {
    final bloc = await _open(tester, _failed(EditiqueErrorType.network));
    expect(find.text('Pas de connexion'), findsOneWidget);
    expect(
      find.text(
        'Vous semblez hors-ligne. Vérifiez votre connexion internet, puis '
        'réessayez.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Réessayer'));
    await tester.pump();
    verify(() => bloc.add(_request)).called(2);
  });

  testWidgets('accès refusé : « Contacter l’administrateur » seul', (
    tester,
  ) async {
    await _open(tester, _failed(EditiqueErrorType.forbidden));
    expect(find.text('Accès refusé'), findsOneWidget);
    expect(find.text('Contacter l’administrateur'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('téléphone 360 : plein écran, bandeau au-dessus de la page', (
    tester,
  ) async {
    await _open(
      tester,
      EditiqueDocumentState(
        status: EditiqueDocumentStatus.success,
        document: sheetDocument(),
      ),
      onAddPhoto: () {},
      window: const Size(360, 740),
    );
    expect(tester.takeException(), isNull);
    final banner = find.byType(DossierSheetPhotoBanner);
    expect(tester.getSize(banner).width, greaterThan(300));
    final add = find.widgetWithText(InkWell, 'Ajouter une photo');
    expect(tester.getSize(add.first).height, greaterThanOrEqualTo(48));
  });
}
