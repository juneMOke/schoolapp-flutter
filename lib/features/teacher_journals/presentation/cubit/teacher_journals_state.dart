part of 'teacher_journals_cubit.dart';

/// La tuile allumée.
enum JournalsView { all, toRemind, toSign, replies }

enum JournalsLoad { loading, ready, failure }

class TeacherJournalsState extends Equatable {
  final JournalsLoad load;
  final Failure? failure;
  final JournalsView view;

  /// La semaine demandée ; nulle, celle en cours.
  final DateTime? monday;
  final TeacherJournalsWeek? week;
  final String search;

  /// L'enseignant ouvert ; nul, la liste.
  final String? teacherId;

  /// Le jour demandé de sa semaine ; nul, celui que la fiche propose.
  final DateTime? day;
  final JournalsLoad repliesLoad;
  final Failure? repliesFailure;
  final List<UnreadReply> replies;

  const TeacherJournalsState({
    this.load = JournalsLoad.loading,
    this.failure,
    this.view = JournalsView.all,
    this.monday,
    this.week,
    this.search = '',
    this.teacherId,
    this.day,
    this.repliesLoad = JournalsLoad.loading,
    this.repliesFailure,
    this.replies = const [],
  });

  /// Les enseignants cherchés, par nom ou matière : d'abord ceux à qui il
  /// manque des séances, puis ceux qui ont des journées à viser.
  List<TeacherJournal> get teachers {
    final wanted = SearchNormalizationHelper.normalize(search);
    return [
      for (final t in week?.teachers ?? const <TeacherJournal>[])
        if (wanted.isEmpty ||
            [t.name, ...t.subjects].any(
              (s) => SearchNormalizationHelper.normalize(s).contains(wanted),
            ))
          t,
    ]..sort((a, b) {
      final missing = b.missing.length.compareTo(a.missing.length);
      if (missing != 0) return missing;
      final toSign = b.toSign.length.compareTo(a.toSign.length);
      return toSign != 0 ? toSign : a.name.compareTo(b.name);
    });
  }

  List<TeacherJournal> get toRemind => [
    for (final t in teachers)
      if (t.missing.isNotEmpty) t,
  ];

  /// Les journées complètes, de la plus ancienne à la plus récente.
  List<(TeacherJournal, TeacherJournalDay)> get toSign =>
      [
        for (final t in teachers)
          for (final d in t.toSign) (t, d),
      ]..sort((a, b) {
        final date = a.$2.date.compareTo(b.$2.date);
        return date != 0 ? date : a.$1.name.compareTo(b.$1.name);
      });

  TeacherJournalsState copyWith({
    JournalsLoad? load,
    Failure? Function()? failure,
    JournalsView? view,
    DateTime? Function()? monday,
    TeacherJournalsWeek? Function()? week,
    String? search,
    String? Function()? teacherId,
    DateTime? Function()? day,
    JournalsLoad? repliesLoad,
    Failure? Function()? repliesFailure,
    List<UnreadReply>? replies,
  }) => TeacherJournalsState(
    load: load ?? this.load,
    failure: failure == null ? this.failure : failure(),
    view: view ?? this.view,
    monday: monday == null ? this.monday : monday(),
    week: week == null ? this.week : week(),
    search: search ?? this.search,
    teacherId: teacherId == null ? this.teacherId : teacherId(),
    day: day == null ? this.day : day(),
    repliesLoad: repliesLoad ?? this.repliesLoad,
    repliesFailure: repliesFailure == null
        ? this.repliesFailure
        : repliesFailure(),
    replies: replies ?? this.replies,
  );

  @override
  List<Object?> get props => [
    load,
    failure,
    view,
    monday,
    week,
    search,
    teacherId,
    day,
    repliesLoad,
    repliesFailure,
    replies,
  ];
}
