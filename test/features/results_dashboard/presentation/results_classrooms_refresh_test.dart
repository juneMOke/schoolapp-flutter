import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/entities/offline/offline_classroom.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_classrooms_refresh.dart';

class _Year extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _Rooms extends MockBloc<ClassroomOfflineEvent, ClassroomOfflineState>
    implements ClassroomOfflineBloc {}

const _request = OfflineClassroomsRequested(academicYearId: 'y');

void main() {
  late PullCompletionBus bus;
  late _Year year;
  late _Rooms rooms;

  setUp(() {
    bus = PullCompletionBus();
    year = _Year();
    rooms = _Rooms();
    when(() => year.state).thenReturn(
      const AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: AcademicYearContext(
          academicYear: AcademicYear(id: 'y', name: '2026', current: true),
          schoolLevelGroups: [],
        ),
      ),
    );
    when(() => rooms.state).thenReturn(
      const ClassroomOfflineState(classroomsStatus: ClassroomStatus.success),
    );
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AcademicYearContextBloc>.value(value: year),
        BlocProvider<ClassroomOfflineBloc>.value(value: rooms),
      ],
      child: ResultsClassroomsRefresh(bus: bus, child: const SizedBox()),
    ),
  );

  testWidgets('les classes arrivent après l\'ouverture : on les relit', (
    tester,
  ) async {
    await pump(tester);
    bus.notifyUpdated({'classrooms'});
    await tester.pump();
    verify(() => rooms.add(_request)).called(1);
  });

  testWidgets('un autre flux ne relit rien', (tester) async {
    await pump(tester);
    bus.notifyUpdated({'attendance'});
    await tester.pump();
    verifyNever(() => rooms.add(_request));
  });

  testWidgets('les classes déjà là ne bougent pas', (tester) async {
    when(() => rooms.state).thenReturn(
      const ClassroomOfflineState(
        classroomsStatus: ClassroomStatus.success,
        classrooms: [
          OfflineClassroom(
            id: 'c',
            academicYearId: 'y',
            schoolLevelGroupId: 'g',
            schoolLevelId: 'l',
            name: '1ère A',
          ),
        ],
      ),
    );
    await pump(tester);
    bus.notifyUpdated({'classrooms'});
    await tester.pump();
    verifyNever(() => rooms.add(_request));
  });

  testWidgets('la page fermée n\'écoute plus', (tester) async {
    await pump(tester);
    await tester.pumpWidget(const SizedBox());
    bus.notifyUpdated({'classrooms'});
    await tester.pump();
    verifyNever(() => rooms.add(_request));
  });
}
