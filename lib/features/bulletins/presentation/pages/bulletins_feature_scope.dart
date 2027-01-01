import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_preview_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_print_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletin_document_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_cible_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_remise_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/bulletins_view_cubit.dart';
import 'package:school_app_flutter/features/bulletins/presentation/bloc/cloture_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_classrooms_refresh.dart';

/// Portée BLoC des bulletins (AGENTS.md §11) : les étapes et la liste, la
/// case choisie (résultats, préparation), la vue (filtre, sélection), la
/// clôture, la remise, les PDF, l'année et les classes pour la cascade.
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
  late final BulletinsCibleCubit _cible;
  late final BulletinsViewCubit _view;
  late final BulletinsRemiseCubit _remise;
  late final BulletinDocumentCubit _document;
  late final BulletinPreviewCubit _preview;
  late final AcademicYearContextBloc _year;
  late final ClassroomOfflineBloc _classrooms;

  @override
  void initState() {
    super.initState();
    final getIt = GetIt.instance;
    _bulletins = getIt<BulletinsCubit>();
    _cloture = getIt<ClotureCubit>();
    _print = getIt<BulletinPrintCubit>();
    _cible = getIt<BulletinsCibleCubit>();
    _view = getIt<BulletinsViewCubit>();
    _remise = getIt<BulletinsRemiseCubit>();
    _document = getIt<BulletinDocumentCubit>();
    _preview = getIt<BulletinPreviewCubit>();
    _year = getIt<AcademicYearContextBloc>()
      ..add(const AcademicYearContextRequested());
    _classrooms = getIt<ClassroomOfflineBloc>();
  }

  @override
  void dispose() {
    _bulletins.close();
    _cloture.close();
    _print.close();
    _cible.close();
    _view.close();
    _remise.close();
    _document.close();
    _preview.close();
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
      BlocProvider<BulletinsCibleCubit>.value(value: _cible),
      BlocProvider<BulletinsViewCubit>.value(value: _view),
      BlocProvider<BulletinsRemiseCubit>.value(value: _remise),
      BlocProvider<BulletinDocumentCubit>.value(value: _document),
      BlocProvider<BulletinPreviewCubit>.value(value: _preview),
      BlocProvider<AcademicYearContextBloc>.value(value: _year),
      BlocProvider<ClassroomOfflineBloc>.value(value: _classrooms),
    ],
    child: ResultsClassroomsRefresh(child: widget.child),
  );
}
