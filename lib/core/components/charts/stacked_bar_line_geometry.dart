import 'dart:math' as math;

// Ce que StackedBarLineChart doit MESURER avant de se peindre : l'échelle,
// la place des étiquettes, celles qu'on montre. Des nombres seulement, qui
// s'éprouvent sans monter de graphique (même partage que CycleBarChart).

/// L'échelle de gauche, aux graduations rondes.
///
/// La maquette du TDB Inscriptions graduait 0 / 8 / 15 : la ligne du milieu ne
/// tombait sur aucun nombre que l'œil sait lire. Le pas est pris dans la suite
/// 1 · 2 · 2,5 · 5 · 10 (× 10ⁿ), et la borne haute en est un multiple.
class NiceAxis {
  /// Borne haute, multiple de [step], jamais sous la plus grande valeur.
  final double max;
  final double step;

  const NiceAxis._(this.max, this.step);

  /// Une échelle d'environ [targetDivisions] intervalles pour [maxValue].
  ///
  /// Une série vide ou nulle garde une échelle de 0 à 1 : un tracé sans
  /// hauteur n'aurait pas de grille où lire « rien ».
  factory NiceAxis.forMax(double maxValue, {int targetDivisions = 3}) {
    if (!maxValue.isFinite || maxValue <= 0) return const NiceAxis._(1, 1);
    final raw = maxValue / math.max(1, targetDivisions);
    final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor());
    final normalized = raw / magnitude;
    const ladder = [1.0, 2.0, 2.5, 5.0, 10.0];
    final factor = ladder.firstWhere((s) => s >= normalized - 1e-9);
    // Des personnes ne se comptent pas par demi : sur une petite série, un pas
    // de 0,5 graduerait des moitiés d'élève.
    final step = math.max(1.0, factor * magnitude);
    final max = (maxValue / step).ceil() * step;
    return NiceAxis._(max, step);
  }

  /// Les graduations, de zéro à [max] compris.
  List<double> get ticks => [for (var v = 0.0; v <= max + 1e-9; v += step) v];
}

/// Où poser le nombre d'une barre.
enum ValueLabelPlacement {
  /// Au-dessus de la barre — le cas ordinaire.
  aboveBar,

  /// Dans le haut de la barre, à l'encre claire : la courbe passait là où le
  /// nombre se serait posé (le « 15 » de vendredi dans la maquette).
  insideBar,

  /// Au-dessus du point de la courbe : la barre est trop basse pour loger le
  /// nombre, et la courbe le couvrirait au-dessus d'elle.
  aboveCurve,
}

/// La place du nombre d'une barre dont le sommet est à [barTopY], quand la
/// courbe passe à [curveY] au même abscisse (`null` : pas de courbe). Les
/// ordonnées croissent vers le bas, comme à l'écran.
///
/// L'étiquette mesure [labelHeight] et s'écarte de [gap] de ce qu'elle suit ;
/// le point de la courbe a un rayon de [markerRadius]. Il n'y a conflit que
/// si le point touche réellement l'étiquette : un écart plus prudent faisait
/// entrer dans la barre des nombres que la courbe ne gênait pas.
ValueLabelPlacement placeValueLabel({
  required double barTopY,
  required double barHeight,
  required double? curveY,
  required double labelHeight,
  required double gap,
  required double markerRadius,
}) {
  if (curveY == null) return ValueLabelPlacement.aboveBar;
  final labelTop = barTopY - gap - labelHeight;
  final labelBottom = barTopY - gap;
  final clashes =
      curveY + markerRadius >= labelTop && curveY - markerRadius <= labelBottom;
  if (!clashes) return ValueLabelPlacement.aboveBar;
  if (barHeight >= labelHeight + 2 * gap) return ValueLabelPlacement.insideBar;
  return ValueLabelPlacement.aboveCurve;
}

/// Les abscisses dont on écrit le libellé : une sur [step], plus la tranche en
/// cours ([current]) toujours. Un libellé ordinaire trop proche de celui de la
/// tranche en cours s'efface devant lui — c'est elle qu'on cherche.
Set<int> visibleBottomLabels({
  required int count,
  required int step,
  required int? current,
  required double pitch,
  required double minSpacing,
}) {
  final visible = <int>{
    for (var i = 0; i < count; i += math.max(1, step)) i,
    if (current != null && current >= 0 && current < count) current,
  };
  if (current == null) return visible;
  visible.removeWhere(
    (i) => i != current && (i - current).abs() * pitch < minSpacing,
  );
  return visible;
}

/// Le libellé de la première valeur de la courbe, à l'échelle de droite,
/// se tait quand il chevaucherait celui de la dernière : la maquette écrivait
/// « 468 » et « 456 » l'un sur l'autre, en vue « Aujourd'hui ».
bool showsFirstLineLabel({
  required double firstY,
  required double lastY,
  required double labelHeight,
}) => (firstY - lastY).abs() >= labelHeight;

/// L'index de la tranche sous l'abscisse [dx], ou `null` hors du tracé.
int? slotAt(
  double dx, {
  required double plotLeft,
  required double pitch,
  required int count,
}) {
  if (count == 0 || pitch <= 0) return null;
  final i = ((dx - plotLeft) / pitch).floor();
  return i < 0 || i >= count ? null : i;
}
