import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_state.dart';

/// L'écran Paiements dans l'adresse : `?mois=2026-08&vue=agents&type=salaires
/// &statut=a-verser&circuit=declaration&verification=a-verifier&paiement=…`,
/// et l'assistant ouvert (`assistant`, `agent`, `brouillon`). Les valeurs par
/// défaut laissent l'adresse nue ; la recherche n'y va pas.
abstract final class PayrollPaymentsAddress {
  static const month = 'mois';
  static const view = 'vue';
  static const kind = 'type';
  static const status = 'statut';
  static const circuit = 'circuit';
  static const review = 'verification';
  static const payment = 'paiement';
  static const assistant = 'assistant';
  static const agent = 'agent';
  static const draft = 'brouillon';

  static const keys = [
    month,
    view,
    kind,
    status,
    circuit,
    review,
    payment,
    assistant,
    agent,
    draft,
  ];

  static const _views = {PayrollPaymentsView.agents: 'agents'};
  static const _kinds = {
    PayrollPaymentKind.salaries: 'salaires',
    PayrollPaymentKind.arrears: 'arrieres',
  };
  static const _statuses = {
    PayrollPaymentsStatus.ongoing: 'en-cours',
    PayrollPaymentsStatus.toApprove: 'a-valider',
    PayrollPaymentsStatus.toPay: 'a-verser',
    PayrollPaymentsStatus.paid: 'verses',
  };
  static const _circuits = {
    PayrollCircuitKind.validation: 'validation',
    PayrollCircuitKind.declaration: 'declaration',
  };
  static const _reviews = {
    PayrollReviewStatus.toReview: 'a-verifier',
    PayrollReviewStatus.conform: 'verifiees',
    PayrollReviewStatus.flagged: 'signalees',
  };
  static const _assistants = {
    PayrollAssistant.salaries: 'salaires',
    PayrollAssistant.arrears: 'arrieres',
    PayrollAssistant.manualArrear: 'arriere-manuel',
  };

  static Map<String, String?> toParams(PayrollPaymentsState state) {
    final question = state.question;
    final request = state.assistant;
    return {
      month: request?.month ?? question.month,
      view: _views[question.view],
      kind: _kinds[question.kind],
      status: _statuses[question.status],
      circuit: _circuits[question.circuit],
      review: _reviews[question.review],
      payment: state.openId,
      assistant: _assistants[request?.kind],
      agent: request?.staffMemberId,
      draft: request?.paymentId,
    };
  }

  static PayrollPaymentsQuestion questionOf(Map<String, String?> values) {
    final read = _key(_circuits, values[circuit]);
    return PayrollPaymentsQuestion(
      // Le mois d'un assistant n'est pas un filtre de la liste.
      month: values[assistant] == null
          ? PayrollMonth.parse(values[month])
          : null,
      view: _key(_views, values[view]) ?? PayrollPaymentsView.payments,
      kind: _key(_kinds, values[kind]),
      status: _key(_statuses, values[status]) ?? PayrollPaymentsStatus.all,
      circuit: read,
      review: read == PayrollCircuitKind.declaration
          ? _key(_reviews, values[review])
          : null,
    );
  }

  static PayrollAssistantRequest? assistantOf(Map<String, String?> values) {
    final wanted = _key(_assistants, values[assistant]);
    return wanted == null
        ? null
        : PayrollAssistantRequest(
            wanted,
            month: PayrollMonth.parse(values[month]),
            staffMemberId: values[agent],
            paymentId: values[draft],
          );
  }

  /// Une valeur inconnue (lien tronqué) vaut le défaut.
  static K? _key<K>(Map<K, String> names, String? value) {
    for (final entry in names.entries) {
      if (entry.value == value) return entry.key;
    }
    return null;
  }
}
