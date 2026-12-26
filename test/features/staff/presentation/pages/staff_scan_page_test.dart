import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/capture/camera/camera_viewfinder_gateway.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/components/capture/document_capture_flow.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_scan_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../student_photo/student_photo_fakes.dart';
import 'staff_agent_harness.dart';

class _MockFlow extends Mock implements DocumentCaptureFlow {}

class _MockContext extends Mock implements BuildContext {}

/// « Numériser » : cadrer, relire, joindre — et importer quand la caméra
/// manque.
void main() {
  final getIt = GetIt.instance;
  const back = CameraLens(name: 'arrière', facing: CameraFacing.back);
  CapturedDocument? attached;

  setUpAll(() async {
    registerFallbackValue(_MockContext());
    registerFallbackValue(DocumentCapturePolicy.staffDocument);
    registerFallbackValue(DocumentCaptureMode.importPdf);
    await StaffAgentHarness.loadFonts();
  });
  setUp(() => attached = null);
  tearDown(() async => getIt.reset());

  Future<void> open(
    WidgetTester tester,
    FakeCameras cameras, {
    Size size = const Size(1280, 800),
  }) async {
    getIt.registerSingleton<CameraViewfinderGateway>(cameras);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                attached = await StaffScanPage.open(context, 'Diplôme'),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await StaffAgentHarness.settle(tester);
  }

  for (final size in const [Size(360, 740), Size(740, 360), Size(1280, 800)]) {
    testWidgets('capturer, reprendre, joindre — ${size.width.toInt()} dp', (
      tester,
    ) async {
      final cameras = FakeCameras([back]);
      await open(tester, cameras, size: size);
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Diplôme'), findsOneWidget);

      final l10n = AppLocalizations.of(
        tester.element(find.byType(StaffScanPage)),
      )!;
      await tester.tap(find.bySemanticsLabel(l10n.hrAgentCameraShoot));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await StaffAgentHarness.settle(tester);
      expect(cameras.opened.single.closed, isTrue);
      expect(find.text(l10n.hrAgentCameraRetake), findsOneWidget);

      await tester.tap(find.text(l10n.hrAgentCameraRetake));
      await StaffAgentHarness.settle(tester);
      expect(cameras.opened, hasLength(2));

      await tester.tap(find.bySemanticsLabel(l10n.hrAgentCameraShoot));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await StaffAgentHarness.settle(tester);
      await tester.tap(find.text(l10n.hrAgentCameraAttach));
      await StaffAgentHarness.settle(tester);
      await tester.pump(const Duration(seconds: 1));
      expect(attached, isNotNull);
      expect(find.byType(StaffScanPage), findsNothing);
    });
  }

  testWidgets('caméra refusée : le dire, et proposer l import', (tester) async {
    final cameras = FakeCameras([back])
      ..lensesError = const CameraAccessDeniedException();
    await open(tester, cameras);

    expect(find.text('Caméra indisponible'), findsOneWidget);
    final file = CapturedDocument(
      bytes: Uint8List.fromList(const [1, 2, 3]),
      mimeType: DocumentMimeType.pdf,
      source: DocumentCaptureSource.import,
      sha256Hex: 'abc',
      capturedAt: DateTime.utc(2026, 9, 29),
      fileName: 'diplome.pdf',
    );
    final flow = _MockFlow();
    when(
      () => flow.run(
        any(),
        title: any(named: 'title'),
        policy: any(named: 'policy'),
        directMode: any(named: 'directMode'),
      ),
    ).thenAnswer((_) async => file);
    getIt.registerSingleton<DocumentCaptureFlow>(flow);
    await tester.tap(find.text('Importer un fichier'));
    await StaffAgentHarness.settle(tester);
    await tester.pump(const Duration(seconds: 1));

    expect(attached, file);
    expect(find.byType(StaffScanPage), findsNothing);
  });
}
