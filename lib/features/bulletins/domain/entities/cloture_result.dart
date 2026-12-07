import 'package:equatable/equatable.dart';

/// La réponse d'une clôture (201) : [emis] bulletins scellés à l'instant,
/// [ignores] élèves qui l'étaient déjà (une reprise), et les numéros émis.
class ClotureResult extends Equatable {
  final bool terminal;
  final int emis;
  final int ignores;
  final List<String> numeros;

  const ClotureResult({
    required this.terminal,
    required this.emis,
    required this.ignores,
    this.numeros = const [],
  });

  @override
  List<Object?> get props => [terminal, emis, ignores, numeros];
}
