import 'package:equatable/equatable.dart';

/// Ce que le compte peut faire d'un dossier d'agent. La fiche, les contrats et
/// les pièces ont chacun leur droit : l'un ne donne jamais l'autre.
class StaffAgentRights extends Equatable {
  /// Écrire la fiche (`hr.staff.write`).
  final bool profile;

  /// Voir les montants (`hr.pay.read`).
  final bool payRead;

  /// Poser et corriger un contrat (`hr.pay.write`).
  final bool payWrite;

  const StaffAgentRights({
    required this.profile,
    required this.payRead,
    required this.payWrite,
  });

  /// Tout : le défaut hors session, comme les portes de permission.
  static const StaffAgentRights all = StaffAgentRights(
    profile: true,
    payRead: true,
    payWrite: true,
  );

  /// Le contrat peut-il se saisir ? Changer un contrat qui existe demande de
  /// le voir : sans les montants, une correction écraserait à l'aveugle.
  bool canWriteContract({required bool hasContract}) =>
      payWrite && (payRead || !hasContract);

  @override
  List<Object?> get props => [profile, payRead, payWrite];
}
