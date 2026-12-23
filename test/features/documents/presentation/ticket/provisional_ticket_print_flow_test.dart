import 'dart:async';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
// Même raison que dans `provisional_ticket_printer_test` : le paquet n'exporte
// pas son interface de plateforme, alors que c'est le point de substitution
// prévu. Sans elle, le repli lèverait `MissingPluginException` sur la VM hôte,
// et « le filet s'est bien déployé » ne serait pas vérifiable.
// ignore: implementation_imports
import 'package:printing/src/interface.dart';
import 'package:school_app_flutter/features/documents/data/ticket/ticket_pdf_fonts.dart';
import 'package:school_app_flutter/features/school/domain/repositories/school_repository.dart';
import 'package:school_app_flutter/features/school/domain/entities/school_logo.dart';
import 'package:school_app_flutter/features/school/domain/entities/school.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/resolve_ticket_copies_use_case.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_logo_band.dart';
import 'package:school_app_flutter/features/school/data/school_logo_band_loader.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/documents/data/printing/thermal_printer_permission.dart';
import 'package:school_app_flutter/features/documents/domain/printing/thermal_printer.dart';
import 'package:school_app_flutter/features/documents/domain/printing/thermal_printer_port.dart';
import 'package:school_app_flutter/features/documents/domain/repositories/provisional_ticket_repository.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/build_provisional_ticket_use_case.dart';
import 'package:school_app_flutter/features/documents/domain/usecases/ticket_print_trace_use_cases.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/provisional_ticket_print_flow.dart';
import 'package:school_app_flutter/features/documents/presentation/ticket/ticket_preview_request.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/documents/domain/printing/ticket_printer_settings.dart';
import '../../../../test_helpers/memory_ticket_printer_settings.dart';

const _netum = ThermalPrinter(
  name: 'NT-8003DD',
  macAddress: 'DC:0D:30:11:22:33',
);

/// L'enchaînement des deux sorties, tel que le guichet le vit.
///
/// Ce fichier n'épingle qu'une chose, mais c'est la décision de fond du lot :
/// **la thermique d'abord, la cause dite, le PDF en filet — et rien du tout
/// quand le caissier renonce.** Le repli est ce qui garantit qu'un parent qui a
/// versé des espèces repart avec un papier ; l'annonce est ce qui évite qu'on
/// aille chercher la panne du côté de l'imprimante quand c'est une permission
/// qui manque.
void main() {
  // Le ticket embarque sa police : chargée ici, hors de l'horloge simulée de
  // `testWidgets`, où le chargement d'une ressource n'aboutit jamais.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await TicketPdfFonts.load();
  });

  late _FakePrinting printing;
  late _FakePort port;
  late _FakePermission permission;
  late _FakeTicketRepository repository;
  late CurrentUserContext userContext;
  late _FakeBandLoader bandLoader;

  late _FakeSchools schools;

  setUp(() {
    schools = _FakeSchools();
    userContext = CurrentUserContext()..set('u-1', schoolId: 'ecole-1');
    bandLoader = _FakeBandLoader();
    printing = _FakePrinting();
    PrintingPlatform.instance = printing;
    port = _FakePort();
    permission = _FakePermission();
    repository = _FakeTicketRepository();
    getIt
      ..registerSingleton<TicketPrinterSettingsStore>(
        MemoryTicketPrinterSettings(),
      )
      ..registerSingleton<ThermalPrinterPort>(port)
      ..registerSingleton<ThermalPrinterPermission>(permission)
      ..registerFactory<BuildProvisionalTicketUseCase>(
        () => BuildProvisionalTicketUseCase(repository),
      )
      // La trace passe par son cas d'usage, comme la composition juste
      // au-dessus : la présentation ne parle jamais à la couche de données.
      ..registerFactory<MarkTicketPrintedUseCase>(
        () => MarkTicketPrintedUseCase(repository),
      )
      // Le logo : le flux résout ces deux-là avant d'imprimer. Les enregistrer
      // ici n'est pas une commodité de test — c'est ce qui rend observable le
      // fait que la bande atteint bien le renderer.
      ..registerSingleton<CurrentUserContext>(userContext)
      ..registerSingleton<SchoolLogoBandLoader>(bandLoader)
      ..registerFactory<ResolveTicketCopiesUseCase>(
        () => ResolveTicketCopiesUseCase(schools),
      );
  });

  tearDown(getIt.reset);

  /// Le même `MaterialApp` dans les deux états, pour que Flutter réutilise son
  /// élément — et donc son `ScaffoldMessenger`. C'est tout l'enjeu du cas
  /// « modale fermée » : le widget appelant meurt, le messenger de
  /// l'application survit, exactement comme sur la tablette.
  Widget harness({required bool withTrigger}) => MaterialApp(
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: withTrigger
          ? Builder(
              builder: (context) => TextButton(
                onPressed: () => printProvisionalTicketWithFallback(
                  context,
                  paymentId: 'pay-1',
                  messenger: ScaffoldMessenger.maybeOf(context),
                  // ⚠️ Aperçu de substitution OBLIGATOIRE : le vrai `PdfPreview`
                  // rasterise par canal de plateforme, et son gabarit de
                  // chargement anime en boucle — `pumpAndSettle` n'y rendrait
                  // jamais la main, et le fichier entier expirerait au lieu
                  // d'échouer franchement.
                  previewBuilder: (_, _) => const SizedBox.shrink(),
                ),
                child: const Text('go'),
              ),
            )
          : const SizedBox.shrink(),
    ),
  );

  /// Lance le flux, et joue le choix de l'imprimante s'il est proposé.
  ///
  /// [dismissAfterChoice] démonte le widget appelant **pendant** l'envoi, une
  /// fois l'imprimante choisie : c'est le caissier qui referme pour servir le
  /// parent suivant.
  Future<void> run(
    WidgetTester tester, {
    String? choose = 'NT-8003DD',
    bool dismissAfterChoice = false,
    int more = 0,
  }) async {
    if (dismissAfterChoice) port.gate = Completer<void>();

    await tester.pumpWidget(harness(withTrigger: true));

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    // L'aperçu s'ouvre d'abord, et c'est LUI qui lance l'impression : rien ne
    // part tant que personne n'a appuyé. Le bouton manque quand le flux a
    // court-circuité avant de montrer quoi que ce soit — versement introuvable,
    // nom d'élève vide : c'est alors le refus qu'on éprouve, pas l'impression.
    if (find.text('Imprimer').evaluate().isNotEmpty) {
      // Le nombre d'exemplaires se règle dans l'aperçu, avant d'imprimer.
      for (var i = 0; i < more; i++) {
        await tester.tap(find.byTooltip('Un exemplaire de plus'));
        await tester.pump();
      }
      await tester.tap(find.text('Imprimer'));
      await tester.pumpAndSettle();
    }

    if (find.byType(AlertDialog).evaluate().isNotEmpty) {
      await tester.tap(find.text(choose ?? 'Annuler'));
      if (dismissAfterChoice) {
        await tester.pump(); // le picker se referme, l'envoi part
      } else {
        await tester.pumpAndSettle();
      }
    }

    if (dismissAfterChoice) {
      await tester.pumpWidget(harness(withTrigger: false));
      port.gate!.complete();
      await tester.pumpAndSettle();
    }
  }

  /// Le trou que la revue a trouvé : l'envoi peut rester en vol une trentaine
  /// de secondes (15 s de connexion + 20 s d'écriture) sans rien montrer à
  /// l'écran, et le caissier ferme la modale pour servir le parent suivant.
  /// Tant que l'issue dépendait du widget, l'appui ne produisait alors **rien
  /// du tout** — ni cause annoncée, ni repli — sur un versement déjà encaissé
  /// et sans chemin de réimpression.
  testWidgets('la modale fermée pendant l\'envoi ne perd pas le ticket', (
    tester,
  ) async {
    port.sendProblem = ThermalPrinterProblem.unreachable;
    await run(tester, dismissAfterChoice: true);

    // Le messenger est celui de l'application, jamais démonté : il porte
    // encore la cause.
    expect(
      find.text(
        'Imprimante injoignable, éteinte ou hors de portée — impression PDF à '
        'la place.',
      ),
      findsOne,
    );
    // Et surtout : le papier sort quand même.
    expect(printing.laidOut, isNotEmpty);
  });

  /// Une permission refusée définitivement ne se redemande plus : Android ne
  /// réaffiche jamais la boîte de dialogue. Sans ce raccourci, le caissier
  /// n'aurait plus aucun chemin vers les réglages depuis l'application — mais
  /// le papier passe d'abord, donc c'est une action offerte, pas une bascule
  /// imposée qui ferait sortir le spouleur en arrière-plan.
  testWidgets('permission verrouillée : le message porte les réglages', (
    tester,
  ) async {
    port.readyProblem = ThermalPrinterProblem.permissionDenied;
    permission.state = ThermalPrinterPermissionState.permanentlyDenied;

    await run(tester);

    expect(find.byType(SnackBarAction), findsOne);
    expect(permission.settingsOpened, isZero);

    await tester.tap(find.byType(SnackBarAction));
    await tester.pumpAndSettle();
    expect(permission.settingsOpened, 1);

    // Le filet s'est déployé sans attendre ce geste.
    expect(printing.laidOut, isNotEmpty);
  });

  /// La trace conditionne le rattrapage d'impression : elle ne doit se poser
  /// que sur un papier RÉELLEMENT sorti. `Printing.layoutPdf` rend la main dès
  /// que le spouleur accepte le document — le caissier peut encore annuler la
  /// boîte système ou choisir « Enregistrer en PDF » —, donc le repli ne prouve
  /// rien et ne marque rien. Marquer sur lui retirerait le rattrapage d'un
  /// versement que personne n'a servi.
  group('trace d\'impression', () {
    testWidgets('la thermique servie marque le versement', (tester) async {
      await run(tester);

      expect(repository.printed, contains('pay-1'));
    });

    /// ⚠️ **La preuve que le FIL existe.** Tout le lot logo peut être vert et
    /// n'être jamais appelé : c'est le mode de défaillance nommé de ce dépôt,
    /// les gardes jamais branchées. Ce test regarde les octets **réellement
    /// envoyés à l'imprimante**, pas un composant en isolation.
    testWidgets('la bande atteint les octets envoyés', (tester) async {
      final bits = Uint8List(72 * 8);
      for (var i = 0; i < bits.length; i++) {
        bits[i] = 0xFF;
      }
      bandLoader.band = TicketLogoBand(
        widthDots: 576,
        heightDots: 8,
        bits: bits,
      );

      await run(tester);

      // Le chargeur a été interrogé avec l'école de la session.
      expect(bandLoader.askedFor, contains('ecole-1'));

      // Et la commande raster est dans le flux parti sur le fil.
      expect(port.sentBytes, isNotEmpty);
      expect(
        _containsRaster(port.sentBytes.single),
        isTrue,
        reason: 'aucun GS v 0 : la bande n\'a pas traversé',
      );
    });

    /// Le repli, vérifié plutôt que supposé : sans bande, les octets sont ceux
    /// d'avant ce lot — aucune commande raster, et un flux qui ne gagne rien.
    testWidgets('sans bande, aucun raster dans les octets', (tester) async {
      bandLoader.band = null;

      await run(tester);

      expect(port.sentBytes, isNotEmpty);
      expect(_containsRaster(port.sentBytes.single), isFalse);
    });

    testWidgets('un repli PDF ne marque rien', (tester) async {
      port.readyProblem = ThermalPrinterProblem.bluetoothOff;

      await run(tester);

      expect(printing.laidOut, isNotEmpty);
      expect(repository.marked, isZero);
    });

    testWidgets('un caissier qui renonce ne marque rien', (tester) async {
      await run(tester, choose: null);

      expect(repository.marked, isZero);
    });
  });

  testWidgets('thermique servie : pas de spouleur, l imprimante est dite', (
    tester,
  ) async {
    await run(tester);

    expect(port.sentTo, equals([_netum.macAddress]));
    // Le filet ne se déploie pas quand le trapèze a tenu : ouvrir le spouleur
    // ici sortirait un SECOND papier pour le même versement.
    expect(printing.laidOut, isEmpty);
    // L'imprimante n'est plus demandée à chaque ticket : l'écran dit où il
    // est parti.
    expect(find.text('Ticket envoyé sur NT-8003DD.'), findsOneWidget);
  });

  /// L'aperçu propre à un module remplace la visionneuse, jamais le reste :
  /// mêmes contrôles, même sortie, même trace.
  group('aperçu du module', () {
    Future<void> runWith(WidgetTester tester, TicketPaperFormat format) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => printProvisionalTicketWithFallback(
                  context,
                  paymentId: 'pay-1',
                  messenger: ScaffoldMessenger.maybeOf(context),
                  openPreview: (context, request) => request.print(
                    content: (balance: true, history: true),
                    copies: request.initialCopies,
                    format: format,
                  ),
                ),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      if (find.byType(AlertDialog).evaluate().isNotEmpty) {
        await tester.tap(find.text('NT-8003DD'));
        await tester.pumpAndSettle();
      }
    }

    testWidgets('ticket : la thermique sert et laisse sa trace', (
      tester,
    ) async {
      await runWith(tester, TicketPaperFormat.roll);
      expect(port.sentTo, [_netum.macAddress]);
      expect(printing.laidOut, isEmpty);
      expect(repository.marked, 1);
    });

    testWidgets('page A4 sur tablette : le spouleur, sans trace', (
      tester,
    ) async {
      await runWith(tester, TicketPaperFormat.sheet);
      expect(port.sentTo, isEmpty);
      expect(printing.laidOut, hasLength(1));
      expect(repository.marked, isZero);
    });

    testWidgets(
      'page A4 sur un poste : le spouleur et sa trace',
      (tester) async {
        await runWith(tester, TicketPaperFormat.sheet);
        expect(printing.laidOut, hasLength(1));
        expect(repository.marked, 1);
      },
      variant: const TargetPlatformVariant({TargetPlatform.windows}),
    );
  });

  /// Le poste de bureau n'a pas de thermique Bluetooth (le paquet n'y parle
  /// que BLE) : « Imprimer » y va droit au spouleur, sans sélecteur
  /// d'imprimante ni permission. Le spouleur y EST l'imprimante : un travail
  /// accepté laisse la trace du papier, sans quoi chaque réimpression
  /// porterait « ORIGINAL » (audit FAC-14).
  group('poste de bureau', () {
    const desktop = TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    });

    testWidgets(
      'le spouleur sort le ticket, la thermique n est jamais vue',
      (tester) async {
        await run(tester);

        expect(printing.laidOut, hasLength(1));
        expect(port.sentTo, isEmpty);
        expect(find.byType(SnackBar), findsNothing);
        expect(repository.marked, 1);
      },
      variant: desktop,
    );

    testWidgets('spouleur indisponible : l échec est dit', (tester) async {
      printing.fails = true;

      await run(tester);

      expect(port.sentTo, isEmpty);
      expect(
        find.text(
          'Impression indisponible : le ticket n\'a pas pu être produit.',
        ),
        findsOneWidget,
      );
      // Aucun papier : aucune trace, le prochain tirage reste l'original.
      expect(repository.marked, isZero);
    }, variant: desktop);
  });

  /// Le contrat NEUF de l'aperçu, et la raison pour laquelle il est tenable au
  /// comptoir : **rien ne part tant que personne n'a appuyé**. Refermer la
  /// visionneuse est un renoncement, et il ne coûte pas une feuille — ni la
  /// thermique, ni le filet, ni la trace qui ferait croire à un papier remis.
  testWidgets('refermer l aperçu sans imprimer ne sort aucun papier', (
    tester,
  ) async {
    await tester.pumpWidget(harness(withTrigger: true));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    // L'aperçu est bien là : il porte le nom de la pièce, pas celui de l'écran.
    expect(find.text('Ticket de perception'), findsOne);

    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();

    expect(port.sentTo, isEmpty);
    expect(printing.laidOut, isEmpty);
    expect(repository.marked, isZero);
  });

  testWidgets('caissier qui renonce : rien, et surtout pas le PDF', (
    tester,
  ) async {
    await run(tester, choose: null);

    expect(port.sentTo, isEmpty);
    // Insister en ouvrant le spouleur système sous les doigts de quelqu'un qui
    // vient d'appuyer sur Annuler serait faire ce qu'on lui refuse.
    expect(printing.laidOut, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('Bluetooth éteint : la cause est dite, PUIS le PDF sort', (
    tester,
  ) async {
    port.readyProblem = ThermalPrinterProblem.bluetoothOff;

    await run(tester);

    expect(
      find.text('Bluetooth éteint — impression PDF à la place.'),
      findsOne,
    );
    expect(printing.laidOut, isNotEmpty);
  });

  testWidgets('aucune imprimante appairée : cause propre, pas « injoignable »', (
    tester,
  ) async {
    port.printers = const [];

    await run(tester);

    // La nuance compte au guichet : « aucune appairée » s'adresse à qui met en
    // service la tablette, « injoignable » à qui rallume la machine.
    expect(
      find.text('Aucune imprimante appairée — impression PDF à la place.'),
      findsOne,
    );
    expect(printing.laidOut, isNotEmpty);
  });

  group('exemplaires', () {
    /// Pages du document — `/Type /Page`, sans compter le nœud `/Pages`.
    int pageCount(Uint8List bytes) => RegExp(
      r'/Type\s*/Page(?![a-z])',
    ).allMatches(String.fromCharCodes(bytes)).length;

    testWidgets('la thermique reçoit le nombre choisi, en un envoi', (
      tester,
    ) async {
      await run(tester, more: 1);

      expect(port.sentBytes, hasLength(1));
      expect(port.sentCopies, equals([2]));
    });

    testWidgets('le repli PDF sort autant de papiers que demandé', (
      tester,
    ) async {
      port.sendProblem = ThermalPrinterProblem.unreachable;

      await run(tester, more: 2);

      expect(pageCount(printing.laidOut.last), 3);
    });

    testWidgets('le compteur part du défaut de l école', (tester) async {
      schools.ticketCopies = 2;

      await run(tester);

      expect(port.sentCopies, equals([2]));
    });

    testWidgets(
      'un échec AVANT le choix de l imprimante : le défaut de l école',
      (tester) async {
        schools.ticketCopies = 2;
        port.readyProblem = ThermalPrinterProblem.bluetoothOff;

        await run(tester);

        // Personne n'a vu le compteur : c'est le réglage de l'école qui décide
        // du nombre de feuilles, pas un « 1 » par défaut.
        expect(pageCount(printing.laidOut.last), 2);
      },
    );

    testWidgets(
      'un échec AVANT le choix de l imprimante : le défaut, un exemplaire',
      (tester) async {
        port.readyProblem = ThermalPrinterProblem.bluetoothOff;

        await run(tester);

        expect(pageCount(printing.laidOut.last), 1);
      },
    );
  });

  testWidgets('les deux sorties rendent le MÊME ticket', (tester) async {
    port.sendProblem = ThermalPrinterProblem.unreachable;

    await run(tester);

    // Le repli reçoit le modèle déjà composé : une seule lecture du versement,
    // donc aucune fenêtre pour qu'une écriture concurrente fasse diverger le
    // papier remis au parent de celui que la thermique n'a pas pu sortir.
    expect(repository.builds, 1);
    expect(printing.laidOut, isNotEmpty);
  });

  testWidgets('versement introuvable : dit, et rien d\'imprimé', (
    tester,
  ) async {
    repository.result = const Left(NotFoundFailure('introuvable'));

    await run(tester);

    expect(
      find.text(
        'Impression indisponible : le ticket n\'a pas pu être produit.',
      ),
      findsOne,
    );
    expect(printing.laidOut, isEmpty);
    expect(port.sentTo, isEmpty);
  });

  /// La seule exception assumée à AM-11 (« le parent repart avec un papier »).
  ///
  /// Elle est du côté de la doctrine, pas contre elle : AM-11 protège la
  /// **preuve d'un versement**, or un ticket qui ne nomme personne n'en est pas
  /// une. Et le gabarit n'imprime pas une ligne blanche pour un nom vide — il
  /// n'émet AUCUNE ligne (cf. `ticket_text_layout_test.dart`, groupe « ce que
  /// le local ne sait pas ») : le papier sortirait avec deux séparateurs qui se
  /// touchent, sans rien qui signale le trou.
  ///
  /// Le refus porte donc sur les DEUX sorties, et les deux assertions comptent :
  /// `printing.laidOut` prouve que le PDF n'est pas parti, `port.sentTo` que la
  /// thermique non plus. Replier sur le PDF ne ferait que produire le même
  /// papier anonyme par l'autre chemin — les deux sorties partent du même
  /// gabarit.
  group('zone élève vide', () {
    const refus =
        'Impression refusée : le nom de l\'élève n\'est pas connu de cette '
        'tablette. Le versement est bien enregistré — réimprimez après la '
        'prochaine synchronisation.';

    testWidgets('nom inconnu : le motif est dit, et rien ne sort', (
      tester,
    ) async {
      // `students` non hydratée : le pull d'Inscription est gardé sur
      // `enrollment.read`, qu'un caissier n'a pas.
      repository.studentFullName = '';

      await run(tester);

      // Le motif dit quoi ATTENDRE, plutôt que d'accuser l'imprimante : le
      // caissier n'a rien à réparer côté matériel.
      expect(find.text(refus), findsOne);
      expect(printing.laidOut, isEmpty);
      expect(port.sentTo, isEmpty);
    });

    testWidgets('un nom fait d\'espaces est refusé comme un nom vide', (
      tester,
    ) async {
      // D'où le `.trim()` de la garde : une ligne `students` présente mais aux
      // colonnes blanches compose un nom d'espaces, qui n'imprime pas
      // davantage — `_wrapped` coupe sur les espaces et n'en retient rien.
      repository.studentFullName = '   ';

      await run(tester);

      expect(find.text(refus), findsOne);
      expect(printing.laidOut, isEmpty);
      expect(port.sentTo, isEmpty);
    });

    /// Le refus ne coûte que du papier : le versement est déjà écrit
    /// localement. Il ne doit surtout pas consommer le rattrapage d'impression,
    /// sans quoi le caissier perdrait le seul chemin qui lui reste vers un
    /// ticket une fois la donnée descendue.
    testWidgets('le rattrapage reste OUVERT après un refus', (tester) async {
      repository.studentFullName = '';

      await run(tester);

      expect(repository.marked, isZero);
      expect(await repository.ticketPrintedAt('pay-1'), isNull);
    });

    /// Non-régression : la garde ne doit fermer que la zone élève vide.
    testWidgets('un nom présent imprime toujours normalement', (tester) async {
      await run(tester);

      expect(port.sentTo, equals([_netum.macAddress]));
      expect(find.text(refus), findsNothing);
      expect(repository.printed, contains('pay-1'));
    });
  });
}

class _FakePort implements ThermalPrinterPort {
  ThermalPrinterProblem? readyProblem;
  ThermalPrinterProblem? sendProblem;
  List<ThermalPrinter> printers = const [_netum];
  final List<String> sentTo = [];
  final List<int> sentCopies = [];

  /// Les octets RÉELLEMENT envoyés. C'est le seul endroit où l'on peut voir si
  /// la bande de logo a traversé tout le chemin — chargeur, flux, renderer —
  /// plutôt que d'exister quelque part sans être appelée.
  final List<Uint8List> sentBytes = [];

  /// Retient l'envoi jusqu'à ce que le test l'ouvre. Sans ce verrou, impossible
  /// de reproduire le vrai cas : sur la tablette, `printBytes` peut rester en
  /// vol une trentaine de secondes, et c'est PENDANT ce temps que le caissier
  /// referme la modale.
  Completer<void>? gate;

  @override
  Future<Either<Failure, Unit>> ensureReady() async {
    final problem = readyProblem;
    return problem == null
        ? const Right(unit)
        : Left(ThermalPrinterFailure(problem));
  }

  @override
  Future<Either<Failure, List<ThermalPrinter>>> pairedPrinters() async {
    final problem = readyProblem;
    return problem == null
        ? Right(printers)
        : Left(ThermalPrinterFailure(problem));
  }

  @override
  Future<Either<Failure, Unit>> printBytes(
    Uint8List bytes, {
    required String macAddress,
    int copies = 1,
  }) async {
    sentCopies.add(copies);
    if (gate != null) await gate!.future;
    final problem = sendProblem;
    if (problem != null) return Left(ThermalPrinterFailure(problem));
    sentTo.add(macAddress);
    sentBytes.add(bytes);
    return const Right(unit);
  }
}

class _FakePermission implements ThermalPrinterPermission {
  ThermalPrinterPermissionState state = ThermalPrinterPermissionState.granted;
  int settingsOpened = 0;

  @override
  Future<bool> isGranted() async => true;

  @override
  Future<ThermalPrinterPermissionState> request() async => state;

  @override
  Future<void> openSettings() async => settingsOpened++;
}

class _FakeTicketRepository implements ProvisionalTicketRepository {
  Either<Failure, TicketReceiptModel>? result;
  int builds = 0;

  /// Le nom tel que la composition le rend. Une chaîne VIDE, jamais `null` :
  /// le repository fait `student?.fullName ?? ''`, donc une table `students`
  /// non hydratée ne se distingue en rien d'un élève réellement anonyme.
  String studentFullName = 'Mbala Kasa Amina';

  @override
  Future<Either<Failure, TicketReceiptModel>> buildForPayment({
    required String paymentId,
    required TicketLabels labels,
  }) async {
    builds++;
    return result ?? Right(_model(labels, studentFullName));
  }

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

TicketReceiptModel _model(TicketLabels labels, String studentFullName) =>
    TicketReceiptModel(
      schoolName: 'Complexe scolaire La Colombe',
      studentFullName: studentFullName,
      reference: 'PROV-TAB1-0001',
      isProvisional: true,
      paidAt: DateTime(2026, 8, 12, 9, 30),
      tenders: TicketTenderLine.identityFrom(
        MoneyBag.of(const [Money(2500000, 'CDF')]),
      ),
      labels: labels,
    );

class _FakePrinting extends PrintingPlatform {
  final List<Uint8List> laidOut = [];

  /// Spouleur absent : `layoutPdf` lève, comme sans canal de plateforme.
  bool fails = false;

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
    if (fails) throw StateError('aucun spouleur');
    laidOut.add(await onLayout(PdfPageFormat.a4));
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

/// Chargeur de bande piloté par le test.
///
/// `implements` plutôt qu'une vraie base : la lecture sqflite FFI ne se résout
/// pas sous le pompage d'un test de widget, et ce n'est pas elle qu'on éprouve
/// ici — le cache a ses propres tests. Ce qui se joue à ce niveau, c'est que la
/// bande **traverse** le flux jusqu'aux octets envoyés à l'imprimante.
/// La commande `GS v 0` est-elle présente dans le flux ?
bool _containsRaster(Uint8List bytes) {
  const marker = [0x1D, 0x76, 0x30, 0x00];
  for (var i = 0; i + marker.length <= bytes.length; i++) {
    var ok = true;
    for (var k = 0; k < marker.length; k++) {
      if (bytes[i + k] != marker[k]) {
        ok = false;
        break;
      }
    }
    if (ok) return true;
  }
  return false;
}

class _FakeBandLoader implements SchoolLogoBandLoader {
  TicketLogoBand? band;
  final List<String?> askedFor = [];

  @override
  Future<TicketLogoBand?> thermalBand(String? schoolId) async {
    askedFor.add(schoolId);
    return band;
  }
}

/// L'école vue par le défaut d'exemplaires : seul [ticketCopies] compte.
class _FakeSchools implements SchoolRepository {
  int? ticketCopies;

  @override
  Future<Either<Failure, School?>> loadCurrentSchool() async => Right(
    School(id: 'ecole-1', name: 'EP Kimbanguiste', ticketCopies: ticketCopies),
  );

  @override
  Future<Either<Failure, SchoolLogo?>> loadCurrentSchoolLogo() async =>
      const Right(null);
}
