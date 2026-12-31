part of 'school_programmes_cubit.dart';

/// Ce que montre la page du niveau.
enum ProgrammesView { all, late, untreated }

enum ProgrammesLoad { loading, ready, failure }

/// Ce que le dernier geste a touché : ces lignes s'éclairent.
typedef ProgrammesFlash = ({int id, Set<String> keys});

class SchoolProgrammesState extends Equatable {
  final ProgrammesLoad load;
  final Failure? failure;
  final ProgrammesView view;

  /// Le niveau demandé ; nul, le premier de l'école.
  final String? levelId;
  final ProgrammesOverview overview;

  /// Le programme ouvert ; nul, la liste du niveau.
  final String? programmeId;
  final ProgrammesLoad detailLoad;
  final Failure? detailFailure;
  final ProgrammeDetail? detail;
  final bool ordering;

  final ProgrammesLoad untreatedLoad;
  final Failure? untreatedFailure;
  final UntreatedLessons untreated;
  final ProgrammesFlash? flash;

  const SchoolProgrammesState({
    this.load = ProgrammesLoad.loading,
    this.failure,
    this.view = ProgrammesView.all,
    this.levelId,
    this.overview = const ProgrammesOverview(),
    this.programmeId,
    this.detailLoad = ProgrammesLoad.loading,
    this.detailFailure,
    this.detail,
    this.ordering = false,
    this.untreatedLoad = ProgrammesLoad.loading,
    this.untreatedFailure,
    this.untreated = (waiting: const [], seen: const []),
    this.flash,
  });

  SchoolProgrammesState copyWith({
    ProgrammesLoad? load,
    Failure? Function()? failure,
    ProgrammesView? view,
    String? Function()? levelId,
    ProgrammesOverview? overview,
    String? Function()? programmeId,
    ProgrammesLoad? detailLoad,
    Failure? Function()? detailFailure,
    ProgrammeDetail? Function()? detail,
    bool? ordering,
    ProgrammesLoad? untreatedLoad,
    Failure? Function()? untreatedFailure,
    UntreatedLessons? untreated,
    ProgrammesFlash? flash,
  }) => SchoolProgrammesState(
    load: load ?? this.load,
    failure: failure == null ? this.failure : failure(),
    view: view ?? this.view,
    levelId: levelId == null ? this.levelId : levelId(),
    overview: overview ?? this.overview,
    programmeId: programmeId == null ? this.programmeId : programmeId(),
    detailLoad: detailLoad ?? this.detailLoad,
    detailFailure: detailFailure == null ? this.detailFailure : detailFailure(),
    detail: detail == null ? this.detail : detail(),
    ordering: ordering ?? this.ordering,
    untreatedLoad: untreatedLoad ?? this.untreatedLoad,
    untreatedFailure: untreatedFailure == null
        ? this.untreatedFailure
        : untreatedFailure(),
    untreated: untreated ?? this.untreated,
    flash: flash ?? this.flash,
  );

  @override
  List<Object?> get props => [
    load,
    failure,
    view,
    levelId,
    overview,
    programmeId,
    detailLoad,
    detailFailure,
    detail,
    ordering,
    untreatedLoad,
    untreatedFailure,
    untreated,
    flash,
  ];
}
