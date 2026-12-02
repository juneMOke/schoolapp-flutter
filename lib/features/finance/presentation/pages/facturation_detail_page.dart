import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/charge_timeliness.dart';
import 'package:school_app_flutter/core/widgets/content_max_width.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/app_bars/student_detail_app_bar.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/embedded_record_pane.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/documents/presentation/bloc/editique_eligibility_cubit.dart';
import 'package:school_app_flutter/features/enrollment_level_correction/presentation/widgets/level_correction_collection_hold.dart';
import 'package:school_app_flutter/features/finance/domain/entities/payment.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/ledger_freshness_cubit.dart';
import 'package:school_app_flutter/features/finance/offline/presentation/bloc/ledger_revalidation_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/fee_section_titles_cubit.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payments_bloc.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/student_charges_bloc.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/student_charge_money.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_charge_detail_intent.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_create_payment_intent.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_detail_intent.dart';
import 'package:school_app_flutter/features/finance/presentation/context/facturation_payment_detail_intent.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/common/finance_context_error_card.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_collect_preflight.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_detail_charges_section.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_detail_data_loader.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_detail_statement_bar.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_charge_detail_dialog.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_detail_payments_section.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/facturation_payment_detail_dialog.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/finance_detail_header.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/payment_correction/facturation_payment_correction_flow.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

class FacturationDetailPage extends StatelessWidget {
  final FacturationDetailIntent intent;

  /// Montrée à côté de la liste Facturation (grand écran) plutôt qu'en page
  /// entière : même barre, même contenu, dans un volet (`EmbeddedRecordPane`).
  final bool embedded;

  /// Volet : la croix de la barre referme la fiche (la liste reste).
  final VoidCallback? onClose;

  const FacturationDetailPage({
    super.key,
    required this.intent,
    this.embedded = false,
    this.onClose,
  });

  String _studentFullName(AppLocalizations l10n) {
    final fullName = [
      intent.lastName,
      intent.firstName,
      intent.surname,
    ].map((value) => value.trim()).where((value) => value.isNotEmpty).join(' ');

    return fullName.isEmpty ? l10n.facturationDetailUnknownValue : fullName;
  }

  /// Classe affichée dans le sur-titre « Facturation · {classe} » (spec §06).
  String _classLabel(AppLocalizations l10n) {
    final value = intent.levelName.trim().isNotEmpty
        ? intent.levelName.trim()
        : intent.levelGroupName.trim();
    return value.isEmpty ? l10n.facturationDetailUnknownValue : value;
  }

  /// [exigibleOnly] : « Régler l'exigible » (FAC-02) — la page s'ouvre avec
  /// les tranches en retard déjà cochées pour leur reste.
  Future<void> _openCreatePayment(
    BuildContext context, {
    bool exigibleOnly = false,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final chargesBloc = context.read<StudentChargesBloc>();

    if (chargesBloc.state.status != StudentChargesStatus.success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.facturationCreatePaymentChargesUnavailable),
        ),
      );
      return;
    }

    // La SEULE attente réseau de cet écran, et elle est bornée. La fiche, elle,
    // s'affiche depuis le local sans rien attendre — mais le « reste » composé
    // ci-dessous borne la saisie et décide s'il faut encaisser : servi périmé
    // parce qu'un versement du poste voisin n'est pas descendu, il fait
    // réencaisser. C'est là que `FACTURATION_OFFLINE_PLAN.md` §13 plaçait cette
    // attente, et nulle part ailleurs.
    final refreshed = await runFacturationCollectPreflight(
      context,
      studentId: intent.studentId,
      academicYearId: intent.academicYearId,
    );
    if (!context.mounted) return;

    // D7 : une correction de niveau en cours retient la caisse de l'élève.
    // Lue APRÈS le préalable, dont la descente a pu apporter la nouvelle
    // grille et lever la garde.
    if (!await ensureCollectionNotHeldByLevelCorrection(
      context,
      studentId: intent.studentId,
      academicYearId: intent.academicYearId,
    )) {
      return;
    }
    if (!context.mounted) return;

    // Relecture locale en échec : on repart de ce qui est déjà affiché plutôt
    // que de fermer le guichet. La page, elle, se remettra à jour toute seule
    // sur le signal de revalidation (relecture silencieuse du loader).
    final charges = refreshed ?? chargesBloc.state.studentCharges;

    // FRONT §6/§8 : on retient les postes dont le RESTE composé est > 0, JAMAIS
    // `status` (miroir serveur — un poste soldé localement afficherait encore
    // UNPAID et réapparaîtrait comme payable → re-encaissement sur ce guichet).
    final unpaid = charges.where((c) => c.remainingInCents > 0).toList();

    if (unpaid.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.facturationCreatePaymentNoChargesAvailable),
        ),
      );
      return;
    }

    // « Régler l'exigible » sur des créances relues : si un autre poste a tout
    // réglé entre-temps, le dire plutôt qu'ouvrir un encaissement vide.
    final prefill = exigibleOnly
        ? unpaid.exigibleCentsByChargeOn(timelinessReference(DateTime.now()))
        : const <String, int>{};
    if (exigibleOnly && prefill.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.facturationDetailExigibleSettledMeanwhile)),
      );
      return;
    }

    if (!context.mounted) return;
    // Écran plein empilé sur la fiche (spec MODALE-12 devenue une page) : le
    // contexte d'affichage et les créances RELUES voyagent dans `extra`, l'élève
    // et l'année dans le chemin — un lien profond reste résoluble.
    await context.push<bool>(
      AppRoutesNames.facturationCreatePaymentPath(
        studentId: intent.studentId,
        academicYearId: intent.academicYearId,
      ),
      extra: FacturationCreatePaymentIntent(
        studentId: intent.studentId,
        academicYearId: intent.academicYearId,
        firstName: intent.firstName,
        lastName: intent.lastName,
        surname: intent.surname,
        levelName: intent.levelName,
        levelGroupName: intent.levelGroupName,
        studentCharges: charges,
        prefillCentsByCharge: prefill,
        // La page de saisie le rappelle dès l'écriture : la fiche relit ses
        // listes sous l'écran de succès, sans dépendre du résultat de `push`.
        onWritten: _ledgerReloader(context),
      ),
    );
  }

  /// Relit versements et créances de la fiche.
  ///
  /// Les BLoCs sont capturés tout de suite : la relecture arrive après une
  /// navigation, d'un contexte qui a pu disparaître — `context.mounted` les
  /// garde, fermés avec la fiche.
  VoidCallback _ledgerReloader(BuildContext context) {
    final paymentsBloc = context.read<PaymentsBloc>();
    final chargesBloc = context.read<StudentChargesBloc>();
    return () {
      if (!context.mounted) return;
      paymentsBloc.add(
        PaymentsRequested(
          studentId: intent.studentId,
          academicYearId: intent.academicYearId,
        ),
      );
      chargesBloc.add(
        StudentChargesByAcademicYearRequested(
          studentId: intent.studentId,
          academicYearId: intent.academicYearId,
        ),
      );
    };
  }

  void _openChargeDetail(BuildContext context, StudentCharge charge) {
    // Détail d'un frais ouvert en popin (spec §16), au-dessus de la page.
    showFacturationChargeDetailDialog(
      context,
      intent: FacturationChargeDetailIntent(
        chargeId: charge.id,
        studentId: intent.studentId,
        academicYearId: intent.academicYearId,
        firstName: intent.firstName,
        lastName: intent.lastName,
        surname: intent.surname,
        levelName: intent.levelName,
        levelGroupName: intent.levelGroupName,
        feeCode: charge.feeCode,
        chargeLabel: charge.label,
        feeTariffCode: charge.feeTariffCode,
        expectedAmountInCents: charge.expectedAmountInCents,
        amountPaidInCents: charge.amountPaidInCents,
        currency: charge.currency,
        chargeStatus: charge.status,
      ),
    );
  }

  Future<void> _openPaymentDetail(BuildContext context, Payment payment) async {
    final chargesBloc = context.read<StudentChargesBloc>();
    final reload = _ledgerReloader(context);
    // Détail d'un paiement ouvert en popin (spec §15), au-dessus de la page.
    final action = await showFacturationPaymentDetailDialog(
      context,
      intent: FacturationPaymentDetailIntent(
        paymentId: payment.id,
        studentId: intent.studentId,
        academicYearId: intent.academicYearId,
        firstName: intent.firstName,
        lastName: intent.lastName,
        surname: intent.surname,
        levelName: intent.levelName,
        levelGroupName: intent.levelGroupName,
        payerFirstName: payment.payerFirstName,
        payerLastName: payment.payerLastName,
        payerMiddleName: payment.payerMiddleName,
        payerPhoneNumber: payment.payerPhoneNumber,
        amounts: payment.amounts,
        paidAt: payment.paidAt,
        // Garde du reçu : tant que l'encaissement n'est pas remonté, son uuid
        // est inconnu du serveur et la demande de pièce répondrait 404.
        isPendingSync: payment.isPendingSync,
        cashierFullName: payment.cashierFullName,
        isCancelled: payment.isCancelled,
        replacesPaymentId: payment.replacesPaymentId,
        correction: payment.correction,
        cancelledAt: payment.cancelledAt,
        cancelledByName: payment.cancelledByName,
        cancellationReasonCode: payment.cancellationReasonCode,
        cancellationReason: payment.cancellationReason,
      ),
    );
    if (action == null || !context.mounted) return;

    // Le détail se referme d'abord, puis le geste s'ouvre (spec §03) : une
    // modale sur une modale ne laisse plus voir la fiche qu'on corrige.
    if (action == FacturationPaymentDetailAction.cancel) {
      // L'annulation est une modale : on relit à son retour, seulement si le
      // geste a été écrit.
      final written = await runFacturationPaymentCancel(
        context,
        payment: payment,
      );
      if (written) reload();
      return;
    }
    // La correction passe par la page d'encaissement : elle relit la fiche
    // dès l'écriture (cf. `FacturationCreatePaymentIntent.onWritten`).
    await runFacturationPaymentCorrection(
      context,
      detail: intent,
      payment: payment,
      charges: chargesBloc.state.studentCharges,
      onWritten: reload,
    );
  }

  /// Totaux, relevé, paiements et frais : la fiche, sans sa barre.
  Widget _content(AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, available) {
        // Grand écran : on élargit le contenu (1180) pour juxtaposer
        // Paiements | Frais ; en dessous, largeur de lecture conservée (880).
        final wide =
            available.maxWidth >= AppBreakpoints.financeDetailTwoColMin;
        final contentMaxWidth = wide
            ? AppDimensions.detailContentMaxWidth
            : AppDimensions.facturationContentMaxWidth;

        return ContentMaxWidth(
          maxWidth: contentMaxWidth,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxWidth < AppDimensions.detailCompactBreakpoint;
              final twoCol =
                  constraints.maxWidth >= AppBreakpoints.financeDetailTwoColMin;
              final blockSpacing = compact
                  ? AppDimensions.spacingM
                  : AppDimensions.detailSectionSpacing;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BlocBuilder<StudentChargesBloc, StudentChargesState>(
                    buildWhen: (prev, curr) =>
                        prev.status != curr.status ||
                        prev.studentCharges != curr.studentCharges,
                    builder: (context, state) {
                      final hasCharges =
                          state.status == StudentChargesStatus.success &&
                          state.studentCharges.isNotEmpty;
                      final charges = state.studentCharges;

                      // Sommes PAR DEVISE. Un élève peut devoir en
                      // dollars et en francs : additionner les deux
                      // donnerait un chiffre que personne ne peut
                      // vérifier, étiqueté avec la première devise venue.
                      //
                      // Déjà payé & reste COMPOSÉS (miroir serveur +
                      // encaissements de ce poste non remontés), FRONT §5.
                      final totalDue = charges.expectedBag;
                      final alreadyPaid = charges.paidTotalBag;
                      final remaining = charges.remainingBag;

                      // Tuiles de synthèse affichées directement sur la page
                      // (l'identité élève + classe vit déjà dans l'AppBar).
                      return FinanceDetailKpiBand(
                        hasCharges: hasCharges,
                        totalDue: totalDue,
                        alreadyPaid: alreadyPaid,
                        remaining: remaining,
                        exigible: charges.exigibleBagOn(
                          timelinessReference(DateTime.now()),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppDimensions.spacingS),
                  FacturationDetailStatementBar(
                    studentId: intent.studentId,
                    academicYearId: intent.academicYearId,
                  ),
                  SizedBox(height: blockSpacing),
                  // Identité inconnue — lien profond ouvert sans
                  // `extra` : on n'affiche pas un solde sans pouvoir dire
                  // à qui il appartient. Une classe manquante, elle, ne
                  // justifie rien de tel : elle ne sert qu'au sur-titre.
                  if (!intent.hasStudentIdentity)
                    FinanceContextErrorCard(
                      title: l10n.facturationDetailContextErrorTitle,
                      message: l10n.facturationDetailContextErrorMessage,
                      icon: Icons.report_problem_outlined,
                      accent: AppColors.warning,
                      accentSoft: AppColors.warning.withValues(alpha: 0.14),
                      borderColor: AppColors.warning.withValues(alpha: 0.2),
                    )
                  else
                    FacturationDetailDataLoader(
                      intent: intent,
                      child: Builder(
                        builder: (blocContext) {
                          final payments = FacturationDetailPaymentsSection(
                            studentId: intent.studentId,
                            academicYearId: intent.academicYearId,
                            onCreatePaymentRequested: () =>
                                _openCreatePayment(blocContext),
                            onSettleExigibleRequested: () => _openCreatePayment(
                              blocContext,
                              exigibleOnly: true,
                            ),
                            onViewPaymentRequested: (payment) =>
                                _openPaymentDetail(blocContext, payment),
                          );
                          final charges = FacturationDetailChargesSection(
                            studentId: intent.studentId,
                            academicYearId: intent.academicYearId,
                            onViewChargeRequested: (charge) =>
                                _openChargeDetail(blocContext, charge),
                          );

                          // Grand écran : Paiements et Frais côte à côte.
                          if (twoCol) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: payments),
                                SizedBox(width: blockSpacing),
                                Expanded(child: charges),
                              ],
                            );
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              payments,
                              SizedBox(height: blockSpacing),
                              charges,
                            ],
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final appBar = StudentDetailAppBar(
      fullName: _studentFullName(l10n),
      eyebrow: '${l10n.facturationDetailEyebrow} · ${_classLabel(l10n)}',
      firstName: intent.firstName,
      lastName: intent.lastName,
      fallbackRoute: AppRoutesNames.facturations,
      showCloseButton: true,
      studentId: intent.studentId,
      onExit: embedded ? onClose : null,
      trailing: const _BillingBalanceAppBarPill(),
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<PaymentsBloc>(create: (_) => getIt<PaymentsBloc>()),
        BlocProvider<StudentChargesBloc>(
          create: (_) => getIt<StudentChargesBloc>(),
        ),
        // Signal « un cycle de rafraîchissement vient d'aboutir » : c'est lui
        // qui remplace l'attente qu'on faisait subir à chaque lecture. Le
        // loader s'en sert pour relire sans skeleton, la légende de fraîcheur
        // pour se réafficher même quand le grand-livre n'a pas bougé.
        BlocProvider<LedgerRevalidationCubit>(
          create: (_) =>
              getIt<LedgerRevalidationCubit>()..watch(intent.studentId),
        ),
        // Fraîcheur du grand-livre (ADR-002) affichée sous les totaux.
        BlocProvider<LedgerFreshnessCubit>(
          create: (_) => getIt<LedgerFreshnessCubit>(),
        ),
        // Titres de sections écrits par l'école (GF-2), pour coiffer les
        // natures qui portent plusieurs tranches. Lecture locale, sans état
        // d'erreur : un catalogue absent laisse les frais nommés par la nature
        // localisée, ce qu'ils étaient déjà avant que ce cache existe.
        BlocProvider<FeeSectionTitlesCubit>(
          create: (_) => getIt<FeeSectionTitlesCubit>()..load(),
        ),
        // Garde d'éditique : le relevé prend le studentId dans son URL, or un
        // élève saisi hors ligne porte un uuid client que le serveur ignore.
        // Résolu une fois au montage — l'id de l'élève ne change pas ici.
        BlocProvider<EditiqueEligibilityCubit>(
          create: (_) =>
              getIt<EditiqueEligibilityCubit>()
                ..resolveForStudent(intent.studentId),
        ),
      ],
      child: embedded
          ? EmbeddedRecordPane(header: appBar, child: _content(l10n))
          : AppPageBackground(
              selectableText: true,
              appBar: appBar,
              child: _content(l10n),
            ),
    );
  }
}

/// Pastille de solde rendue dans l'AppBar (spec §06).
///
/// Vit dans le sous-arbre du [MultiBlocProvider] de la page, donc le
/// [StudentChargesBloc] est bien accessible depuis l'AppBar.
class _BillingBalanceAppBarPill extends StatelessWidget {
  const _BillingBalanceAppBarPill();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<StudentChargesBloc, StudentChargesState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.studentCharges != curr.studentCharges,
      builder: (context, state) {
        final hasCharges =
            state.status == StudentChargesStatus.success &&
            state.studentCharges.isNotEmpty;
        if (!hasCharges) {
          return const SizedBox.shrink();
        }

        // Solde = somme des restes COMPOSÉS (FRONT §5), PAR DEVISE : le miroir
        // serveur seul ferait réapparaître un poste soldé localement comme dû.
        //
        // `withoutZeros` : une devise entièrement soldée n'a rien à dire dans
        // une pastille d'alerte.
        final remaining = state.studentCharges.remainingBag.withoutZeros;
        final hasBalance = remaining.isNotEmpty;

        // Une pastille est une alerte, pas un relevé : la place d'un seul
        // montant. Au-delà d'une devise, elle dit qu'il reste quelque chose et
        // laisse le détail aux cartes — n'en montrer qu'un des deux serait un
        // mensonge, et les deux ne tiennent pas.
        final sole = remaining.soleEntry;

        return FacturationBalancePill(
          hasBalance: hasBalance,
          label: !hasBalance
              ? l10n.facturationBalanceUpToDatePill
              : sole != null
              ? l10n.facturationBalanceDuePill(MoneyFormat.format(sole))
              : l10n.facturationBalanceDueMultiCurrencyPill,
        );
      },
    );
  }
}
