import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/outbox_author_directory.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart'
    show GeneratedDocumentLocalModel;
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_models.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/payment_draft_guards.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

/// Un versement prêt à écrire : ses lignes, et son reçu provisoire.
class ComposedPayment {
  final PaymentLocalModel payment;
  final List<PaymentAllocationLocalModel> allocations;
  final List<PaymentTenderLocalModel> tenders;
  final GeneratedDocumentLocalModel receipt;

  const ComposedPayment({
    required this.payment,
    required this.allocations,
    required this.tenders,
    required this.receipt,
  });
}

/// Valide un brouillon d'encaissement et compose ses lignes locales — sans rien
/// écrire.
///
/// Partagé par l'encaissement et par la correction d'un versement : le
/// remplaçant EST un encaissement, et il doit passer par les mêmes gardes
/// money-grade. Deux copies de ces gardes finiraient par diverger sur de
/// l'argent.
class PaymentComposer {
  final IdGenerator _idGenerator;
  final CurrentUserContext? _currentUser;
  final OutboxAuthorDirectory? _authorDirectory;
  final DeviceIdentityService? _deviceIdentity;

  /// L'id de la tablette ENREGISTRÉE pour l'école (carnet, FAC-01), `null`
  /// sans enregistrement : c'est lui qui porte les plages du carnet, et sa
  /// génération peut dépasser 0 après un réenregistrement.
  final Future<String?> Function()? _enrolledDeviceId;

  const PaymentComposer({
    required IdGenerator idGenerator,
    CurrentUserContext? currentUser,
    OutboxAuthorDirectory? authorDirectory,
    DeviceIdentityService? deviceIdentity,
    Future<String?> Function()? enrolledDeviceId,
  }) : _idGenerator = idGenerator,
       _currentUser = currentUser,
       _authorDirectory = authorDirectory,
       _deviceIdentity = deviceIdentity,
       _enrolledDeviceId = enrolledDeviceId;

  /// [replacesPaymentId] : le versement que celui-ci remplace, pour un
  /// remplaçant de correction.
  Future<Either<Failure, ComposedPayment>> compose(
    RecordPaymentDraft draft, {
    required int nowMs,
    String? replacesPaymentId,
  }) async {
    final guarded = PaymentDraftGuards.check(draft);
    final refused = guarded.fold<Failure?>((f) => f, (_) => null);
    if (refused != null) return Left(refused);
    final tenderDrafts = guarded.getOrElse(() => const []);
    final mobileMoney = (draft.method ?? '').toUpperCase() == 'MOBILE_MONEY';
    final reference = draft.externalReference?.trim();

    // Caissier et appareil sont résolus AVANT la transaction et STAMPÉS sur
    // la ligne : le ticket provisoire est une projection de `payments`, et il
    // doit pouvoir nommer qui a encaissé des mois plus tard, sur une tablette
    // partagée, alors que l'entrée d'outbox qui portait l'auteur aura été
    // supprimée à l'ACK (RG-012-7/11). Best-effort : une identité indisponible
    // laisse les colonnes vides, jamais un encaissement en échec.
    final cashierUid = _currentUser?.uid;
    final cashier = cashierUid == null
        ? null
        : await _resolveCashier(cashierUid);
    final deviceId = await _resolveDeviceId();
    final paymentId = _idGenerator.newId();

    final payment = PaymentLocalModel(
      id: paymentId,
      clientUuid: paymentId,
      studentId: draft.studentId,
      academicYearId: draft.academicYearId,
      method: draft.method ?? 'CASH',
      paidAt: draft.paidAt,
      payerFirstName: draft.payerFirstName,
      payerLastName: draft.payerLastName,
      payerMiddleName: draft.payerMiddleName,
      payerPhoneNumber: draft.payerPhoneNumber,
      cashierUid: cashierUid,
      cashierFirstName: cashier?.firstName,
      cashierLastName: cashier?.lastName,
      // L'id de la tablette POUR CETTE ÉCOLE, celui que compare le serveur
      // (FAC-11) ; le numéro provisoire garde l'id d'installation.
      deviceId: await _enrolled() ?? _schoolDeviceId(deviceId),
      replacesPaymentId: replacesPaymentId,
      updatedAt: nowMs,
      externalReference: reference == null || reference.isEmpty
          ? null
          : reference,
      // Gardé seulement pour un mobile money, comme le serveur (avenant A4).
      mobileMoneyOperator: mobileMoney ? draft.mobileMoneyOperator?.wire : null,
      payerRelationship: draft.payerRelationship?.wire,
      changeLines: [
        for (final money in draft.changeGiven) PaymentChangeGiven(money),
      ],
    );

    final allocations = draft.allocations
        .map(
          (a) => PaymentAllocationLocalModel(
            id: _idGenerator.newId(),
            clientUuid: _idGenerator.newId(),
            paymentId: paymentId,
            studentChargeId: a.studentChargeId,
            feeTariffId: a.feeTariffId,
            feeCode: a.feeCode,
            studentChargeLabel: a.studentChargeLabel,
            amountInCents: a.amountInCents,
            currency: a.currency,
          ),
        )
        .toList();

    final tenders = [
      for (final tender in tenderDrafts)
        PaymentTenderLocalModel(
          id: _idGenerator.newId(),
          clientUuid: _idGenerator.newId(),
          paymentId: paymentId,
          amountInCents: tender.amountInCents,
          currency: tender.currency,
          rateMicros: tender.rateMicros,
          pivotCurrency: tender.pivotCurrency,
          roundingInCents: tender.roundingInCents,
          rateText: tender.rateText,
        ),
    ];

    final number = provisionalNumber(paymentId, deviceId);
    final receipt = GeneratedDocumentLocalModel(
      id: _idGenerator.newId(),
      docDomain: 'PAYMENT',
      paymentId: paymentId,
      studentId: draft.studentId,
      docType: 'RC',
      number: number,
      provisionalNumber: number,
      createdAt: nowMs,
    );

    return Right(
      ComposedPayment(
        payment: payment,
        allocations: allocations,
        tenders: tenders,
        receipt: receipt,
      ),
    );
  }

  /// Identité affichable du caissier. `null` si l'annuaire ne sait pas répondre
  /// — auquel cas le ticket taira le nom plutôt que d'inventer.
  Future<OutboxAuthorIdentity?> _resolveCashier(String uid) async {
    try {
      return await _authorDirectory?.identityOf(uid);
    } catch (_) {
      return null;
    }
  }

  /// Identifiant d'installation, généré au premier besoin. `null` si le secure
  /// storage est indisponible : l'encaissement prime sur la traçabilité.
  Future<String?> _resolveDeviceId() async {
    try {
      return await _deviceIdentity?.getOrCreateDeviceId();
    } catch (_) {
      return null;
    }
  }

  Future<String?> _enrolled() async {
    try {
      final id = await _enrolledDeviceId?.call();
      return id == null || id.isEmpty ? null : id;
    } catch (_) {
      return null;
    }
  }

  /// L'id d'installation décliné pour l'école courante, en génération 0 —
  /// celle d'une tablette jamais réenregistrée (au-delà, [_enrolled] le
  /// donne) ; l'id brut si l'école est inconnue, `null` sans id du tout.
  String? _schoolDeviceId(String? installId) {
    if (installId == null || installId.isEmpty) return installId;
    final schoolId = _currentUser?.schoolId;
    if (schoolId == null || schoolId.isEmpty) return installId;
    try {
      return DeviceIdentityService.schoolDeviceId(installId, schoolId);
    } catch (_) {
      // Un id d'installation qui ne serait pas un uuid : l'encaissement prime.
      return installId;
    }
  }

  /// `PROV-<idAppareil>-<8 hex du paiement>` (RG-012-10, zone Z3).
  ///
  /// Le segment appareil est OMIS quand l'identifiant n'a pas pu être résolu :
  /// le format dégradé `PROV-<8 hex>` reste celui déjà produit sur le terrain
  /// avant la v19, donc lisible par tout ce qui existe. Deux formats coexistent
  /// délibérément — aucune migration ne réécrit les numéros déjà remis à des
  /// parents sur du papier.
  static String provisionalNumber(String paymentId, String? deviceId) {
    final suffix = paymentId.substring(0, 8).toUpperCase();
    if (deviceId == null || deviceId.isEmpty) return 'PROV-$suffix';
    return 'PROV-${DeviceIdentityService.shorten(deviceId)}-$suffix';
  }
}
