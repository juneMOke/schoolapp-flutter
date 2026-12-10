import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/student_finder_entry.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/student_finder_repository.dart';

class StudentFinderState extends Equatable {
  final String query;
  final List<StudentFinderEntry> matches;

  /// La saisie fait au moins [StudentFinderCubit.minLetters] lettres.
  final bool searched;

  const StudentFinderState({
    this.query = '',
    this.matches = const [],
    this.searched = false,
  });

  @override
  List<Object?> get props => [query, matches, searched];
}

/// « Retrouver un élève » (C18) : toute l'école, dès 2 lettres, sur le nom,
/// le post-nom ou le prénom, sans accents ; 8 propositions au plus.
///
/// Le corpus est chaud : lu une fois par année, ses clés déjà normalisées ;
/// entre deux frappes seul le terme bouge.
class StudentFinderCubit extends Cubit<StudentFinderState> {
  static const minLetters = 2;
  static const limit = 8;

  final StudentFinderRepository _dao;
  String? _year;
  List<StudentFinderEntry> _corpus = const [];
  Future<void>? _loading;

  StudentFinderCubit(this._dao) : super(const StudentFinderState());

  Future<void> _ensure(String academicYearId) {
    if (_year == academicYearId && _loading != null) return _loading!;
    _year = academicYearId;
    return _loading = () async {
      try {
        _corpus = await _dao.activeMembers(academicYearId);
      } catch (_) {
        _corpus = const []; // Sans roster lisible, la recherche ne trouve rien.
      }
    }();
  }

  Future<void> search(String academicYearId, String query) async {
    await _ensure(academicYearId);
    if (isClosed) return;
    final needle = SearchNormalizationHelper.normalize(query.trim());
    if (needle.length < minLetters) {
      emit(StudentFinderState(query: query));
      return;
    }
    // Un nom qui commence par le terme passe avant un nom qui le contient.
    final starts = <StudentFinderEntry>[];
    final contains = <StudentFinderEntry>[];
    for (final entry in _corpus) {
      if (entry.keys.any((k) => k.startsWith(needle))) {
        starts.add(entry);
      } else if (entry.keys.any((k) => k.contains(needle))) {
        contains.add(entry);
      }
    }
    int byName(StudentFinderEntry a, StudentFinderEntry b) =>
        a.fullName.compareTo(b.fullName);
    starts.sort(byName);
    contains.sort(byName);
    emit(
      StudentFinderState(
        query: query,
        matches: [...starts, ...contains].take(limit).toList(),
        searched: true,
      ),
    );
  }

  void clear() => emit(const StudentFinderState());
}
