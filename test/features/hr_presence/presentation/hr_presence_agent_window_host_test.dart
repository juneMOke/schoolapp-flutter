import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window_host.dart';

void main() {
  late ValueNotifier<({String? agent, bool ready})> asked;
  late List<String> events;
  HrPresenceAgentWindowRequest? request;

  Future<void> pump(WidgetTester tester, {bool justified = false}) async {
    events = [];
    await tester.pumpWidget(
      MaterialApp(
        // La page dans son navigateur, comme sous la coquille.
        home: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => ValueListenableBuilder(
              valueListenable: asked,
              builder: (_, value, _) => HrPresenceAgentWindowHost(
                agent: value.agent,
                ready: value.ready,
                request: (agent) => HrPresenceAgentWindowRequest(
                  staffMemberId: agent,
                  month: '2026-10',
                ),
                onAgentChanged: (next) {
                  events.add('suivant $next');
                  asked.value = (agent: next, ready: true);
                },
                onClosed: () {
                  events.add('fermée');
                  asked.value = (agent: null, ready: true);
                },
                onJustified: () => events.add('justifié'),
                open: (context, given) async {
                  request = given;
                  await showDialog<void>(
                    context: context,
                    builder: (_) =>
                        Center(child: Text('fenêtre ${given.staffMemberId}')),
                  );
                  return justified;
                },
                child: const Text('page'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => asked = ValueNotifier((agent: null, ready: true)));

  testWidgets('attend que la page soit prête', (tester) async {
    asked.value = (agent: 'a', ready: false);
    await pump(tester);
    expect(find.text('fenêtre a'), findsNothing);
    asked.value = (agent: 'a', ready: true);
    await tester.pumpAndSettle();
    expect(find.text('fenêtre a'), findsOneWidget);
  });

  testWidgets('fermée par l\'appui dehors : la page oublie l\'agent et relit', (
    tester,
  ) async {
    asked.value = (agent: 'a', ready: true);
    await pump(tester, justified: true);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(events, ['justifié', 'fermée']);
    expect(find.text('fenêtre a'), findsNothing);
  });

  testWidgets('« Suivant » garde la fenêtre ; la page la ferme ensuite', (
    tester,
  ) async {
    asked.value = (agent: 'a', ready: true);
    await pump(tester);
    request!.onAgentChanged!('b');
    await tester.pumpAndSettle();
    expect(find.text('fenêtre a'), findsOneWidget);
    asked.value = (agent: null, ready: true);
    await tester.pumpAndSettle();
    expect(find.textContaining('fenêtre'), findsNothing);
    expect(find.text('page'), findsOneWidget);
    expect(events, ['suivant b']);
  });

  testWidgets('un autre agent demandé remplace la fenêtre', (tester) async {
    asked.value = (agent: 'a', ready: true);
    await pump(tester);
    asked.value = (agent: 'c', ready: true);
    await tester.pumpAndSettle();
    expect(find.text('fenêtre a'), findsNothing);
    expect(find.text('fenêtre c'), findsOneWidget);
    expect(events, isEmpty);
  });
}
