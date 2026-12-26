import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_roster_query.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_state.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_location_filters.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_snapshot_source.dart';

/// Un écran RH · Personnel : lecture **locale** du fichier du personnel —
/// celle que lisent aussi RH · Présences et RH · Paie, donc la même vérité —,
/// et filtres en mémoire.
///
/// Une instance par écran : le Tableau de bord et le Fichier gardent chacun
/// leur recherche, leur catégorie et leur ordre.
///
/// Au montage, le cubit lit la tablette **puis** tire les flux. Si le fichier
/// n'a jamais été descendu, il attend ce premier tirage avant de conclure : un
/// fichier vide n'est une réponse qu'une fois téléchargé.
class HrPersonnelCubit extends Cubit<HrPersonnelState> {
  final StaffSnapshotSource _source;
  final DateTime Function() _now;
  void Function()? _unwatch;

  HrPersonnelCubit({
    required StaffSnapshotSource source,
    DateTime Function() now = DateTime.now,
  }) : _source = source,
       _now = now,
       super(HrPersonnelState.initial(today: dayOf(now())));

  Future<void> load() async {
    emit(state.copyWith(status: HrPersonnelStatus.loading, clearFailure: true));
    _unwatch ??= _source.watch(() => unawaited(refresh()));
    final first = await _source.read();
    if (isClosed) return;
    final settled = first.fold(
      (failure) {
        // Une base illisible ne se répare pas en tirant le réseau.
        emit(
          state.copyWith(status: HrPersonnelStatus.failure, failure: failure),
        );
        return true;
      },
      (snapshot) {
        if (!snapshot.hasEverSynced) return false;
        _emitReady(snapshot);
        unawaited(_source.pull());
        return true;
      },
    );
    if (settled) return;

    await _source.pull();
    if (isClosed) return;
    final second = await _source.read();
    if (isClosed) return;
    second.fold(
      (failure) => emit(
        state.copyWith(status: HrPersonnelStatus.failure, failure: failure),
      ),
      _emitReady,
    );
  }

  /// Relecture **silencieuse** après un pull, un flush ou la fermeture d'une
  /// page agent : jamais de squelette, et un échec garde l'écran tel quel.
  Future<void> refresh() async {
    if (isClosed) return;
    final result = await _source.read();
    if (isClosed) return;
    result.fold((_) {}, (snapshot) {
      if (state.status == HrPersonnelStatus.ready) _emitReady(snapshot);
    });
  }

  /// F5 / Ctrl+R : redescend les flux. La relecture suit d'elle-même — le
  /// tirage réveille [StaffSnapshotSource.watch].
  Future<void> reload() async {
    if (isClosed) return;
    await _source.pull();
  }

  /// « Réessayer » : les envois refusés de l'agent repartent. Rend leur nombre
  /// — zéro, il n'y a rien à renvoyer —, ou `null` si la tablette n'a pas pu
  /// les remettre en file.
  Future<int?> resend(String staffMemberId) async {
    final result = await _source.resend(staffMemberId);
    await refresh();
    return result.fold((_) => null, (count) => count);
  }

  void _emitReady(StaffFileSnapshot snapshot) => emit(
    state.copyWith(
      status: HrPersonnelStatus.ready,
      snapshot: snapshot,
      today: dayOf(_now()),
      clearFailure: true,
    ),
  );

  // ── Filtres ───────────────────────────────────────────────────────────

  /// Une autre question : la liste repart de sa première page.
  void _ask(HrRosterQuery query) {
    if (query == state.query) return;
    emit(state.copyWith(query: query, page: 0));
  }

  void setText(String text) => _ask(state.query.withText(text));

  void setCategory(HrCategoryKey? category) =>
      _ask(state.query.withCategory(category));

  /// La ligne « Par catégorie » touchée : pose le filtre, ou le retire si
  /// c'était déjà le sien.
  void toggleCategory(HrCategoryKey category) =>
      _ask(state.query.toggleCategory(category));

  void setContract(StaffContractFilter? contract) =>
      _ask(state.query.withContract(contract));

  void setIncompleteOnly({required bool value}) =>
      _ask(state.query.withIncompleteOnly(value: value));

  void setUnsentOnly({required bool value}) =>
      _ask(state.query.withUnsentOnly(value: value));

  void setSort(HrRosterSort sort) => _ask(state.query.withSort(sort));

  /// L'en-tête « Agent » du Fichier : alphabétique, puis inversé.
  void toggleNameOrder() => setSort(
    state.query.sort == HrRosterSort.name
        ? HrRosterSort.nameDescending
        : HrRosterSort.name,
  );

  /// L'adresse a changé (F5, Précédent) : catégorie, ordre et affichage en
  /// une seule émission. La recherche, qui n'y figure pas, reste.
  void applyLocation(HrLocationFilters filters) => emit(
    state.copyWith(
      query: filters.applyTo(state.query),
      viewMode: filters.viewMode,
      page: filters.page,
    ),
  );

  void clearFilters() => _ask(state.query.cleared());

  /// À partir de 0.
  void setPage(int page) {
    if (page == state.page) return;
    emit(state.copyWith(page: page));
  }

  void setViewMode(CollectionViewMode mode) {
    if (mode == state.viewMode) return;
    emit(state.copyWith(viewMode: mode));
  }

  /// Le jour **de l'école** à [moment], `aaaa-mm-jj` : une tablette réglée sur
  /// un autre fuseau changerait sinon d'ancienneté et de contrat en vigueur.
  static String dayOf(DateTime moment) =>
      SchoolTime.today(moment).toIso8601String().substring(0, 10);

  @override
  Future<void> close() {
    _unwatch?.call();
    return super.close();
  }
}
