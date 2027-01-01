import 'package:school_app_flutter/core/error/failures.dart';

/// L'échec de transport d'un tirage : reste une [ServerFailure] pour qui ne
/// regarde pas plus loin, et dit sa vraie [cause] à l'écran qui la demande.
class PullTransportFailure extends ServerFailure {
  final Failure cause;

  const PullTransportFailure(super.message, {required this.cause});

  @override
  List<Object?> get props => [message, cause];

  @override
  String toString() => ServerFailure(message).toString();
}
