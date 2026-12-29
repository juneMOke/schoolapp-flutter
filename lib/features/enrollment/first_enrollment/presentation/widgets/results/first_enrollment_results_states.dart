import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/primary_button.dart';
import 'package:school_app_flutter/core/components/buttons/secondary_button.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_chips.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Premier chargement : six lignes fantômes, « Recherche… » (§5).
class FirstEnrollmentLoading extends StatelessWidget {
  const FirstEnrollmentLoading({super.key});

  @override
  Widget build(BuildContext context) => EteeloListSkeleton(
    rowCount: 6,
    semanticsLabel: AppLocalizations.of(context)!.feSearching,
  );
}

/// « Aucun élève inscrit pour l'instant » + « Nouvelle inscription ».
class FirstEnrollmentEmpty extends StatelessWidget {
  final VoidCallback? onNewEnrollment;

  const FirstEnrollmentEmpty({super.key, required this.onNewEnrollment});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final create = onNewEnrollment;
    return EteeloEmptyResult(
      label: l10n.feEmptyTitle,
      description: l10n.feEmptyBody,
      medallionIcon: Icons.person_add_alt_1_outlined,
      fullWidthCard: true,
      primaryAction: create == null
          ? null
          : PrimaryButton(
              label: l10n.feNewEnrollment,
              icon: Icons.person_add_alt_1_outlined,
              onPressed: create,
              fullWidth: false,
            ),
    );
  }
}

/// « Aucun élève ne correspond » : avec un nom ou un matricule saisi,
/// « Inscrire cet élève » (pré-rempli, A10) ; sinon « Effacer les critères ».
class FirstEnrollmentNoMatch extends StatelessWidget {
  final FirstEnrollmentQuery query;
  final ValueChanged<FirstEnrollmentQuery> onQuery;
  final VoidCallback? onEnrollThis;

  const FirstEnrollmentNoMatch({
    super.key,
    required this.query,
    required this.onQuery,
    required this.onEnrollThis,
  });

  bool get _identity =>
      query.lastName.isNotEmpty ||
      query.surname.isNotEmpty ||
      query.firstName.isNotEmpty ||
      query.matricule.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final enroll = onEnrollThis;
    final clear = SecondaryButton(
      label: l10n.feClearCriteria,
      icon: Icons.filter_alt_off_outlined,
      onPressed: () => onQuery(clearedQuery(query)),
      fullWidth: false,
    );
    return EteeloEmptyResult(
      label: l10n.feNoMatchTitle,
      description: _identity
          ? l10n.feNoMatchBodyIdentity
          : l10n.feNoMatchBodyOther,
      fullWidthCard: true,
      primaryAction: _identity && enroll != null
          ? PrimaryButton(
              label: l10n.feEnrollThis,
              icon: Icons.person_add_alt_1_outlined,
              onPressed: enroll,
              fullWidth: false,
            )
          : clear,
      secondaryAction: _identity && enroll != null ? clear : null,
    );
  }
}
