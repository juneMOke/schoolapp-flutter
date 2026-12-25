import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/dev/dev_tools_entry.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/home/presentation/pages/accueil_page.dart';
import 'package:school_app_flutter/features/home/presentation/widget/accueil/accueil_module_bloc.dart';
import 'package:school_app_flutter/features/home/presentation/widget/accueil/accueil_sub_module_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

/// Tous les droits déclarés : ces tests portent sur la mise en page des pavés,
/// pas sur le filtrage (couvert par `module_access_registry_test.dart`).
const _tousDroits = <String>[
  'enrollment.read',
  'enrollment.write',
  'enrollment.stats.read',
  'finance.charge.read',
  'finance.stats.read',
  'classroom.read',
  'classroom.stats.read',
  'attendance.read',
  'attendance.stats.read',
  'discipline.read',
  'academics.course.read',
  'academics.result.read',
  'schedule.read',
  'editique.write',
  'school.provisioning.write',
];

/// La page d'accueil est montée sans `AcademicYearContextBloc` : les lectures
/// défensives du bandeau (salutation, année scolaire) doivent tenir. L'`AuthBloc`,
/// lui, est indispensable depuis ADR-014 — la grille se filtre sur son ensemble
/// de permissions, et un repli silencieux sur « tout afficher » désactiverait le
/// gating sans que rien ne le signale.
void main() {
  late NavigationBloc navigationBloc;
  late _MockAuthBloc authBloc;

  Widget buildHarness() {
    authBloc = _MockAuthBloc();
    const authState = AuthState(
      status: AuthStatus.authenticated,
      permissions: _tousDroits,
    );
    when(() => authBloc.state).thenReturn(authState);
    whenListen(
      authBloc,
      Stream<AuthState>.value(authState),
      initialState: authState,
    );

    return MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          navigationBloc = NavigationBloc(
            AppLocalizations.of(context)!,
            permissions: _tousDroits,
          );
          return MultiBlocProvider(
            providers: [
              BlocProvider<NavigationBloc>.value(value: navigationBloc),
              BlocProvider<AuthBloc>.value(value: authBloc),
            ],
            // `AccueilPage` monte son propre Scaffold défilant
            // (`AppPageBackground`) : rien à ajouter autour.
            child: const AccueilPage(),
          );
        },
      ),
    );
  }

  Future<void> pumpAccueil(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 2400));
    addTearDown(() async => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildHarness());
    await tester.pumpAndSettle();
  }

  testWidgets('affiche les neuf pavés modules et annonce leur page d\'entrée', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpAccueil(tester);

    expect(find.byType(AccueilModuleBloc), findsNWidgets(9));

    // Le libellé d'accessibilité de l'en-tête nomme la destination réelle :
    // le tableau de bord quand il existe, sinon la première page du module.
    const entryByModule = {
      'Inscriptions': 'Tableau de bord',
      'Finances': 'Tableau de bord',
      // Module propre depuis 2026-09-02. Depuis qu'il a un tableau de bord,
      // l'en-tête y mène — la synthèse d'abord, les noms ensuite.
      'Recouvrement': 'Tableau de bord',
      'Classes': 'Tableau de bord',
      'Cours': 'Emploi du temps',
      // `schedule.read` seul : l'emploi du temps par classe, sans le
      // calendrier (`calendar.read`).
      'Agenda & Horaires': 'Emploi du temps',
      'Résultats': 'Résultats par classe',
      'Disciplines': 'Tableau de bord',
      // Page unique : l'en-tête mène là où mène l'unique ligne.
      'Configuration': 'Paramètres de l\'école',
    };
    for (final module in entryByModule.entries) {
      expect(
        find.bySemanticsLabel('${module.key} — ouvrir ${module.value}'),
        findsOneWidget,
        reason: 'pavé « ${module.key} »',
      );
    }

    semantics.dispose();
  });

  testWidgets('annonce le nombre de pages de chaque module', (tester) async {
    await pumpAccueil(tester);

    // Configuration et Agenda & Horaires (l'emploi du temps seul, sans
    // `calendar.read`) : page unique, au singulier.
    expect(find.text('1 page'), findsNWidgets(2));
    // Finances (tableau de bord + Facturations) et Contrôle des frais
    // (tableau de bord + contrôle par frais) en ont deux.
    expect(find.text('2 pages'), findsNWidgets(2));
    // Inscriptions (Réinscription rétablie le 2026-11-30, Pré-inscription
    // toujours masquée), Classes et Disciplines en ont trois.
    expect(find.text('3 pages'), findsNWidgets(3));
    // Cours (emploi du temps, programme, journal, évaluations) et Résultats
    // (par classe, palmarès, bulletins, documents, sans la saisie) en ont
    // quatre.
    expect(find.text('4 pages'), findsNWidgets(2));
  });

  testWidgets('l\'en-tête d\'un pavé ouvre le tableau de bord du module', (
    tester,
  ) async {
    await pumpAccueil(tester);

    await tester.tap(find.text('Inscriptions'));
    await tester.pumpAndSettle();

    expect(
      navigationBloc.state.selectedMenuId,
      MenuConstants.inscriptionsMenuId,
    );
    expect(
      navigationBloc.state.selectedSubMenuId,
      MenuConstants.inscriptionsDashboardId,
    );
  });

  testWidgets('un module sans tableau de bord ouvre son premier sous-module', (
    tester,
  ) async {
    await pumpAccueil(tester);

    // Cours n'a pas de tableau de bord : la page d'entrée est « Emploi du
    // temps » (spec §03, note « page d'entrée »).
    await tester.tap(find.text('Cours'));
    await tester.pumpAndSettle();

    expect(navigationBloc.state.selectedMenuId, MenuConstants.coursesMenuId);
    expect(navigationBloc.state.selectedSubMenuId, MenuConstants.timetableId);
  });

  testWidgets('une pastille de sous-module navigue vers son propre écran', (
    tester,
  ) async {
    await pumpAccueil(tester);

    // Le témoin était « Pré-inscriptions », masquée depuis (`kHiddenSubMenus`).
    // « Contrôle par frais » est la PASTILLE ; le pavé qui la porte s'intitule
    // « Recouvrement » depuis le renommage du module (RECOUVREMENT_PLAN.md D2).
    await tester.tap(find.text('Contrôle par frais'));
    await tester.pumpAndSettle();

    // La pastille absorbe le tap : on atterrit sur le sous-écran, pas sur
    // le tableau de bord du pavé parent.
    expect(
      navigationBloc.state.selectedSubMenuId,
      MenuConstants.recouvrementControlId,
    );
  });

  testWidgets('chaque page de chaque module a sa pastille sur le pavé', (
    tester,
  ) async {
    await pumpAccueil(tester);

    // 2 + 2 + 2 + 3 + 3 + 1 + 4 + 1 sous-modules (spec §03 ; Cours en a quatre
    // depuis le programme de cours et le journal de classe ; Finances redescendue
    // à 2, le Recouvrement ayant emporté sa page dans son propre module,
    // où il en a depuis deux ; plus le pavé Configuration). Inscriptions en a
    // trois : Réinscription rétablie le 2026-11-30, Pré-inscription masquée
    // (`kHiddenSubMenus`).
    // Résultats gagne le palmarès le 2026-12-05, les bulletins le 2026-12-07,
    // les documents le 2026-12-24.
    expect(find.byType(AccueilSubModulePill), findsNWidgets(23));
  });

  /// L'accueil est le **seul** chemin vers `/dev/components` et
  /// `/dev/ticket-print` : les deux routes existent dans le routeur mais ne
  /// sont référencées que par cette porte. La retirer d'ici les rendrait
  /// silencieusement inatteignables — ce qu'elles ont déjà été.
  ///
  /// Le test tient en debug comme en release : `flutter test` s'exécute
  /// toujours avec `kDebugMode` à `true`, valeur sous laquelle la porte est
  /// montée. La production, elle, la voit disparaître au const-folding.
  testWidgets('porte les outils de développement en bas de page', (
    tester,
  ) async {
    await pumpAccueil(tester);

    expect(find.byType(DevToolsEntry), findsOneWidget);
  });
}
