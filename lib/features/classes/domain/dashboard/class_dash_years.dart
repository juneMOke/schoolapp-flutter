import 'package:equatable/equatable.dart';

/// Une année passée proposée par le bandeau.
class ClassDashYear extends Equatable {
  final String id;
  final String name;

  const ClassDashYear({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

/// Les années passées de l'école, et ce que la tablette sait de leurs
/// effectifs.
abstract interface class ClassDashYears {
  /// De la plus récente à la plus ancienne ; vide si rien n'est connu.
  Future<List<ClassDashYear>> pastYears(String currentYearId);

  /// L'effectif de l'année [yearId], pour « vs l'an dernier ». `null` quand
  /// la tablette ne la connaît pas ou qu'elle n'a aucune classe : l'écran ne
  /// compare alors à rien, jamais à zéro.
  Future<int?> studentsOf(String yearId);
}
