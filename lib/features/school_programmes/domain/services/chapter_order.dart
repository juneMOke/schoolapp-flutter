import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';

typedef OrderSlot = ({String chapterId, String? periodId});

/// Un chapitre déplacé : son numéro et sa période, avant et après.
typedef ChapterMove = ({
  ProgrammeChapter chapter,
  int from,
  int to,
  String? fromPeriodId,
  String? toPeriodId,
});

/// Le nouvel ordre d'un programme, tant qu'il n'est pas enregistré.
///
/// Un chapitre commencé garde sa place et sa période, et aucun autre ne passe
/// devant lui. Un chapitre n'entre pas dans une période clôturée. Au bord
/// d'une période, un chapitre passe d'abord dans la voisine sans changer de
/// numéro.
class ChapterOrder extends Equatable {
  final ProgrammeDetail programme;
  final List<OrderSlot> slots;

  /// Ceux que la direction a déplacés elle-même : on les montre, pas leurs
  /// voisins poussés d'un rang.
  final Set<String> touched;

  const ChapterOrder._(this.programme, this.slots, this.touched);

  ChapterOrder.of(this.programme)
    : slots = [
        for (final (period, chapters) in programme.byPeriod)
          for (final c in chapters) (chapterId: c.id, periodId: period?.id),
      ],
      touched = const {};

  List<OrderSlot> get _origin => ChapterOrder.of(programme).slots;

  /// Les périodes dans l'ordre ; `null` en dernier s'il y a des chapitres
  /// sans période.
  List<String?> get _periods => [
    for (final (period, _) in programme.byPeriod) period?.id,
  ];

  int indexOf(String chapterId) =>
      slots.indexWhere((s) => s.chapterId == chapterId);

  List<ProgrammeChapter> chaptersOf(String? periodId) => [
    for (final s in slots)
      if (s.periodId == periodId) programme.chapter(s.chapterId)!,
  ];

  bool get dirty {
    final origin = _origin;
    return Iterable<int>.generate(
      slots.length,
    ).any((i) => slots[i] != origin[i]);
  }

  /// Un cran plus haut ou plus bas ; nul si une règle l'interdit.
  ChapterOrder? step(String chapterId, {required bool down}) {
    final at = indexOf(chapterId);
    if (at < 0) return null;
    final slot = slots[at];
    final next = down ? at + 1 : at - 1;
    final neighbour = next < 0 || next >= slots.length ? null : slots[next];
    if (neighbour != null && neighbour.periodId == slot.periodId) {
      final swapped = _valid(
        [...slots]
          ..removeAt(at)
          ..insert(next, slot),
        chapterId,
      );
      // Sans période, un voisin commencé n'empêche pas d'en rejoindre une.
      if (swapped != null || slot.periodId != null) return swapped;
    }
    // Au bord de sa période : la voisine ouverte la plus proche.
    final periods = _periods;
    var p = periods.indexOf(slot.periodId) + (down ? 1 : -1);
    while (p >= 0 && p < periods.length && _closed(periods[p])) {
      p += down ? 1 : -1;
    }
    if (p < 0 || p >= periods.length || periods[p] == null) return null;
    return place(
      chapterId,
      periods[p],
      down ? 0 : chaptersOf(periods[p]).length,
    );
  }

  /// Pose le chapitre à la place [position] de la période [periodId].
  ChapterOrder? place(String chapterId, String? periodId, int position) {
    final at = indexOf(chapterId);
    if (at < 0) return null;
    if (periodId != slots[at].periodId &&
        (periodId == null || _closed(periodId))) {
      return null;
    }
    final next = <OrderSlot>[];
    for (final p in _periods) {
      final group = [
        for (final s in slots)
          if (s.periodId == p && s.chapterId != chapterId) s,
      ];
      if (p == periodId) {
        group.insert(position.clamp(0, group.length), (
          chapterId: chapterId,
          periodId: p,
        ));
      }
      next.addAll(group);
    }
    return _valid(next, chapterId);
  }

  bool _closed(String? periodId) => programme.period(periodId)?.closed ?? false;

  /// Personne ne passe devant un chapitre commencé : ceux qui le précèdent
  /// maintenant le précédaient déjà. Sans période, il n'a pas de place dans
  /// l'année : il ne retient pas ceux qui en ont une.
  ChapterOrder? _valid(List<OrderSlot> next, String moved) {
    if (programme.chapter(moved)?.started ?? true) return null;
    final origin = _origin;
    for (final chapter in programme.chapters.where((c) => c.started)) {
      final before = {
        for (final s in origin.takeWhile((s) => s.chapterId != chapter.id))
          s.chapterId,
      };
      if (next
          .takeWhile((s) => s.chapterId != chapter.id)
          .any(
            (s) =>
                !before.contains(s.chapterId) &&
                (chapter.periodId != null || s.periodId == null),
          )) {
        return null;
      }
    }
    return ChapterOrder._(programme, next, {...touched, moved});
  }

  List<ChapterMove> get moves {
    final origin = _origin;
    final all = <ChapterMove>[];
    for (final (to, slot) in slots.indexed) {
      final from = origin.indexWhere((s) => s.chapterId == slot.chapterId);
      if (from == to && origin[from].periodId == slot.periodId) continue;
      all.add((
        chapter: programme.chapter(slot.chapterId)!,
        from: from + 1,
        to: to + 1,
        fromPeriodId: origin[from].periodId,
        toPeriodId: slot.periodId,
      ));
    }
    final own = [
      for (final m in all)
        if (touched.contains(m.chapter.id)) m,
    ];
    return own.isEmpty ? all : own;
  }

  ChapterMove? moveOf(String chapterId) =>
      moves.where((m) => m.chapter.id == chapterId).firstOrNull;

  @override
  List<Object?> get props => [programme, slots, touched];
}
