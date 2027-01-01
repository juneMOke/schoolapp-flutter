import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_question.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

/// Un renvoi vers le Registre depuis le tableau de bord ou Validations : ce
/// qu'il ouvre, et la pastille qui le dit (R1).
class ExpenseRegisterHandoff extends Equatable {
  final ExpenseRegisterPeriod period;
  final ExpenseRegisterFilter filter;

  /// La pastille « {libellé} » ; `null` = un simple filtre, sans pastille.
  final String? label;

  /// Une liste précise de dépenses ; `null` = pas de restriction.
  final Set<String>? ids;

  const ExpenseRegisterHandoff({
    required this.period,
    this.filter = ExpenseRegisterFilter.none,
    this.label,
    this.ids,
  });

  @override
  List<Object?> get props => [period, filter, label, ids];
}

/// Ce que le module retient pendant la session : la période, partagée avec le
/// tableau de bord, et un renvoi en attente, consommé une seule fois.
///
/// Scopé à son propriétaire (le compte et l'école) : sous un autre, il repart
/// de zéro.
class ExpenseRegisterMemory {
  final String? Function() _owner;
  String? _seenOwner;
  ExpenseRegisterPeriod? _period;
  ExpenseRegisterHandoff? _handoff;
  bool _visaTab = false;
  bool _cumulative = false;
  bool _newRequest = false;
  SalariesQuestion _salaries = const SalariesQuestion();

  ExpenseRegisterMemory({String? Function()? owner})
    : _owner = owner ?? _nobody {
    _seenOwner = _owner();
  }

  static String? _nobody() => null;

  ExpenseRegisterPeriod get period => periodOr(ExpenseRegisterPeriod.initial);

  /// La période choisie dans la session, sinon [fallback] : le Registre
  /// s'ouvre sur le mois, le Tableau de bord sur l'année.
  ExpenseRegisterPeriod periodOr(ExpenseRegisterPeriod fallback) {
    _followOwner();
    return _period ?? fallback;
  }

  /// La lecture « Cumulé » du Tableau de bord, gardée pendant la session.
  bool get cumulative {
    _followOwner();
    return _cumulative;
  }

  set cumulative(bool value) {
    _followOwner();
    _cumulative = value;
  }

  /// « Nouvelle demande » depuis le Tableau de bord : le Registre s'ouvre sur
  /// son formulaire, une seule fois.
  void askNewRequest() {
    _followOwner();
    _newRequest = true;
  }

  bool takeNewRequest() {
    _followOwner();
    final asked = _newRequest;
    _newRequest = false;
    return asked;
  }

  set period(ExpenseRegisterPeriod value) {
    _followOwner();
    _period = value;
  }

  /// Validations rouvre sur l'onglet quitté.
  bool get visaTab {
    _followOwner();
    return _visaTab;
  }

  set visaTab(bool value) {
    _followOwner();
    _visaTab = value;
  }

  /// Dépenses salariales rouvre sur l'onglet et la période quittés.
  SalariesQuestion get salaries {
    _followOwner();
    return _salaries;
  }

  set salaries(SalariesQuestion value) {
    _followOwner();
    _salaries = value;
  }

  void handOff(ExpenseRegisterHandoff value) {
    _followOwner();
    _handoff = value;
  }

  ExpenseRegisterHandoff? takeHandoff() {
    _followOwner();
    final value = _handoff;
    _handoff = null;
    return value;
  }

  void _followOwner() {
    final owner = _owner();
    if (owner == _seenOwner) return;
    _seenOwner = owner;
    _period = null;
    _cumulative = false;
    _newRequest = false;
    _handoff = null;
    _visaTab = false;
    _salaries = const SalariesQuestion();
  }
}
