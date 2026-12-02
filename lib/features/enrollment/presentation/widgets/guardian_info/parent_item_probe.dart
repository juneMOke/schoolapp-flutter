import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/probe_guardian_use_case.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_models.dart';

/// Ce que la sonde a trouvé pour une carte de tuteur : le propriétaire de
/// chacun de ses numéros (R13) et un homonyme exact (R15).
class ParentItemProbeResult {
  /// Propriétaire du numéro à l'indice donné (0 = principal), s'il en a un.
  final Map<int, LocalParent> owners;
  final LocalParent? homonym;

  const ParentItemProbeResult({this.owners = const {}, this.homonym});

  static const empty = ParentItemProbeResult();
}

/// Interroge la sonde pour une carte. Toute lecture en échec vaut « rien
/// trouvé » : la sonde éclaire la saisie, elle ne la bloque jamais par
/// panne — le serveur revérifie au push.
class ParentItemProbe {
  final ProbeGuardianUseCase _useCase;

  const ParentItemProbe(this._useCase);

  Future<ParentItemProbeResult> run({
    required String parentId,
    required ParentItemValue value,
  }) async {
    final owners = <int, LocalParent>{};
    final phones = [value.phoneNumber, ...value.secondaryPhones];
    for (var i = 0; i < phones.length; i++) {
      final phone = phones[i].trim();
      if (!PhoneNumberFormat.isCompleteE164(phone)) continue;
      final result = await _useCase.ownerOfPhone(
        phone,
        excludedParentId: parentId,
      );
      result.fold((_) {}, (owner) {
        if (owner != null) owners[i] = owner;
      });
    }
    LocalParent? homonym;
    final byName = await _useCase.homonymOf(
      lastName: value.lastName,
      surname: value.surname,
      firstName: value.firstName,
      excludedParentId: parentId,
    );
    byName.fold((_) {}, (found) => homonym = found);
    return ParentItemProbeResult(owners: owners, homonym: homonym);
  }
}
