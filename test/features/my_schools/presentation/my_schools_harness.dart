import 'dart:io';
import 'dart:ui' as ui;

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/auth/data/services/school_switcher.dart';
import 'package:school_app_flutter/features/auth/domain/entities/authenticated_user.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_wire.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools_repository.dart';
import 'package:school_app_flutter/features/my_schools/domain/new_school.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/cubit/my_schools_cubit.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/schools_address.dart';
import 'package:school_app_flutter/features/my_schools/presentation/pages/my_schools_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../my_schools_samples.dart';

const _shots = String.fromEnvironment('CAPTURES');

const kFormats = {
  'telephone': Size(360, 740),
  'telephone-paysage': Size(740, 360),
  'tablette7': Size(600, 960),
  'tablette7-paysage': Size(960, 600),
  'tablette10': Size(800, 1280),
  'tablette10-paysage': Size(1280, 800),
  'poste': Size(1440, 1278),
  'grand-poste': Size(1920, 1080),
};

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

/// Un serveur en mémoire : ce qu'on y pose est ce que la page reçoit.
class FakeMySchoolsRepository implements MySchoolsRepository {
  Either<Failure, Dated<MySchools>> list = Right(
    Dated(MySchoolsWire.list(mySchoolsJson())),
  );
  Either<Failure, Dated<SchoolsDashboard>> figures = Right(
    Dated(MySchoolsWire.dashboard(dashboardJson())),
  );
  Dated<MySchools>? savedList;

  /// Les chiffres demandés : période et province.
  final asked = <(CollectionPeriod, String?)>[];

  @override
  Future<Either<Failure, Dated<MySchools>>> schools() async => list;

  @override
  Future<Dated<MySchools>?> savedSchools() async => savedList;

  @override
  Future<Either<Failure, Dated<SchoolsDashboard>>> dashboard(
    CollectionPeriod period, {
    String? province,
  }) async {
    asked.add((period, province));
    return figures;
  }

  @override
  Future<Dated<SchoolsDashboard>?> savedDashboard(
    CollectionPeriod period, {
    String? province,
  }) async => null;

  @override
  Future<Either<Failure, Dated<SchoolFigures>>> school(
    String id,
    CollectionPeriod period,
  ) async => figures.map((d) => Dated(d.value.byId(id)!));

  final created = <NewSchool>[];
  Either<Failure, String> creation = const Right('neuve');

  @override
  Future<Either<Failure, String>> createSchool(NewSchool school) async {
    created.add(school);
    return creation;
  }
}

class MySchoolsBench {
  final repository = FakeMySchoolsRepository();
  final auth = MockAuthBloc();
  final entered = <String>[];
  int pending = 0;

  /// La réponse à une demande d'entrée ; l'échec par défaut garde la page.
  Either<Failure, SchoolEntry> entry = const Left(ServerFailure());

  late final cubit = MySchoolsCubit(
    repository: repository,
    prepare: (id) async {
      entered.add(id);
      return entry;
    },
    sendPending: () async => pending,
  );

  MySchoolsBench({AuthStatus status = AuthStatus.choosingSchool}) {
    final state = AuthState(
      status: status,
      user: const AuthenticatedUser(
        id: 'u1',
        email: 'junior@example.test',
        firstName: 'Junior',
        lastName: 'Moke',
        role: 'DIRECTOR',
        schoolId: 'go',
      ),
    );
    whenListen(auth, const Stream<AuthState>.empty(), initialState: state);
  }

  final _boundary = GlobalKey();

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1440, 1278),
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await cubit.load();
    await tester.pumpWidget(
      RepaintBoundary(
        key: _boundary,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<MySchoolsCubit>.value(value: cubit),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: TextScaler.linear(scale),
              ),
              child: child!,
            ),
            home: child,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    if (_shots.isEmpty) return;
    final render =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_shots/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }
}

/// Tient l'adresse, comme le routeur.
class PageHost extends StatefulWidget {
  final SchoolsAddress address;

  const PageHost(this.address, {super.key});

  @override
  State<PageHost> createState() => PageHostState();
}

class PageHostState extends State<PageHost> {
  late var address = widget.address;

  @override
  Widget build(BuildContext context) => MySchoolsPage(
    now: () => DateTime.utc(2026, 12, 11, 9),
    // Par l'adresse écrite : ce qui n'y tient pas se perdrait ici aussi.
    address: SchoolsAddress.of(Uri.parse(address.location)),
    onAddress: (a) => setState(() => address = a),
  );
}

Future<void> loadFonts() async {
  Future<void> font(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(
        File(path).readAsBytes().then((b) => ByteData.sublistView(b)),
      );
    }
    await loader.load();
  }

  await font('Inter', [
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/inter/Inter_18pt-$weight.ttf',
  ]);
  await font('Lora', ['assets/fonts/lora/Lora-SemiBold.ttf']);
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    await font('MaterialIcons', [
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  }
}
