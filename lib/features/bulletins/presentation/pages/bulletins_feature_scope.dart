import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_download_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';

/// Portée BLoC des bulletins (AGENTS.md §11) : les étapes et la liste, la
/// clôture, les PDF, l'année et les classes pour la cascade.
class BulletinsFeatureScope extends StatefulWidget {
  final Widget child;

  const BulletinsFeatureScope({super.key, required this.child});

  @override
  State<BulletinsFeatureScope> createState() => _BulletinsFeatureScopeState();
}

class _BulletinsFeatureScopeState extends State<BulletinsFeatureScope> {
  late final BulletinsCubit _bulletins;
  late final ClotureCubit _cloture;
  late final BulletinPrintCubit _print;
  late final BulletinsDownloadCubit _download;
  late final AcademicYearContextBloc _year;
  late final ClassroomOfflineBloc _classrooms;

  @override
  void initState() {
    super.initState();
    final getIt = GetIt.instance;
    _bulletins = getIt<BulletinsCubit>();
    _cloture = getIt<ClotureCubit>();
    _print = getIt<BulletinPrintCubit>();
    _download = getIt<BulletinsDownloadCubit>();
    _year = getIt<AcademicYearContextBloc>()
      ..add(const AcademicYearContextRequested());
    _classrooms = getIt<ClassroomOfflineBloc>();
  }

  @override
  void dispose() {
    _bulletins.close();
    _cloture.close();
    _print.close();
    _download.close();
    _year.close();
    _classrooms.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<BulletinsCubit>.value(value: _bulletins),
      BlocProvider<ClotureCubit>.value(value: _cloture),
      BlocProvider<BulletinPrintCubit>.value(value: _print),
      BlocProvider<BulletinsDownloadCubit>.value(value: _download),
      BlocProvider<AcademicYearContextBloc>.value(value: _year),
      BlocProvider<ClassroomOfflineBloc>.value(value: _classrooms),
    ],
    child: widget.child,
  );
}
