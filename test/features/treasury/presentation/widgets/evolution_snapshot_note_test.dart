import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_dashboard_repository.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_evolution_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/evolution_panel.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../treasury_fixtures.dart';

class _MockRepository extends Mock implements TreasuryDashboardRepository {}

class _PhotoCubit extends TreasuryEvolutionCubit {
  _PhotoCubit(DateTime photoAt) : super(_MockRepository(), today: demoDay) {
    emit(
      state.copyWith(
        status: TreasuryEvolutionStatus.ready,
        evolution: treasuryEvolution(),
        snapshotAt: photoAt,
      ),
    );
  }
}

void main() {
  final photoAt = DateTime.now();

  Future<void> pump(WidgetTester tester, DateTime? announcedAt) async {
    setTestWindow(tester, const Size(1280, 1200));
    await tester.pumpWidget(
      treasuryHost(
        BlocProvider<TreasuryEvolutionCubit>(
          key: UniqueKey(),
          create: (_) => _PhotoCubit(photoAt),
          child: EvolutionPanel(
            firstDay: DateTime(2026, 9),
            today: demoDay,
            online: false,
            announcedAt: announcedAt,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('une photo dit son heure, sauf si la page vient de la dire', (
    tester,
  ) async {
    final lead = find.textContaining('Chiffres du serveur');
    await pump(tester, null);
    expect(lead, findsOneWidget);
    await pump(tester, photoAt);
    expect(lead, findsNothing);
    await pump(tester, photoAt.add(const Duration(minutes: 1)));
    expect(lead, findsNothing);
    await pump(tester, photoAt.subtract(const Duration(days: 2)));
    expect(lead, findsOneWidget);
  });
}
