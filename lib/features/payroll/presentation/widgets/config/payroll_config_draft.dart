import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/settings/payroll_settings_version.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_settings_bounds.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_field.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

/// Un texte du barème : une mention du bulletin. Vidé, il rend celle du
/// modèle papier, ou la ville de l'école pour le lieu.
class _TextRule {
  final String? Function(PayrollSettings settings) read;
  final PayrollSettings Function(PayrollSettings settings, String? value) write;
  final int max;

  const _TextRule({required this.read, required this.write, required this.max});
}

/// Le barème en cours de saisie. Ce qui se tape vit dans des champs, le reste
/// dans [_edited] ; [effective] les réunit, une valeur hors bornes laissant
/// place à celle du barème en vigueur — la simulation et l'effet montré ne
/// lisent jamais une valeur refusée.
class PayrollConfigDraft extends ChangeNotifier {
  PayrollSettings _base;
  PayrollSettings _edited;
  late final Map<String, PayrollConfigNumber> _numbers = {
    for (final number in PayrollConfigNumbers.of(_base)) number.field: number,
  };
  late final Map<String, _TextRule> _texts = _textRules(_base);
  final Map<String, TextEditingController> _controllers = {};

  PayrollConfigDraft(PayrollSettings saved) : _base = saved, _edited = saved {
    for (final field in [..._numbers.keys, ..._texts.keys]) {
      _controllers[field] = TextEditingController(text: _textOf(saved, field))
        ..addListener(notifyListeners);
    }
  }

  static const _place = 'payments.payslipPlace';

  /// Les intitulés du modèle papier, tels que le serveur les sert à une école
  /// qui n'en a posé aucun (`BulletinDePaieCorps`) : une donnée du bulletin,
  /// pas un libellé de l'écran.
  static const _paperSignatures = (
    beneficiary: 'Le bénéficiaire',
    director: 'Vu et approuvé par le DG',
    cashier: 'Le caissier (la caissière)',
  );

  static Map<String, _TextRule> _textRules(PayrollSettings settings) => {
    if (settings.payments.isServed)
      _place: _TextRule(
        max: PayrollPaymentSettings.maxPayslipPlaceLength,
        read: (s) => s.payments.payslipPlace,
        write: (s, value) => s.copyWith(
          payments: s.payments.copyWith(payslipPlace: () => value),
        ),
      ),
    if (settings.wideSettingsServed)
      for (final (field, index) in const [
        ('signatureBeneficiaryLabel', 0),
        ('signatureDirectorLabel', 1),
        ('signatureCashierLabel', 2),
      ])
        field: _TextRule(
          max: PayrollSettingsBounds.maxSignatureLabel,
          read: (s) => _signatures(s)[index],
          write: (s, value) {
            final labels = _signatures(s)..[index] = value;
            return s.copyWith(
              signatures: (
                beneficiary: labels[0],
                director: labels[1],
                cashier: labels[2],
              ),
            );
          },
        ),
  };

  static List<String?> _signatures(PayrollSettings s) => [
    s.signatureBeneficiaryLabel,
    s.signatureDirectorLabel,
    s.signatureCashierLabel,
  ];

  /// Les réglages en vigueur.
  PayrollSettings get base => _base;

  List<String> get currencies => _base.byCurrency.keys.toList();
  bool get showsWide => _base.wideSettingsServed;
  bool get showsPayments => _base.payments.isServed;

  TextEditingController controller(String field) => _controllers[field]!;
  PayrollConfigNumber number(String field) => _numbers[field]!;
  int maxLengthOf(String field) => _texts[field]!.max;

  /// Ce que porte l'interrupteur ou le choix, hors champs de texte.
  PayrollSettings get edited => _edited;

  void edit(PayrollSettings Function(PayrollSettings settings) change) {
    _edited = change(_edited);
    notifyListeners();
  }

  void editPayments(
    PayrollPaymentSettings Function(PayrollPaymentSettings payments) change,
  ) => edit((s) => s.copyWith(payments: change(s.payments)));

  void toggleKind(StaffContractKind kind) => edit(
    (s) => s.copyWith(
      allowanceEligibleKinds: s.allowanceEligibleKinds.contains(kind)
          ? s.allowanceEligibleKinds.difference({kind})
          : {...s.allowanceEligibleKinds, kind},
    ),
  );

  /// Au moins une nature reste permise : la dernière ne se décoche pas.
  void toggleNature(ManualArrearNature nature) => editPayments((p) {
    final natures = p.manualArrearNatures;
    if (!natures.contains(nature)) {
      return p.copyWith(
        manualArrearNatures: [
          for (final each in ManualArrearNature.selectable)
            if (each == nature || natures.contains(each)) each,
        ],
      );
    }
    return natures.length == 1
        ? p
        : p.copyWith(
            manualArrearNatures: [
              for (final each in natures)
                if (each != nature) each,
            ],
          );
  });

  static String _textOfNumber(PayrollConfigNumber number, PayrollSettings s) =>
      number.format(number.read(s));

  String _textOf(PayrollSettings settings, String field) =>
      switch (_numbers[field]) {
        final number? => _textOfNumber(number, settings),
        null => _texts[field]!.read(settings) ?? '',
      };

  bool isInvalid(String field) {
    final text = controller(field).text;
    final number = _numbers[field];
    return number == null
        ? text.trim().length > _texts[field]!.max
        : !number.isValid(number.parse(text));
  }

  Set<String> get invalidFields => {
    for (final field in _controllers.keys)
      if (isInvalid(field)) field,
  };

  bool get hasErrors => _controllers.keys.any(isInvalid);

  /// Le barème saisi, les valeurs refusées exclues.
  PayrollSettings get effective {
    var settings = _edited;
    for (final MapEntry(key: field, value: number) in _numbers.entries) {
      // Un champ intact garde la valeur rangée : son texte peut être moins
      // précis qu'elle.
      final untouched = controller(field).text == _textOf(_base, field);
      settings = number.write(
        settings,
        untouched || isInvalid(field)
            ? number.read(_base)
            : number.parse(controller(field).text)!,
      );
    }
    for (final MapEntry(key: field, value: rule) in _texts.entries) {
      final text = controller(field).text.trim();
      settings = rule.write(
        settings,
        isInvalid(field)
            ? rule.read(_base)
            : text.isEmpty
            ? null
            : text,
      );
    }
    return settings;
  }

  /// Ce qui a changé, valeurs refusées exclues.
  List<PayrollSettingChange> get changes =>
      PayrollSettingsDiff.changes(_base, effective);

  /// Une valeur refusée est une modification : on ne quitte pas sans le dire.
  bool get isDirty => hasErrors || changes.isNotEmpty;

  /// Les champs du fil touchés, refusés compris. Un plafond par devise compte
  /// une fois.
  Set<String> get touched => {
    for (final change in changes) change.field,
    for (final field in invalidFields) field.split('#').first,
  };

  /// Le champ de saisie [field] diffère-t-il du barème en vigueur ?
  bool isTouched(String field) {
    final text = controller(field).text;
    final number = _numbers[field];
    return number == null
        ? text.trim() != _textOf(_base, field).trim()
        : text != _textOf(_base, field) &&
              number.parse(text) != number.read(_base);
  }

  int countOf(PayrollSettingsSection section) => touched
      .where((field) => PayrollSettingsDiff.sectionOf(field) == section)
      .length;

  /// L'enregistrement a réussi : [saved] devient le barème en vigueur, et la
  /// saisie repart de lui.
  void adopt(PayrollSettings saved) {
    _base = saved;
    _edited = saved;
    _fill(saved);
  }

  /// Le barème en vigueur a changé (enregistrement, autre poste) : ce que
  /// personne n'a touché suit ; une saisie en cours n'est jamais écrasée.
  void rebase(PayrollSettings saved) {
    if (saved == _base) return;
    final mine = PayrollSettingsDiff.changes(_base, _edited);
    final before = {
      for (final field in _controllers.keys) field: _textOf(_base, field),
    };
    final edited = _edited;
    _edited = saved;
    for (final change in mine) {
      _edited = _carry(change.field, edited, _edited);
    }
    _base = saved;
    for (final field in _controllers.keys) {
      if (controller(field).text == before[field]) {
        controller(field).text = _textOf(saved, field);
      }
    }
    notifyListeners();
  }

  /// Reporte sur [to] le réglage [field] de [from] : seuls ceux qui ne se
  /// tapent pas passent par ici.
  static PayrollSettings _carry(
    String field,
    PayrollSettings from,
    PayrollSettings to,
  ) {
    final p = from.payments;
    PayrollSettings payments(PayrollPaymentSettings next) =>
        to.copyWith(payments: next);
    return switch (field) {
      'absenceDeductionEnabled' => to.copyWith(
        absenceDeductionEnabled: from.absenceDeductionEnabled,
      ),
      'legalDeductionsEnabled' => to.copyWith(
        legalDeductionsEnabled: from.legalDeductionsEnabled,
      ),
      'childcareEnabled' => to.copyWith(
        childcareEnabled: from.childcareEnabled,
      ),
      'salaryAdvancesEnabled' => to.copyWith(
        salaryAdvancesEnabled: from.salaryAdvancesEnabled,
      ),
      'staffLoansEnabled' => to.copyWith(
        staffLoansEnabled: from.staffLoansEnabled,
      ),
      'allowanceEligibleKinds' => to.copyWith(
        allowanceEligibleKinds: from.allowanceEligibleKinds,
      ),
      'payments.defaultRoundingSteps' => payments(
        to.payments.copyWith(defaultRoundingSteps: p.defaultRoundingSteps),
      ),
      'payments.circuitRequired' => payments(
        to.payments.copyWith(circuitRequired: p.circuitRequired),
      ),
      'payments.declarationEnabled' => payments(
        to.payments.copyWith(declarationEnabled: p.declarationEnabled),
      ),
      'payments.declarationProofRequired' => payments(
        to.payments.copyWith(
          declarationProofRequired: p.declarationProofRequired,
        ),
      ),
      'payments.approvalMethods' => payments(
        to.payments.copyWith(approvalMethods: p.approvalMethods),
      ),
      'payments.flagReasons' => payments(
        to.payments.copyWith(flagReasons: p.flagReasons),
      ),
      'payments.arrearsOrder' => payments(
        to.payments.copyWith(arrearsOrder: p.arrearsOrder),
      ),
      'payments.manualArrearNatures' => payments(
        to.payments.copyWith(manualArrearNatures: p.manualArrearNatures),
      ),
      'payments.openingBalanceProofRequired' => payments(
        to.payments.copyWith(
          openingBalanceProofRequired: p.openingBalanceProofRequired,
        ),
      ),
      _ => to,
    };
  }

  /// « Annuler » : retour au barème en vigueur.
  void discard() {
    _edited = _base;
    _fill(_base);
  }

  /// « Valeurs par défaut » d'une rubrique, ou de tout le barème : elles
  /// remplissent la saisie, rien n'est enregistré. Les listes de l'école
  /// (façons de donner l'accord, motifs) n'ont pas de défaut ici : elles
  /// restent.
  void resetToDefaults([PayrollSettingsSection? section]) {
    final defaults = _defaults();
    bool within(String field) =>
        section == null || PayrollSettingsDiff.sectionOf(field) == section;
    for (final field in PayrollSettingsDiff.flatten(_base).keys) {
      if (within(field)) _edited = _carry(field, defaults, _edited);
    }
    for (final field in _controllers.keys) {
      if (within(field.split('#').first)) {
        controller(field).text = _textOf(defaults, field);
      }
    }
    notifyListeners();
  }

  /// Les défauts, pour les seules devises que l'école a réglées.
  PayrollSettings _defaults() {
    const defaults = PayrollSettings.defaults;
    return _base.copyWith(
      monthlyHoursDivisor: defaults.monthlyHoursDivisor,
      overtimeMultiplierPermille: defaults.overtimeMultiplierPermille,
      allowanceEligibleKinds: defaults.allowanceEligibleKinds,
      absenceDeductionEnabled: defaults.absenceDeductionEnabled,
      byCurrency: {
        for (final MapEntry(key: currency, value: rule)
            in _base.byCurrency.entries)
          currency: defaults.byCurrency[currency] ?? rule,
      },
      cnssEmployerPermille: defaults.cnssEmployerPermille,
      inppPermille: defaults.inppPermille,
      onemPermille: defaults.onemPermille,
      advanceMaxPercent: defaults.advanceMaxPercent,
      loanMaxMonths: defaults.loanMaxMonths,
      childcareEnabled: defaults.childcareEnabled,
      legalDeductionsEnabled: defaults.legalDeductionsEnabled,
      salaryAdvancesEnabled: defaults.salaryAdvancesEnabled,
      staffLoansEnabled: defaults.staffLoansEnabled,
      signatures: _paperSignatures,
      payments: _base.payments.copyWith(
        defaultSharePercent: defaults.payments.defaultSharePercent,
        defaultRoundingSteps: {
          ..._base.payments.defaultRoundingSteps,
          ...defaults.payments.defaultRoundingSteps,
        },
        declarationEnabled: false,
        declarationLimits: const {},
        declarationProofRequired: false,
        circuitRequired: false,
        arrearsOrder: defaults.payments.arrearsOrder,
        manualArrearNatures: defaults.payments.manualArrearNatures,
        manualArrearMaxMonths: defaults.payments.manualArrearMaxMonths,
        manualArrearDeclarationLimits: const {},
        openingBalanceProofRequired: false,
        payslipPlace: () => null,
      ),
    );
  }

  void _fill(PayrollSettings settings) {
    for (final field in _controllers.keys) {
      controller(field).text = _textOf(settings, field);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
