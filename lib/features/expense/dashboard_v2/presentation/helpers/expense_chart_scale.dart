import 'dart:math' as math;

/// L'échelle d'un graphique : deux repères ronds, le second au-dessus du
/// plus haut (« 2,5 M », « 5 M »).
class ExpenseChartScale {
  final int step;

  const ExpenseChartScale._(this.step);

  factory ExpenseChartScale.of(Iterable<int> values) {
    final highest = values.fold(0, math.max);
    if (highest <= 0) return const ExpenseChartScale._(5000);
    final half = highest / 2;
    final power = math.pow(10, (math.log(half) / math.ln10).floor());
    for (final factor in const [1, 2, 2.5, 5, 10]) {
      final step = power * factor;
      if (step >= half) return ExpenseChartScale._(step.ceil());
    }
    return ExpenseChartScale._((power * 10).ceil());
  }

  int get top => step * 2;

  double fraction(num value) => (value / top).clamp(0, 1).toDouble();
}
