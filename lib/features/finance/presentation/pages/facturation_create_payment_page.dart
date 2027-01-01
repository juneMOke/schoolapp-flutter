import 'package:school_app_flutter/core/money/cash_register_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/components/keyboard/eteelo_submit_shortcut.dart';
import 'package:school_app_flutter/core/components/app_bars/student_detail_app_bar.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/finance_offline_bloc.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/exchange_rates_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/fee_section_titles_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/facturation_charge_group_entry.dart';
import 'package:school_app_flutter/core/money/tender_settlement.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_settlement_section.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/student_charge_designation.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payments_bloc.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_create_payment_intent.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/facturation_collect_form_model.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/facturation_collect_labels.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/facturation_payer_form_controller.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/facturation_rate_board.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/facturation_settlement_reads.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/common/finance_context_error_card.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/common/finance_section_card.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_collect_action_bar.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_create_payment_layout.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_create_payment_charges_section.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_create_payment_confirm_dialog.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_create_payment_date_section.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_create_payment_payer_section.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_payer_search_dialog.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_payer_identity.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_payer_suggestions_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_target_cubit.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_payment_correction_context.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/payment_correction/facturation_payment_correction_student_card.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/facturation_payment_correction_reads.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_offline_payment_mapper.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/payment_correction/facturation_payment_corrected_dialog.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/payment_correction/facturation_payment_correction_sections.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Page d'encaissement (ex-popin MODALE-12) : identité du payeur, frais à
/// régler, total en direct et CTA ancré au bas de l'écran.
///
/// Écran plein, et non plus une popin posée sur la fiche : un encaissement se
/// saisit à quatre champs et autant de lignes de frais qu'en compte l'année. Il
/// porte donc la charte des autres écrans du dossier élève — barre sombre à
/// initiales, cartes de section, liseré or-doux.
///
/// Elle fournit son propre [FinanceOfflineBloc] (chemin d'écriture
/// offline-first) : la page vit sur sa propre route, hors de l'arbre de la
/// fiche. Au succès, elle se referme en rendant `true` — c'est la fiche qui
/// resynchronise ses listes une fois revenue à l'écran.
class FacturationCreatePaymentPage extends StatelessWidget {
  final FacturationCreatePaymentIntent intent;

  const FacturationCreatePaymentPage({super.key, required this.intent});

  /// Une lecture ratée laisse la recherche seule : l'encaissement n'en dépend
  /// pas.
  static Future<List<LocalPayerIdentity>> _loadKnownPayers(
    String studentId,
  ) async {
    final result = await getIt<GetPayerSuggestionsUseCase>()(studentId);
    return result.fold((_) => const [], (payers) => payers);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<FinanceOfflineBloc>(
          create: (_) => getIt<FinanceOfflineBloc>(),
        ),
        // La série de taux de l'école, chargée au montage. Vide tant que rien
        // n'est paramétré : la bascule de devise n'apparaît alors pas, et
        // l'écran est celui d'avant.
        BlocProvider<ExchangeRatesCubit>(
          create: (_) => getIt<ExchangeRatesCubit>()..load(),
        ),
        // Les titres de sections écrits par l'école, pour nommer les natures
        // comme la fiche les nomme. Lecture locale, sans état d'erreur : un
        // catalogue absent laisse la nature localisée.
        BlocProvider<FeeSectionTitlesCubit>(
          create: (_) => getIt<FeeSectionTitlesCubit>()..load(),
        ),
        // Le geste de correction, seulement quand la page sert à corriger.
        if (intent.correction != null) ...[
          BlocProvider<PaymentCorrectionCubit>(
            create: (_) => getIt<PaymentCorrectionCubit>(),
          ),
          BlocProvider<PaymentCorrectionTargetCubit>(
            create: (_) => getIt<PaymentCorrectionTargetCubit>(),
          ),
        ],
      ],
      // La vue ne lit pas le cubit elle-même : elle reçoit la série. C'est ce
      // qui la garde montable seule — et sans taux, c'est-à-dire dans le cas
      // courant, elle rend exactement l'écran d'avant.
      child: BlocBuilder<ExchangeRatesCubit, ExchangeRatesState>(
        buildWhen: (previous, current) => previous.rates != current.rates,
        builder: (context, rates) =>
            BlocBuilder<FeeSectionTitlesCubit, FeeSectionTitlesState>(
              buildWhen: (previous, current) =>
                  previous.titles != current.titles,
              builder: (context, titles) => FacturationCreatePaymentView(
                intent: intent,
                rates: rates.rates,
                sectionTitles: titles,
                loadKnownPayers: _loadKnownPayers,
              ),
            ),
      ),
    );
  }
}

/// Contenu de la page d'encaissement (état du formulaire + soumission).
class FacturationCreatePaymentView extends StatefulWidget {
  final FacturationCreatePaymentIntent intent;

  /// La série de taux de l'école. Vide = aucun taux paramétré : la bascule de
  /// devise ne s'affiche pas, et l'écran est celui d'avant la V2.
  final List<ExchangeRate> rates;

  /// Les titres de sections écrits par l'école. Vide = on nomme par la nature
  /// localisée, c'est-à-dire l'écran d'avant.
  final FeeSectionTitlesState sectionTitles;

  /// Instant de référence — **injecté par les tests seulement**. `null` =
  /// l'horloge du poste.
  final DateTime? now;

  /// Les payeurs connus de l'élève. `null` : aucune liste à dérouler.
  final Future<List<LocalPayerIdentity>> Function(String studentId)?
  loadKnownPayers;

  const FacturationCreatePaymentView({
    super.key,
    required this.intent,
    this.loadKnownPayers,
    this.rates = const [],
    this.sectionTitles = const FeeSectionTitlesState(),
    this.now,
  });

  @override
  State<FacturationCreatePaymentView> createState() =>
      _FacturationCreatePaymentViewState();
}

class _FacturationCreatePaymentViewState
    extends State<FacturationCreatePaymentView> {
  final _payer = FacturationPayerFormController();

  /// L'état de la saisie et les gestes qui le font évoluer.
  ///
  /// La page ne garde que ce qui relève du widget : les verrous de navigation,
  /// le rendu, et l'enveloppe `setState`. Tout le reste — lignes, natures, jour
  /// désigné, dérivations — vit dans [FacturationCollectFormModel], avec ses
  /// tests unitaires.
  ///
  /// Reconstruit — et seulement alors — quand une correction change d'élève
  /// (D1) : les lignes sont celles des créances d'un autre élève.
  late FacturationCollectFormModel _model;

  /// Anti double-dialogue : un second déclencheur (retour système pendant que
  /// la flèche a déjà ouvert la confirmation) est ignoré.
  bool _closeConfirmationOpen = false;

  /// Confirmation d'encaissement en vol. Fige le formulaire et éteint le CTA :
  /// deux taps rapides ouvriraient deux confirmations, donc deux versements
  /// pour un seul acte de guichet.
  bool _collectInFlight = false;

  // ── La correction d'un versement (quand `intent.correction` est posé) ──
  final _correctionDetail = TextEditingController();
  PaymentCorrectionReason? _correctionReason;
  bool _cashMoved = false;
  bool _originTenderCurrenciesApplied = false;

  /// Les taux corrigés à la main, **par paire** (`USD>CDF`).
  ///
  /// Contrôleurs, boîtes ouvertes et amorces formaient trois champs de cette
  /// classe ; ils forment en réalité un objet — [FacturationRateBoard] — et les
  /// règles qui les lient y sont écrites, avec leurs tests.
  late final FacturationRateBoard _rates;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _rates = FacturationRateBoard(onChanged: _onChanged);
    _model = _modelOf(widget.intent.unpaidCharges);
    final correction = widget.intent.correction;
    // Le motif choisi dans la fiche du reçu (Finances v2), avant d'écouter
    // la précision.
    _correctionReason = correction?.initialReason;
    _correctionDetail.text = correction?.initialReasonDetail ?? '';
    _payer.addListener(_onChanged);
    _correctionDetail.addListener(_onChanged);
    _loadKnownPayers();
    if (correction != null) {
      _prefillOrigin(correction);
      _payer.applyPayer(
        LocalPayerIdentity(
          lastName: correction.origin.payerLastName ?? '',
          firstName: correction.origin.payerFirstName ?? '',
          middleName: correction.origin.payerMiddleName,
          phoneNumber: correction.origin.payerPhoneNumber,
          origin: PayerOrigin.previousPayment,
        ),
      );
      _applyOriginTenderCurrencies();
    } else if (widget.intent.prefillCentsByCharge.isNotEmpty) {
      // « Régler l'exigible » : les tranches en retard, cochées pour leur
      // reste ; le caissier peut encore tout changer.
      _model.prefill(centsByCharge: widget.intent.prefillCentsByCharge);
    }
  }

  FacturationCollectFormModel _modelOf(Iterable<StudentCharge> charges) =>
      FacturationCollectFormModel.fromCharges(
        charges: charges,
        rates: _rates,
        // ⚠️ Un RAPPEL, jamais une valeur : la série de taux arrive en
        // asynchrone, et un modèle qui l'aurait captée ici convertirait au taux
        // d'une série périmée (piège P1).
        settlementOf: _settlement,
        nowOf: () => _now,
      )..addListener(_onChanged);

  /// L'origine, posée comme saisie à la main, au jour d'origine (D2).
  void _prefillOrigin(FacturationPaymentCorrectionContext correction) {
    _model.prefill(
      centsByCharge: correction.origin.centsByCharge,
      day: SchoolTime.today(correction.originPaidAt),
    );
    _originTenderCurrenciesApplied = false;
    _applyOriginTenderCurrencies();
  }

  /// Changer d'élève (D1) : les lignes deviennent celles de [charges]. Le jour
  /// de l'origine reste. Vers l'élève d'origine, l'origine est de nouveau
  /// posée.
  void _switchStudent(Iterable<StudentCharge> charges, {required bool origin}) {
    // Le champ qui a le curseur appartient peut-être à l'ancien modèle.
    FocusManager.instance.primaryFocus?.unfocus();
    final previous = _model;
    final day = previous.paidDay;
    _model = _modelOf(charges.where((c) => c.remainingInCents > 0));
    final correction = widget.intent.correction;
    if (origin && correction != null) {
      _prefillOrigin(correction);
    } else {
      _model.prefill(centsByCharge: const {}, day: day);
    }
    // Les champs de l'ancien modèle sont encore montés jusqu'à la fin de cette
    // image : les libérer maintenant lèverait.
    WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    setState(() {});
  }

  void _onTargetState(PaymentCorrectionTargetState state) {
    final charges = state.targetCharges;
    if (state.target != null && charges != null) {
      _correctionReason = PaymentCorrectionReason.wrongStudent;
      _switchStudent(charges, origin: false);
    } else if (state.target == null && !state.loadFailed) {
      if (_correctionReason == PaymentCorrectionReason.wrongStudent) {
        _correctionReason = null;
      }
      _switchStudent(widget.intent.unpaidCharges, origin: true);
    }
  }

  @override
  void didUpdateWidget(covariant FacturationCreatePaymentView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rates != widget.rates) _applyOriginTenderCurrencies();
  }

  /// La devise du tiroir d'origine (D7), dès que la série de taux est là :
  /// sans elle, le comptoir converti ne se calcule pas.
  void _applyOriginTenderCurrencies() {
    final correction = widget.intent.correction;
    if (correction == null || _originTenderCurrenciesApplied) return;
    final byChargeCurrency = correction.origin.tenderCurrencyByChargeCurrency;
    if (byChargeCurrency.isEmpty) return;
    if (widget.rates.isEmpty) return;
    _originTenderCurrenciesApplied = true;
    _model.prefillTenderCurrencies(byChargeCurrency);
  }

  @override
  void dispose() {
    _correctionDetail.dispose();
    _rates.dispose();
    _payer.dispose();
    _model.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  /// Le seul endroit où un geste devient un rendu.
  ///
  /// Les gestes vivent dans le modèle et ne connaissent ni widget ni `setState`
  /// (piège P2). Tout passe par ici : oublier l'enveloppe donnerait un écran qui
  /// ne se rafraîchit pas, sans la moindre erreur pour le dire.
  void _act(void Function() gesture) => setState(gesture);

  /// Demande de sortie (flèche de la barre, retour système) : passe toujours
  /// par une confirmation, contrairement au succès d'encaissement qui referme
  /// directement (cf. [_onCollect]). `Navigator.pop()` ci-dessous quitte
  /// réellement la page : contrairement à `maybePop`/au retour système, il
  /// n'est pas soumis au [PopScope] et n'est donc pas re-intercepté.
  Future<void> _requestClose() async {
    if (_closeConfirmationOpen) return;
    _closeConfirmationOpen = true;
    try {
      final confirmed = await _confirmClose();
      if (!mounted || !confirmed) return;
      RouteExitGuard.release(context);
      Navigator.of(context).pop();
    } finally {
      _closeConfirmationOpen = false;
    }
  }

  Future<bool> _confirmClose() {
    final l10n = AppLocalizations.of(context)!;
    return showAppConfirmationDialog(
      context: context,
      title: l10n.facturationCreatePaymentCloseConfirmTitle,
      message: l10n.facturationCreatePaymentCloseConfirmMessage,
      confirmLabel: l10n.facturationCreatePaymentCloseConfirmAction,
      cancelLabel: l10n.facturationCreatePaymentCloseConfirmCancel,
      isDestructive: true,
    );
  }

  /// Le caissier a tapé ce qui est posé sur le comptoir.
  ///
  /// **Une seule conversion, au niveau de la nature**, puis la cascade en devise
  /// de créance. Convertir tranche par tranche tronquerait N fois là où une
  /// seule troncature suffit — et le parent verrait un total qui ne retombe pas
  /// sur ce qu'il a posé.
  /// Recopie dans le comptoir de la nature ce que ses tranches font entrer.
  ///
  /// Somme des `tenderCents` des lignes — donc exactement ce que
  /// `tendersFor` agrégera pour le serveur. Recalculer autrement afficherait un
  /// chiffre que le versement ne portera pas.
  /// L'état du règlement : les taux du référentiel, plus ceux corrigés.
  ///
  /// Reconstruit à chaque rendu — il n'y a pas d'état à synchroniser, seulement
  /// une devise par ligne et des taux par paire.
  TenderSettlement _settlement() => TenderSettlement(
    rates: widget.rates,
    // Le taux qui vaut au jour du VERSEMENT : aujourd'hui pour un
    // encaissement, le jour d'origine pour une correction — et c'est la même
    // série, à la même date, que le serveur relira pour juger d'un écart.
    // Proposer le taux du jour à une correction ferait signaler comme
    // divergent un versement que personne n'a mal converti.
    at: SchoolTime.composeInstant(day: _model.paidDay, now: _now),
    overriddenRates: _rates.overrides,
  );

  /// Le règlement d'une ligne : ce qu'elle éteint, ce que le tiroir garde, et
  /// ce qui repart avec le parent.
  ///
  /// **Le champ que le caissier vient de taper fait foi.** S'il a saisi le
  /// montant posé sur le comptoir, l'imputation se déduit vers le bas et
  /// l'excédent devient de la monnaie à rendre ; s'il a saisi l'imputation, le
  /// comptoir en découle exactement.
  /// Recopie dans le champ du comptoir ce que l'imputation vaut, sans jamais
  /// toucher au champ qui a le curseur.
  /// Les taux à afficher — un par paire réellement convertie.
  List<FacturationRatePair> _ratePairs(TenderSettlement settlement) {
    final seen = <String>{};
    final pairs = <FacturationRatePair>[];
    for (final line in linesOf(settlement, _model.entries)) {
      final rate = line.rate;
      if (rate == null) continue;
      final key = TenderSettlement.pairKey(rate.base, rate.quote);
      if (!seen.add(key)) continue;
      pairs.add(
        FacturationRatePair(
          rate: rate,
          referenceRate: settlement.referenceRateFor(rate.base, rate.quote),
          controller: _rates.controllerOf(key),
          editing: _rates.isEditing(key),
          // `setState` reste ICI : le tableau des taux ne connaît ni widget ni
          // cycle de rendu, il reçoit un rappel et s'en tient là.
          onEdit: () => setState(() => _rates.open(key, rate)),
          diverges: settlement.divergesFor(rate.base, rate.quote),
        ),
      );
    }
    return pairs;
  }

  /// Le récapitulatif à valider : une entrée par nature réglée, ses tranches
  /// dessous.
  ///
  /// Une nature qui ne règle qu'une tranche n'expose pas d'enfant : la ligne EST
  /// la tranche, et la redoubler n'apprendrait rien.
  List<FacturationConfirmAllocationGroup> _confirmGroups(
    TenderSettlement settlement,
    AppLocalizations l10n,
  ) => [
    for (final group in _model.groups)
      if (group.allocatedCents > 0)
        FacturationConfirmAllocationGroup(
          label: group.isSingleTranche
              ? chargeDesignation(group.tranches.single.charge, l10n)
              : chargeGroupDesignation(
                  group.asChargeGroup,
                  l10n,
                  schoolTitle: widget.sectionTitles.titleOf(group.feeCode),
                ),
          amount: moneyLabel(group.allocatedCents, group.currency),
          derivedAmount: tenderLabel(
            groupTenderCents(settlement, group),
            group.effectiveTenderCurrency,
          ),
          items: group.isSingleTranche
              ? const []
              : [
                  for (final tranche in group.tranches)
                    if (tranche.effectiveCents > 0)
                      FacturationConfirmAllocationItem(
                        label: chargeDesignation(tranche.charge, l10n),
                        amount: moneyLabel(
                          tranche.effectiveCents,
                          tranche.charge.currency,
                        ),
                        derivedAmount: tenderLabelOf(
                          lineOf(settlement, tranche),
                        ),
                      ),
                ],
        ),
  ];

  /// Le taux d'une NATURE, rendu « 2 800 FC / $ ».
  ///
  /// Un seul taux pour tout le groupe : ses tranches partagent la devise de
  /// créance, donc la paire. C'est ce qui remplace les N taux identiques que
  /// l'écran affichait, une fois par tranche.
  String? _groupRateLabel(
    TenderSettlement settlement,
    FacturationChargeGroupEntry group,
  ) {
    if (!group.isConverted) return null;
    final rate = settlement.rateFor(
      group.currency,
      group.effectiveTenderCurrency,
    );
    return rate == null ? null : rateLabel(rate);
  }

  /// Ce qui repart avec le parent sur cette nature, ou `null`.
  ///
  /// **Calculée au groupe**, et pas comme la somme des monnaies de ses
  /// tranches : les tranches ne rendent rien quand c'est le groupe qui porte le
  /// comptoir. L'excédent est ce que le parent a posé moins ce que le tiroir
  /// conserve.
  String? _groupChangeLabel(
    TenderSettlement settlement,
    FacturationChargeGroupEntry group,
    AppLocalizations l10n,
  ) {
    if (!group.isConverted || !group.tenderIsSource) return null;
    return changeLabel(
      group.tenderedCents - groupTenderCents(settlement, group),
      group.effectiveTenderCurrency,
      l10n,
    );
  }

  List<LocalPayerIdentity> _knownPayers = const [];

  Future<void> _loadKnownPayers() async {
    final payers = await widget.loadKnownPayers?.call(widget.intent.studentId);
    if (!mounted || payers == null) return;
    setState(() => _knownPayers = payers);
  }

  /// Le payeur connu que les champs désignent : dérivé d'eux, il disparaît de
  /// la liste dès que le caissier les retape.
  LocalPayerIdentity? get _selectedKnownPayer {
    final typed = LocalPayerIdentity(
      lastName: _payer.lastName.text,
      firstName: _payer.firstName.text,
      middleName: _payer.middleName.text,
      origin: PayerOrigin.previousPayment,
    );
    for (final payer in _knownPayers) {
      if (payer.matchKey == typed.matchKey) return payer;
    }
    return null;
  }

  /// Ouvre l'annuaire local des payeurs et reprend celui qui en revient.
  Future<void> _pickPayer() async {
    final payer = await showFacturationPayerSearchDialog(
      context: context,
      studentId: widget.intent.studentId,
    );
    if (!mounted || payer == null) return;
    _payer.applyPayer(payer);
  }

  Future<void> _onCollect(AppLocalizations l10n) async {
    // Deux refus, et ils ne disent pas la même chose. Celui-ci est un DROIT —
    // ai-je un payeur valide, un geste n'est-il pas déjà en vol — et il regarde
    // la page. Celui du modèle, juste en dessous, dit qu'il n'y a RIEN à
    // encaisser.
    //
    // Un versement mixte, lui, est un cas NOMINAL depuis que le contrat porte
    // `amounts[]` : c'est un acte de guichet, donc un versement, un reçu.
    if (!_payer.isValid || _collectInFlight) return;

    final draft = _model.buildDraft();
    if (draft == null) return;

    final settlement = _settlement();
    final converted = hasConversion(settlement, _model.entries);
    // Ce qu'on valide est ce que le parent va poser sur le comptoir : la popin
    // annonce le PERÇU, et détaille dessous ce que ce versement éteint.
    final totalLabel = converted
        ? bagLabel(tenderBagOf(settlement, _model.entries))
        : bagLabel(draft.amounts);

    final offlineBloc = context.read<FinanceOfflineBloc>();
    final phone = _payer.phone.text.trim();

    // L'événement est assemblé ICI, et non dans le modèle : `PaymentsCreateRequested`
    // est déclarée dans un `part` de `payments_bloc.dart` et n'est pas
    // importable seule. La faire entrer dans le modèle y ferait entrer le BLoC
    // entier — le modèle rend donc ce qu'il sait en types de domaine, et la page
    // porte la dépendance, là où elle appartient.
    final request = PaymentsCreateRequested(
      studentId: widget.intent.studentId,
      academicYearId: widget.intent.academicYearId,
      paidAt: draft.paidAt,
      amounts: draft.amounts,
      tenders: draft.tenders,
      // Les quatre partent en `null` quand rien n'a été saisi — jamais en `''`.
      // « Pas de payeur » est un fait, pas un nom de longueur zéro : c'est la
      // distinction que le serveur s'est donnée en V114, et une chaîne vide la
      // ferait disparaître dès la première écriture.
      payerFirstName: _payer.nameOf(_payer.firstName),
      payerLastName: _payer.nameOf(_payer.lastName),
      payerMiddleName: _payer.nameOf(_payer.middleName),
      payerPhoneNumber: _payer.valueOf(_payer.phone),
      allocations: draft.allocations,
    );

    setState(() => _collectInFlight = true);
    // La sur-couche 2 étapes porte la confirmation PUIS le résultat
    // (processing → succès | échec) : le paiement n'est créé qu'à l'étape
    // résultat et le toast est remplacé par la popin. Elle RESTE une popin —
    // un récapitulatif se lit par-dessus la saisie qu'il résume.
    final outcome = await showFacturationCreatePaymentConfirmDialog(
      context,
      financeOfflineBloc: offlineBloc,
      totalLabel: totalLabel,
      // Le taux, sous le montant validé — et seulement quand il y en a UN à
      // dire. Deux taux sur une ligne se liraient comme un seul, et le parent
      // conteste au guichet le chiffre qu'il a lu.
      rateLabel: singleRateLabel(linesOf(settlement, _model.entries)),
      studentName: studentFullName(widget.intent, l10n),
      // `null` quand rien n'a été saisi : le récapitulatif escamote alors son
      // bloc payeur au lieu d'y afficher un tiret. On valide ce qu'on a saisi,
      // et un tiret dans un récapitulatif de validation se lit comme une donnée
      // qu'on aurait perdue en route.
      payerName: _payer.composedName,
      payerPhone: phone,
      // Les tranches, SOUS le nom de leur nature (GE-5). Le caissier valide une
      // répartition : ne montrer que « Minerval 120 000 » lui ferait signer une
      // ventilation qu'il n'a pas vue, et c'est elle — pas le total — qui
      // figurera sur la note de perception.
      allocations: _confirmGroups(settlement, l10n),
      request: request,
      // La MÊME horloge que le reste de la page. Sans elle, la popin recomposait
      // `paidAt` sur `DateTime.now()` : le jour désigné arrivait juste en
      // production, mais aucun test ne pouvait le prouver — et trois d'entre eux
      // rougissaient une heure par jour, quand l'heure murale de l'école passait
      // minuit et que la recomposition reculait d'un jour.
      now: widget.now,
    );

    if (!mounted) {
      return;
    }
    setState(() => _collectInFlight = false);
    // Succès rendu par la popin résultat → on quitte la page en rendant `true`.
    // C'est la fiche qui resynchronise ses listes au retour : faire le refresh
    // là-bas évite qu'un éventuel échec de rechargement ne contredise l'écran
    // de succès.
    if (outcome == FacturationCollectOutcome.succeeded) {
      // `pop()` (pas `maybePop`) pour ne pas déclencher la confirmation de
      // sortie : il n'y a plus rien à perdre.
      widget.intent
        ..markSpent()
        ..onWritten?.call();
      RouteExitGuard.release(context);
      Navigator.of(context).pop(true);
    }
  }

  /// Le remplaçant tel que la saisie le compose, par créance.
  Map<String, int> get _replacementCentsByCharge => {
    for (final entry in _model.entries)
      if (entry.effectiveCents > 0) entry.charge.id: entry.effectiveCents,
  };

  bool get _correctionReasonComplete {
    final reason = _correctionReason;
    if (reason == null) return false;
    return !reason.requiresDetail || _correctionDetail.text.trim().isNotEmpty;
  }

  /// « Annuler et remplacer » : le même récapitulatif qu'un encaissement, puis
  /// l'écriture. Le geste annule un versement : il se relit avant de partir.
  Future<void> _onCorrect(AppLocalizations l10n) async {
    final correction = widget.intent.correction;
    final reason = _correctionReason;
    if (correction == null || reason == null) return;
    if (!_payer.isValid || _collectInFlight) return;
    final draft = _model.buildDraft();
    if (draft == null) return;

    final target = context.read<PaymentCorrectionTargetCubit>().state.target;
    final request = PaymentsCreateRequested(
      // L'élève retenu (D1), sinon celui de l'origine.
      studentId: target?.studentId ?? widget.intent.studentId,
      academicYearId: widget.intent.academicYearId,
      paidAt: draft.paidAt,
      amounts: draft.amounts,
      tenders: draft.tenders,
      payerFirstName: _payer.nameOf(_payer.firstName),
      payerLastName: _payer.nameOf(_payer.lastName),
      payerMiddleName: _payer.nameOf(_payer.middleName),
      payerPhoneNumber: _payer.valueOf(_payer.phone),
      allocations: draft.allocations,
    );
    final settlement = _settlement();
    final totalLabel = hasConversion(settlement, _model.entries)
        ? bagLabel(tenderBagOf(settlement, _model.entries))
        : bagLabel(draft.amounts);

    setState(() => _collectInFlight = true);
    final outcome = await showFacturationCreatePaymentConfirmDialog(
      context,
      financeOfflineBloc: context.read<FinanceOfflineBloc>(),
      totalLabel: totalLabel,
      rateLabel: singleRateLabel(linesOf(settlement, _model.entries)),
      // L'élève qui recevra le versement : celui retenu, s'il a changé.
      studentName: target == null
          ? studentFullName(widget.intent, l10n)
          : [
              target.lastName,
              target.surname,
              target.firstName,
            ].whereType<String>().where((n) => n.isNotEmpty).join(' '),
      payerName: _payer.composedName,
      payerPhone: _payer.phone.text.trim(),
      allocations: _confirmGroups(settlement, l10n),
      request: request,
      now: widget.now,
      confirmation: FacturationConfirmOnlyLabels(
        title: l10n.paymentCorrectionConfirmTitle(totalLabel),
        notice: l10n.paymentCorrectionConfirmNotice,
        action: l10n.paymentCorrectionSubmit,
      ),
    );
    if (!mounted) return;
    if (outcome != FacturationCollectOutcome.confirmed) {
      setState(() => _collectInFlight = false);
      return;
    }

    context.read<PaymentCorrectionCubit>().submit(
      PaymentCorrectionDraft(
        paymentId: correction.origin.paymentId,
        reason: reason,
        reasonDetail: _correctionDetail.text,
        cashMoved: _cashMoved,
        replacement: withOriginInstant(
          recordPaymentDraftFromRequest(request, now: widget.now),
          correction,
          _model.paidDay,
        ),
      ),
    );
  }

  Future<void> _onCorrectionState(PaymentCorrectionState state) async {
    switch (state.phase) {
      case PaymentCorrectionPhase.succeeded:
        await showFacturationPaymentCorrectedDialog(
          context,
          replacementPaymentId: state.outcome?.replacementPaymentId,
        );
        if (!mounted) return;
        widget.intent
          ..markSpent()
          ..onWritten?.call();
        RouteExitGuard.release(context);
        Navigator.of(context).pop(true);
      case PaymentCorrectionPhase.failed:
        setState(() => _collectInFlight = false);
      case PaymentCorrectionPhase.idle || PaymentCorrectionPhase.submitting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settlement = _settlement();
    // Un montant compté hors tolérance éteint le CTA : la garde locale le
    // refuserait de toute façon, et un refus après le geste se lit comme une
    // panne alors que c'est une saisie à corriger.
    final allocations = settledBagOf(settlement, _model.entries);
    final correction = widget.intent.correction;
    final moved =
        correction != null &&
        context.select<PaymentCorrectionTargetCubit, bool>(
          (cubit) => cubit.state.target != null,
        );
    final unchanged =
        correction != null &&
        !moved &&
        correctionUnchanged(
          correction: correction,
          replacementCentsByCharge: _replacementCentsByCharge,
          replacementDay: _model.paidDay,
        );
    final canCollect =
        _payer.isValid &&
        !allocations.isAllZero &&
        !_collectInFlight &&
        !tenderInvariantBroken(settlement, _model.entries) &&
        (correction == null || (_correctionReasonComplete && !unchanged));
    // « Converti » n'est pas « une devise a été choisie » : régler en dollars
    // des créances en dollars n'est pas une conversion. Ce qui compte est qu'un
    // taux s'applique réellement quelque part — sinon la barre annoncerait « À
    // percevoir » sur un versement où rien n'a bougé d'unité.
    final converted = hasConversion(settlement, _model.entries);
    final VoidCallback? onCollect = !canCollect
        ? null
        : correction == null
        ? () => _onCollect(l10n)
        : () => _onCorrect(l10n);

    return PopScope(
      // Bloque le retour système / `maybePop` : toute sortie passe par
      // `_requestClose`. `Navigator.pop()` direct (succès d'encaissement) n'est
      // pas concerné par ce garde-fou.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _requestClose();
      },
      // Précédent du navigateur, lien, fermeture de l'onglet : un
      // encaissement en vol retient la page, une saisie demande confirmation
      // (cf. `onExit` de la route).
      child: RouteExitGuard(
        isBusy: () => _collectInFlight,
        hasUnsavedWork: () => !allocations.isAllZero,
        confirmExit: _confirmClose,
        child: EteeloSubmitShortcut(
          autofocus: false,
          onSubmit: widget.intent.hasDisplayContext ? onCollect : null,
          child: AppPageBackground(
            appBar: StudentDetailAppBar(
              fullName: studentFullName(widget.intent, l10n),
              eyebrow:
                  '${l10n.facturationCreatePaymentEyebrow} · '
                  '${classLabel(widget.intent, l10n)}',
              firstName: widget.intent.firstName,
              lastName: widget.intent.lastName,
              studentId: widget.intent.studentId,
              fallbackRoute: AppRoutesNames.facturationDetailPath(
                studentId: widget.intent.studentId,
                academicYearId: widget.intent.academicYearId,
              ),
              // Une saisie en cours ne se perd pas sur un tap : la flèche passe par
              // la même confirmation que le retour système.
              onExit: _requestClose,
            ),
            // Sans contexte d'affichage il n'y a pas de saisie sous la barre :
            // proposer d'encaisser sous une carte d'erreur n'a aucun sens.
            bottomNavigationBar: widget.intent.hasDisplayContext
                ? FacturationCollectActionBar(
                    totalLabel: converted
                        ? bagLabel(tenderBagOf(settlement, _model.entries))
                        : bagLabel(allocations),
                    settledLabel: converted ? bagLabel(allocations) : null,
                    actionLabel: correction == null
                        ? null
                        : l10n.paymentCorrectionSubmit,
                    actionIcon: correction == null
                        ? Icons.account_balance_wallet_outlined
                        : Icons.repeat_rounded,
                    onCollect: onCollect,
                    maxWidth: FacturationCreatePaymentLayout.maxWidthFor(
                      context,
                    ),
                  )
                : null,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                // Largeur de lecture de la Facturation : un formulaire étalé sur
                // 1180 dp éloigne les libellés de leurs champs. Sur grand écran,
                // deux colonnes de lecture (cf. `FacturationCreatePaymentLayout`).
                constraints: BoxConstraints(
                  maxWidth: FacturationCreatePaymentLayout.maxWidthFor(context),
                ),
                child: correction == null
                    ? _body(l10n, settlement)
                    : MultiBlocListener(
                        listeners: [
                          BlocListener<
                            PaymentCorrectionCubit,
                            PaymentCorrectionState
                          >(
                            listenWhen: (a, b) => a.phase != b.phase,
                            listener: (_, state) => _onCorrectionState(state),
                          ),
                          BlocListener<
                            PaymentCorrectionTargetCubit,
                            PaymentCorrectionTargetState
                          >(
                            listenWhen: (a, b) =>
                                a.target != b.target ||
                                a.targetCharges != b.targetCharges,
                            listener: (_, state) => _onTargetState(state),
                          ),
                        ],
                        child: _body(l10n, settlement, unchanged: unchanged),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(
    AppLocalizations l10n,
    TenderSettlement settlement, {
    bool unchanged = false,
  }) {
    // Lien profond ouvert sans contexte : on n'encaisse pas au nom de quelqu'un
    // qu'on ne sait pas nommer. La fiche pose la même garde sur son propre
    // contexte.
    if (!widget.intent.hasDisplayContext) {
      return FinanceContextErrorCard(
        title: l10n.facturationCreatePaymentContextErrorTitle,
        message: l10n.facturationCreatePaymentContextErrorMessage,
        icon: Icons.report_problem_outlined,
        accent: AppColors.warning,
        accentSoft: AppColors.warning.withValues(alpha: 0.14),
        borderColor: AppColors.warning.withValues(alpha: 0.2),
      );
    }

    final correction = widget.intent.correction;
    return FacturationCreatePaymentLayout(
      header: [
        if (correction != null) ...[
          FacturationPaymentCorrectionOriginCard(
            amounts: correction.originAmounts,
            paidAt: correction.originPaidAt,
          ),
          BlocBuilder<
            PaymentCorrectionTargetCubit,
            PaymentCorrectionTargetState
          >(
            builder: (context, target) =>
                FacturationPaymentCorrectionStudentCard(
                  originName: studentFullName(widget.intent, l10n),
                  target: target.target,
                  results: target.results,
                  query: target.query,
                  targetSettled:
                      target.target != null && _model.entries.isEmpty,
                  loadFailed: target.loadFailed,
                  enabled: !_collectInFlight,
                  onSearch: (query) =>
                      context.read<PaymentCorrectionTargetCubit>().search(
                        query: query,
                        academicYearId: widget.intent.academicYearId,
                        excludeStudentId: widget.intent.studentId,
                      ),
                  onSelect: (picked) =>
                      context.read<PaymentCorrectionTargetCubit>().select(
                        picked,
                        academicYearId: widget.intent.academicYearId,
                      ),
                  onRestore: () =>
                      context.read<PaymentCorrectionTargetCubit>().reset(),
                ),
          ),
        ],
      ],
      payer: FinanceSectionCard(
        backgroundColor: AppColors.surfaceRaised,
        borderColor: AppColors.border,
        child: FacturationCreatePaymentPayerSection(
          lastNameController: _payer.lastName,
          firstNameController: _payer.firstName,
          middleNameController: _payer.middleName,
          phoneController: _payer.phone,
          onPickPayer: _pickPayer,
          knownPayers: _knownPayers,
          selectedPayer: _selectedKnownPayer,
          onPayerSelected: _payer.applyPayer,
          phoneErrorText: _payer.phoneErrorText(l10n),
          readOnly: _collectInFlight,
        ),
      ),
      // Le versement est daté du jour de sa saisie : aucune date ne se choisit
      // (continuité des tickets, lot C). Seule une correction montre un jour,
      // celui de l'origine, que le remplaçant garde — le caissier voit ainsi
      // dans quelle pile de la caisse son ticket atterrit.
      date: correction == null
          ? null
          : FinanceSectionCard(
              backgroundColor: AppColors.surfaceRaised,
              borderColor: AppColors.border,
              child: FacturationCreatePaymentDateSection(
                paidAt: _model.paidDay,
              ),
            ),
      charges: FacturationCreatePaymentChargesSection(
        // Un modèle neuf (D1) reconstruit toute la section : aucune ligne ne
        // doit garder les champs d'un modèle libéré.
        key: ObjectKey(_model),
        groups: _model.groups,
        schoolTitleOf: widget.sectionTitles.titleOf,
        onGroupToggle: _collectInFlight
            ? null
            : (group, value) => _act(() => _model.groupToggle(group, value)),
        onGroupSettleAll: _collectInFlight
            ? null
            : (group) => _act(() => _model.groupSettleAll(group)),
        onGroupAmountEdited: _collectInFlight
            ? null
            : (group) => _act(() => _model.groupAmountEdited(group)),
        onGroupTenderEdited: _collectInFlight
            ? null
            : (group) => _act(() => _model.groupTenderEdited(group)),
        onGroupToggleExpanded: _collectInFlight
            ? null
            : (group) => _act(() => _model.groupToggleExpanded(group)),
        onGroupTenderCurrencyChanged: _collectInFlight
            ? null
            : (group, currency) => _act(
                () => _model.groupTenderCurrencyChanged(group, currency),
              ),
        groupCurrencyOptionsOf: (group) =>
            settlement.optionsFor(group.currency),
        groupRateLabelOf: (group) => _groupRateLabel(settlement, group),
        groupChangeLabelOf: (group) =>
            _groupChangeLabel(settlement, group, l10n),
        onToggle: _collectInFlight
            ? null
            : (entry, value) => _act(() => _model.toggle(entry, value)),
        onSettleAll: _collectInFlight
            ? null
            : (entry) => _act(() => _model.settleAll(entry)),
        // Le taux vit au-dessus des lignes : il est le même pour toutes
        // celles d'une même paire, et l'écrire deux fois en ferait deux.
        settlement: TenderSettlementSection(
          pairs: _ratePairs(settlement),
          enabled: !_collectInFlight,
          // ⚠️ L'absence de taux se dit **quand elle est vraie**, jamais
          // parce qu'aucune conversion n'est encore choisie. Le mesurer sur
          // les paires converties faisait annoncer « aucun taux paramétré »
          // sur un guichet qui venait d'en recevoir deux — le message le plus
          // trompeur possible, puisqu'il désigne le paramétrage alors que
          // tout est en place.
          explainWhenUnavailable: hasNoConvertibleCharge(
            settlement,
            _model.entries,
          ),
        ),
        currencyOptionsOf: (entry) =>
            settlement.optionsFor(entry.charge.currency),
        onTenderCurrencyChanged: _collectInFlight
            ? null
            : (entry, currency) =>
                  _act(() => _model.tenderCurrencyChanged(entry, currency)),
        onAllocationEdited: _collectInFlight
            ? null
            : (entry) => _act(() => _model.allocationEdited(entry)),
        onTenderEdited: _collectInFlight
            ? null
            : (entry) => _act(() => _model.tenderEdited(entry)),
        rateLabelOf: (entry) => lineRateLabel(lineOf(settlement, entry)),
        changeLabelOf: (entry) =>
            lineChangeLabel(lineOf(settlement, entry), l10n),
      ),
      footer: correction == null
          ? null
          : FacturationPaymentCorrectionReasonCard(
              reason: _correctionReason,
              onReasonSelected: (reason) =>
                  setState(() => _correctionReason = reason),
              detailController: _correctionDetail,
              cashMoved: _cashMoved,
              onCashMovedChanged: (value) => setState(() => _cashMoved = value),
              gapLabel: correctionGapLabel(
                settledBagOf(settlement, _model.entries),
                correction.originAmounts,
              ),
              unchanged: unchanged,
              failure: context.select<PaymentCorrectionCubit, String?>(
                (cubit) => switch (cubit.state.failure) {
                  LevelCorrectionHoldFailure() => AppLocalizations.of(
                    context,
                  )!.levelCorrectionCollectionHeld,
                  CashRegisterClosedFailure(:final currency) =>
                    AppLocalizations.of(
                      context,
                    )!.cashRegisterClosedHeld(currency),
                  final failure => failure?.message,
                },
              ),
              enabled: !_collectInFlight,
            ),
    );
  }
}
