import 'package:school_app_flutter/core/money/cash_closure_reader.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_origin.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_cancel_cash_effect.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';

/// Ce que l'annulation d'un versement fera à la caisse, lu sur la tablette
/// (audit FAC-05). `null` si le versement est illisible : la boîte retombe
/// alors sur l'ancien affichage.
///
/// La règle est celle du serveur, ligne par ligne, pour un versement en
/// espèces :
/// - argent rendu : une sortie aujourd'hui ;
/// - argent pas rendu : rien si la ligne n'est entrée dans aucune journée,
///   rien si une clôture vivante de cette devise couvre sa journée **ou une
///   journée suivante** (`noLongerCounts` du serveur), sinon l'entrée est
///   défaite.
///
/// Ce que la tablette ne peut pas savoir, elle ne l'affirme pas (`kept`
/// nul) : une ligne entrée après clôture (sa réponse de caisse peut être en
/// attente), ou des clôtures qu'elle ne reçoit pas.
///
/// Un versement qui n'est pas en espèces ne touche jamais la caisse.
class PreviewPaymentCancelCashUseCase {
  final PaymentCorrectionRepository _repository;

  /// Absent quand la Trésorerie n'est pas montée : l'issue « argent pas
  /// rendu » reste alors inconnue.
  final CashClosureReader? _closures;

  const PreviewPaymentCancelCashUseCase(this._repository, this._closures);

  Future<PaymentCancelCashPreview?> call(String paymentId) async {
    final loaded = await _repository.loadOrigin(paymentId);
    final origin = loaded.fold((_) => null, (o) => o);
    if (origin == null || origin.tenders.isEmpty) return null;
    return preview(origin);
  }

  Future<PaymentCancelCashPreview> preview(
    PaymentCorrectionOrigin origin,
  ) async {
    if (!origin.isCash) return const PaymentCancelCashPreview(notCash: true);
    final refunded = [
      for (final t in origin.tenders)
        if (t.amountInCents > 0)
          CashEffectLine(
            CashEffectKind.outToday,
            Money(t.amountInCents, t.currency),
          ),
    ];
    return PaymentCancelCashPreview(
      refunded: refunded,
      kept: await _kept(origin.tenders),
    );
  }

  Future<List<CashEffectLine>?> _kept(
    List<PaymentCorrectionOriginTender> tenders,
  ) async {
    final closures = _closures;
    if (closures == null) return null;
    if (tenders.any((t) => !t.cashDayKnown || t.afterClosure)) return null;
    final lines = <CashEffectLine>[];
    for (final t in tenders) {
      if (t.amountInCents <= 0) continue;
      final amount = Money(t.amountInCents, t.currency);
      final day = _day(t.cashDay);
      if (day == null) {
        lines.add(CashEffectLine(CashEffectKind.noCashDay, amount));
        continue;
      }
      final bool closed;
      try {
        closed = await closures.hasLiveClosureFrom(day, t.currency);
      } catch (_) {
        // Clôtures illisibles : ne rien affirmer plutôt qu'un effet faux.
        return null;
      }
      lines.add(
        CashEffectLine(
          closed ? CashEffectKind.dayClosed : CashEffectKind.entryUndone,
          amount,
          day: day,
        ),
      );
    }
    return lines;
  }

  static DateTime? _day(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    return parsed == null
        ? null
        : DateTime(parsed.year, parsed.month, parsed.day);
  }
}
