import 'dart:async';

import 'package:dartz/dartz.dart' show Either, Left;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/auth/data/services/school_switcher.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools_repository.dart';
import 'package:school_app_flutter/features/my_schools/domain/new_school.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';

part 'my_schools_state.dart';

/// Les écoles du compte connecté : une instance pour toute l'application, que
/// le sélecteur de la barre du haut et « Mes écoles » partagent.
class MySchoolsCubit extends Cubit<MySchoolsState> {
  final MySchoolsRepository _repository;
  final Future<Either<Failure, SchoolEntry>> Function(String schoolId) _prepare;
  final Future<int> Function() _sendPending;

  /// Change à la déconnexion : la réponse demandée pour un compte ne s'affiche
  /// pas sous le suivant.
  int _account = 0;

  MySchoolsCubit({
    required MySchoolsRepository repository,
    required Future<Either<Failure, SchoolEntry>> Function(String schoolId)
    prepare,
    required Future<int> Function() sendPending,
  }) : _repository = repository,
       _prepare = prepare,
       _sendPending = sendPending,
       super(const MySchoolsState());

  /// La copie de l'appareil d'abord, puis le serveur.
  Future<void> load() async {
    final account = _account;
    bool gone() => isClosed || account != _account;
    emit(state.copyWith(isLoading: true, failure: () => null));
    if (state.schools == null) {
      final saved = await _repository.savedSchools();
      if (gone()) return;
      if (saved != null) emit(state.copyWith(schools: saved));
    }
    final result = await _repository.schools();
    if (gone()) return;
    result.fold(
      (failure) =>
          emit(state.copyWith(isLoading: false, failure: () => failure)),
      (schools) => emit(state.copyWith(isLoading: false, schools: schools)),
    );
    if (state.schools?.value.needsChoice ?? false) await _loadFigures(gone);
  }

  Future<void> _loadFigures(bool Function() gone) async {
    if (state.dashboard == null) {
      final saved = await _repository.savedDashboard(
        CollectionPeriod.currentMonth,
      );
      if (gone()) return;
      if (saved != null) emit(state.copyWith(dashboard: saved));
    }
    final result = await _repository.dashboard(CollectionPeriod.currentMonth);
    if (gone()) return;
    // Le sélecteur s'en passe ; le tableau de bord, lui, dira pourquoi.
    result.fold((failure) {
      if (state._isDefault) {
        emit(state.copyWith(figuresFailure: () => failure));
      }
    }, (d) => emit(state.copyWith(dashboard: d)));
  }

  /// Les chiffres de [period], dans une [province] ou dans toutes, pour la
  /// page. Ceux du mois en cours sont déjà chargés avec la liste.
  Future<void> showPeriod(CollectionPeriod period, {String? province}) async {
    final account = _account;
    bool gone() =>
        isClosed ||
        account != _account ||
        state.period != period ||
        state.province != province;
    emit(
      state.copyWith(
        period: period,
        province: () => province,
        otherPeriod: () => null,
        figuresFailure: () => null,
      ),
    );
    if (state._isDefault) {
      // Rien n'est encore lu : `load` s'en charge.
      if (state.dashboard == null && state.schools != null) {
        await _loadFigures(gone);
      }
      return;
    }
    final saved = await _repository.savedDashboard(period, province: province);
    if (gone()) return;
    if (saved != null) emit(state.copyWith(otherPeriod: () => saved));
    final result = await _repository.dashboard(period, province: province);
    if (gone()) return;
    emit(
      result.fold(
        (failure) => state.copyWith(figuresFailure: () => failure),
        (d) => state.copyWith(otherPeriod: () => d),
      ),
    );
  }

  /// Une école en détail — téléphone et cycles en plus ; `null` si la réponse
  /// manque : la fiche garde alors ce qu'elle a.
  Future<SchoolFigures?> sheet(String schoolId, CollectionPeriod period) async {
    final result = await _repository.school(schoolId, period);
    return result.fold((_) => null, (figures) => figures.value);
  }

  /// Crée une école, puis relit la liste — même sans réponse : l'école existe
  /// peut-être.
  Future<Either<Failure, String>> createSchool(NewSchool school) async {
    final result = await _repository.createSchool(school);
    if (!isClosed) await load();
    return result;
  }

  /// Demande au serveur l'entrée dans [schoolId]. `null` si une autre est déjà
  /// en train de s'ouvrir. L'école de départ ne bouge pas.
  Future<Either<Failure, SchoolEntry>?> prepareEntry(String schoolId) async {
    if (state.enteringId != null) return null;
    final account = _account;
    emit(state.copyWith(enteringId: () => schoolId));
    Either<Failure, SchoolEntry> result;
    try {
      result = await _prepare(schoolId);
    } catch (_) {
      result = const Left(ServerFailure());
    }
    if (isClosed || account != _account) return null;
    emit(state.copyWith(enteringId: () => null));
    return result;
  }

  /// Tente l'envoi de ce qui attend dans l'école ouverte, et rend ce qui reste.
  Future<int> sendPending() async {
    try {
      return await _sendPending();
    } catch (_) {
      return 0;
    }
  }

  void clear() {
    _account++;
    emit(const MySchoolsState());
  }
}
