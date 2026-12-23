import 'package:json_annotation/json_annotation.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_write.dart';

part 'fee_item_wire.g.dart';

/// Une échéance sur le fil (§1.3) : `{rank, dueDate, amountInCents}`.
@JsonSerializable(createFactory: false)
class FeeInstallmentWireModel {
  final int rank;

  /// Le jour d'échéance, `yyyy-MM-dd` (jour de calendrier, sans heure).
  final String dueDate;
  final int amountInCents;

  const FeeInstallmentWireModel({
    required this.rank,
    required this.dueDate,
    required this.amountInCents,
  });

  Map<String, dynamic> toJson() => _$FeeInstallmentWireModelToJson(this);
}

/// Un niveau et son échéancier.
@JsonSerializable(createFactory: false, explicitToJson: true)
class FeeLevelWireModel {
  final String schoolLevelId;
  final List<FeeInstallmentWireModel> installments;

  const FeeLevelWireModel({
    required this.schoolLevelId,
    required this.installments,
  });

  Map<String, dynamic> toJson() => _$FeeLevelWireModelToJson(this);
}

/// Corps de `POST` et de `PUT /finance/fee-items` (§1.3).
///
/// [academicYearId] n'est posé qu'à la création : le `POST` l'exige
/// (`ACADEMIC_YEAR_REQUIRED`), le `PUT` l'ignore (avenant B1, A5).
@JsonSerializable(createFactory: false, explicitToJson: true)
class FeeItemWriteModel {
  final String id;
  @JsonKey(includeIfNull: false)
  final String? academicYearId;
  final String name;
  final String feeCode;
  final String currency;
  final List<FeeLevelWireModel> levels;

  const FeeItemWriteModel({
    required this.id,
    this.academicYearId,
    required this.name,
    required this.feeCode,
    required this.currency,
    required this.levels,
  });

  /// [creating] : le corps d'un `POST`, qui porte l'année.
  factory FeeItemWriteModel.of(FeeItemWrite fee, {required bool creating}) =>
      FeeItemWriteModel(
        id: fee.id,
        academicYearId: creating ? fee.academicYearId : null,
        name: fee.name.trim(),
        feeCode: fee.feeCode,
        currency: fee.currency,
        // Chaque niveau envoyé reçoit le même échéancier : c'est la portée.
        levels: [
          for (final level in fee.levelIds)
            FeeLevelWireModel(
              schoolLevelId: level,
              installments: [
                for (final i in fee.installments)
                  FeeInstallmentWireModel(
                    rank: i.rank,
                    dueDate: dayOf(i.day),
                    amountInCents: i.amountInCents,
                  ),
              ],
            ),
        ],
      );

  static String dayOf(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => _$FeeItemWriteModelToJson(this);
}

/// Un montant sur le fil (`Money`).
@JsonSerializable(createToJson: false)
class MoneyWireModel {
  final int amountInCents;
  final String currency;

  const MoneyWireModel({required this.amountInCents, required this.currency});

  factory MoneyWireModel.fromJson(Map<String, dynamic> json) =>
      _$MoneyWireModelFromJson(json);
}

/// `retroactive` de la réponse (§1.3, §1.5) : des comptes de créances
/// (entiers) et des montants par devise (`[Money]`).
@JsonSerializable(createToJson: false)
class FeeRetroactiveWireModel {
  final int? createdCharges;
  final int? revisedCharges;
  final int? reopenedCharges;
  final int? cancelledCharges;
  final List<MoneyWireModel>? carriedOver;
  final List<MoneyWireModel>? refundsDue;

  const FeeRetroactiveWireModel({
    this.createdCharges,
    this.revisedCharges,
    this.reopenedCharges,
    this.cancelledCharges,
    this.carriedOver,
    this.refundsDue,
  });

  factory FeeRetroactiveWireModel.fromJson(Map<String, dynamic> json) =>
      _$FeeRetroactiveWireModelFromJson(json);
}

/// Réponse de `POST`, de `PUT` et de `DELETE` : `{feeItem, retroactive,
/// archived}` — un frais neuf ou un niveau ajouté est rétroactif (les élèves
/// déjà inscrits reçoivent leurs créances, `createdCharges`). Lue avec
/// tolérance : un champ absent vaut « rien à dire ». Un `DELETE` qui efface le
/// frais entier rend `feeItem: null` (avenant B1, A5).
@JsonSerializable(createToJson: false)
class FeeWriteResultModel {
  final Map<String, dynamic>? feeItem;
  final FeeRetroactiveWireModel? retroactive;
  final bool? archived;

  const FeeWriteResultModel({this.feeItem, this.retroactive, this.archived});

  factory FeeWriteResultModel.fromJson(Map<String, dynamic> json) =>
      _$FeeWriteResultModelFromJson(json);

  FeeWriteOutcome toEntity() {
    MoneyBag bag(List<MoneyWireModel>? list) => MoneyBag.of([
      for (final m in list ?? const <MoneyWireModel>[])
        Money(m.amountInCents, m.currency),
    ]);
    final id = feeItem?['id'];
    return FeeWriteOutcome(
      feeItemId: id is String ? id : null,
      createdCharges: retroactive?.createdCharges ?? 0,
      revisedCharges: retroactive?.revisedCharges ?? 0,
      reopenedCharges: retroactive?.reopenedCharges ?? 0,
      cancelledCharges: retroactive?.cancelledCharges ?? 0,
      carriedOver: bag(retroactive?.carriedOver),
      refundsDue: bag(retroactive?.refundsDue),
      archived: archived ?? false,
    );
  }
}
