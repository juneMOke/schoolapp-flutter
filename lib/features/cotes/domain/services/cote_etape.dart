import 'package:equatable/equatable.dart';

/// Une étape en deux notes, en centièmes. [partielle] : une des deux manque,
/// et compte 0.
class CoteEtape extends Equatable {
  final int centis;
  final bool partielle;

  const CoteEtape(this.centis, {this.partielle = false});

  @override
  List<Object?> get props => [centis, partielle];
}

/// (TE + EE) / 2, arrondi au centième, .5 vers le haut (HALF_UP, comme le
/// serveur). Une note absente compte 0 et rend l'étape partielle ; sans
/// aucune des deux, l'étape n'est pas notée.
///
/// Une note neutralisée (absent, dispensé) ne compte pas : l'étape vaut l'autre.
CoteEtape? etapeOf(
  int? te,
  int? ee, {
  bool teNeutralised = false,
  bool eeNeutralised = false,
}) {
  if (te == null && ee == null) return null;
  if (teNeutralised) return CoteEtape(ee!);
  if (eeNeutralised) return CoteEtape(te!);
  final sum = (te ?? 0) + (ee ?? 0);
  return CoteEtape((sum + 1) ~/ 2, partielle: te == null || ee == null);
}
