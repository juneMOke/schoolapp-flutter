import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_draft.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fee_editor_state.dart';

/// Ce qui ouvre la fenêtre (I3, I4) : le frais, la classe, les niveaux
/// préremplis.
class FeeEditorRequest {
  final FeeEditorMode mode;
  final FeeScheduleData data;

  /// La classe d'où l'on vient (modification, ajout, « Nouveau frais »).
  final String? levelId;

  /// Le frais modifié ou ajouté à la classe.
  final FeeItem? item;

  /// Niveaux préremplis à la création (« Frais pour ce cycle »).
  final Set<String> levelIds;

  const FeeEditorRequest._({
    required this.mode,
    required this.data,
    this.levelId,
    this.item,
    this.levelIds = const {},
  });

  factory FeeEditorRequest.create(
    FeeScheduleData data, {
    Set<String> levelIds = const {},
  }) => FeeEditorRequest._(
    mode: FeeEditorMode.create,
    data: data,
    levelIds: levelIds,
  );

  factory FeeEditorRequest.edit(
    FeeScheduleData data,
    FeeItem item,
    String levelId,
  ) => FeeEditorRequest._(
    mode: item.appliesTo(levelId)
        ? FeeEditorMode.edit
        : FeeEditorMode.addToLevel,
    data: data,
    item: item,
    levelId: levelId,
  );

  /// L'échéancier de départ : celui de la classe, sinon celui d'une classe
  /// du même cycle qui a le frais (ajout depuis une case vide).
  List<FeeInstallment> get seed {
    final item = this.item;
    final level = levelId;
    if (item == null || level == null) return const [];
    if (item.appliesTo(level)) return item.installmentsOf(level);
    final cycle = data.cycleOfLevel(level);
    for (final l in cycle?.levels ?? const []) {
      if (item.appliesTo(l.id)) return item.installmentsOf(l.id);
    }
    return item.byLevel.values.firstOrNull ?? const [];
  }

  FeeEditorState initialState() {
    final item = this.item;
    final seed = this.seed;
    final rows = seed.isEmpty
        ? const [EditorRow(0, DraftInstallment())]
        : [
            for (final (i, s) in seed.indexed)
              EditorRow(
                i,
                DraftInstallment(day: s.dueDay, cents: s.amountInCents),
              ),
          ];
    final total = seed.fold(0, (s, i) => s + i.amountInCents);
    final level = levelId;
    return FeeEditorState(
      mode: mode,
      name: item?.name ?? '',
      feeCode: item?.feeCode ?? data.natures.firstOrNull?.code,
      currency: item?.currency ?? CurrencyCode.usd,
      totalCents: total == 0 ? null : total,
      rows: rows,
      levelIds: mode == FeeEditorMode.create ? levelIds : {?level},
      pickerCycleId: _pickerCycle(),
    );
  }

  String? _pickerCycle() {
    final first = levelIds.firstOrNull ?? levelId;
    if (first != null) return data.cycleOfLevel(first)?.group.id;
    return data.cycles.firstOrNull?.group.id;
  }
}
