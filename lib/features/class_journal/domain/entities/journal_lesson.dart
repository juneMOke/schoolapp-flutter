import 'package:equatable/equatable.dart';

/// La leçon vue pendant une séance, et si la séance l'a terminée. Une seule
/// valeur : rien n'est « terminé » sans leçon.
class JournalLesson extends Equatable {
  final String id;
  final bool done;

  const JournalLesson(this.id, {this.done = false});

  @override
  List<Object?> get props => [id, done];
}
