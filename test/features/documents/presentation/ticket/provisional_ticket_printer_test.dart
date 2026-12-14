import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
// Le paquet n'exporte pas son interface de plateforme, alors que c'est le point
// de substitution prévu (`PrintingPlatform.instance`) et celui qu'utilise sa
// propre suite. Sans elle, `layoutPdf` lève `MissingPluginException` sur la VM
// hôte et le chemin nominal — celui qui compose pour le média annoncé — resterait
// entièrement non testé.
// ignore: implementation_imports
import 'package:printing/src/interface.dart';
import 'package:school_app_flutter/features/documents/data/ticket/ticket_pdf_fonts.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/documents/data/ticket/ticket_block_geometry.dart';
import 'package:school_app_flutter/features/documents/domain/repositories/provisional_ticket_repository.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/build_provisional_ticket_use_case.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/provisional_ticket_printer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Le repli d'impression compose le ticket **pour le média que le spouleur
/// annonce**, dans `onLayout`. Tout s'y joue : le format n'est plus imposé, il
/// est reçu — et un rendu qui lèverait à cet endroit annulerait toute la tâche
/// d'impression, là où le rendu était auparavant fait AVANT l'appel plateforme
/// et donc attrapable.
void main() {
  // Le ticket embarque sa police : chargée ici, hors de l'horloge simulée de
  // `testWidgets`, où le chargement d'une ressource n'aboutit jamais.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await TicketPdfFonts.load();
  });

  late _FakePrinting printing;
  late _FakeTicketRepository repository;

  setUp(() {
    printing = _FakePrinting();
    PrintingPlatform.instance = printing;
    repository = _FakeTicketRepository();
    if (getIt.isRegistered<BuildProvisionalTicketUseCase>()) {
      getIt.unregister<BuildProvisionalTicketUseCase>();
    }
    getIt.registerFactory<BuildProvisionalTicketUseCase>(
      () => BuildProvisionalTicketUseCase(repository),
    );
  });

  tearDown(() => getIt.unregister<BuildProvisionalTicketUseCase>());

  testWidgets('compose pour le média annoncé, pas pour le format proposé', (
    tester,
  ) async {
    // Le spouleur annonce une thermique 80 mm, marges minimales nulles : c'est
    // ce média-là que le ticket doit épouser, pas l'A4 de la proposition.
    const announced = PdfPageFormat(
      80 * PdfPageFormat.mm,
      200 * PdfPageFormat.mm,
    );
    printing.announce = announced;

    final printed = await _print(tester);

    expect(printed, isTrue);
    expect(printing.proposedFormat, PdfPageFormat.a4);
    expect(printing.laidOut, isNotEmpty);
    // Preuve que le rendu a bien suivi le média : sur la laize du ticket, aucun
    // cadre de découpe n'est tracé — il n'y a pas de papier à retirer.
    expect(TicketBlockGeometry.hasPaperToCut(announced), isFalse);
    expect(_dashPatterns(printing.laidOut.last), 0);
  });

  testWidgets('une feuille de bureau reçoit bien le cadre de découpe', (
    tester,
  ) async {
    printing.announce = PdfPageFormat.a4;

    await _print(tester);

    expect(_dashPatterns(printing.laidOut.last), 2);
  });

  // Le repli sort ce que le caissier a demandé à la thermique : autant de
  // papiers, chacun sur sa feuille — jamais deux tickets sur une même page.
  testWidgets('le repli sort autant d\'exemplaires que demandé', (
    tester,
  ) async {
    printing.announce = PdfPageFormat.a4;

    await _print(tester, copies: 3);

    expect(_pageCount(printing.laidOut.last), 3);
    // Chaque feuille garde son propre cadre de découpe.
    expect(_dashPatterns(printing.laidOut.last), 6);
  });

  testWidgets('un seul exemplaire par défaut', (tester) async {
    printing.announce = PdfPageFormat.a4;

    await _print(tester);

    expect(_pageCount(printing.laidOut.last), 1);
  });

  // Un média que le bloc ne peut pas honorer ne doit pas emporter la tâche
  // entière : le repli est le filet, il ne casse pas à son tour.
  testWidgets('un média impossible retombe sur le rendu de référence', (
    tester,
  ) async {
    printing.announce = const PdfPageFormat(80 * PdfPageFormat.mm, 1);

    final printed = await _print(tester);

    expect(printed, isTrue);
    // La signature du repli : c'est la page A4 de référence qui est remise, pas
    // un rendu sur le média impossible. Sans cette assertion le test passerait
    // aussi si le rendu avait réussi — et ne prouverait donc rien.
    expect(
      String.fromCharCodes(printing.laidOut.last),
      contains('MediaBox[0 0 595.27559 841.88976]'),
    );
  });

  testWidgets('un service d\'impression absent est DIT, jamais avalé', (
    tester,
  ) async {
    printing.failure = MissingPluginException('pas de canal');

    expect(await _print(tester), isFalse);
  });

  testWidgets('un encaissement introuvable n\'imprime rien', (tester) async {
    repository.result = const Left(NotFoundFailure('introuvable'));

    expect(await _print(tester), isFalse);
    expect(printing.laidOut, isEmpty);
  });
}

Future<bool> _print(WidgetTester tester, {int copies = 1}) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
    ),
  );

  // La composition et l'impression sont deux gestes depuis que le ticket a deux
  // sorties : un modèle introuvable n'atteint jamais le spouleur, et c'est ce
  // que vérifie le cas « encaissement introuvable » ci-dessus.
  final built = await buildProvisionalTicket(captured, paymentId: 'pay-1');
  final model = built.fold((_) => null, (model) => model);
  if (model == null) return false;

  // Le repli ne prend plus de `BuildContext` : il doit pouvoir se déployer
  // après la fermeture de la modale d'encaissement.
  return printProvisionalTicket(
    model: model,
    cutNotice: AppLocalizations.of(captured)!.ticketCutNotice,
    copies: copies,
  );
}

/// Pages du document — `/Type /Page`, sans compter le nœud `/Pages`.
int _pageCount(Uint8List bytes) => RegExp(
  r'/Type\s*/Page(?![a-z])',
).allMatches(String.fromCharCodes(bytes)).length;

/// Occurrences du motif de pointillés — le marqueur des deux horizontales de
/// découpe dans le flux de contenu.
int _dashPatterns(Uint8List bytes) =>
    '[3 3] 0 d'.allMatches(_inflate(bytes)).length;

String _inflate(Uint8List bytes) {
  final raw = String.fromCharCodes(bytes);
  final buffer = StringBuffer();
  var index = raw.indexOf('stream');

  while (index >= 0) {
    final end = raw.indexOf('endstream', index);
    if (end < 0) break;
    var start = index + 'stream'.length;
    while (start < end && _isEol(raw.codeUnitAt(start))) {
      start++;
    }
    var stop = end;
    while (stop > start && _isEol(raw.codeUnitAt(stop - 1))) {
      stop--;
    }
    try {
      buffer.write(
        String.fromCharCodes(zlib.decode(bytes.sublist(start, stop).toList())),
      );
    } catch (_) {
      // Flux non déflaté : sans intérêt ici.
    }
    index = raw.indexOf('stream', end + 'endstream'.length);
  }

  return buffer.toString();
}

bool _isEol(int code) => code == 13 || code == 10;

class _FakeTicketRepository implements ProvisionalTicketRepository {
  Either<Failure, TicketReceiptModel>? result;

  @override
  Future<Either<Failure, TicketReceiptModel>> buildForPayment({
    required String paymentId,
    required TicketLabels labels,
  }) async => result ?? Right(_model(labels));
  int marked = 0;
  final Set<String> printed = {};

  @override
  Future<void> markTicketPrinted(String paymentId) async {
    marked++;
    printed.add(paymentId);
  }

  /// La trace, telle que la production la rend : une date dès qu'un papier est
  /// sorti d'ici. Le fake ne retient pas l'instant réel — aucun test ne le lit
  /// — mais il doit rendre `null` tant que rien n'est sorti, sans quoi la
  /// bascule de libellé ne serait pas discriminée.
  @override
  Future<DateTime?> ticketPrintedAt(String paymentId) async =>
      printed.contains(paymentId) ? DateTime(2026, 9, 8, 10) : null;
}

TicketReceiptModel _model(TicketLabels labels) => TicketReceiptModel(
  schoolName: 'Complexe scolaire La Colombe',
  studentFullName: 'Mbala Kasa Amina',
  reference: 'PROV-A1B2C3',
  isProvisional: true,
  paidAt: DateTime(2026, 8, 4, 14, 7),
  tenders: TicketTenderLine.identityFrom(
    MoneyBag.of(const [Money(150000, 'CDF')]),
  ),
  labels: labels,
);

/// Spouleur de test : rejoue le contrat réel du plugin — `onLayout` est rappelé
/// avec le média **sélectionné**, jamais avec le format proposé.
class _FakePrinting extends PrintingPlatform {
  PdfPageFormat announce = PdfPageFormat.a4;
  PdfPageFormat? proposedFormat;
  Object? failure;
  final List<Uint8List> laidOut = [];

  @override
  Future<bool> layoutPdf(
    Printer? printer,
    LayoutCallback onLayout,
    String name,
    PdfPageFormat format,
    bool dynamicLayout,
    bool usePrinterSettings,
    OutputType outputType,
    bool forceCustomPrintPaper,
  ) async {
    proposedFormat = format;
    if (failure != null) throw failure!;
    laidOut.add(await onLayout(announce));
    return true;
  }

  @override
  Future<PrintingInfo> info() async => throw UnimplementedError();

  @override
  Future<List<Printer>> listPrinters() => throw UnimplementedError();

  @override
  Future<Printer?> pickPrinter(Rect bounds) => throw UnimplementedError();

  @override
  Future<bool> sharePdf(
    Uint8List bytes,
    String filename,
    Rect bounds,
    String? subject,
    String? body,
    List<String>? emails,
  ) => throw UnimplementedError();

  @override
  Future<Uint8List> convertHtml(
    String html,
    String? baseUrl,
    PdfPageFormat format,
  ) => throw UnimplementedError();

  @override
  Stream<PdfRaster> raster(Uint8List document, List<int>? pages, double dpi) =>
      throw UnimplementedError();
}
