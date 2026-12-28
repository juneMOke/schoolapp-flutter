import 'dart:async';

import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_state.dart';

/// Rassemble les verdicts qui se suivent de près : la file en envoie plusieurs
/// d'affilée, et le dernier annoncé remplacerait les autres à l'écran.
class VerdictDigest {
  final _heard = <ServerVerdict>[];
  Timer? _quiet;

  /// Tout ce qui est encore à l'écran, [verdict] compris ; un même niveau
  /// s'additionne.
  List<ServerVerdict> add(ServerVerdict verdict) {
    final i = _heard.indexWhere(
      (v) => v.levelId == verdict.levelId && v.refusal == verdict.refusal,
    );
    i < 0 ? _heard.add(verdict) : _heard[i] = _heard[i] + verdict;
    _quiet?.cancel();
    _quiet = Timer(AppSnackBar.undoDuration, _heard.clear);
    return List.unmodifiable(_heard);
  }

  void dispose() => _quiet?.cancel();
}
