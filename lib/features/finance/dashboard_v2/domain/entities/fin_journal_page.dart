import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';

/// Les statuts du journal (R9), avec leur valeur du fil.
enum FinJournalStatus {
  all('ALL'),
  valid('VALID'),
  cancelled('CANCELLED'),
  noReason('NO_REASON');

  const FinJournalStatus(this.wire);
  final String wire;

  static FinJournalStatus? fromWire(String? v) {
    for (final s in values) {
      if (s.wire == v) return s;
    }
    return null;
  }
}

/// Les filtres du journal **et** de ses deux exports (règle 14). Ils ne
/// s'appliquent pas au tableau de bord.
class FinJournalFilter extends Equatable {
  /// Valeur du fil pour « élèves sans affectation active ».
  static const String unassignedClassroom = 'UNASSIGNED';

  final FinJournalStatus status;

  /// `CASH` par défaut (Q5 : le journal de caisse est en espèces) ;
  /// `MOBILE_MONEY` sert la tuile mobile money (I2).
  final FinPaymentMethod method;
  final String query;
  final String? currency;
  final String? classroomId;

  /// Le frais retenu (`feeItemId`) ; à défaut de frais, sa nature.
  final String? feeItemId;
  final String? feeCode;

  const FinJournalFilter({
    this.status = FinJournalStatus.all,
    this.method = FinPaymentMethod.cash,
    this.query = '',
    this.currency,
    this.classroomId,
    this.feeItemId,
    this.feeCode,
  });

  static const FinJournalFilter none = FinJournalFilter();

  /// Aucun filtre posé au-delà du statut et du moyen.
  bool get hasCriteria =>
      query.trim().isNotEmpty ||
      currency != null ||
      classroomId != null ||
      feeItemId != null ||
      feeCode != null;

  FinJournalFilter copyWith({
    FinJournalStatus? status,
    FinPaymentMethod? method,
    String? query,
    Object? currency = _keep,
    Object? classroomId = _keep,
    Object? feeItemId = _keep,
    Object? feeCode = _keep,
  }) => FinJournalFilter(
    status: status ?? this.status,
    method: method ?? this.method,
    query: query ?? this.query,
    currency: identical(currency, _keep) ? this.currency : currency as String?,
    classroomId: identical(classroomId, _keep)
        ? this.classroomId
        : classroomId as String?,
    feeItemId: identical(feeItemId, _keep)
        ? this.feeItemId
        : feeItemId as String?,
    feeCode: identical(feeCode, _keep) ? this.feeCode : feeCode as String?,
  );

  /// Retire les critères, garde le statut et le moyen (« Effacer les filtres »).
  FinJournalFilter cleared() =>
      FinJournalFilter(status: status, method: method);

  Map<String, dynamic> toQuery() => {
    'status': status.wire,
    'method': method.wire ?? FinPaymentMethod.cash.wire,
    if (query.trim().isNotEmpty) 'q': query.trim(),
    'currency': ?currency,
    'classroomId': ?classroomId,
    'feeItemId': ?feeItemId,
    if (feeItemId == null && feeCode != null) 'feeCode': feeCode,
  };

  @override
  List<Object?> get props => [
    status,
    method,
    query.trim(),
    currency,
    classroomId,
    feeItemId,
    feeCode,
  ];
}

const Object _keep = Object();

/// Une page du journal : ses lignes, les compteurs de chaque statut sous les
/// autres filtres, et les totaux de toute la sélection, par devise.
class FinJournalPage extends Equatable {
  final List<FinJournalLine> lines;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final Map<FinJournalStatus, int> counts;
  final List<Money> totals;

  /// Lu sur la dernière photo de l'appareil, hors ligne.
  final DateTime? cachedAt;

  const FinJournalPage({
    required this.lines,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    this.counts = const {},
    this.totals = const [],
    this.cachedAt,
  });

  int countOf(FinJournalStatus status) => counts[status] ?? 0;

  FinJournalPage cached(DateTime at) => FinJournalPage(
    lines: lines,
    page: page,
    size: size,
    totalElements: totalElements,
    totalPages: totalPages,
    counts: counts,
    totals: totals,
    cachedAt: at,
  );

  @override
  List<Object?> get props => [
    lines,
    page,
    size,
    totalElements,
    totalPages,
    counts,
    totals,
    cachedAt,
  ];
}
