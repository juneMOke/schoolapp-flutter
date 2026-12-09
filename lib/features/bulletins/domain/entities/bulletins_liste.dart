import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';

/// La liste des bulletins d'une étape ou d'une période, et d'où elle vient.
///
/// [horsLigne] : la copie gardée sur la tablette, servie faute de réseau ;
/// [recueLe] dit alors de quand elle date. En ligne, la copie confirmée par un
/// `304` n'est pas « hors ligne » : le serveur vient de dire qu'elle est à
/// jour.
class BulletinsListe extends Equatable {
  final List<BulletinScelle> bulletins;
  final bool horsLigne;
  final DateTime? recueLe;

  const BulletinsListe({
    required this.bulletins,
    this.horsLigne = false,
    this.recueLe,
  });

  @override
  List<Object?> get props => [bulletins, horsLigne, recueLe];
}
