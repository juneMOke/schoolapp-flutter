import 'package:uuid/uuid.dart';

/// L'identifiant d'un envoi. Le même contenu garde le même jusqu'à [done] :
/// réessayer après une coupure n'écrit pas deux fois.
class RetryId {
  Object? _content;
  String _id = '';

  String of(Object content) {
    if (content != _content) {
      _content = content;
      _id = const Uuid().v4();
    }
    return _id;
  }

  void done() => _content = null;
}
