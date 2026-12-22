import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_fee_parts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_guardians_read.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/card/dossier_landmark_parts.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/enrollment_fee_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre repères de la carte (R2, Q8) : Âge, Tuteur principal, Frais de
/// l'année, Pièces jointes. 4 colonnes dès 760, sinon 2 × 2.
class DossierLandmarks extends StatelessWidget {
  final DossierFacts facts;
  final bool twoByTwo;

  const DossierLandmarks({
    super.key,
    required this.facts,
    required this.twoByTwo,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cells = [
      _age(l10n),
      _guardian(l10n),
      _fees(l10n),
      _attachments(l10n),
    ];
    const rule = BorderSide(color: AppColors.stateFocusOnDark);
    Widget cell(int i) => Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        border: Border(
          left: (twoByTwo ? i.isOdd : i > 0) ? rule : BorderSide.none,
          top: twoByTwo && i >= 2 ? rule : BorderSide.none,
        ),
      ),
      child: cells[i],
    );
    final Widget grid = twoByTwo
        ? Column(
            children: [
              for (final row in const [
                [0, 1],
                [2, 3],
              ])
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [for (final i in row) Expanded(child: cell(i))],
                  ),
                ),
            ],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (var i = 0; i < 4; i++) Expanded(child: cell(i))],
            ),
          );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.statePressedOnDark,
        border: Border(top: rule),
      ),
      child: grid,
    );
  }

  Widget _age(AppLocalizations l10n) {
    final s = facts.view.detail.student;
    final age = DossierTexts.ageOn(s.dateOfBirth, facts.today);
    final born = DateTime.tryParse(s.dateOfBirth.trim());
    return DossierLandmark(
      icon: Icons.calendar_today_outlined,
      label: l10n.pdLandmarkAge,
      values: [
        DossierLandmarkValue(age == null ? l10n.pdEmpty : l10n.pdAgeYears(age)),
      ],
      // Sans date (spec v2.2) : « — » et « date de naissance à compléter ».
      sub: born == null
          ? l10n.pdBirthDateToComplete
          : l10n.pdBornOn(DossierTexts.genderKey(s.gender), born),
    );
  }

  Widget _guardian(AppLocalizations l10n) {
    final p = facts.primaryGuardian;
    if (p == null) {
      return DossierLandmark(
        icon: Icons.person_add_alt_outlined,
        label: l10n.pdLandmarkGuardian,
        values: [
          DossierLandmarkValue(l10n.pdGuardianNone, color: AppColors.orDoux),
        ],
        sub: l10n.pdGuardianNoneHint,
      );
    }
    final phone = DossierFacts.callablePhonesOf(p).first;
    final name = DossierTexts.parentName(p);
    return DossierLandmark(
      icon: Icons.call_outlined,
      label: l10n.pdLandmarkGuardian,
      values: [DossierLandmarkValue(name)],
      trailing: DossierCallSquare(phone: phone, name: name),
      sub: '${dossierRelation(l10n, p)} · ${DossierFacts.displayPhone(phone)}',
    );
  }

  Widget _fees(AppLocalizations l10n) {
    final fees = facts.view.fees;
    if (!fees.available || fees.totals.isEmpty) {
      return DossierLandmark(
        icon: Icons.payments_outlined,
        label: l10n.pdLandmarkFees,
        values: [DossierLandmarkValue(l10n.pdEmpty)],
        sub: l10n.pdFeesUnavailable,
      );
    }
    return DossierLandmark(
      icon: Icons.payments_outlined,
      label: l10n.pdLandmarkFees,
      values: [
        for (final t in fees.totals)
          t.remainingCents > 0
              ? DossierLandmarkValue(
                  l10n.pdFeesDue(
                    DossierTexts.money(t.remainingCents, t.currency),
                  ),
                  color: AppColors.feeStatusDueOnDark,
                )
              : DossierLandmarkValue(
                  l10n.pdFeesUpToDate,
                  color: AppColors.feeStatusPaidOnDark,
                ),
      ],
      extra: [
        for (final t in fees.totals) ...[
          const SizedBox(height: AppSpacing.xs),
          DossierBar(
            ratio: t.percent / 100,
            fill: AppColors.orDoux,
            track: AppColors.stateFocusOnDark,
            height: PdDim.landmarkBar,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(_feesSub(l10n, fees, t), style: dossierLandmarkSub),
        ],
      ],
    );
  }

  /// « 360 $ payés sur 1 040 $ » ; rien encore payé (élève tout juste
  /// inscrit, Q16) : « 75 $ à payer à l'inscription », lu sur le compte.
  static String _feesSub(
    AppLocalizations l10n,
    DossierFees fees,
    DossierFeeTotal t,
  ) {
    if (t.paidCents == 0) {
      final atEnrollment = fees.lines
          .where(
            (l) =>
                l.currency == t.currency &&
                EnrollmentFeeSummary.isEnrollmentFee(l.feeCode),
          )
          .fold<int>(0, (sum, l) => sum + l.remainingCents);
      if (atEnrollment > 0) {
        return l10n.pdFeesDueAtEnrollment(
          DossierTexts.money(atEnrollment, t.currency),
        );
      }
    }
    return l10n.pdFeesPaidOf(
      DossierTexts.money(t.paidCents, t.currency),
      DossierTexts.money(t.expectedCents, t.currency),
    );
  }

  /// Q19 : les pièces attendues comptées comme l'assistant — l'acte, plus
  /// un bulletin par classe passée (aucun pour une première scolarisation).
  Widget _attachments(AppLocalizations l10n) {
    final reportCards = facts.view.reportCardsExpected;
    final total = 1 + reportCards;
    final received =
        (facts.birthCertificateReceived ? 1 : 0) +
        (reportCards > 0
            ? facts.view.reportCardsFilled.clamp(0, reportCards)
            : 0);
    final toBring = total - received;
    return DossierLandmark(
      icon: Icons.attach_file_rounded,
      label: l10n.pdLandmarkAttachments,
      values: [DossierLandmarkValue(l10n.pdAttachOfTotal(received, total))],
      sub: toBring > 0
          ? l10n.pdAttachToBring(toBring)
          : l10n.pdAttachAllProvided,
    );
  }
}
