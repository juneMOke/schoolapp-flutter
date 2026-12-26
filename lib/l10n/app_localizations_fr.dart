// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get hello => 'Bonjour';

  @override
  String get login => 'Connexion';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get pleaseEnterPassword => 'Veuillez entrer votre mot de passe';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit comporter au moins 6 caractères';

  @override
  String get pleaseEnterEmail => 'Veuillez entrer votre email';

  @override
  String get pleaseEnterValidEmail => 'Veuillez entrer un email valide';

  @override
  String get loginEyebrow => 'Espace direction';

  @override
  String get loginSubtitle => 'Accédez au tableau de bord de votre école.';

  @override
  String get loginEmailLabel => 'Adresse e-mail';

  @override
  String get loginSubmitting => 'Connexion…';

  @override
  String get loginSignature => 'eteyelo · l\'école en lingala';

  @override
  String get loginBrandTitle => 'L\'école congolaise reliée au numérique.';

  @override
  String get loginBrandTitleCondensed => 'L\'école reliée au numérique.';

  @override
  String get loginBrandTitleHighlight => 'numérique';

  @override
  String get loginBrandSubtitle =>
      'Inscriptions, finances, classes et présences — une seule application, sur tout écran.';

  @override
  String get loginEmailRequired => 'L\'adresse e-mail est requise.';

  @override
  String get loginEmailInvalid => 'Format d\'e-mail invalide.';

  @override
  String get loginPasswordRequired => 'Le mot de passe est requis.';

  @override
  String get loginErrorInvalidCredentials =>
      'E-mail ou mot de passe incorrect. Vérifiez vos identifiants et réessayez.';

  @override
  String get loginErrorNetwork => 'Pas de connexion. Vérifiez votre réseau.';

  @override
  String get loginErrorAccountDisabled =>
      'Compte désactivé. Contactez l\'administrateur de votre école.';

  @override
  String get loginErrorServer => 'Erreur serveur. Réessayez dans un instant.';

  @override
  String loginErrorRateLimited(int seconds) {
    return 'Trop de tentatives. Réessayez dans $seconds s';
  }

  @override
  String get loginContactAdmin => 'Contacter l\'administrateur';

  @override
  String get loginErrorOfflineFirstLogin =>
      'Pas de connexion, et ce compte ne s\'est jamais connecté sur cette tablette. Une première connexion en ligne est nécessaire.';

  @override
  String get loginErrorOfflineWindowExpired =>
      'Période de travail hors-ligne expirée. Reconnectez-vous en ligne dès que le réseau revient.';

  @override
  String get showPassword => 'Afficher';

  @override
  String get hidePassword => 'Masquer';

  @override
  String get schoolApp => 'ETEELO CONNECT';

  @override
  String browserTabTitle(String page) {
    return '$page · ETEELO CONNECT';
  }

  @override
  String get splashBrandPrimary => 'ETEELO';

  @override
  String get splashBrandSecondary => 'CONNECT';

  @override
  String get splashTagline => 'Simplifier la gestion de votre école';

  @override
  String get splashSemanticsLabel => 'ETEELO CONNECT — écran de démarrage';

  @override
  String get schoolLogoSemanticsLabel => 'Logo de l\'école';

  @override
  String get sessionOfflineBanner => 'Session hors-ligne — vérifiée localement';

  @override
  String get sessionWarningBanner =>
      'Session à rafraîchir — reconnectez-vous bientôt';

  @override
  String get sessionReadOnlyBanner =>
      'Lecture seule — reconnexion en ligne requise';

  @override
  String get splashErrorTitle => 'Connexion impossible';

  @override
  String get splashErrorMessage =>
      'Impossible de charger les données de l\'application. Vérifiez votre connexion, puis réessayez.';

  @override
  String get webOfflineTitle => 'Connexion requise';

  @override
  String get webOfflineMessage =>
      'La version web fonctionne uniquement en ligne. Vérifiez votre connexion : l\'application reprendra d\'elle-même dès son retour.';

  @override
  String get splashErrorRetry => 'Réessayer';

  @override
  String get accueilUnknownRightsTitle => 'Droits non connus';

  @override
  String get accueilUnknownRightsMessage =>
      'Vos droits ne sont pas encore connus sur cet appareil. Reconnectez-vous en ligne pour les récupérer.';

  @override
  String get accueilNoAccessTitle => 'Aucun module accessible';

  @override
  String get accueilNoAccessMessage =>
      'Votre compte ne donne accès à aucun module. Contactez l\'administrateur de votre école pour qu\'il ajuste vos droits.';

  @override
  String get accueilNoAccessOfflineMessage =>
      'Votre session a été ouverte hors ligne et aucun droit n\'est connu pour ce compte. Reconnectez-vous en ligne dès que le réseau est disponible.';

  @override
  String get splashForbiddenTitle => 'Accès non autorisé';

  @override
  String get splashForbiddenMessage =>
      'Votre compte ne dispose pas des droits nécessaires pour ouvrir l\'application. Contactez l\'administrateur de votre école.';

  @override
  String get splashNotProvisionedTitle => 'École pas encore paramétrée';

  @override
  String get splashNotProvisionedMessage =>
      'Cette école n\'a pas encore d\'année scolaire ouverte. La configuration déclare l\'année, les classes et les frais, puis met l\'établissement en service.';

  @override
  String get splashNotProvisionedAction => 'Configurer l\'école';

  @override
  String get splashNotProvisionedWaitMessage =>
      'Cette école n\'a pas encore d\'année scolaire ouverte. Seule la direction peut la configurer — rapprochez-vous d\'elle avant de réessayer.';

  @override
  String get configurationTitle => 'Configuration';

  @override
  String get configurationSubtitle => 'Mise en service de l\'école';

  @override
  String configurationStepCounter(int current, int total) {
    return 'Étape $current / $total';
  }

  @override
  String get configurationExitTooltip => 'Quitter la configuration';

  @override
  String get configurationStepSchool => 'École';

  @override
  String get configurationStepAcademicYear => 'Année';

  @override
  String get configurationStepStructure => 'Structure';

  @override
  String get configurationStepFees => 'Frais';

  @override
  String get configurationStepActivation => 'Activation';

  @override
  String configurationStepSemantics(int current, int total, String title) {
    return 'Étape $current sur $total, $title';
  }

  @override
  String get configurationBack => 'Retour';

  @override
  String get configurationSave => 'Enregistrer';

  @override
  String get configurationContinue => 'Continuer';

  @override
  String get configurationSaving => 'Enregistrement…';

  @override
  String get configurationSaved => 'Enregistré';

  @override
  String get configurationDraftSaved => 'Brouillon enregistré';

  @override
  String get configurationSaveBarDefaultHint =>
      'Complétez les champs obligatoires pour continuer';

  @override
  String get configurationSchoolSectionTitle => 'Identité de l\'école';

  @override
  String get configurationSchoolSectionSubtitle =>
      'Ces informations apparaissent sur les attestations, reçus et bulletins.';

  @override
  String get configurationSchoolName => 'Dénomination de l\'école';

  @override
  String get configurationSchoolCountry => 'Pays';

  @override
  String get configurationSchoolCity => 'Ville';

  @override
  String get configurationSchoolDistrict => 'District';

  @override
  String get configurationSchoolMunicipality => 'Commune';

  @override
  String get configurationSchoolMunicipalityPlaceholder => 'District d\'abord';

  @override
  String get configurationSchoolAddress => 'Adresse';

  @override
  String get configurationSchoolPhone => 'Téléphone de l\'école';

  @override
  String get configurationSchoolTillPhone => 'Téléphone de la caisse';

  @override
  String get configurationSchoolTicketCopies => 'Exemplaires par ticket';

  @override
  String get configurationSchoolTicketCopiesHelper =>
      'Nombre proposé d\'office à l\'impression d\'un ticket de perception ou de vente. Le caissier peut l\'ajuster à chaque ticket.';

  @override
  String configurationSchoolTicketCopiesDefault(int count) {
    return '$count (par défaut)';
  }

  @override
  String get configurationSchoolEmail => 'E-mail de l\'école';

  @override
  String configurationSchoolMissingHint(String fields) {
    return 'À compléter : $fields';
  }

  @override
  String get configurationSchoolReadOnlyNote =>
      'Pays et ville sont fixés : l\'application est déployée à Kinshasa.';

  @override
  String get configurationYearSectionTitle => 'Année académique';

  @override
  String get configurationYearSectionSubtitle =>
      'Une première année est proposée d\'après la date du jour — ajustez les dates si besoin.';

  @override
  String get configurationYearProposed => 'Proposée automatiquement';

  @override
  String get configurationYearEdited => 'Modifiée';

  @override
  String get configurationYearRestore => 'Rétablir la proposition';

  @override
  String get configurationYearStart => 'Début des cours';

  @override
  String get configurationYearEnd => 'Fin de l\'année';

  @override
  String get configurationYearDuration => 'Durée';

  @override
  String configurationYearDurationValue(int months) {
    return '≈ $months mois';
  }

  @override
  String get configurationYearRangeError => 'La fin doit suivre le début';

  @override
  String get configurationYearPeriodsNote =>
      'Le découpage en périodes (trimestres, semestres) se règle plus tard, dans Résultats.';

  @override
  String get configurationStructureTitle => 'Cycles, niveaux et classes';

  @override
  String configurationTotalCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cycles',
      one: 'cycle',
    );
    return '$_temp0';
  }

  @override
  String configurationTotalLevels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'niveaux',
      one: 'niveau',
    );
    return '$_temp0';
  }

  @override
  String configurationTotalClassrooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'classes',
      one: 'classe',
    );
    return '$_temp0';
  }

  @override
  String configurationTotalCourses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cours',
      one: 'cours',
    );
    return '$_temp0';
  }

  @override
  String get configurationCycleClassroomsPerLevel => 'Classes par niveau';

  @override
  String get configurationCycleNotOffered => 'Non proposé';

  @override
  String configurationCycleSummary(int open, int total, int classrooms) {
    String _temp0 = intl.Intl.pluralLogic(
      classrooms,
      locale: localeName,
      other: '$classrooms classes',
      one: '$classrooms classe',
    );
    return '$open / $total · $_temp0';
  }

  @override
  String get configurationLevelNotOffered => 'Niveau non proposé cette année';

  @override
  String get configurationLevelNoGrid =>
      'Aucun barème officiel — ces classes n\'auront aucun cours.';

  @override
  String configurationSectionsServed(String level) {
    return 'Barèmes servis sur $level';
  }

  @override
  String configurationSectionCourses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours',
      one: '$count cours',
    );
    return '$_temp0';
  }

  @override
  String configurationStructureHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes seront créées pour l\'année',
      one: '$count classe sera créée pour l\'année',
    );
    return '$_temp0';
  }

  @override
  String get configurationStructureEmptyHint => 'Cochez au moins un niveau';

  @override
  String get configurationStructureEmptyTitle => 'Aucun niveau retenu';

  @override
  String get configurationStructureEmptyMessage =>
      'Une école a besoin d\'au moins une classe pour ouvrir les inscriptions. Rétablissez la proposition par défaut ou cochez les niveaux que vous ouvrez.';

  @override
  String get configurationStructureRestore => 'Rétablir la proposition';

  @override
  String get configurationFeesTitle => 'Frais scolaires';

  @override
  String get configurationFeeNew => 'Nouveau frais';

  @override
  String get configurationFeeFormTitle => 'Nouveau frais';

  @override
  String get configurationFeeFormEditTitle => 'Modifier le frais';

  @override
  String get configurationFeeType => 'Type de frais';

  @override
  String configurationFeeTypeOthers(int count) {
    return 'Autres types ($count)';
  }

  @override
  String get configurationFeeLabel => 'Libellé affiché aux parents';

  @override
  String get configurationFeeAmount => 'Montant';

  @override
  String get configurationFeeCurrency => 'Devise';

  @override
  String get configurationFeeDueAt => 'Échéance';

  @override
  String get configurationFeeScope => 'Assiette';

  @override
  String get configurationFeeScopeAll => 'Tous les niveaux ouverts';

  @override
  String get configurationFeeScopeSome => 'Certains niveaux';

  @override
  String configurationFeeScopeAllHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count niveaux ouverts',
      one: '$count niveau ouvert',
    );
    return 'S\'appliquera aux $_temp0';
  }

  @override
  String configurationFeeScopeCount(int selected, int total) {
    return '$selected / $total sélectionnés';
  }

  @override
  String get configurationFeeScopeWholeCycle => 'Tout le cycle';

  @override
  String get configurationFeeAdd => 'Ajouter le frais';

  @override
  String get configurationFeeUpdate => 'Mettre à jour';

  @override
  String get configurationFeeCancel => 'Annuler';

  @override
  String configurationFeeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frais définis',
      one: '$count frais défini',
      zero: 'Aucun frais défini',
    );
    return '$_temp0';
  }

  @override
  String configurationFeeCatalogTotal(String total) {
    return 'Total catalogue : $total';
  }

  @override
  String get configurationFeePerStudent => 'par élève';

  @override
  String configurationFeeLevelsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count niveaux',
      one: '$count niveau',
    );
    return '$_temp0';
  }

  @override
  String configurationFeeDueLabel(String date) {
    return 'échéance $date';
  }

  @override
  String configurationFeeDeleted(String label) {
    return 'Frais « $label » supprimé';
  }

  @override
  String get configurationFeeEdit => 'Modifier le frais';

  @override
  String get configurationFeeDelete => 'Supprimer le frais';

  @override
  String configurationFeeSaved(String label) {
    return 'Frais « $label » enregistré';
  }

  @override
  String get configurationFeesEmptyTitle => 'Aucun frais pour l\'instant';

  @override
  String get configurationFeesEmptyMessage =>
      'Ajoutez au moins un frais — inscription, minerval, cantine — pour que la facturation puisse générer les notes de perception.';

  @override
  String get configurationFeesEmptyAction => 'Créer le premier frais';

  @override
  String get configurationFeesEmptyHint =>
      'Ajoutez au moins un frais pour continuer';

  @override
  String get configurationFeesDraftHint =>
      'Terminez le frais en cours d\'édition';

  @override
  String configurationFeesValidHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frais seront rattachés aux niveaux ouverts',
      one: '$count frais sera rattaché aux niveaux ouverts',
    );
    return '$_temp0';
  }

  @override
  String get configurationSummaryTitle => 'Récapitulatif';

  @override
  String get configurationSummaryEdit => 'Modifier';

  @override
  String get configurationSummarySchool => 'École';

  @override
  String get configurationSummaryYear => 'Année académique';

  @override
  String configurationSummaryStructure(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '$count classe',
    );
    return 'Structure · $_temp0';
  }

  @override
  String get configurationSummaryFees => 'Frais scolaires';

  @override
  String get configurationSummaryMissing => 'à renseigner';

  @override
  String configurationSummaryCycleLine(int levels, int classrooms) {
    String _temp0 = intl.Intl.pluralLogic(
      levels,
      locale: localeName,
      other: '$levels niveaux',
      one: '$levels niveau',
    );
    String _temp1 = intl.Intl.pluralLogic(
      classrooms,
      locale: localeName,
      other: '$classrooms classes',
      one: '$classrooms classe',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get configurationSummaryNoGrid => 'aucun barème';

  @override
  String get configurationCheckSchool => 'Identité de l\'école complète';

  @override
  String get configurationCheckYear => 'Année académique datée';

  @override
  String configurationCheckClassrooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes prêtes à ouvrir',
      one: '$count classe prête à ouvrir',
      zero: 'Aucune classe à ouvrir',
    );
    return '$_temp0';
  }

  @override
  String configurationCheckFees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frais rattachés aux niveaux',
      one: '$count frais rattaché aux niveaux',
      zero: 'Aucun frais rattaché aux niveaux',
    );
    return '$_temp0';
  }

  @override
  String get configurationActivate => 'Activer l\'école';

  @override
  String get configurationActivating => 'Activation…';

  @override
  String get configurationActivateBlocked =>
      'Complétez les points en ambre pour activer.';

  @override
  String get configurationActivateFailed =>
      'L\'activation a échoué — réessayez.';

  @override
  String configurationActivatedTitle(String school) {
    return '$school est en service';
  }

  @override
  String configurationActivatedMessage(String year, int classrooms, int fees) {
    String _temp0 = intl.Intl.pluralLogic(
      classrooms,
      locale: localeName,
      other: '$classrooms classes',
      one: '$classrooms classe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fees,
      locale: localeName,
      other: '$fees frais',
      one: '$fees frais',
    );
    return 'L\'année $year est ouverte avec $_temp0 et $_temp1. Vous pouvez inscrire vos premiers élèves.';
  }

  @override
  String get configurationGoHome => 'Aller à l\'accueil';

  @override
  String get configurationReviewSetup => 'Revoir la configuration';

  @override
  String get configurationWarningsTitle => 'À savoir avant d\'activer';

  @override
  String get menuConfiguration => 'Configuration';

  @override
  String get subMenuConfigurationSchool => 'Paramètres de l\'école';

  @override
  String get configurationSettingsTitle => 'Configuration de l\'école';

  @override
  String configurationSettingsInService(String school) {
    return '$school · en service';
  }

  @override
  String configurationSettingsSummary(String year, int classrooms, int levels) {
    String _temp0 = intl.Intl.pluralLogic(
      classrooms,
      locale: localeName,
      other: '$classrooms classes',
      one: '$classrooms classe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      levels,
      locale: localeName,
      other: '$levels niveaux',
      one: '$levels niveau',
    );
    return 'Année $year · $_temp0 · $_temp1';
  }

  @override
  String get configurationSettingsNextYear => 'Préparer l\'année suivante';

  @override
  String get configurationSettingsNextYearTooltip =>
      'Indisponible pour l\'instant : l\'assistant ne peut pas être rejoué, le serveur refuserait une année déjà ouverte. Un geste dédié reste à livrer.';

  @override
  String get configurationSettingsTabIdentity => 'Identité de l\'école';

  @override
  String get configurationSettingsTabStructure => 'Cycles, niveaux et classes';

  @override
  String get configurationSettingsTabFees => 'Frais scolaires';

  @override
  String get configurationSettingsReadOnly => 'lecture';

  @override
  String get configurationSettingsStructureReadOnlyNote =>
      'La structure ne se modifie plus après la mise en service. Le serveur ne sait pas encore refuser proprement la suppression d\'un niveau peuplé : la câbler ici risquerait de casser des inscriptions en cours.';

  @override
  String get configurationSettingsSaved => 'Modifications enregistrées';

  @override
  String get configurationSettingsSave => 'Enregistrer';

  @override
  String get configurationSettingsNoYear => 'Aucune année ouverte';

  @override
  String configurationSettingsTariffsForLevel(String level) {
    return 'Tarifs de $level';
  }

  @override
  String get configurationSettingsTariffOne =>
      'Ici, un tarif porte un seul niveau : chaque ligne se modifie séparément.';

  @override
  String get configurationSectionsTitle => 'Sections de frais';

  @override
  String get configurationSectionsSubtitle =>
      'Le nom que votre école donne à chaque nature. Tous les tarifs d\'une même nature s\'affichent sous ce titre.';

  @override
  String get configurationSectionsSave => 'Enregistrer les sections';

  @override
  String get configurationSectionsSaved => 'Sections enregistrées';

  @override
  String get configurationSectionsHiddenHint =>
      'Masquée : plus proposée à la saisie, mais toujours comptée dans les statistiques.';

  @override
  String get configurationSectionsLabelRequired =>
      'Chaque section doit porter un nom.';

  @override
  String get configurationSectionsReorderHint =>
      'Glissez une section pour la remonter ; l\'ordre est celui du sélecteur de tarifs.';

  @override
  String get configurationTariffAdd => 'Ajouter un tarif';

  @override
  String get configurationTariffEdit => 'Modifier le tarif';

  @override
  String get configurationTariffNew => 'Nouveau tarif';

  @override
  String get configurationTariffDelete => 'Supprimer le tarif';

  @override
  String configurationTariffDeleteConfirm(String label) {
    return 'Supprimer « $label » ? Les créances déjà générées ne sont pas touchées.';
  }

  @override
  String get configurationTariffSaved => 'Tarif enregistré';

  @override
  String get configurationTariffDeleted => 'Tarif supprimé';

  @override
  String get configurationTariffNone => 'Aucun tarif sur ce niveau';

  @override
  String get configurationFeeTypesUnavailableTitle =>
      'Types de frais indisponibles';

  @override
  String get configurationFeeTypesUnavailableMessage =>
      'Le référentiel des types de frais n\'a pas été chargé. Rechargez-le pour saisir les frais de l\'école.';

  @override
  String get configurationLoadingA11yLabel =>
      'Chargement des données de l\'étape';

  @override
  String get configurationErrorNetworkTitle => 'Connexion perdue';

  @override
  String get configurationErrorNetworkMessage =>
      'La configuration n\'a pas été envoyée. Vérifiez votre connexion, puis réessayez.';

  @override
  String get configurationErrorSessionTitle => 'Votre session a expiré';

  @override
  String get configurationErrorSessionMessage =>
      'Reconnectez-vous pour reprendre là où vous en étiez. Votre saisie est conservée.';

  @override
  String get configurationErrorForbiddenTitle => 'Accès refusé';

  @override
  String get configurationErrorForbiddenMessage =>
      'Seul le promoteur peut configurer l\'école. Contactez l\'administrateur de votre établissement.';

  @override
  String get configurationErrorServerTitle =>
      'Le serveur n\'a pas pu enregistrer';

  @override
  String get configurationErrorServerMessage =>
      'Une panne est survenue. Réessayez, et citez le code ci-dessous au support si elle persiste.';

  @override
  String get configurationErrorRateTitle => 'Trop de demandes';

  @override
  String get configurationErrorRateMessage =>
      'Le serveur demande une pause. Patientez quelques instants avant de reprendre.';

  @override
  String get configurationErrorYearExistsTitle =>
      'Cette année scolaire existe déjà';

  @override
  String get configurationErrorYearExistsMessage =>
      'Le paramétrage est un geste d\'amorçage : il n\'ajoute pas une année à une école qui en a déjà une. Reprenez à l\'étape de l\'année pour en déclarer une autre.';

  @override
  String get configurationErrorYearExistsAction => 'Revenir à l\'année';

  @override
  String get configurationErrorRetry => 'Réessayer';

  @override
  String get configurationErrorSignIn => 'Se reconnecter';

  @override
  String get configurationErrorContact => 'Contacter l\'administrateur';

  @override
  String get configurationErrorIncident => 'Code incident';

  @override
  String get configurationErrorReloadCatalog => 'Recharger le référentiel';

  @override
  String splashVersion(String version, String build) {
    return 'v$version (build $build)';
  }

  @override
  String get logout => 'Déconnexion';

  @override
  String welcome(String name) {
    return 'Bienvenue$name !';
  }

  @override
  String get signInToContinue => 'Connectez-vous pour continuer';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordTitle => 'Mot de passe oublié';

  @override
  String get receiveOtp => 'Recevoir un code OTP';

  @override
  String get enterEmailToReceiveOtp =>
      'Saisissez votre email pour recevoir un code de vérification.';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get otpValidation => 'Validation OTP';

  @override
  String get enterSixDigitCode => 'Entrez le code à 6 chiffres';

  @override
  String codeSentTo(String email) {
    return 'Code envoyé à $email';
  }

  @override
  String get otpCodeLabel => 'Code OTP';

  @override
  String get validateCode => 'Valider le code';

  @override
  String get otpMustBeSixDigits => 'Le code OTP doit contenir 6 chiffres';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get chooseNewPassword => 'Choisissez un nouveau mot de passe';

  @override
  String account(String email) {
    return 'Compte: $email';
  }

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get validateAndLogin => 'Valider et se connecter';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get pleaseConfirmPassword => 'Veuillez confirmer votre mot de passe';

  @override
  String get resetEyebrow => 'Réinitialisation';

  @override
  String get resetBrandTitle => 'Récupération d\'accès en toute sécurité.';

  @override
  String get resetBrandTitleCondensed => 'Récupération d\'accès.';

  @override
  String get resetBrandTitleHighlight => 'd\'accès';

  @override
  String get resetBrandSubtitle =>
      'Réinitialisez votre mot de passe en toute sécurité.';

  @override
  String resetStepIndicator(int step, int total, String label) {
    return 'Étape $step sur $total · $label';
  }

  @override
  String get resetStepLabelEmail => 'E-mail';

  @override
  String get resetStepLabelCode => 'Code';

  @override
  String get resetStepLabelPassword => 'Nouveau mot de passe';

  @override
  String get resetBackToLogin => 'Retour';

  @override
  String get menuInscriptions => 'Inscriptions';

  @override
  String get menuFinances => 'Finances';

  @override
  String get menuClasses => 'Classes';

  @override
  String get menuDisciplines => 'Disciplines';

  @override
  String get subMenuDashboard => 'Tableau de bord';

  @override
  String get subMenuPreRegistrations => 'Pré-inscriptions';

  @override
  String get subMenuReRegistrations => 'Réinscriptions';

  @override
  String get subMenuFirstRegistration => 'Première inscription';

  @override
  String get subMenuBilling => 'Comptes élèves';

  @override
  String get menuRecouvrement => 'Recouvrement';

  @override
  String get subMenuFeeControl => 'Contrôle par frais';

  @override
  String get menuBoutique => 'Boutique';

  @override
  String get subMenuBoutiqueTill => 'Caisse';

  @override
  String get subMenuOrganization => 'Composition\ndes classes';

  @override
  String get classesOrganisationHeroTitle => 'Composition des classes';

  @override
  String get classesOrganisationHeroSubtitle =>
      'Repartissez les élèves d\'un niveau en sous-classes (ex. 1ere année A, 1ere année B, 1ere année C) et visualisez la liste des élèves par sous-classe.';

  @override
  String get classesOrganisationSearchTitle =>
      'Sélection du niveau à organiser';

  @override
  String classesOrganisationHeaderEyebrow(String schoolYear) {
    return 'Composition des classes · Année $schoolYear';
  }

  @override
  String get classesOrganisationLevelPlaceholder =>
      'Choisissez d\'abord un cycle';

  @override
  String get classesOrganisationSearchHint =>
      'Sélectionnez le cycle et le niveau à organiser, puis lancez la recherche pour afficher la répartition actuelle ou préparer la distribution en sous-classes.';

  @override
  String get classesOrganisationClassroomFieldLabel => 'Sous-classe';

  @override
  String get classesOrganisationDistributionLabel => 'Critère de répartition';

  @override
  String get classesOrganisationDistributionByGender => 'Répartition par genre';

  @override
  String get classesOrganisationDistributionByPercentage =>
      'Répartition par moyenne';

  @override
  String get classesOrganisationDistributeByGenderAction =>
      'Lancer la répartition par genre';

  @override
  String get classesOrganisationDistributeOfflineHint =>
      'Vous semblez hors-ligne. Une connexion est nécessaire pour lancer la répartition.';

  @override
  String get classesOrganisationDistributeLoadErrorHint =>
      'Impossible de calculer l\'effectif à répartir pour le moment. Réessayez plus tard.';

  @override
  String get classesDistributionResultEyebrow => 'Répartition par genre';

  @override
  String get classesDistributionProcessingTitle => 'Répartition en cours…';

  @override
  String get classesDistributionSuccessTitle => 'Répartition réussie';

  @override
  String get classesDistributionSuccessSubtitle =>
      'Les élèves ont été répartis de façon équilibrée par genre.';

  @override
  String get classesDistributionRecapTitle => 'Effectif par classe';

  @override
  String classesDistributionClassHeadcount(int count) {
    return '$count élèves';
  }

  @override
  String get classesDistributionErrorTitle => 'Échec de la répartition';

  @override
  String get classesDistributionErrorMessage =>
      'Les classes sont restées intactes. Vous pouvez réessayer.';

  @override
  String get classesDistributionRetry => 'Réessayer';

  @override
  String get classesDistributionClose => 'Fermer';

  @override
  String get classesDistributionKpiHeadcount => 'Effectif';

  @override
  String get classesDistributionKpiClasses => 'Classes';

  @override
  String get classesDistributionKpiBoys => 'Garçons';

  @override
  String get classesDistributionKpiGirls => 'Filles';

  @override
  String get classesDistributionViewGrid => 'Grille';

  @override
  String get classesDistributionViewList => 'Liste';

  @override
  String classesDistributionClassLabel(String code) {
    return 'Classe $code';
  }

  @override
  String classesDistributionClassCapacity(int count, int capacity) {
    return '$count élèves · capacité $capacity';
  }

  @override
  String get classesDistributionCapacityFull => 'complet';

  @override
  String get classesOrganisationDistributionSuccess =>
      'Répartition terminée avec succès.';

  @override
  String get classesOrganisationSplitInfo =>
      'Mode sous-classes actif : affichage par sous-classe avec effectifs et statistiques.';

  @override
  String get classesOrganisationNonSplitInfo =>
      'Mode classe unique actif : liste des élèves du niveau sélectionné.';

  @override
  String get classesOrganisationLoadingTitle => 'Chargement des classes…';

  @override
  String get classesOrganisationEmptyTitle => 'Aucun élève à répartir';

  @override
  String get classesOrganisationEmptyInvite =>
      'Inscrivez des élèves dans ce niveau pour lancer la répartition.';

  @override
  String get classesOrganisationOverviewErrorTitle => 'Chargement impossible';

  @override
  String get classesOrganisationTransferDialogTitle => 'Transférer l\'élève';

  @override
  String get classesReassignCurrentClassState => 'Classe actuelle';

  @override
  String get classesReassignUnassignedState => 'Non réparti';

  @override
  String get classesReassignCurrentBadge => 'Actuelle';

  @override
  String get classesReassignFullBadge => 'Complet';

  @override
  String classesReassignOptionStats(int eff, int cap, int boys, int girls) {
    return '$eff/$cap · G $boys · F $girls';
  }

  @override
  String get classesOrganisationTransferAction => 'Transférer';

  @override
  String get classesOrganisationTransferInProgress => 'Transfert en cours...';

  @override
  String get classesOrganisationTransferQueued =>
      'Transfert enregistré — en attente de synchronisation.';

  @override
  String get classesOrganisationTransferPendingBadge => 'En attente';

  @override
  String get classesOrganisationTransferNoTarget =>
      'Aucune sous-classe de destination disponible.';

  @override
  String get classesOrganisationSelectCycleAndLevelTitle =>
      'Sélectionnez un cycle et un niveau';

  @override
  String get classesOrganisationSelectCycleAndLevelSubtitle =>
      'Commencez par choisir un cycle, puis un niveau pour afficher la composition des classes.';

  @override
  String get classesOrganisationSelectLevelTitle => 'Sélectionnez un niveau';

  @override
  String classesOrganisationSelectLevelSubtitle(String cycleName) {
    return 'Choisissez maintenant un niveau dans le cycle $cycleName.';
  }

  @override
  String get classesOrganisationPendingTitle => 'Niveau pas encore réparti';

  @override
  String classesOrganisationPendingMessage(int count, String levelName) {
    return 'Les $count élèves de $levelName ne sont rattachés à aucune classe. La répartition automatique équilibre les classes par genre.';
  }

  @override
  String classesOrganisationPendingStudentsToDistribute(int count) {
    return '$count élèves à répartir';
  }

  @override
  String classesOrganisationGenderBoysPill(int count) {
    return 'G · $count';
  }

  @override
  String classesOrganisationGenderGirlsPill(int count) {
    return 'F · $count';
  }

  @override
  String get classesOrganisationUnassignedTitle => 'Élèves non répartis';

  @override
  String get classesOrganisationUnassignedSubtitle =>
      'Nouveaux arrivants, transferts annulés…';

  @override
  String get classesOrganisationUnassignedBadge => 'À affecter';

  @override
  String get classesOrganisationNoMembers => 'Aucun élève dans cette classe.';

  @override
  String get classesOrganisationAssignAction => 'Affecter';

  @override
  String get classesOrganisationAssignDialogTitle => 'Affecter l\'élève';

  @override
  String get classesOrganisationAssignSuccess => 'Élève affecté à la classe.';

  @override
  String get classesOrganisationAssignRejected =>
      'Affectation refusée : cet élève est déjà dans une classe, ou son inscription n\'est pas sur ce niveau. Actualisez la liste.';

  @override
  String get classesOrganisationAssignNotFound =>
      'Classe ou inscription introuvable. Actualisez la liste.';

  @override
  String classesOrganisationLoadingClassroomsCount(int count) {
    return 'Chargement des membres de $count sous-classes...';
  }

  @override
  String get classesOrganisationStudentDetailSoon =>
      'Le détail élève sera disponible au prochain lot.';

  @override
  String get classesOrganisationErrorNetwork =>
      'Vérifiez votre connexion internet.';

  @override
  String get classesOrganisationErrorNotFound =>
      'Aucune donnée trouvée pour ces critères.';

  @override
  String get classesOrganisationErrorValidation =>
      'Certaines informations saisies sont invalides.';

  @override
  String get classesOrganisationErrorUnauthorized => 'Accès non autorisé.';

  @override
  String get classesOrganisationErrorInvalidCredentials =>
      'Identifiants invalides.';

  @override
  String get classesOrganisationErrorServer =>
      'Erreur serveur, réessayez plus tard.';

  @override
  String get classesOrganisationErrorStorage => 'Erreur de stockage local.';

  @override
  String get classesOrganisationErrorAuth =>
      'Session non valide, reconnectez-vous.';

  @override
  String get classesOrganisationErrorUnknown => 'Une erreur est survenue.';

  @override
  String get classesListSearchTitle => 'Formulaire de recherche';

  @override
  String get classesListSearchHint => '';

  @override
  String get classesListClassroomOptionalLabel => 'Classe (optionnel)';

  @override
  String get classesListClassroomPlaceholder => 'Choisissez d\'abord un niveau';

  @override
  String get classesListClassroomNonePlaceholder =>
      'Aucune classe pour ce niveau';

  @override
  String get classesListSearchLevelPlaceholder => 'Choisissez un cycle';

  @override
  String get classesListLevelColumnLabel => 'Niveau';

  @override
  String get classesListLevelUnknown => '—';

  @override
  String get classesListInitialEmptyTitle => 'Aucune recherche en cours';

  @override
  String get classesListInitialEmptyMessage =>
      'Choisissez un niveau, ou renseignez l\'identité complète d\'un élève, pour afficher des résultats.';

  @override
  String get classesListNoMatchTitle =>
      'Aucun élève ne correspond aux critères';

  @override
  String get classesListNoMatchMessage =>
      'Essayez d\'élargir vos filtres ou de modifier votre recherche.';

  @override
  String classesListResultsSummary(int count, String criteria) {
    return '$count élèves trouvés — $criteria';
  }

  @override
  String classesListResultsSummaryWithoutCriteria(int count) {
    return '$count élèves trouvés';
  }

  @override
  String get classesListClassroomChipLabel => 'Classe';

  @override
  String get classesListLoadingClassroomMembers =>
      'Chargement des membres de la classe...';

  @override
  String get classesListClassroomEmptyMessage =>
      'Aucun élève n\'est actuellement affecté à cette classe.';

  @override
  String get classesListClassroomFilteredEmptyMessage =>
      'Aucun élève de cette classe ne correspond aux filtres saisis.';

  @override
  String get classesListStudentDetailSoon =>
      'Le détail élève sera disponible dans une prochaine version.';

  @override
  String get classesListExportSuccess => 'Export copié dans le presse-papiers.';

  @override
  String get classesListExportFailed =>
      'Impossible de préparer l\'export pour le moment.';

  @override
  String get classesListExportNothingToExport =>
      'Aucune donnée à exporter pour cette recherche.';

  @override
  String get classesListCopyCsv => 'Copier en CSV';

  @override
  String get subMenuClassesList => 'Listes de classe';

  @override
  String get subMenuAttendance => 'Présences';

  @override
  String get subMenuDisciplinesList => 'Disciplines';

  @override
  String get menuCourses => 'Cours';

  @override
  String get subMenuMyCourses => 'Mes évaluations';

  @override
  String get subMenuTimetable => 'Emploi du temps';

  @override
  String myCoursesCount(int classCount, int courseCount) {
    String _temp0 = intl.Intl.pluralLogic(
      classCount,
      locale: localeName,
      other: '$classCount classes',
      one: '1 classe',
      zero: '0 classe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      courseCount,
      locale: localeName,
      other: '$courseCount cours',
      one: '1 cours',
      zero: '0 cours',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String myCoursesUnsyncedClassroomNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours masqués — classe non synchronisée',
      one: '1 cours masqué — classe non synchronisée',
    );
    return '$_temp0';
  }

  @override
  String get myCoursesUnsyncedClassroomName => 'Classe non synchronisée';

  @override
  String myCoursesDegradedClassroomNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cours affichés sans leur classe — la synchronisation des classes n\'a pas encore abouti',
      one:
          '1 cours affiché sans sa classe — la synchronisation des classes n\'a pas encore abouti',
    );
    return '$_temp0';
  }

  @override
  String get myCoursesExpandAll => 'Tout déplier';

  @override
  String get myCoursesCollapseAll => 'Tout replier';

  @override
  String myCoursesClassCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours',
      one: '1 cours',
      zero: '0 cours',
    );
    return '$_temp0';
  }

  @override
  String myCoursesStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
      zero: 'Aucun élève',
    );
    return '$_temp0';
  }

  @override
  String get myCoursesLoadingA11yLabel => 'Chargement de vos cours';

  @override
  String get myCoursesEmptyTitle => 'Aucun cours affecté';

  @override
  String get myCoursesEmptyDescription =>
      'Aucun cours ne vous est rattaché pour le moment. Les cours que vous enseignez apparaîtront ici, regroupés par classe.';

  @override
  String get myCoursesErrorNetworkTitle => 'Pas de connexion';

  @override
  String get myCoursesErrorNetworkMessage =>
      'Vous semblez hors-ligne. Vérifiez votre connexion internet, puis réessayez.';

  @override
  String get myCoursesErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get myCoursesErrorUnauthorizedMessage =>
      'Votre session a expiré. Reconnectez-vous pour consulter vos cours.';

  @override
  String get myCoursesErrorForbiddenTitle => 'Accès refusé';

  @override
  String get myCoursesErrorForbiddenMessage =>
      'Vous n\'avez pas les droits requis pour consulter ces cours.';

  @override
  String get myCoursesErrorServerTitle => 'Erreur du serveur';

  @override
  String get myCoursesErrorServerMessage =>
      'Une erreur est survenue de notre côté. Réessayez dans un instant.';

  @override
  String get myCoursesErrorUnknownTitle => 'Chargement impossible';

  @override
  String get myCoursesErrorUnknownMessage =>
      'Une erreur inattendue est survenue lors du chargement de vos cours.';

  @override
  String get myCoursesErrorRetry => 'Réessayer';

  @override
  String get myCoursesErrorReconnect => 'Se reconnecter';

  @override
  String get myCoursesErrorContactAdmin => 'Contacter l\'administrateur';

  @override
  String myCoursesErrorIncidentCode(String code) {
    return 'Code incident : $code';
  }

  @override
  String get courseDetailBackToCourses => 'Mes évaluations';

  @override
  String courseDetailEvaluationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count évaluations',
      one: '1 évaluation',
      zero: 'Aucune évaluation',
    );
    return '$_temp0';
  }

  @override
  String courseDetailToGrade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à saisir',
      one: '1 à saisir',
      zero: '0 à saisir',
    );
    return '$_temp0';
  }

  @override
  String get courseDetailNextEvalEyebrow => 'Prochaine évaluation';

  @override
  String courseDetailEvalMetaShort(String date, String max) {
    return '$date · /$max pts';
  }

  @override
  String courseDetailEvalMeta(String date, String max, int poids) {
    return '$date · /$max pts · poids $poids';
  }

  @override
  String courseDetailSemesterLabel(int ordre) {
    return 'Semestre $ordre';
  }

  @override
  String courseDetailTrimesterLabel(int ordre) {
    return 'Trimestre $ordre';
  }

  @override
  String courseDetailPeriodLabel(int ordre) {
    return 'Période $ordre';
  }

  @override
  String get courseDetailExamLabel => 'Examen';

  @override
  String get courseDetailStatutClosed => 'Clôturée';

  @override
  String get courseDetailStatutCurrent => 'En cours';

  @override
  String get courseDetailStatutUpcoming => 'À venir';

  @override
  String courseDetailBucketNotes(int saisies, int total, int evals) {
    String _temp0 = intl.Intl.pluralLogic(
      evals,
      locale: localeName,
      other: '$evals éval.',
      one: '1 éval.',
      zero: '0 éval.',
    );
    return '$saisies/$total notes · $_temp0';
  }

  @override
  String get courseDetailBucketNoEval => 'Aucune évaluation';

  @override
  String get courseDetailExamToPlan => 'À planifier';

  @override
  String courseDetailNoteGlobaleTitle(String label) {
    return 'Note globale — $label';
  }

  @override
  String get courseDetailProvisional => 'provisoire';

  @override
  String get courseDetailCoteSaisie => 'Cote saisie';

  @override
  String get courseDetailClassAverageLabel => 'Moyenne de classe';

  @override
  String courseDetailAbove50(int count, int total) {
    return '$count/$total élèves ≥ 50 %';
  }

  @override
  String get courseDetailNoAverage => 'Pas encore de moyenne';

  @override
  String get courseDetailByStudent => 'Par élève';

  @override
  String get courseDetailBadgeGraded => 'Notée';

  @override
  String courseDetailBadgeInProgress(int saisies, int total) {
    return 'En cours · $saisies/$total';
  }

  @override
  String get courseDetailBadgeUpcoming => 'À venir';

  @override
  String courseDetailEvalExpected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves attendus',
      one: '1 élève attendu',
      zero: '0 élève attendu',
    );
    return '$_temp0';
  }

  @override
  String courseDetailReleveTitle(String label) {
    return 'Notes globales — $label';
  }

  @override
  String get courseDetailReleveKpiAverage => 'Moyenne';

  @override
  String get courseDetailReleveKpiAbove50 => '≥ 50 %';

  @override
  String get courseDetailReleveKpiEvals => 'Évals';

  @override
  String get courseDetailSortRanking => 'Classement';

  @override
  String get courseDetailSortAlpha => 'Alphabétique';

  @override
  String get courseDetailReleveMethod =>
      'Note globale = points obtenus ÷ maximum, pondérés par le poids.';

  @override
  String get courseDetailReleveEmpty => 'Aucune note saisie';

  @override
  String get courseDetailLoadingA11yLabel => 'Chargement du cours';

  @override
  String get courseDetailEmptyTitle => 'Aucune évaluation';

  @override
  String get courseDetailEmptyDescription =>
      'Ce cours n\'a pas encore d\'évaluation.';

  @override
  String get courseDetailBucketEmptyUpcoming =>
      'Sélection à venir — aucune évaluation planifiée pour l\'instant.';

  @override
  String get courseDetailBucketEmptyNone =>
      'Aucune évaluation rattachée à cette sélection.';

  @override
  String get courseDetailErrorNetworkMessage =>
      'Vous semblez hors-ligne. Vérifiez votre connexion, puis réessayez.';

  @override
  String get courseDetailErrorUnauthorizedMessage =>
      'Votre session a expiré. Reconnectez-vous pour consulter ce cours.';

  @override
  String get courseDetailErrorForbiddenMessage =>
      'Vous n\'avez pas les droits requis pour consulter ce cours.';

  @override
  String get courseDetailErrorServerMessage =>
      'Une erreur est survenue de notre côté. Réessayez dans un instant.';

  @override
  String get courseDetailErrorUnknownMessage =>
      'Une erreur inattendue est survenue lors du chargement du cours.';

  @override
  String get courseDetailErrorNotFoundTitle => 'Cours introuvable';

  @override
  String get courseDetailErrorNotFoundMessage =>
      'Ce cours n\'existe plus ou n\'est pas accessible.';

  @override
  String get evalTypeInterro => 'Interrogation';

  @override
  String get evalTypeDevoir => 'Devoir';

  @override
  String get evalTypeExamen => 'Examen';

  @override
  String get evalCreateTitle => 'Nouvelle évaluation';

  @override
  String get evalCreateFieldSemestre => 'Semestre';

  @override
  String get evalCreateFieldTrimestre => 'Trimestre';

  @override
  String get evalCreateFieldSousPeriode => 'Période';

  @override
  String get evalCreateExamPlaceholder => 'Examen semestriel';

  @override
  String get evalCreateFieldDate => 'Date';

  @override
  String get evalCreateFieldDateHint => 'jj/mm/aaaa';

  @override
  String get evalCreateFieldMax => 'Maximum';

  @override
  String get evalCreateFieldPoids => 'Poids';

  @override
  String get evalCreateFieldChapitres => 'Chapitres concernés';

  @override
  String get evalCreateChapitresEmpty =>
      'Aucun chapitre disponible pour ce cours';

  @override
  String get evalCreateCancel => 'Annuler';

  @override
  String get evalCreateSubmit => 'Créer l\'évaluation';

  @override
  String evalCreateHint(int count, String classroom) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count élèves de $classroom seront ajoutés',
      one: 'L\'élève de $classroom sera ajouté',
      zero: 'Aucun élève de $classroom ne sera ajouté',
    );
    return '$_temp0 avec le statut « En attente ».';
  }

  @override
  String get evalCreateSuccessToast => 'Évaluation créée';

  @override
  String get evalCreateErrorToast =>
      'La création de l\'évaluation a échoué. Réessayez.';

  @override
  String get evalCreateNoExamError =>
      'Pas d\'examen pour ce cours sur cette période.';

  @override
  String get evalCreateClosedPeriodError =>
      'Période clôturée : impossible d\'y ajouter une évaluation.';

  @override
  String get evalCreateMaxReachedError =>
      'Plafond de saisie atteint pour cette date.';

  @override
  String get evalCreateSujetHint =>
      'Les questions, leurs points et les réponses attendues se rédigent ensuite dans la section Sujet.';

  @override
  String evalTitleRanked(String type, int rank) {
    return '$type $rank';
  }

  @override
  String evalTitleWithSuffix(String base, String suffix) {
    return '$base — $suffix';
  }

  @override
  String evalDerivedName(String type, String date) {
    return '$type du $date';
  }

  @override
  String dureeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String dureeHours(int hours) {
    return '$hours h';
  }

  @override
  String dureeHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String get dureeOther => 'Autre';

  @override
  String get dureeUndefined => 'Non définie';

  @override
  String get dureeOtherMinutes => 'Minutes';

  @override
  String dureeEquivalent(String duree) {
    return 'soit $duree';
  }

  @override
  String get sujetDureeLabel => 'Durée';

  @override
  String get sujetProgrammeLabel => 'Au programme';

  @override
  String get sujetProgrammeFromChapters => 'Reprendre les chapitres';

  @override
  String sujetProgrammeLine(int number) {
    return 'Point $number du programme';
  }

  @override
  String get sujetProgrammeHint => 'Ce que l\'élève doit réviser';

  @override
  String get sujetProgrammeRemove => 'Retirer ce point';

  @override
  String get sujetProgrammeAdd => 'Ajouter un point';

  @override
  String get sujetConsignesLabel => 'Consignes';

  @override
  String get sujetConsignesHint => 'Matériel autorisé, documents fournis…';

  @override
  String get formOptionalMark => '(optionnel)';

  @override
  String get sujetSectionTitle => 'Sujet';

  @override
  String sujetSummaryQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
      zero: 'Aucune question',
    );
    return '$_temp0';
  }

  @override
  String sujetPointsOf(String total, String max) {
    return '$total / $max pts';
  }

  @override
  String get sujetShowAnswers => 'Afficher les réponses';

  @override
  String get sujetHideAnswers => 'Masquer les réponses';

  @override
  String get sujetRevealAnswer => 'Afficher la réponse';

  @override
  String get sujetHideAnswer => 'Masquer la réponse';

  @override
  String get sujetEdit => 'Modifier';

  @override
  String get sujetEmptyTitle => 'Sujet à rédiger';

  @override
  String get sujetEmptyDescription =>
      'Ajoutez les questions, leurs points et les réponses attendues.';

  @override
  String get sujetEmptyAction => 'Rédiger le sujet';

  @override
  String sujetQuestionBadge(int number) {
    return 'Q$number';
  }

  @override
  String sujetQuestionPoints(String points) {
    return '$points pts';
  }

  @override
  String get sujetPointsSuffix => 'pts';

  @override
  String sujetQuestionPointsLabel(int number) {
    return 'Points de la question $number';
  }

  @override
  String sujetQuestionEnonceLabel(int number) {
    return 'Énoncé de la question $number';
  }

  @override
  String get sujetQuestionEnonceHint => 'Énoncé de la question';

  @override
  String get sujetAnswerHeader =>
      'Réponse attendue · visible du professeur uniquement';

  @override
  String get sujetAnswerHint => 'Réponse attendue (optionnel)';

  @override
  String sujetAnswerRead(String answer) {
    return 'Réponse attendue — $answer';
  }

  @override
  String get sujetMoveUp => 'Monter';

  @override
  String get sujetMoveDown => 'Descendre';

  @override
  String get sujetDuplicate => 'Dupliquer';

  @override
  String get sujetDelete => 'Supprimer';

  @override
  String get sujetIncomplete => 'À compléter';

  @override
  String sujetIncompleteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions à compléter',
      one: '1 question à compléter',
    );
    return '$_temp0';
  }

  @override
  String get sujetAddQuestion => 'Ajouter une question';

  @override
  String get sujetAddFirstQuestion => 'Ajouter la première question';

  @override
  String sujetBaremeValue(String total, String max) {
    return 'Barème $total / $max pts';
  }

  @override
  String get sujetBaremeEmpty => 'Aucun point attribué';

  @override
  String sujetBaremeUnder(String gap) {
    return 'Reste $gap pts à répartir';
  }

  @override
  String get sujetBaremeComplete => 'Barème complet';

  @override
  String sujetBaremeOver(String gap) {
    return 'Dépasse le maximum de $gap pts';
  }

  @override
  String sujetBaremeAdjust(String max) {
    return 'Ajuster le maximum à $max';
  }

  @override
  String get sujetBaremeLocked => 'Maximum figé : des notes sont saisies';

  @override
  String get sujetCancel => 'Annuler';

  @override
  String get sujetClose => 'Fermer';

  @override
  String get sujetSave => 'Enregistrer le sujet';

  @override
  String get sujetSaving => 'Enregistrement…';

  @override
  String sujetSavedToast(String summary) {
    return 'Sujet enregistré — $summary';
  }

  @override
  String get sujetSaveError =>
      'L\'enregistrement du sujet a échoué. Vos modifications sont conservées.';

  @override
  String get sujetRejectedMaxLocked =>
      'Le serveur a refusé le sujet : le maximum ne change plus, des notes sont saisies.';

  @override
  String get sujetRejectedQuestionMismatch =>
      'Le serveur a refusé le sujet : une question appartient déjà à une autre évaluation. Modifiez le sujet puis enregistrez-le.';

  @override
  String get sujetRejectedGeneric =>
      'Le serveur a refusé le sujet. Modifiez-le puis enregistrez-le.';

  @override
  String get sujetRejectedEmptyPublished =>
      'Un sujet publié garde au moins une question : ajoutez-en une, ou retirez d\'abord la publication.';

  @override
  String get sujetResendWithoutMax => 'Renvoyer sans changer le maximum';

  @override
  String get sujetPendingSend => 'En attente d\'envoi';

  @override
  String get sujetResentToast => 'Sujet renvoyé sans changer le maximum';

  @override
  String get sujetDiscardTitle => 'Abandonner les modifications du sujet ?';

  @override
  String get sujetDiscardMessage =>
      'Le sujet n\'est pas enregistré. En quittant, vos modifications seront perdues.';

  @override
  String get sujetDiscardConfirm => 'Abandonner';

  @override
  String get sujetDiscardCancel => 'Continuer la rédaction';

  @override
  String publicationConfirmItem(String item) {
    return '✓ $item';
  }

  @override
  String copieViewerScope(String branche, String classroom) {
    return '$branche · $classroom';
  }

  @override
  String get copieSectionTitle => 'Copie';

  @override
  String copiePrintedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imprimée $count fois',
      one: 'Imprimée 1 fois',
      zero: 'Jamais imprimée',
    );
    return '$_temp0';
  }

  @override
  String copieSharedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'partagée $count fois',
      one: 'partagée 1 fois',
      zero: 'jamais partagée',
    );
    return '$_temp0';
  }

  @override
  String get copieOptionsLabel => 'Afficher sur la copie';

  @override
  String get copieOptionProgramme => 'Programme';

  @override
  String get copieOptionPoints => 'Points';

  @override
  String get copieOptionConsignes => 'Consignes';

  @override
  String get copieOptionDuree => 'Durée';

  @override
  String get copieOptionReponses => 'Réponses';

  @override
  String get copieCorrigeWarning =>
      'C\'est un corrigé — à ne pas distribuer avant l\'épreuve.';

  @override
  String get copieShow => 'Afficher la copie';

  @override
  String get copieShowCorrige => 'Afficher le corrigé';

  @override
  String get copieNeedsQuestion => 'Ajoutez au moins une question au sujet.';

  @override
  String copiePrintCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count impressions',
      one: '1 impression',
      zero: '0 impression',
    );
    return '$_temp0';
  }

  @override
  String copieShareCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partages',
      one: '1 partage',
      zero: '0 partage',
    );
    return '$_temp0';
  }

  @override
  String copieLastDiffusion(String label) {
    return 'Dernière diffusion : $label';
  }

  @override
  String get copieHistory => 'Historique';

  @override
  String get copieCorrigePill => 'corrigé';

  @override
  String copieDiffusionPrinted(String date) {
    return 'imprimée le $date';
  }

  @override
  String copieDiffusionShared(String canal, String date) {
    return 'partagée ($canal) le $date';
  }

  @override
  String get copieCanalSysteme => 'partage du système';

  @override
  String get copieCanalWhatsapp => 'WhatsApp';

  @override
  String get copieCanalEmail => 'e-mail';

  @override
  String get copieCanalLien => 'lien';

  @override
  String copieViewerTitle(String scope) {
    return 'Copie élève — $scope';
  }

  @override
  String copieViewerTitleCorrige(String scope) {
    return 'Corrigé — $scope';
  }

  @override
  String get copieViewerCorrigeWarning =>
      'Corrigé : à ne pas distribuer avant l\'épreuve';

  @override
  String get copieBuildError =>
      'La copie n\'a pas pu être préparée. Réessayez.';

  @override
  String get copiePrintedToast => 'Copie envoyée à l\'impression';

  @override
  String get copieSharedToast => 'Copie partagée';

  @override
  String copieSheetDuree(String duree) {
    return 'Durée : $duree';
  }

  @override
  String copieSheetNotedOn(String max) {
    return 'Noté sur $max pts';
  }

  @override
  String get copieSheetName => 'Nom :';

  @override
  String copieSheetGrade(String max) {
    return 'Note : ____ / $max';
  }

  @override
  String copieSheetQuestionPoints(String points) {
    return '($points pts)';
  }

  @override
  String copieSheetCorrige(String answer) {
    return 'Corrigé — $answer';
  }

  @override
  String get publicationSectionTitle => 'Publication aux parents';

  @override
  String get publicationSubtitlePublished => 'envoyé par WhatsApp';

  @override
  String get publicationKindSujet => 'Sujet du devoir';

  @override
  String get publicationKindCorrige => 'Corrigé (questions + réponses)';

  @override
  String get publicationKindNotes => 'Notes';

  @override
  String get publicationInClass => 'En classe';

  @override
  String get publicationNotPublished => 'Non publié';

  @override
  String publicationPublishedOn(String date) {
    return 'Publié le $date';
  }

  @override
  String publicationUpdatedOn(String published, String date) {
    return '$published · màj $date';
  }

  @override
  String get publicationSujetInClass =>
      'Le sujet d\'une interrogation ou d\'un examen se fait en classe : il ne se publie pas.';

  @override
  String publicationSujetDue(String date) {
    return 'À rendre le $date.';
  }

  @override
  String publicationCorrigeWaiting(int saisies, int total) {
    return 'Disponible quand l\'évaluation est entièrement corrigée — $saisies/$total notes saisies.';
  }

  @override
  String get publicationPendingWrites =>
      'Des modifications attendent leur envoi : la publication sera possible une fois en ligne.';

  @override
  String get publicationPublish => 'Publier';

  @override
  String get publicationWithdraw => 'Retirer';

  @override
  String get publicationPublishNotes => 'Publier les notes';

  @override
  String get publicationNotesPublished => 'Notes publiées';

  @override
  String publicationNotesPublishedOn(String date) {
    return 'Notes publiées le $date';
  }

  @override
  String get publicationNotesReady => 'Prêtes à être publiées';

  @override
  String get publicationNotesWaiting =>
      'Publication possible quand toutes les notes sont saisies';

  @override
  String get publicationConfirmTitle => 'Publier aux parents ?';

  @override
  String publicationConfirmAudience(int count, String classroom) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyé par WhatsApp aux parents des $count élèves de $classroom.',
      one: 'Envoyé par WhatsApp aux parents de l\'élève de $classroom.',
    );
    return '$_temp0';
  }

  @override
  String get publicationConfirmSujetItems =>
      'Les énoncés, les points, le programme, les consignes et la durée';

  @override
  String get publicationConfirmSujetNote => 'Jamais les réponses attendues';

  @override
  String get publicationConfirmCorrigeItems =>
      'Les questions et leurs réponses attendues';

  @override
  String get publicationConfirmNotesItems =>
      'Chaque parent ne reçoit que la note de son enfant';

  @override
  String publicationSentToast(String kind) {
    return 'Publication envoyée aux parents — $kind';
  }

  @override
  String publicationWithdrawnToast(String kind) {
    return 'Publication retirée — $kind';
  }

  @override
  String get publicationRefusedIncomplete =>
      'L\'évaluation n\'est pas entièrement corrigée.';

  @override
  String publicationRefusedIncompleteCount(int saisies, int effectif) {
    return 'L\'évaluation n\'est pas entièrement corrigée : $saisies/$effectif notes.';
  }

  @override
  String get publicationRefusedEmpty => 'Le sujet n\'a aucune question.';

  @override
  String get publicationRefusedNotOwned =>
      'Vous ne pouvez pas publier pour ce cours.';

  @override
  String get publicationOffline =>
      'Hors ligne : la publication demande une connexion.';

  @override
  String get publicationFailed => 'La publication n\'a pas abouti. Réessayez.';

  @override
  String get evalRejectionPeriodClosed => 'Rejetée : période clôturée';

  @override
  String get evalRejectionExamNotAllowed => 'Rejetée : examen non autorisé';

  @override
  String get evalRejectionMaxReached => 'Rejetée : plafond atteint';

  @override
  String get evalRejectionGeneric => 'Rejetée par le serveur';

  @override
  String get noteRejectionUnknownEvaluation => 'Évaluation inconnue du serveur';

  @override
  String get noteRejectionNoExam => 'Cours déclaré sans examen';

  @override
  String get noteRejectionPeriodeClose => 'Période close';

  @override
  String get noteRejectionInvalid => 'Note invalide';

  @override
  String get noteRejectionPointsMissing => 'Points manquants';

  @override
  String get noteRejectionPointsOutOfRange => 'Points hors barème';

  @override
  String get noteRejectionCommentTooLong => 'Commentaire trop long';

  @override
  String get noteRejectionContextUnavailable => 'Contexte indisponible';

  @override
  String get noteRejectionGeneric => 'Rejetée par le serveur';

  @override
  String get evalDetailBack => 'Retour au cours';

  @override
  String get evalSaisieBack => 'Retour à l\'évaluation';

  @override
  String get evalSaisiePageTitle => 'Saisie des notes';

  @override
  String evalChipDuree(String duree) {
    return 'Durée : $duree';
  }

  @override
  String evalDetailNotesProgress(int saisies, int total) {
    return '$saisies / $total notes saisies';
  }

  @override
  String get evalDetailSaisirNotes => 'Saisir les notes';

  @override
  String get evalDetailSaisieNotes => 'Saisie des notes';

  @override
  String get evalBadgeComplete => 'Clôturée';

  @override
  String evalBadgePartial(int done, int total) {
    return 'Saisie en cours · $done/$total';
  }

  @override
  String get evalBadgeUpcoming => 'À venir';

  @override
  String evalChipMax(String max) {
    return 'Maximum : $max pts';
  }

  @override
  String evalChipPoids(int poids) {
    return 'Poids : $poids';
  }

  @override
  String get evalModeTable => 'Tableau';

  @override
  String get evalModeFocus => 'Focus';

  @override
  String evalCountNotee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notées',
      one: '$count notée',
      zero: '$count notées',
    );
    return '$_temp0';
  }

  @override
  String evalCountEnAttente(int count) {
    return '$count en attente';
  }

  @override
  String evalCountAbsJust(int count) {
    return '$count abs. just.';
  }

  @override
  String evalCountAbsNonJust(int count) {
    return '$count abs. non just.';
  }

  @override
  String get evalStatutNotee => 'Notée';

  @override
  String get evalStatutEnAttente => 'En attente';

  @override
  String get evalStatutAbsJust => 'Abs. just.';

  @override
  String get evalStatutAbsNonJust => 'Abs. non just.';

  @override
  String evalNoteMaxError(String max) {
    return 'max $max';
  }

  @override
  String get evalAbsenceJustifieTooltip => 'Absence justifiée';

  @override
  String get evalAbsenceNonJustifieTooltip => 'Absence non justifiée';

  @override
  String get evalFocusClear => 'Effacer · en attente';

  @override
  String get evalFocusPrevious => 'Précédent';

  @override
  String get evalFocusNext => 'Suivant';

  @override
  String get evalFocusLast => 'Dernier élève';

  @override
  String evalFocusPosition(int index, int total) {
    return 'Élève $index / $total';
  }

  @override
  String evalSaveCounter(int done, int total) {
    return '$done / $total saisies';
  }

  @override
  String evalSaveErrorsAlert(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes au-dessus du maximum',
      one: '1 note au-dessus du maximum',
      zero: '0 note au-dessus du maximum',
    );
    return '$_temp0';
  }

  @override
  String get evalSaveButton => 'Enregistrer les notes';

  @override
  String get evalSaveButtonSaving => 'Enregistrement…';

  @override
  String evalSaveSuccessToast(int notees, int enAttente) {
    String _temp0 = intl.Intl.pluralLogic(
      notees,
      locale: localeName,
      other: '$notees notées',
      one: '$notees notée',
      zero: '$notees notées',
    );
    return 'Notes enregistrées — $_temp0 · $enAttente en attente';
  }

  @override
  String get evalSaveErrorToast =>
      'Échec de l\'enregistrement. Vos saisies sont conservées.';

  @override
  String get evalSaisieEmptyTitle => 'Aucun élève';

  @override
  String get evalSaisieEmptyDescription =>
      'Aucun élève n\'est inscrit dans cette classe.';

  @override
  String get evalSaisieLoadingA11y => 'Chargement de la saisie des notes';

  @override
  String get evalSaisieErrorNetworkMessage =>
      'Vous semblez hors-ligne. Vérifiez votre connexion, puis réessayez.';

  @override
  String get evalSaisieErrorUnauthorizedMessage =>
      'Votre session a expiré. Reconnectez-vous pour saisir les notes.';

  @override
  String get evalSaisieErrorForbiddenMessage =>
      'Vous n\'avez pas les droits requis pour saisir ces notes.';

  @override
  String get evalSaisieErrorServerMessage =>
      'Une erreur est survenue de notre côté. Réessayez dans un instant.';

  @override
  String get evalSaisieErrorUnknownMessage =>
      'Une erreur inattendue est survenue lors du chargement de la saisie.';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Paramètres';

  @override
  String get home => 'Accueil';

  @override
  String accueilBannerGreeting(String firstName) {
    return 'Bonjour, $firstName';
  }

  @override
  String get accueilBannerGreetingGeneric => 'Bonjour';

  @override
  String accueilBannerSchoolLocation(String school, String locality) {
    return '$school · $locality';
  }

  @override
  String accueilBannerSchoolYear(String year) {
    return 'Année scolaire $year';
  }

  @override
  String get accueilModulesEyebrow => 'Vos modules';

  @override
  String get accueilModulesTitle => 'Où souhaitez-vous aller ?';

  @override
  String get accueilModulesIntro =>
      'Ces modules couvrent la vie de l\'école — chaque bloc ouvre son tableau de bord ou ses pages.';

  @override
  String get accueilModuleInscriptionsDescription =>
      'Premières inscriptions, réinscriptions et pré-inscriptions de vos élèves.';

  @override
  String get accueilModuleFinancesDescription =>
      'Encaissements de l\'école, facturation des élèves et impression des tickets.';

  @override
  String get accueilModuleFeeControlDescription =>
      'Pour un frais donné, qui l\'a soldé, qui n\'a versé qu\'une part, qui n\'a rien versé.';

  @override
  String get accueilModuleBoutiqueDescription =>
      'Caisse au comptant des articles de l\'école et suivi des ventes.';

  @override
  String get accueilModuleClassesDescription =>
      'Composition des classes et liste des élèves par cycle.';

  @override
  String get accueilModuleCoursDescription =>
      'Emploi du temps de la semaine et suivi de vos cours.';

  @override
  String get accueilModuleResultatsDescription =>
      'Pourcentages par période, par classe entière ou pour un élève précis.';

  @override
  String get accueilModuleDisciplinesDescription =>
      'Présences du jour, dossiers de discipline et suivi des élèves.';

  @override
  String get accueilModuleConfigurationDescription =>
      'Identité de l\'école, structure des cycles et niveaux, grille des frais scolaires.';

  @override
  String accueilModulePageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String accueilModuleCardSemantics(String module, String page) {
    return '$module — ouvrir $page';
  }

  @override
  String accueilSubModuleSemantics(String module, String page) {
    return '$page — module $module';
  }

  @override
  String get accueilSignature => 'eteyelo · l\'école en lingala';

  @override
  String get homeTopBarPendingSubtitle => 'Suivi des dossiers en attente';

  @override
  String get homeTopBarNotificationsTooltip => 'Notifications';

  @override
  String get homeUserMenuTooltip => 'Menu utilisateur';

  @override
  String get homeSidebarCollapseTooltip => 'Replier le menu';

  @override
  String get homeSidebarExpandTooltip => 'Étendre le menu';

  @override
  String get homeOpenNavigationDrawerTooltip => 'Ouvrir le menu';

  @override
  String get homeSidebarFooterLabel => 'Tableau de bord scolaire';

  @override
  String get homeSidebarNavigationLabel => 'Navigation principale';

  @override
  String get searchCollapsedEdit => 'Modifier la recherche';

  @override
  String searchCollapsedSemantics(String criteria) {
    return 'Recherche : $criteria';
  }

  @override
  String get pageUnderConstruction =>
      'Cette page est en cours de développement';

  @override
  String get shellBackAgainToExit =>
      'Appuyez de nouveau sur Retour pour quitter';

  @override
  String get preRegistrations => 'Pré-Inscriptions';

  @override
  String get searchStudents => 'Rechercher des élèves';

  @override
  String get reRegistrationSearchHint =>
      'Retrouvez un élève ou une classe de l\'année précédente à réinscrire';

  @override
  String get reRegistrationSearchTitle => 'Rechercher un élève';

  @override
  String get reRegistrationSearchLevelPlaceholder => 'Choisissez un cycle';

  @override
  String get reRegistrationAcademicInfoHelp =>
      'Sélectionnez le cycle et le niveau ciblés pour filtrer les résultats.';

  @override
  String get reRegistrationSearchNoOptions =>
      'Aucun niveau/cycle disponible pour la recherche.';

  @override
  String get reRegistrationSearchNeedCriteria =>
      'Renseignez soit Prénom, Nom et Post-nom, soit Cycle/Niveau.';

  @override
  String get reRegistrationSearchReady =>
      'Critères valides, vous pouvez lancer la recherche.';

  @override
  String get reRegistrationSearchInvitationTitle =>
      'Lancez une recherche de re-inscription';

  @override
  String get reRegistrationSearchInvitationMessage =>
      'Remplissez le formulaire ci-dessus puis cliquez sur Rechercher pour afficher les dossiers.';

  @override
  String get preRegistrationSearchHint =>
      'Retrouvez une pré-inscription par élève ou par cycle/niveau souhaité';

  @override
  String get preRegistrationSearchTitle => 'Rechercher une pré-inscription';

  @override
  String get preRegistrationSearchLevelPlaceholder => 'Choisissez un cycle';

  @override
  String get preRegistrationSearchInvitationTitle =>
      'Lancez une recherche de pré-inscription';

  @override
  String get preRegistrationSearchInvitationMessage =>
      'Remplissez le formulaire ci-dessus puis cliquez sur Rechercher pour afficher les demandes.';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get surname => 'Post-nom';

  @override
  String get dateOfBirth => 'Date de Naissance';

  @override
  String get search => 'Rechercher';

  @override
  String get clear => 'Effacer';

  @override
  String get searchModeSwitchLabel => 'Rechercher par';

  @override
  String get searchModeSemantics => 'Mode de recherche';

  @override
  String get searchModeByClass => 'Par classe';

  @override
  String get searchModeByIdentity => 'Par identité';

  @override
  String get searchModeClassHint =>
      'Choisissez un cycle puis un niveau pour lister toute la classe ; un nom, même partiel, y restreint la liste. Pour retrouver un élève sans connaître sa classe, basculez sur « Par identité ».';

  @override
  String get searchModeIdentityHint =>
      'Un seul nom suffit : nom, post-nom ou prénom. Pour lister toute une classe, basculez sur « Par classe ».';

  @override
  String get searchRefineByNameLabel => 'Affiner par nom (facultatif)';

  @override
  String get searchRefineByNamePlaceholder => 'Nom de l\'élève, même partiel';

  @override
  String get viewDetails => 'Voir les détails';

  @override
  String get editEnrollment => 'Modifier';

  @override
  String get exportData => 'Exporter';

  @override
  String get noResultsFound => 'Aucun résultat trouvé';

  @override
  String get enrollmentNoResultsDescription =>
      'Aucun élève ne correspond à vos critères de recherche.';

  @override
  String get enrollmentEmptyTitle => 'Aucun résultat';

  @override
  String get enrollmentEmptyDescription =>
      'Aucune inscription ne correspond à ces critères. Ajustez votre recherche, ou créez la fiche si l\'élève n\'est pas encore enregistré.';

  @override
  String get enrollmentEmptyWithoutFilterDescription =>
      'Aucune inscription pour le moment.';

  @override
  String get enrollmentEmptyCreateAction => 'Inscrire un nouvel élève';

  @override
  String get enrollmentErrorRetry => 'Réessayer';

  @override
  String get enrollmentErrorReconnect => 'Se reconnecter';

  @override
  String get enrollmentErrorContactAdmin => 'Contacter l\'administrateur';

  @override
  String get enrollmentErrorNetworkTitle => 'Pas de connexion';

  @override
  String get enrollmentErrorNetworkMessage =>
      'Vous semblez hors-ligne. Vérifiez votre connexion internet, puis relancez.';

  @override
  String get enrollmentErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get enrollmentErrorUnauthorizedMessage =>
      'Votre session a expiré. Reconnectez-vous pour continuer.';

  @override
  String get enrollmentErrorForbiddenTitle => 'Accès refusé';

  @override
  String get enrollmentErrorForbiddenMessage =>
      'Vous n\'avez pas les droits requis pour voir cette liste.';

  @override
  String get enrollmentErrorServerTitle => 'Erreur du serveur';

  @override
  String get enrollmentErrorServerMessage =>
      'Une erreur est survenue de notre côté. Réessayez dans un instant.';

  @override
  String enrollmentErrorIncidentCode(String code) {
    return 'Code incident : $code';
  }

  @override
  String get enrollmentErrorUnknownTitle => 'Chargement impossible';

  @override
  String get enrollmentErrorUnknownMessage =>
      'Une erreur inattendue est survenue lors du chargement des résultats.';

  @override
  String get loadingStudents => 'Chargement des étudiants...';

  @override
  String enrollmentResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
      zero: '0 résultat',
    );
    return '$_temp0';
  }

  @override
  String paginationPageIndicator(int current, int total) {
    return 'Page $current / $total';
  }

  @override
  String paginationResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
      zero: '0 résultat',
    );
    return '$_temp0';
  }

  @override
  String paginationRange(int start, int end, int total, String unit) {
    return '$start–$end sur $total $unit';
  }

  @override
  String get paginationNavigationLabel => 'Pagination';

  @override
  String get unitStudents => 'élèves';

  @override
  String enrollmentResultCardOpenLabel(String name, String status) {
    return 'Ouvrir la fiche de $name, statut $status';
  }

  @override
  String get refresh => 'Actualiser';

  @override
  String get statusPending => 'En Attente';

  @override
  String get statusValidated => 'Validé';

  @override
  String get statusRejected => 'Rejeté';

  @override
  String get enrollmentCode => 'Code d\'Inscription';

  @override
  String get enrollmentDetailTitle => 'Dossier d\'inscription';

  @override
  String get enrollmentUnknownStudent => 'Élève non renseigné';

  @override
  String get enrollmentDetailLoadingTitle => 'Chargement du dossier';

  @override
  String get enrollmentDetailLoadingMessage =>
      'Veuillez patienter pendant la récupération des informations.';

  @override
  String get enrollmentDetailLoadErrorTitle =>
      'Impossible de charger le dossier';

  @override
  String get enrollmentDetailRetryAction => 'Réessayer';

  @override
  String get gender => 'Genre';

  @override
  String get actions => 'Actions';

  @override
  String get personalInformation => 'Informations personnelles';

  @override
  String get address => 'Adresse';

  @override
  String get previousYear => 'Année Précédente';

  @override
  String get targetYear => 'Année Cible';

  @override
  String get guardianInformation => 'Informations des tuteurs';

  @override
  String get guardianAddAction => 'Ajouter un tuteur/responsable';

  @override
  String get guardianSaveAction => 'Enregistrer';

  @override
  String get guardianRelationshipLabel => 'Relation';

  @override
  String get guardianMarkAsPrimary => 'Désigner comme tuteur principal';

  @override
  String get guardianPrimaryRequiredHint =>
      'Au moins un tuteur principal est requis';

  @override
  String get guardianPrincipalBadge => 'Principal';

  @override
  String get guardianToggleCard => 'Ouvrir ou fermer la carte tuteur';

  @override
  String get guardianIncompleteHint => 'Fiche incomplète';

  @override
  String get guardianEmailOptionalInline => '(facultatif)';

  @override
  String get guardianDeleteAction => 'Supprimer ce tuteur';

  @override
  String get guardianDeleteConfirmTitle => 'Confirmer la suppression';

  @override
  String get guardianDeleteConfirmMessage =>
      'Voulez-vous vraiment supprimer ce tuteur ? Cette action est irréversible.';

  @override
  String get guardianDeleteConfirmAction => 'Supprimer';

  @override
  String get guardianUnlinkSuccess => 'Tuteur supprimé avec succès.';

  @override
  String guardianUnlinkError(String message) {
    return 'Erreur lors de la suppression du tuteur : $message';
  }

  @override
  String get guardianSearchDialogTitle => 'Rechercher un parent existant';

  @override
  String get guardianSearchDialogEyebrow => 'Tuteurs';

  @override
  String get guardianSearchModeSemantics => 'Mode de recherche';

  @override
  String get guardianSearchModeByPhone => 'Par numéro';

  @override
  String get guardianSearchModeByIdentity => 'Par identité';

  @override
  String get guardianSearchPhoneHint =>
      'Le numéro suffit, même partiel : « 8169 » remonte tous les tuteurs concernés.';

  @override
  String get guardianSearchIdentityHint =>
      'Nom et prénom sont requis. Le postnom affine la recherche s\'il est connu.';

  @override
  String get guardianSearchResultsPlaceholder =>
      'Les tuteurs correspondants s\'afficheront ici.';

  @override
  String get guardianSearchEmptyTitle => 'Aucun parent trouvé';

  @override
  String get guardianSearchEmptyDescription =>
      'Aucun parent ne correspond à ces critères. Vérifiez la saisie ou ajoutez-le comme nouveau tuteur.';

  @override
  String get guardianSearchAlreadyAddedError =>
      'Ce parent est déjà ajouté à cette inscription.';

  @override
  String get guardianSearchIdentityLockedHint =>
      'Informations issues d\'une fiche existante — non modifiables ici.';

  @override
  String get guardianSearchErrorRetry => 'Réessayer';

  @override
  String get guardianLinkExistingBannerTitle =>
      'Ce tuteur est déjà enregistré à l\'école ?';

  @override
  String get guardianLinkExistingBannerDescription =>
      'Retrouvez sa fiche au lieu de la ressaisir : elle remplacera ce que porte cette carte.';

  @override
  String get guardianLinkExistingAction => 'Rechercher une fiche';

  @override
  String get guardianPhoneConflictDialogEyebrow => 'Tuteurs';

  @override
  String get guardianPhoneConflictDialogTitle => 'Ce numéro est déjà utilisé';

  @override
  String guardianPhoneConflictDialogMessage(String phoneNumber) {
    return '$phoneNumber appartient déjà à une fiche existante. Rattachez-la à l\'élève, ou corrigez le numéro saisi.';
  }

  @override
  String get guardianPhoneConflictUseAction => 'Utiliser cette fiche';

  @override
  String get guardianPhoneConflictFixPhoneAction => 'Corriger le numéro';

  @override
  String get guardianPhoneConflictNotFoundTitle => 'Fiche introuvable';

  @override
  String get guardianPhoneConflictNotFoundDescription =>
      'Aucune fiche portant ce numéro n\'a pu être retrouvée. Corrigez le numéro saisi.';

  @override
  String get guardianPhoneDuplicateInFormError =>
      'Ce numéro est déjà saisi pour un autre tuteur de ce dossier.';

  @override
  String get guardianLinkTargetGoneError =>
      'Ce tuteur n\'est plus dans le dossier : la fiche n\'a pas été rattachée.';

  @override
  String get schoolFees => 'Frais Scolaires';

  @override
  String get summary => 'Résumé';

  @override
  String get summaryYes => 'Oui';

  @override
  String get summaryNo => 'Non';

  @override
  String get summaryChargesTotalDue => 'Total à régler';

  @override
  String get summaryChargesUnavailable =>
      'Montants indisponibles pour le moment.';

  @override
  String get summaryValidationNoticeTitle => 'Avant validation';

  @override
  String get summaryValidationNoticeBody =>
      'Vous certifiez que les informations sont exactes. Le dossier passera au statut validé et un reçu pourra être généré.';

  @override
  String get nextPage => 'Page suivante';

  @override
  String get previousPage => 'Page précédente';

  @override
  String get finish => 'Terminer';

  @override
  String get personalInfoSubtitle => 'Informations personnelles modifiables';

  @override
  String get firstNameHelp => 'Le prénom officiel de l\'élève.';

  @override
  String get lastNameHelp => 'Le nom de famille de l\'élève.';

  @override
  String get surnameHelp => 'Le postnom ou autre nom usuel.';

  @override
  String get dateOfBirthHelp =>
      'Utiliser le sélecteur pour choisir la date de naissance.';

  @override
  String get birthPlace => 'Lieu de naissance';

  @override
  String get birthPlaceHelp => 'Ville ou localité de naissance.';

  @override
  String get nationality => 'Nationalité';

  @override
  String get nationalityHelp => 'Nationalité principale de l\'élève.';

  @override
  String get genderHelp => 'Sexe renseigné pour le dossier administratif.';

  @override
  String get selectDateOfBirthHelpText => 'Sélectionner une date de naissance';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String enterFieldHint(String label) {
    return 'Saisir $label';
  }

  @override
  String get firstNameExample => 'Claudine';

  @override
  String get lastNameExample => 'Furah';

  @override
  String get surnameExample => 'Sifiwe';

  @override
  String get selectPlaceholderChoose => 'Choisir';

  @override
  String get requiredSemanticSuffix => 'obligatoire';

  @override
  String get selectSearchPlaceholder => 'Rechercher…';

  @override
  String get selectSearchClear => 'Effacer la recherche';

  @override
  String get selectNoOptionMatches => 'Aucune option ne correspond';

  @override
  String get selectNoOptionAvailable => 'Aucune option disponible';

  @override
  String get selectOpenPanelSemantic => 'Ouvrir la liste des options';

  @override
  String get dateHint => 'jj/mm/aaaa';

  @override
  String get genderMale => 'Masculin';

  @override
  String get genderFemale => 'Féminin';

  @override
  String get city => 'Ville';

  @override
  String get cityHelp => 'Ville de résidence de l\'élève.';

  @override
  String get district => 'District';

  @override
  String get districtHelp => 'District ou arrondissement.';

  @override
  String get municipality => 'Commune';

  @override
  String get municipalityHelp => 'Commune de résidence de l\'élève.';

  @override
  String get neighborhood => 'Quartier';

  @override
  String get neighborhoodHelp => 'Quartier ou avenue de résidence.';

  @override
  String get addressComplementary => 'Adresse complémentaire';

  @override
  String get addressComplementaryHelp =>
      'Précisez rue, avenue et numéro si nécessaire.';

  @override
  String get addressComplementaryPlaceholder => 'Ex: 10, Avenue La source';

  @override
  String get fullAddress => 'Adresse complète';

  @override
  String get fullAddressHelp => 'Adresse complète de résidence.';

  @override
  String get academicYearLabel => 'Année scolaire';

  @override
  String get academicYearLabelHelp => 'Année scolaire de référence.';

  @override
  String get schoolLabel => 'École';

  @override
  String get schoolLabelHelp => 'Nom de l\'école précédente.';

  @override
  String get schoolCycle => 'Cycle';

  @override
  String get schoolCycleHelp => 'Cycle d\'enseignement précédent.';

  @override
  String get schoolLevelLabel => 'Niveau';

  @override
  String get schoolLevelLabelHelp => 'Niveau d\'étude précédent.';

  @override
  String get averageLabel => 'Moyenne';

  @override
  String get averageLabelHelp => 'Moyenne annuelle obtenue.';

  @override
  String get rankingLabel => 'Classement';

  @override
  String get rankingLabelHelp => 'Classement dans la classe.';

  @override
  String get yearValidated => 'Année validée';

  @override
  String get yearValidatedHelp =>
      'Indique si l\'élève a validé son année scolaire précédente.';

  @override
  String get yearNotValidated => 'Non validée';

  @override
  String get yearValidationUnknown => 'Non renseignée';

  @override
  String get guardianEmergencyContactLabel => 'Contact d\'urgence';

  @override
  String get guardianEmergencyContactBadge => 'Urgence';

  @override
  String get guardianEmergencyContactHint =>
      'Un seul tuteur par élève : en désigner un retire la désignation précédente.';

  @override
  String get guardianEmergencyContactAmbiguous =>
      'Un seul tuteur peut être le contact d\'urgence de cet élève.';

  @override
  String get guardianEmergencyContactSaved => 'Contact d\'urgence mis à jour.';

  @override
  String get guardianEmergencyContactCleared => 'Contact d\'urgence retiré.';

  @override
  String get guardianEmergencyContactRetry => 'Réessayer';

  @override
  String get guardianEmergencyContactFailed =>
      'La désignation du contact d\'urgence a échoué.';

  @override
  String get medicalNotesLabel => 'État de santé';

  @override
  String get medicalNotesHelp =>
      'Allergies, traitement en cours, conduite à tenir. Facultatif.';

  @override
  String get medicalNotesSectionTitle => 'Santé';

  @override
  String get formerStudentLabel => 'Ancien élève de l\'école';

  @override
  String get formerStudentHelp =>
      'Cochez si l\'enfant a déjà été inscrit dans cette école, même avant l\'application.';

  @override
  String get formerStudentLockedHelp =>
      'Réinscription : l\'enfant vient d\'un dossier de l\'année précédente dans cette école.';

  @override
  String get previousSchoolOptionalHint =>
      'Facultatif — laissez vide si l\'enfant n\'a pas encore été scolarisé.';

  @override
  String get averageOutOfRangeError =>
      'La moyenne doit être comprise entre 0 et 100.';

  @override
  String get currentAcademicYearLabel => 'Année académique';

  @override
  String get currentAcademicYearHelp => 'Année académique cible.';

  @override
  String get targetCycleLabel => 'Cycle souhaité';

  @override
  String get targetCycleLabelHelp => 'Cycle souhaité pour l\'inscription.';

  @override
  String get targetLevelLabel => 'Niveau souhaité';

  @override
  String get targetLevelLabelHelp => 'Niveau souhaité pour l\'inscription.';

  @override
  String get targetLevelAutoBadge => 'Auto';

  @override
  String get targetLevelAutoBadgeHelp =>
      'Classe calculée automatiquement depuis la classe de l\'année précédente. Modifiez le cycle ou le niveau pour la remplacer.';

  @override
  String get optionLabel => 'Option';

  @override
  String get optionLabelHelp => 'Option ou spécialisation souhaitée.';

  @override
  String get toDefine => 'À définir';

  @override
  String get primaryGuardian => 'Tuteur Principal';

  @override
  String guardianNumber(int number) {
    return 'Tuteur $number';
  }

  @override
  String get noGuardianInfo => 'Aucune information de tuteur disponible';

  @override
  String get identificationNumberLabel => 'Numéro d\'identification';

  @override
  String get identificationNumberHelp => 'Numéro d\'identification officiel.';

  @override
  String get phoneNumberLabel => 'Téléphone';

  @override
  String get guardianPhoneNumberAbsent => 'Sans numéro';

  @override
  String get guardianPhoneNumberOptionalNotice =>
      'Sert à la connexion au portail parent : le lien arrive par WhatsApp sur ce numéro, et un mauvais numéro ne donne aucun accès, sans message d\'erreur. Facultatif : sans numéro, ce tuteur ne recevra aucune notification et ne pourra pas être repris pour un frère ou une sœur.';

  @override
  String get phoneNumberHelp => 'Numéro de téléphone du tuteur.';

  @override
  String get phoneNumberCountryCodeLabel => 'Indicatif pays';

  @override
  String phoneNumberInvalidError(int expectedDigits) {
    return 'Numéro de téléphone invalide ($expectedDigits chiffres attendus après l\'indicatif).';
  }

  @override
  String get emailLabel => 'Email';

  @override
  String get emailLabelHelp => 'Adresse email du tuteur.';

  @override
  String get relationshipFather => 'Père';

  @override
  String get relationshipMother => 'Mère';

  @override
  String get relationshipGuardian => 'Tuteur';

  @override
  String get relationshipUncle => 'Oncle';

  @override
  String get relationshipAunt => 'Tante';

  @override
  String get relationshipGrandparent => 'Grand-parent';

  @override
  String get relationshipOther => 'Autre';

  @override
  String get stepPersonalInfoSubtitle => 'Informations générales de l\'élève';

  @override
  String get stepAddressSubtitle => 'Localisation et adresse complète';

  @override
  String get stepAddressTitle => 'Adresse de l\'élève';

  @override
  String get stepAcademicSubtitle => 'Historique académique et objectifs';

  @override
  String get stepAcademicPreviousSubtitle =>
      'Historique académique de l\'année précédente';

  @override
  String get stepAcademicTargetSubtitle =>
      'Objectifs académiques pour l\'année cible';

  @override
  String get stepGuardianSubtitle => 'Responsables légaux et contacts';

  @override
  String get stepSummarySubtitle => 'Récapitulatif final du dossier';

  @override
  String get wizardStepShortPersonal => 'Identité';

  @override
  String get wizardStepShortAddress => 'Adresse';

  @override
  String get wizardStepShortPrevious => 'Année préc.';

  @override
  String get wizardStepShortTarget => 'Année cible';

  @override
  String get wizardStepShortCharges => 'Frais';

  @override
  String get wizardStepShortGuardian => 'Tuteurs';

  @override
  String get wizardStepShortSummary => 'Résumé';

  @override
  String stepIndicator(int current, int total) {
    return 'Étape $current / $total';
  }

  @override
  String wizardStepNumberShort(int number) {
    return 'Étape $number';
  }

  @override
  String get stepForwardHint =>
      'Cliquez sur Continuer pour avancer étape par étape.';

  @override
  String get journeyModeNew => 'Nouvelle';

  @override
  String get journeyModeEdit => 'Modification';

  @override
  String get journeyModeView => 'Consultation';

  @override
  String get journeyCloseAction => 'Fermer';

  @override
  String get wizardExitConfirmTitle => 'Quitter l\'inscription ?';

  @override
  String get wizardExitConfirmMessage =>
      'Une inscription est en cours. Les modifications non enregistrées de l\'étape actuelle seront perdues ; les étapes déjà enregistrées restent disponibles en brouillon.';

  @override
  String get wizardExitConfirmAction => 'Quitter';

  @override
  String get wizardExitStayAction => 'Continuer la saisie';

  @override
  String get enrollmentFinalizeConfirmEyebrow => 'Dernière étape';

  @override
  String get enrollmentFinalizeConfirmTitle => 'Valider l\'inscription ?';

  @override
  String get enrollmentFinalizeConfirmMessage =>
      'Cette action confirme le dossier et le place en file de synchronisation. Vérifiez le récapitulatif avant de valider.';

  @override
  String get enrollmentFinalizeProcessingTitle =>
      'Validation de l\'inscription…';

  @override
  String get enrollmentFinalizeSuccessTitle => 'Inscription validée';

  @override
  String get enrollmentFinalizeErrorTitle => 'Échec de la validation';

  @override
  String get enrollmentFinalizeRetryAction => 'Réessayer';

  @override
  String get enrollmentFinalizeCloseAction => 'Fermer';

  @override
  String get enrollmentFinalizeContinueAction => 'Continuer';

  @override
  String get stepSaveStateIdle => 'Aucune saisie';

  @override
  String get stepSaveStateIncomplete => 'Champs incomplets';

  @override
  String get stepSaveStatePending => 'Modifications non enregistrées';

  @override
  String get stepSaveStateSaving => 'Enregistrement en cours...';

  @override
  String get stepSaveStateSaved => 'Étape enregistrée';

  @override
  String get validatePersonalInfoHint =>
      'Veuillez compléter les informations personnelles.';

  @override
  String get validateAddressHint =>
      'Veuillez compléter l\'adresse de l\'élève.';

  @override
  String get validateAcademicInfoHint =>
      'Veuillez compléter les informations académiques.';

  @override
  String get validateGuardianInfoHint =>
      'Veuillez vérifier les informations du/des tuteur(s).';

  @override
  String get enrollmentReadyForValidation =>
      'Dossier prêt pour validation finale.';

  @override
  String get completedEnrollmentRedirecting =>
      'Ce dossier est déjà complété. Redirection vers Première Inscription.';

  @override
  String get validateEnrollment => 'Valider l\'inscription';

  @override
  String get validatingEnrollment => 'Validation en cours...';

  @override
  String get goToFirstRegistration => 'Retourner à la première inscription';

  @override
  String get personalInfoSaveHintBeforeContinue =>
      'Veuillez enregistrer vos modifications avant de continuer.';

  @override
  String get personalInfoValidationReasonsTitle =>
      'Veuillez corriger les champs suivants :';

  @override
  String requiredFieldError(String field) {
    return 'Le champ $field est requis.';
  }

  @override
  String invalidNumberFieldError(String field) {
    return 'Le champ $field doit contenir un nombre valide.';
  }

  @override
  String get savePersonalInfo => 'Enregistrer les informations personnelles';

  @override
  String get savingPersonalInfo => 'Enregistrement en cours...';

  @override
  String get personalInfoSaveSuccess =>
      'Informations personnelles mises à jour avec succès.';

  @override
  String personalInfoSaveError(String message) {
    return 'Erreur lors de la mise à jour : $message';
  }

  @override
  String get saveAddress => 'Enregistrer l\'adresse';

  @override
  String get savingAddress => 'Enregistrement de l\'adresse...';

  @override
  String get saveAcademicInfo => 'Enregistrer les informations académiques';

  @override
  String get savingAcademicInfo => 'Enregistrement en cours...';

  @override
  String get saveGuardianInfo => 'Enregistrer le tuteur';

  @override
  String get savingGuardianInfo => 'Enregistrement du tuteur...';

  @override
  String get academicInfoValidationReasonsTitle =>
      'Veuillez corriger les champs académiques suivants :';

  @override
  String get academicInfoSaveHintBeforeContinue =>
      'Veuillez enregistrer les modifications académiques avant de continuer.';

  @override
  String get academicInfoSaveSuccess =>
      'Informations académiques mises à jour avec succès.';

  @override
  String academicInfoSaveError(String message) {
    return 'Erreur lors de la mise à jour des informations académiques : $message';
  }

  @override
  String get addressValidationReasonsTitle =>
      'Veuillez corriger les informations d\'adresse suivantes :';

  @override
  String get addressNoCityAvailable =>
      'Aucune ville disponible dans le catalogue.';

  @override
  String get addressSelectCityFirst => 'Sélectionnez d\'abord une ville.';

  @override
  String get addressNoDistrictAvailable =>
      'Aucun district disponible pour cette ville.';

  @override
  String get addressSelectDistrictFirst => 'Sélectionnez d\'abord un district.';

  @override
  String get addressNoMunicipalityAvailable =>
      'Aucune commune disponible pour ce district.';

  @override
  String get addressSelectMunicipalityFirst =>
      'Sélectionnez d\'abord une commune.';

  @override
  String get addressNoNeighborhoodAvailable =>
      'Aucun quartier disponible pour cette commune.';

  @override
  String get addressSaveHintBeforeContinue =>
      'Veuillez enregistrer les modifications d\'adresse avant de continuer.';

  @override
  String get addressSaveSuccess => 'Adresse mise à jour avec succès.';

  @override
  String addressSaveError(String message) {
    return 'Erreur lors de la mise à jour de l\'adresse : $message';
  }

  @override
  String get enrollmentStudentColumnLabel => 'Eleve';

  @override
  String get enrollmentStatusFilterLabel => 'Statut';

  @override
  String get enrollmentStatusFilterAll => 'Tous les statuts';

  @override
  String get enrollmentStatusInProgress => 'En cours';

  @override
  String get enrollmentDraftBadge => 'Brouillon';

  @override
  String get enrollmentTypeReEnrollment => 'Réinscription';

  @override
  String get enrollmentReenrollmentCandidateBadge => 'À réinscrire';

  @override
  String get enrollmentReRegisteredBadge => 'Réinscrit';

  @override
  String get enrollmentStatusAdminCompleted => 'Complété (Administratif)';

  @override
  String get enrollmentStatusFinancialCompleted => 'Complété (Financier)';

  @override
  String get enrollmentStatusCompleted => 'Complété';

  @override
  String get enrollmentStatusValidated => 'Validé';

  @override
  String get enrollmentStatusRejected => 'Rejeté';

  @override
  String get enrollmentStatusCancelled => 'Annulé';

  @override
  String get enrollmentReadOnlyTitle => 'Mode consultation';

  @override
  String get enrollmentReadOnlyMessage =>
      'Élève déjà inscrit — dossier consultable mais non modifiable. Parcourez les étapes pour vérifier les informations.';

  @override
  String get enrollmentReeditAction => 'Modifier';

  @override
  String get enrollmentReeditReadOnlyMessage =>
      'Dossier complété. Vous pouvez le corriger : l\'enregistrement le repassera en cours et le remettra dans la file d\'envoi.';

  @override
  String get enrollmentReeditExitTitle => 'Correction non validée';

  @override
  String get enrollmentReeditExitMessage =>
      'Ce dossier est en cours de correction et n\'a pas été validé. Tant qu\'il ne l\'est pas, l\'élève n\'apparaît plus dans la facturation.';

  @override
  String get enrollmentReeditExitConfirm => 'Quitter quand même';

  @override
  String get enrollmentReeditExitResume => 'Reprendre la correction';

  @override
  String get enrollmentEditableTitle => 'Mode édition';

  @override
  String get enrollmentEditableMessage =>
      'Ce dossier est en cours (IN_PROGRESS). Les informations peuvent être modifiées.';

  @override
  String get studentChargesStepTitle => 'Frais de l\'élève';

  @override
  String get studentChargesStepSubtitle =>
      'Montants financiers appliqués à l\'élève';

  @override
  String get studentChargesLoading => 'Chargement des charges de l\'élève...';

  @override
  String get studentChargesRetry => 'Réessayer';

  @override
  String get studentChargesEmpty => 'Aucune charge disponible pour cet élève.';

  @override
  String get studentChargesFeeGridUnavailable =>
      'La grille tarifaire n\'est pas disponible sur cet appareil pour cette année. Synchronisez avant de poursuivre.';

  @override
  String get studentChargesTariffsWithheld =>
      'Les frais ne peuvent pas être calculés : votre compte n\'a pas accès à la grille tarifaire. Demandez à un compte habilité de synchroniser cet appareil.';

  @override
  String get studentChargesUnavailable =>
      'Impossible de charger les charges sans élève ou niveau cible.';

  @override
  String get studentChargesAmountColumn => 'Montant';

  @override
  String get studentChargesLabelColumn => 'Libellé';

  @override
  String get studentChargesActionsColumn => 'Actions';

  @override
  String get studentChargesAmountPaidLabel => 'Montant payé';

  @override
  String get studentChargesSaveAction => 'Enregistrer les charges';

  @override
  String get studentChargesSavingAction => 'Enregistrement des charges...';

  @override
  String get studentChargesSaveSuccess => 'Charges enregistrées avec succès.';

  @override
  String get studentChargesSaveHintBeforeContinue =>
      'Veuillez enregistrer les modifications des charges avant de continuer.';

  @override
  String get enrollmentReductionsSectionTitle => 'Réductions';

  @override
  String get studentChargesTotalLabel => 'Total';

  @override
  String get studentChargesHelperText =>
      'Les montants peuvent être modifiés ultérieurement depuis la fiche de l\'élève.';

  @override
  String get studentChargesNetworkError =>
      'Impossible de charger les charges. Vérifiez votre connexion internet.';

  @override
  String get studentChargesNotFound => 'Aucune charge trouvée pour cet élève.';

  @override
  String get studentChargesValidationError =>
      'Les informations de charges demandées sont invalides.';

  @override
  String get studentChargesUnauthorizedError =>
      'Vous n\'êtes pas autorisé à consulter ces charges.';

  @override
  String get studentChargesInvalidCredentialsError =>
      'Vos identifiants ne permettent pas d\'accéder aux charges.';

  @override
  String get studentChargesServerError =>
      'Le serveur est indisponible pour le moment.';

  @override
  String get studentChargesStorageError =>
      'Une erreur locale empêche l\'affichage des charges.';

  @override
  String get studentChargesAuthError =>
      'Une erreur d\'authentification empêche le chargement des charges.';

  @override
  String get studentChargesUnknownError =>
      'Une erreur inattendue est survenue lors du chargement des charges.';

  @override
  String get studentChargeStatusDue => 'À régler';

  @override
  String get studentChargeStatusPartial => 'Partiel';

  @override
  String get studentChargeStatusPaid => 'Payé';

  @override
  String get studentChargeFeeCodeTuition => 'Frais de scolarité';

  @override
  String get studentChargeFeeCodeRegistration => 'Frais d\'inscription';

  @override
  String get studentChargeFeeCodeEnrollment => 'Frais d\'enrôlement';

  @override
  String get studentChargeFeeCodeApplication => 'Frais de dossier';

  @override
  String get studentChargeFeeCodeAdmission => 'Frais d\'admission';

  @override
  String get studentChargeFeeCodeCanteen => 'Cantine';

  @override
  String get studentChargeFeeCodeTransport => 'Transport';

  @override
  String get studentChargeFeeCodeBoarding => 'Internat';

  @override
  String get studentChargeFeeCodeBooks => 'Livres et matériels';

  @override
  String get studentChargeFeeCodeUniform => 'Uniforme';

  @override
  String get studentChargeFeeCodeExamination => 'Frais d\'examen';

  @override
  String get studentChargeFeeCodeLabFee => 'Frais de laboratoire';

  @override
  String get studentChargeFeeCodeActivity => 'Frais d\'activités';

  @override
  String get studentChargeFeeCodeSports => 'Frais de sport';

  @override
  String get studentChargeFeeCodeLibrary => 'Frais de bibliothèque';

  @override
  String get studentChargeFeeCodeTechnology =>
      'Frais technologie / informatique';

  @override
  String get studentChargeFeeCodeDevelopment =>
      'Frais de développement / infrastructure';

  @override
  String get studentChargeFeeCodeInsurance => 'Assurance';

  @override
  String get studentChargeFeeCodeSecurityDeposit => 'Caution';

  @override
  String get studentChargeFeeCodeProcessingFee => 'Frais de traitement';

  @override
  String get studentChargeFeeCodeLatePaymentFee => 'Pénalité de retard';

  @override
  String get studentChargeFeeCodeRefund => 'Remboursement';

  @override
  String get studentChargeFeeCodeOther => 'Autre';

  @override
  String studentChargeDueAtLabel(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Échéance : $dateString';
  }

  @override
  String chargeDesignationWithTariffCode(String label, String code) {
    return '$label ($code)';
  }

  @override
  String get studentChargeFeeCodeFallback => 'Frais scolaire';

  @override
  String get finBillSubMenu => 'Encaissement';

  @override
  String finBillOvertitle(String year) {
    return 'Finances · encaissement · $year';
  }

  @override
  String get finBillTitle => 'Encaisser un parent';

  @override
  String get finBillSubtitle =>
      'Choisissez le cycle puis la classe, ou tapez directement le nom de l’élève.';

  @override
  String finBillToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reçus',
      one: '1 reçu',
      zero: '0 reçu',
    );
    return 'Encaissé aujourd’hui · $_temp0';
  }

  @override
  String get finBillCycleLabel => '1 · Cycle';

  @override
  String get finBillAllCycles => 'Tous les cycles';

  @override
  String get finBillLevelLabel => '2 · Classe';

  @override
  String get finBillLevelNeedsCycle => 'Choisissez un cycle';

  @override
  String get finBillWholeLevel => 'Toute la classe…';

  @override
  String get finBillStudentLabel => '3 · Élève';

  @override
  String get finBillAssistedSchool => 'saisie assistée';

  @override
  String get finBillAssistedCycle => 'saisie assistée dans le cycle';

  @override
  String get finBillAssistedLevel => 'saisie assistée dans la classe';

  @override
  String get finBillStudentHint => 'Nom, post-nom ou prénom de l’élève';

  @override
  String finBillSuggestHead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves trouvés',
      one: '1 élève trouvé',
    );
    return '$_temp0 · ↑ ↓ pour choisir, Entrée pour ouvrir';
  }

  @override
  String get finBillSuggestOpen => 'Ouvrir';

  @override
  String get finBillClearSearch => 'Effacer la recherche';

  @override
  String get finBillStartTitle => 'Quel élève encaissez-vous ?';

  @override
  String get finBillStartHint =>
      'Commencez par le cycle, ou tapez directement le nom de l’élève.';

  @override
  String finBillClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 classe',
    );
    return '$_temp0';
  }

  @override
  String finBillStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
      zero: 'Aucun élève',
    );
    return '$_temp0';
  }

  @override
  String finBillLevelsTitle(String cycle) {
    return 'Quelle classe en $cycle ?';
  }

  @override
  String get finBillLevelsHint =>
      'Ouvrez la classe de l’élève, ou tapez son nom.';

  @override
  String get finBillBackToCycles => 'Cycles';

  @override
  String finBillListTitle(String students, String scope) {
    return '$students · $scope';
  }

  @override
  String get finBillColStudent => 'Élève';

  @override
  String get finBillColLevel => 'Classe';

  @override
  String get finBillColPaid => 'Déjà payé';

  @override
  String get finBillColRemaining => 'Reste à payer';

  @override
  String get finBillNothingToPay => 'Rien à payer';

  @override
  String finBillOpenAccount(String name) {
    return 'Ouvrir le compte de $name';
  }

  @override
  String finBillRemoveFilter(String label) {
    return 'Retirer le filtre $label';
  }

  @override
  String finBillRange(String from, String to, String total) {
    return '$from–$to sur $total élèves';
  }

  @override
  String get finBillEmptyTitle => 'Aucun élève ne correspond';

  @override
  String get finBillEmptyHint =>
      'Vérifiez l’orthographe : nom, post-nom ou prénom.';

  @override
  String get finBillEmptyInScope =>
      'Personne de ce nom ici. Cherchez dans toute l’école ?';

  @override
  String get finBillSearchWholeSchool => 'Chercher dans toute l’école';

  @override
  String get finBillLoading => 'Chargement des élèves';

  @override
  String get finBillErrorTitle => 'Les élèves n’ont pas pu être lus';

  @override
  String get finBillErrorBody =>
      'La lecture des élèves de la tablette a échoué. Réessayez ; si cela se reproduit, signalez le code ci-dessous.';

  @override
  String get finBillRetry => 'Réessayer';

  @override
  String finBillAccountOvertitle(String level) {
    return 'Compte élève · $level';
  }

  @override
  String get finBillAccountCall => 'Appeler';

  @override
  String get finBillAccountCost => 'Coût de l’année';

  @override
  String get finBillAccountCostDetail => 'tous les frais de l’élève';

  @override
  String get finBillAccountPaid => 'Déjà payé';

  @override
  String finBillAccountPaidPercent(int percent) {
    return '$percent % du total';
  }

  @override
  String get finBillAccountRemaining => 'Reste à payer';

  @override
  String get finBillAccountRemainingDetail => 'jusqu’à la fin de l’année';

  @override
  String get finBillAccountCollect => 'Encaisser un paiement';

  @override
  String get finBillAccountStatement => 'Relevé de compte';

  @override
  String get finBillAccountBack => 'Retour à la liste';

  @override
  String finBillAccountWhere(String name) {
    return 'Où en est $name ?';
  }

  @override
  String finBillAccountLateCount(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements en retard',
      one: '1 paiement en retard',
    );
    return '$name a $_temp0.';
  }

  @override
  String get finBillAccountDueNowLabel => 'À régler maintenant : ';

  @override
  String get finBillAccountDueNowTail =>
      '. Voici ce qui était attendu et n’est pas encore payé.';

  @override
  String finBillAccountLateSince(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'depuis $days jours',
      one: 'depuis 1 jour',
      zero: 'aujourd’hui',
    );
    return 'Attendue le $date · $_temp0';
  }

  @override
  String get finBillAccountCollectLate => 'Encaisser ces retards';

  @override
  String get finBillAccountUpcoming => 'Ensuite, les prochaines échéances';

  @override
  String finBillAccountUpcomingWhen(String date, String when) {
    return 'Le $date · $when';
  }

  @override
  String get finBillAccountNoLate =>
      'Toutes les échéances passées sont réglées.';

  @override
  String get finBillAccountSettled =>
      'Plus rien à encaisser pour cet élève : tous les frais de l’année sont réglés. Merci au parent !';

  @override
  String get finBillAccountNoFees =>
      'Aucun frais n’est encore facturé à cet élève pour l’année.';

  @override
  String get finBillAccountFees => 'Frais de l’élève';

  @override
  String finBillAccountFeesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frais',
      one: '1 frais',
    );
    return 'Ce que coûte chaque frais, ce qui est payé, ce qui reste · $_temp0';
  }

  @override
  String get finBillAccountFeeCost => 'Coût';

  @override
  String get finBillAccountFeePaid => 'Payé';

  @override
  String get finBillAccountFeeLeft => 'Reste';

  @override
  String get finBillAccountSingleDue => 'Échéance';

  @override
  String finBillAccountInstallment(int rank) {
    return 'Tranche $rank';
  }

  @override
  String get finBillAccountStatePaid => 'Payée';

  @override
  String get finBillAccountStatePartial => 'Acompte';

  @override
  String finBillAccountAlreadyPaid(String amount) {
    return '$amount déjà versés';
  }

  @override
  String finBillAccountStatePartialOf(String amount) {
    return 'Payée en partie · $amount';
  }

  @override
  String finBillAccountAnd(String first, String second) {
    return '$first et $second';
  }

  @override
  String get finBillAccountStateToSettle => 'À régler';

  @override
  String get finBillAccountStateUpcoming => 'À venir';

  @override
  String get finBillAccountFeeSettled => 'Soldé';

  @override
  String get finBillAccountFeeOpen => 'Voir les versements de ce frais';

  @override
  String get finBillAccountPayments => 'Derniers paiements';

  @override
  String finBillAccountPaymentsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reçus',
      one: '1 reçu',
    );
    return '$_temp0 · du plus récent au plus ancien';
  }

  @override
  String get finBillAccountNoPayments =>
      'Aucun paiement enregistré pour cet élève. Le premier reçu apparaîtra ici.';

  @override
  String get finBillAccountToday => 'Aujourd’hui';

  @override
  String finBillAccountReceipt(String number) {
    return 'Reçu $number';
  }

  @override
  String get finBillAccountReceiptPending => 'Reçu en attente de numéro';

  @override
  String finBillAccountPaidBy(String name) {
    return 'payé par $name';
  }

  @override
  String finBillAccountCollectedBy(String name) {
    return 'encaissé par $name';
  }

  @override
  String finBillAccountLineSettled(String fee) {
    return '$fee · soldé';
  }

  @override
  String finBillAccountLinePartial(String fee) {
    return '$fee · acompte';
  }

  @override
  String get finBillAccountCancelled => 'Annulé';

  @override
  String get finBillAccountOpenReceipt => 'Ouvrir le reçu';

  @override
  String get finBillAccountErrorTitle => 'Le compte ne s’ouvre pas';

  @override
  String get finBillAccountNotEnrolled =>
      'Cet élève n’est pas inscrit sur l’année affichée.';

  @override
  String finBillAccountInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dans $days jours',
      one: 'demain',
      zero: 'aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String finBillAccountInMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'dans $months mois',
      one: 'dans 1 mois',
    );
    return '$_temp0';
  }

  @override
  String get finBillAccountNoDueDate => 'sans échéance';

  @override
  String finBillAccountPercent(int percent) {
    return '$percent %';
  }

  @override
  String finBillAccountMonthAbbr(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String finBillAccountWeekdayLong(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String finBillAccountClock(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.Hm(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String finCollectAlreadyPaid(String amount) {
    return '$amount déjà versés';
  }

  @override
  String finCollectDoneSub(String amount, String number) {
    return '$amount · reçu $number';
  }

  @override
  String finCollectDoneReceipt(String number, String time) {
    return 'Reçu $number · $time';
  }

  @override
  String finCollectDonePending(String receipt, String time) {
    return '$receipt · $time';
  }

  @override
  String get finCollectBackToAccount => 'Retour au compte';

  @override
  String get finCollectGivenOpen => 'Calculer la monnaie à rendre';

  @override
  String finCollectShortInstallment(int rank) {
    return 'T$rank';
  }

  @override
  String finCorrectRate(String level, String day, String rate) {
    return '$level · taux du $day : 1 \$ = $rate FC';
  }

  @override
  String finCorrectReceivedOn(String day, String time) {
    return 'Reçu le $day à $time';
  }

  @override
  String finCorrectMotive(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get finCorrectChooseStudent =>
      'Choisissez l’élève à qui revient ce versement';

  @override
  String get finCorrectAmount => 'Espèces du versement corrigé';

  @override
  String get finCorrectFailed =>
      'La correction n’a pas été enregistrée. Le versement d’origine n’a pas changé.';

  @override
  String get finCorrectOriginMissing =>
      'Ce versement ne se ressaisit pas depuis cette tablette. Il n’a pas été annulé.';

  @override
  String get finCorrectInProgress => 'Correction en cours';

  @override
  String get finCorrectAbandonTitle => 'Abandonner cette correction ?';

  @override
  String get finCorrectAbandonBody =>
      'Vos changements seront perdus. Le versement d’origine reste valable : rien n’a été annulé.';

  @override
  String get finCorrectAbandonStay => 'Continuer la correction';

  @override
  String get finCorrectClose => 'Fermer la correction';

  @override
  String get finCorrectBalanceChanged =>
      'Le reste à payer vient de changer : un versement est sans doute arrivé d’un autre poste. Rien n’a été annulé, vérifiez les montants.';

  @override
  String get finCollectOvertitle => 'Encaisser un paiement · espèces';

  @override
  String finCollectRate(String level, String rate) {
    return '$level · taux du jour 1 \$ = $rate FC';
  }

  @override
  String finCollectNoRate(String level) {
    return '$level · pas de taux du jour : chaque frais se paie dans sa devise';
  }

  @override
  String get finCollectClose => 'Fermer l’encaissement';

  @override
  String get finCollectCrumb => 'Encaisser';

  @override
  String get finCollectStep1Title => 'Que paie le parent ?';

  @override
  String get finCollectStep1Hint =>
      'Cochez les frais, puis dites pour chacun s’il paie en dollars ou en francs.';

  @override
  String get finCollectDueGroup => 'À régler maintenant';

  @override
  String get finCollectUpcomingGroup => 'Prochaines échéances';

  @override
  String get finCollectCheckAll => 'Tout cocher';

  @override
  String get finCollectUncheckAll => 'Tout décocher';

  @override
  String finCollectDueOn(String date) {
    return 'Échue le $date';
  }

  @override
  String finCollectDueAt(String date, String until) {
    return 'Échéance $date · $until';
  }

  @override
  String get finCollectSettledWhole => 'réglé en entier';

  @override
  String get finCollectDeposit => 'acompte';

  @override
  String finCollectOutOf(String amount) {
    return 'sur $amount';
  }

  @override
  String get finCollectSplitTitle =>
      'Réparti sur les tranches, la plus ancienne d’abord';

  @override
  String finCollectSplitLeft(String amount) {
    return 'reste $amount';
  }

  @override
  String get finCollectRemaining => 'reste à payer';

  @override
  String get finCollectPaysIn => 'Il paie en';

  @override
  String get finCollectDollars => '\$ · Dollars';

  @override
  String get finCollectFrancs => 'FC · Francs';

  @override
  String get finCollectConverted => 'converti';

  @override
  String get finCollectAmountPaid => 'Montant versé';

  @override
  String finCollectAll(String amount) {
    return 'Tout : $amount';
  }

  @override
  String get finCollectAllShort => 'Tout';

  @override
  String get finCollectValueUsd => 'Valeur à régler en dollars';

  @override
  String get finCollectValueCdf => 'Valeur à régler en francs';

  @override
  String get finCollectGivesCdf => 'Le parent donne en francs';

  @override
  String get finCollectGivesUsd => 'Le parent donne en dollars';

  @override
  String finCollectFormula(String from, String rate, String to) {
    return '$from × $rate = $to';
  }

  @override
  String finCollectFormulaChange(
    String due,
    String rate,
    String given,
    String change,
  ) {
    return '$due ÷ $rate → $given · à rendre $change';
  }

  @override
  String get finCollectSwap => 'Saisir l’autre montant';

  @override
  String get finCollectStep2Title => 'Qui paie ?';

  @override
  String get finCollectStep2Hint => 'Facultatif : le nom imprimé sur le reçu.';

  @override
  String get finCollectNoPayer => 'Aucun payeur · facultatif';

  @override
  String get finCollectNewPayer => 'Nouveau payeur';

  @override
  String finCollectPaidBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versements',
      one: '1 versement',
    );
    return '$_temp0';
  }

  @override
  String get finCollectPayerLastName => 'Nom';

  @override
  String get finCollectPayerMiddleName => 'Post-nom';

  @override
  String get finCollectPayerFirstName => 'Prénom';

  @override
  String get finCollectPayerPhone => 'Téléphone';

  @override
  String get finCollectPayerLink => 'Lien avec l’élève';

  @override
  String get finCollectLinkUncle => 'Oncle / tante';

  @override
  String get finCollectLinkSibling => 'Frère / sœur';

  @override
  String get finCollectPayerSave => 'Choisir ce payeur';

  @override
  String get finCollectPayerRequired => 'Nom, prénom et téléphone sont requis.';

  @override
  String get finCollectSummary => 'Récapitulatif';

  @override
  String get finCollectToReceive => 'À recevoir';

  @override
  String get finCollectToGiveBack => 'À rendre au parent';

  @override
  String get finCollectSubmit => 'Encaisser';

  @override
  String finCollectSubmitAmount(String amount) {
    return 'Encaisser $amount';
  }

  @override
  String get finCollectNeedOne => 'Cochez au moins un frais';

  @override
  String get finCollectBadAmount =>
      'Un montant est vide ou dépasse ce qui reste';

  @override
  String get finCollectConfirmOvertitle => 'Vérifiez avant d’encaisser';

  @override
  String get finCollectConfirmTitle => 'Confirmer l’encaissement';

  @override
  String get finCollectSettledFees => 'Frais réglés';

  @override
  String get finCollectSettled => 'soldée';

  @override
  String finCollectPartLeft(String amount) {
    return 'acompte · reste $amount';
  }

  @override
  String get finCollectCashToReceive => 'Espèces à recevoir';

  @override
  String get finCollectInDollars => 'En dollars';

  @override
  String get finCollectInFrancs => 'En francs';

  @override
  String get finCollectEdit => 'Modifier';

  @override
  String get finCollectDone => 'Paiement encaissé';

  @override
  String get finCollectInProgress => 'Encaissement en cours';

  @override
  String get finCollectAbandonTitle => 'Abandonner cet encaissement ?';

  @override
  String get finCollectAbandonBody =>
      'Les frais cochés et les montants saisis seront perdus. Rien n’a été encaissé.';

  @override
  String get finCollectAbandonStay => 'Continuer l’encaissement';

  @override
  String get finCollectAbandonLeave => 'Abandonner';

  @override
  String get finCollectNothing =>
      'Rien à encaisser : tous les frais sont soldés.';

  @override
  String get finCollectBalanceChanged =>
      'Le reste à payer vient de changer : un versement est sans doute arrivé d’un autre poste. Rien n’a été encaissé, vérifiez les montants.';

  @override
  String get finDashCorrectNotCash =>
      'Ce versement n’est pas en espèces : il ne se ressaisit pas d’ici. Annulez-le, puis encaissez de nouveau.';

  @override
  String finDashKeptFigures(String date) {
    return 'Relecture impossible : ces chiffres datent du $date.';
  }

  @override
  String finBillAccountRefundTitle(String amount) {
    return 'Remboursement à faire : $amount';
  }

  @override
  String get finBillAccountRefundBody =>
      'Un frais a baissé alors qu’il était déjà payé. Cette somme reste à rendre au parent.';

  @override
  String get finFeesNotReread =>
      'Le barème affiché n’a pas pu être relu : il se mettra à jour à la prochaine synchronisation.';

  @override
  String get finCollectFailed =>
      'L’encaissement n’a pas été enregistré. Rien n’a été encaissé.';

  @override
  String get finCollectGiven => 'Argent donné';

  @override
  String get finCollectChangeDue => 'Monnaie à rendre';

  @override
  String finCollectGivenShort(String amount) {
    return 'Il manque $amount';
  }

  @override
  String get finBillFeeSheetNone =>
      'Aucun versement sur ce frais pour l’instant.';

  @override
  String get finBillFeeSheetCollect => 'Encaisser ce frais';

  @override
  String get finBillFeeSheetClose => 'Fermer';

  @override
  String get finBillStatementConfirmTitle => 'Émettre le relevé de compte ?';

  @override
  String get finBillStatementConfirmBody =>
      'Chaque relevé reçoit un numéro : n’en émettez qu’un par demande du parent.';

  @override
  String get finBillStatementConfirmAction => 'Émettre le relevé';

  @override
  String get finBillStatementOffline =>
      'Le relevé s’émet en ligne : reconnectez la tablette.';

  @override
  String get facturationSearchTitle => 'Rechercher les élèves';

  @override
  String get facturationSearchHint =>
      'Renseignez le Prénom, Nom et Post-nom et/ou le Cycle/Niveau pour filtrer les résultats.';

  @override
  String get facturationSearchInvitationTitle => 'Aucune recherche en cours';

  @override
  String get facturationSearchInvitationMessage =>
      'Saisissez un nom ou un niveau ci-dessus pour afficher les élèves correspondants.';

  @override
  String get communicationPickAnnouncementTitle => 'Choisissez un communiqué';

  @override
  String get communicationPickAnnouncementMessage =>
      'Son message, son audience et sa diffusion s\'affichent ici, à côté de la liste.';

  @override
  String get facturationPickStudentTitle => 'Choisissez un élève';

  @override
  String get facturationPickStudentMessage =>
      'Son compte s\'affiche ici, à côté de la liste : frais, versements et solde.';

  @override
  String get facturationViewChargesLabel => 'Voir les charges';

  @override
  String get facturationActionsColumnLabel => 'Actions';

  @override
  String get facturationNoResultsDescription =>
      'Aucun élève ne correspond à ces critères. Modifiez le formulaire et relancez la recherche.';

  @override
  String get facturationEmptyEnrollmentWithheld =>
      'La liste des élèves relève du module Inscription, auquel ce profil n\'a pas accès : aucun élève ne peut être affiché ici, quels que soient les critères. Votre administrateur peut ouvrir cet accès.';

  @override
  String get facturationEmptyTitle => 'Aucun élève trouvé';

  @override
  String get facturationSearchHelpBanner =>
      'Recherchez toute une classe (cycle + niveau), ou un élève précis (un seul nom suffit).';

  @override
  String get facturationSearchCycleLabel => 'Cycle';

  @override
  String get facturationSearchLevelLabel => 'Niveau';

  @override
  String get facturationSearchLevelPlaceholder => 'Choisissez un cycle';

  @override
  String get feeControlSearchTitle => 'Contrôler un frais';

  @override
  String get feeControlSearchHelpBanner =>
      'Choisissez la classe puis le frais à contrôler. Le statut de paiement porte sur ce frais uniquement.';

  @override
  String get feeControlSearchClassGroupTitle => 'Classe et frais';

  @override
  String get feeControlSearchStudentGroupTitle => 'Affiner par élève';

  @override
  String get feeControlSearchStudentGroupHint => 'Facultatif';

  @override
  String get feeControlSearchCycleLabel => 'Cycle';

  @override
  String get feeControlSearchLevelLabel => 'Niveau';

  @override
  String get feeControlSearchLevelPlaceholder => 'Choisissez un cycle';

  @override
  String get feeControlClassroomLabel => 'Classe';

  @override
  String get feeControlClassroomPlaceholder => 'Choisissez un niveau';

  @override
  String get feeControlClassroomAll => 'Toutes les classes du niveau';

  @override
  String get feeControlClassroomEmptyForLevel =>
      'Aucune classe n\'est composée pour ce niveau : le contrôle porte sur tout le niveau.';

  @override
  String get feeControlClassroomWithheld =>
      'Les classes relèvent d\'un module auquel ce profil n\'a pas accès : le contrôle porte sur tout le niveau.';

  @override
  String get feeControlFeeLabel => 'Frais';

  @override
  String get feeControlFeePlaceholder => 'Choisissez un niveau';

  @override
  String get feeControlFeeEmptyForLevel =>
      'Aucun frais n\'est défini pour ce niveau.';

  @override
  String get feeControlFeeGridMissing =>
      'La grille tarifaire n\'est pas encore descendue sur cet appareil. Synchronisez pour pouvoir contrôler un frais.';

  @override
  String get feeControlFeeGridWithheld =>
      'La grille tarifaire relève d\'un module auquel ce profil n\'a pas accès : elle ne descendra pas sur cet appareil, quelle que soit la synchronisation. Votre administrateur peut ouvrir cet accès.';

  @override
  String get feeControlFeeLoadFailed =>
      'La liste des frais de ce niveau n\'a pas pu être lue sur cet appareil. Réessayez ; si le problème persiste, fermez puis rouvrez l\'application.';

  @override
  String get feeControlFeeLoadRetry => 'Réessayer';

  @override
  String feeControlFeeTrancheCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranches',
      one: '$count tranche',
    );
    return '$_temp0';
  }

  @override
  String get feeControlPaymentStatusLabel => 'Statut de paiement';

  @override
  String get feeControlPaymentStatusAll => 'Tous';

  @override
  String get feeControlViewDetailLabel => 'Voir la fiche financière';

  @override
  String get feeControlSummaryA11yLabel => 'Synthèse du contrôle des frais';

  @override
  String get feeControlSummaryStudents => 'Élèves concernés';

  @override
  String get feeControlInvitationTitle => 'Aucun contrôle en cours';

  @override
  String get feeControlInvitationMessage =>
      'Choisissez une classe puis un frais ci-dessus pour voir qui l\'a réglé.';

  @override
  String get feeControlEmptyTitle => 'Aucun élève trouvé';

  @override
  String get feeControlNoResultsDescription =>
      'Aucun élève ne correspond à ces critères. Modifiez le formulaire et relancez la recherche.';

  @override
  String get feeControlEmptyEnrollmentWithheld =>
      'Les élèves relèvent du module Inscription, auquel ce profil n\'a pas accès : le contrôle ne peut porter sur personne, quels que soient les critères. Votre administrateur peut ouvrir cet accès.';

  @override
  String get feeControlEmptyClassroomWithheld =>
      'La composition des classes relève d\'un module auquel ce profil n\'a pas accès : le contrôle par classe est impossible. Relancez sans filtrer par classe pour porter sur tout le niveau.';

  @override
  String get feeControlEmptyRosterMissing =>
      'La liste des élèves de cette classe n\'est pas encore descendue sur cet appareil. Synchronisez, puis relancez le contrôle.';

  @override
  String get feeControlEmptyNoLocalEnrollment =>
      'Aucun élève de cette classe n\'a de dossier d\'inscription local sur cette année. Synchronisez les inscriptions, puis relancez le contrôle.';

  @override
  String get feeControlNoChargeDescription =>
      'Aucun élève de cette classe ne porte ce frais : il n\'a pas encore été généré pour eux, ou il ne s\'applique pas à ce niveau.';

  @override
  String get feeControlEmptyNoEnrollmentForLevel =>
      'Aucun élève inscrit à ce niveau sur cet appareil. Si des inscriptions viennent d\'être saisies ailleurs, synchronisez puis relancez le contrôle.';

  @override
  String get feeControlNoChargeForLevelDescription =>
      'Aucun élève de ce niveau ne porte ce frais : il n\'a pas encore été généré pour eux, ou il ne leur est pas applicable.';

  @override
  String get feeControlDashboardCycleAll => 'Tous les cycles';

  @override
  String get recouvrementCyclesTitle => 'Où en est chaque niveau';

  @override
  String get recouvrementCyclesHint =>
      'Par cycle, dans l\'ordre de l\'école. Ouvrez un cycle pour voir ses niveaux.';

  @override
  String get recouvrementCycleUnplaced => 'Non rattachés à un cycle';

  @override
  String get recouvrementCycleExpand => 'Voir les niveaux de ce cycle';

  @override
  String get recouvrementCycleCollapse => 'Masquer les niveaux';

  @override
  String recouvrementCountSettled(int count) {
    return '$count tout payé';
  }

  @override
  String recouvrementCountPartial(int count) {
    return '$count partiellement';
  }

  @override
  String recouvrementCountNone(int count) {
    return '$count rien payé';
  }

  @override
  String recouvrementCountTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '$count élève',
    );
    return '$_temp0';
  }

  @override
  String recouvrementSettledPercent(int percent) {
    return '$percent %';
  }

  @override
  String recouvrementBreakdownA11y(
    String name,
    int settled,
    int total,
    int percent,
    int partial,
    int none,
  ) {
    return '$name : $settled sur $total élèves ont tout payé ($percent %), $partial en partie, $none rien';
  }

  @override
  String recouvrementLevelView(String level) {
    return 'Voir le détail : $level';
  }

  @override
  String get recouvrementControlBack => 'Retour au tableau de bord';

  @override
  String get facturationOffShellBack => 'Retour';

  @override
  String get feeControlDashboardLevelUnknown => 'Niveau non renseigné';

  @override
  String get feeControlDashboardLevelMissing => 'Niveau absent du référentiel';

  @override
  String get feeControlDashboardNoFeesTitle => 'Aucun frais facturé';

  @override
  String get feeControlDashboardNoFeesDescription =>
      'Aucune créance n\'existe sur cet appareil pour cette année. Synchronisez, puis rouvrez le tableau de bord.';

  @override
  String get feeControlDashboardEmptyTitle => 'Aucun élève concerné';

  @override
  String get feeControlDashboardEmptyDescription =>
      'Personne ne porte ce frais dans ce périmètre : il n\'a pas encore été généré, ou il ne s\'applique pas ici.';

  @override
  String feeControlDashboardUnbilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves inscrits ne portent pas ce frais',
      one: '$count élève inscrit ne porte pas ce frais',
    );
    return '$_temp0';
  }

  @override
  String feeControlDashboardRemaining(String amounts) {
    return 'Reste à recouvrer : $amounts';
  }

  @override
  String feeControlCriteriaFee(String label) {
    return 'Frais : $label';
  }

  @override
  String feeControlCriteriaClassroom(String label) {
    return 'Classe : $label';
  }

  @override
  String feeControlCriteriaStatus(String label) {
    return 'Statut : $label';
  }

  @override
  String facturationBalanceDuePill(String amount) {
    return '$amount dû';
  }

  @override
  String get facturationBalanceDueMultiCurrencyPill => 'Solde dû';

  @override
  String get facturationBalanceUpToDatePill => 'À jour';

  @override
  String get pendingSyncBadge => 'En attente de synchro';

  @override
  String facturationFreshnessAt(String time) {
    return 'Compte à jour à $time';
  }

  @override
  String get facturationFreshnessNever =>
      'Compte jamais synchronisé sur cet appareil';

  @override
  String facturationChargeLineRemainingSuffix(String amount) {
    return '$amount restant';
  }

  @override
  String facturationPaymentRecordedToast(String amount) {
    return 'Paiement de $amount enregistré';
  }

  @override
  String get facturationChargeStatementCopied =>
      'Relevé copié dans le presse-papiers';

  @override
  String get facturationChargeStatementEmpty =>
      'Aucun paiement à exporter pour ce frais.';

  @override
  String get facturationCsvHeaderFee => 'Frais';

  @override
  String get facturationCsvHeaderImputedAmount => 'Montant imputé (USD)';

  @override
  String get facturationDetailBackLabel => 'Retour aux comptes élèves';

  @override
  String get facturationDetailContextErrorTitle =>
      'Contexte de détail indisponible';

  @override
  String get facturationDetailContextErrorMessage =>
      'Les informations nécessaires pour afficher ce détail ne sont pas disponibles. Revenez à la liste puis relancez la consultation.';

  @override
  String get facturationDetailUnknownValue => '-';

  @override
  String get facturationDetailStudentSectionTitle => 'Informations de l\'élève';

  @override
  String get facturationDetailStudentLastName => 'Nom';

  @override
  String get facturationDetailStudentFirstName => 'Prénom';

  @override
  String get facturationDetailStudentSurname => 'Post-nom';

  @override
  String get facturationDetailStudentLevelGroup => 'Cycle';

  @override
  String get facturationDetailStudentLevel => 'Niveau';

  @override
  String get facturationDetailInfoTitle => 'Fiche financière';

  @override
  String get facturationDetailEyebrow => 'Compte élève';

  @override
  String get facturationDetailInfoSubtitle =>
      'Consultez les paiements récents et l\'état des charges de l\'élève.';

  @override
  String get facturationDetailHeaderKpiTotalDue => 'Total dû';

  @override
  String get facturationDetailHeaderKpiAlreadyPaid => 'Déjà payé';

  @override
  String get facturationDetailHeaderKpiRemaining => 'Reste à payer';

  @override
  String get facturationDetailInfoChipPayments => 'Paiements';

  @override
  String get facturationDetailInfoChipCharges => 'Charges';

  @override
  String get facturationDetailPaymentsSectionTitle => 'Derniers paiements';

  @override
  String get facturationDetailPaymentsSectionSubtitle =>
      'Historique des encaissements enregistrés pour cet élève.';

  @override
  String facturationDetailPaymentsRecordedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements enregistrés',
      one: '1 paiement enregistré',
      zero: 'Aucun paiement enregistré',
    );
    return '$_temp0';
  }

  @override
  String facturationDetailPaymentsRecordedWithTotal(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versements · $total',
      one: '1 versement · $total',
      zero: 'Aucun versement enregistré',
    );
    return '$_temp0';
  }

  @override
  String get facturationPaymentMethodCash => 'Espèces';

  @override
  String get facturationDetailCollectPaymentAction => 'Encaisser un paiement';

  @override
  String get facturationDetailPaymentsRetry => 'Réessayer';

  @override
  String get facturationDetailPaymentsEmpty =>
      'Aucun paiement n\'a été enregistré pour cet élève.';

  @override
  String get facturationDetailPaymentsWithheldSubtitle =>
      'Suivi tenu par la caisse.';

  @override
  String get facturationDetailPaymentsWithheld =>
      'Le détail des encaissements relève de la caisse : il n\'est pas affiché sur ce profil. Le total déjà payé, en haut de la fiche, reste exact.';

  @override
  String get facturationDetailPaymentPayerColumn => 'Payeur';

  @override
  String get facturationDetailPaymentPaidAtColumn => 'Date';

  @override
  String get facturationDetailPaymentAmountColumn => 'Montant';

  @override
  String get facturationDetailPaymentActionsColumn => 'Actions';

  @override
  String get facturationDetailViewPaymentLabel => 'Voir le détail du paiement';

  @override
  String get facturationDetailViewChargeLabel => 'Voir le détail de la charge';

  @override
  String get facturationPaymentDetailHeroTitle => 'Détail du paiement';

  @override
  String get facturationPaymentDetailHeroSubtitle =>
      'Consultez les informations de ce paiement et la répartition des montants alloués.';

  @override
  String get facturationPaymentInfoSectionTitle => 'Informations du paiement';

  @override
  String get facturationPaymentPayerLabel => 'Payeur';

  @override
  String get facturationPaymentPayerUnnamed => 'Sans payeur nommé';

  @override
  String get facturationPaymentLineReceiptPending =>
      'Reçu en attente de numéro';

  @override
  String get facturationPaymentAmountLabel => 'Montant global payé';

  @override
  String get facturationPaymentPaidAtLabel => 'Date de paiement';

  @override
  String get facturationPaymentAmountPaidLabel => 'Montant versé';

  @override
  String get facturationPaymentMethodLabel => 'Moyen de paiement';

  @override
  String get facturationPaymentCollectedByLabel => 'Encaissé par';

  @override
  String get facturationPaymentTicketNotPrinted =>
      'Jamais imprimé depuis cette tablette.';

  @override
  String facturationPaymentTicketPrintedAt(String date) {
    return 'Imprimé le $date';
  }

  @override
  String get facturationPaymentPrintTicketAction => 'Imprimer maintenant';

  @override
  String get facturationPaymentReprintTicketAction => 'Réimprimer le ticket';

  @override
  String get facturationPaymentReceiptLabel => 'Reçu n°';

  @override
  String get facturationPaymentStudentLabel => 'Élève';

  @override
  String get facturationPaymentDownloadReceiptLabel => 'Télécharger le reçu';

  @override
  String get facturationPaymentReceiptForbiddenHint =>
      'Vous n\'avez pas le droit d\'émettre cette pièce.';

  @override
  String get facturationPaymentReceiptPendingSyncHint =>
      'Le reçu sera disponible une fois le paiement synchronisé.';

  @override
  String get facturationPaymentReceiptNumberPending =>
      'En attente de synchronisation';

  @override
  String get facturationPaymentCloseLabel => 'Fermer';

  @override
  String get facturationPaymentAllocationsSectionTitle =>
      'Répartition par frais';

  @override
  String get facturationPaymentAllocationsSectionSubtitle =>
      'Liste des charges couvertes par ce paiement.';

  @override
  String get facturationPaymentAllocationsTotalLabel => 'Total alloué';

  @override
  String get facturationPaymentAllocationsEmpty =>
      'Aucune allocation n\'a été trouvée pour ce paiement.';

  @override
  String get facturationPaymentAllocationsConsistencyOk =>
      'La somme des allocations est cohérente avec le montant global payé.';

  @override
  String get facturationPaymentAllocationsConsistencyWarning =>
      'Incohérence détectée : la somme des allocations ne correspond pas au montant global payé.';

  @override
  String get facturationPaymentAllocationsNetworkError =>
      'Impossible de charger les allocations du paiement. Vérifiez votre connexion internet.';

  @override
  String get facturationPaymentAllocationsNotFound =>
      'Aucune allocation trouvée pour ce paiement.';

  @override
  String get facturationPaymentAllocationsValidationError =>
      'Les informations demandées pour les allocations sont invalides.';

  @override
  String get facturationPaymentAllocationsUnauthorizedError =>
      'Vous n\'êtes pas autorisé à consulter les allocations de ce paiement.';

  @override
  String get facturationPaymentAllocationsInvalidCredentialsError =>
      'Vos identifiants ne permettent pas d\'accéder aux allocations de ce paiement.';

  @override
  String get facturationPaymentAllocationsServerError =>
      'Le serveur est indisponible pour le moment.';

  @override
  String get facturationPaymentAllocationsStorageError =>
      'Une erreur locale empêche l\'affichage des allocations.';

  @override
  String get facturationPaymentAllocationsAuthError =>
      'Une erreur d\'authentification empêche le chargement des allocations.';

  @override
  String get facturationPaymentAllocationsUnknownError =>
      'Une erreur inattendue est survenue lors du chargement des allocations.';

  @override
  String get facturationDetailChargesSectionTitle => 'Frais de l\'élève';

  @override
  String get facturationDetailChargesSectionSubtitle =>
      'Répartition des montants attendus, payés et restants.';

  @override
  String facturationDetailChargesSummary(
    int feeCount,
    int trancheCount,
    int unsettledCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      feeCount,
      locale: localeName,
      other: '$feeCount frais',
      one: '1 frais',
      zero: 'Aucun frais',
    );
    String _temp1 = intl.Intl.pluralLogic(
      trancheCount,
      locale: localeName,
      other: '$trancheCount tranches',
      one: '1 tranche',
    );
    String _temp2 = intl.Intl.pluralLogic(
      unsettledCount,
      locale: localeName,
      other: '$unsettledCount restent à régler',
      one: '1 reste à régler',
      zero: 'tout est soldé',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String get facturationDetailChargesRetry => 'Réessayer';

  @override
  String get facturationDetailChargesEmpty =>
      'Aucune charge n\'a été trouvée pour cet élève.';

  @override
  String get facturationDetailChargeLabelColumn => 'Libellé';

  @override
  String get facturationDetailChargeExpectedAmountColumn => 'Attendu';

  @override
  String get facturationDetailChargePaidAmountColumn => 'Payé';

  @override
  String get facturationDetailChargeRemainingAmountColumn => 'Reste';

  @override
  String get facturationDetailChargeStatusColumn => 'Statut';

  @override
  String get facturationDetailChargeTotalsLabel => 'Totaux';

  @override
  String get facturationPaymentsNetworkError =>
      'Impossible de charger les paiements. Vérifiez votre connexion internet.';

  @override
  String get facturationPaymentsNotFound =>
      'Aucun paiement trouvé pour cet élève.';

  @override
  String get facturationPaymentsValidationError =>
      'Les informations demandées pour les paiements sont invalides.';

  @override
  String get facturationPaymentsUnauthorizedError =>
      'Vous n\'êtes pas autorisé à consulter ces paiements.';

  @override
  String get facturationPaymentsInvalidCredentialsError =>
      'Vos identifiants ne permettent pas d\'accéder aux paiements.';

  @override
  String get facturationPaymentsServerError =>
      'Le serveur est indisponible pour le moment.';

  @override
  String get facturationPaymentsStorageError =>
      'Une erreur locale empêche l\'affichage des paiements.';

  @override
  String get facturationPaymentsAuthError =>
      'Une erreur d\'authentification empêche le chargement des paiements.';

  @override
  String get facturationPaymentsUnknownError =>
      'Une erreur inattendue est survenue lors du chargement des paiements.';

  @override
  String get facturationCopyStatementLabel => 'Copier le relevé';

  @override
  String get facturationChargeDetailBackLabel => 'Retour au compte de l\'élève';

  @override
  String get facturationChargeDetailHeroTitle => 'Détail du frais';

  @override
  String get facturationChargeDetailHeroSubtitle =>
      'Consultez l\'état de cette charge et les paiements qui y ont été alloués.';

  @override
  String get facturationChargeDetailInfoSectionTitle =>
      'Informations de la charge';

  @override
  String get facturationChargeDetailExpectedAmountLabel => 'Montant attendu';

  @override
  String get facturationChargeDetailPaidAmountLabel => 'Montant payé';

  @override
  String get facturationChargeDetailRemainingAmountLabel => 'Reste à payer';

  @override
  String get facturationChargeDetailStatusLabel => 'Statut';

  @override
  String get facturationChargeDetailAllocationsSectionTitle =>
      'Paiements affectés';

  @override
  String get facturationChargeDetailAllocationsSectionSubtitle =>
      'Détail des paiements alloués à cette charge.';

  @override
  String get facturationChargeDetailAllocationLabelColumn => 'Allocation';

  @override
  String get facturationChargeDetailAllocationsTotalLabel => 'Total alloué';

  @override
  String get facturationChargeDetailAllocationsEmpty =>
      'Aucune allocation n\'a été trouvée pour cette charge.';

  @override
  String get facturationChargeDetailAllocationsWithheld =>
      'L\'imputation des versements relève de la caisse : elle n\'est pas détaillée sur ce profil. Le montant déjà payé, ci-dessus, reste exact.';

  @override
  String get facturationChargeDetailAllocationsRetry => 'Réessayer';

  @override
  String get facturationChargeDetailAllocationsNetworkError =>
      'Impossible de charger les allocations. Vérifiez votre connexion internet.';

  @override
  String get facturationChargeDetailAllocationsNotFound =>
      'Aucune allocation trouvée pour cette charge.';

  @override
  String get facturationChargeDetailAllocationsValidationError =>
      'Les informations demandées pour les allocations sont invalides.';

  @override
  String get facturationChargeDetailAllocationsUnauthorizedError =>
      'Vous n\'êtes pas autorisé à consulter les allocations de cette charge.';

  @override
  String get facturationChargeDetailAllocationsInvalidCredentialsError =>
      'Vos identifiants ne permettent pas d\'accéder aux allocations de cette charge.';

  @override
  String get facturationChargeDetailAllocationsServerError =>
      'Le serveur est indisponible pour le moment.';

  @override
  String get facturationChargeDetailAllocationsStorageError =>
      'Une erreur locale empêche l\'affichage des allocations.';

  @override
  String get facturationChargeDetailAllocationsAuthError =>
      'Une erreur d\'authentification empêche le chargement des allocations.';

  @override
  String get facturationChargeDetailAllocationsUnknownError =>
      'Une erreur inattendue est survenue lors du chargement des allocations.';

  @override
  String get facturationChargeDetailContextErrorTitle =>
      'Contexte de détail de charge indisponible';

  @override
  String get facturationChargeDetailContextErrorMessage =>
      'Les informations nécessaires pour afficher cette charge ne sont pas disponibles. Revenez à la liste puis relancez la consultation.';

  @override
  String get facturationCreatePaymentBackLabel =>
      'Retour au compte de l\'élève';

  @override
  String get facturationCreatePaymentHeroTitle => 'Nouveau paiement';

  @override
  String get facturationCreatePaymentHeroSubtitle =>
      'Renseignez les informations du payeur et les allocations pour enregistrer un paiement.';

  @override
  String get facturationCreatePaymentPayerSectionTitle =>
      'Informations du payeur';

  @override
  String get facturationCreatePaymentEyebrow => 'Encaissement';

  @override
  String get facturationCreatePaymentContextErrorTitle =>
      'Encaissement indisponible';

  @override
  String get facturationCreatePaymentContextErrorMessage =>
      'Les informations nécessaires à cet encaissement ne sont pas disponibles. Revenez à la fiche de l\'élève puis relancez l\'encaissement.';

  @override
  String get facturationCreatePaymentPayerLastNameLabel => 'Nom';

  @override
  String get facturationCreatePaymentPayerLastNameHint => 'Entrez le nom';

  @override
  String get facturationCreatePaymentPayerFirstNameLabel => 'Prénom';

  @override
  String get facturationCreatePaymentPayerFirstNameHint => 'Entrez le prénom';

  @override
  String get facturationCreatePaymentPayerMiddleNameLabel =>
      'Post-nom (optionnel)';

  @override
  String get facturationCreatePaymentPayerMiddleNameHint =>
      'Entrez le post-nom';

  @override
  String get facturationCreatePaymentPayerFieldRequired =>
      'Ce champ est obligatoire';

  @override
  String get facturationCreatePaymentPayerPhoneLabel => 'Téléphone du payeur';

  @override
  String get facturationCreatePaymentPayerOptionalNotice =>
      'Ces informations sont facultatives : un versement peut être encaissé sans nommer le payeur. Le reçu, lui, porte toujours l\'élève et les frais réglés.';

  @override
  String get facturationCreatePaymentPayerPickAction => 'Choisir un payeur';

  @override
  String get facturationCreatePaymentKnownPayerLabel => 'Payeur déjà connu';

  @override
  String get facturationCreatePaymentKnownPayerPlaceholder =>
      'Choisir dans la liste';

  @override
  String get facturationCreatePaymentOtherPayerAction =>
      'Chercher un autre payeur';

  @override
  String get facturationCreatePaymentPayerPickHelp =>
      'Reprenez un payeur déjà venu à la caisse, ou saisissez-le ci-dessous.';

  @override
  String get facturationPayerSearchDialogEyebrow => 'Encaissement';

  @override
  String get facturationPayerSearchDialogTitle => 'Choisir un payeur';

  @override
  String get facturationPayerSearchModeSemantics => 'Mode de recherche';

  @override
  String get facturationPayerSearchModeByPhone => 'Par numéro';

  @override
  String get facturationPayerSearchModeByIdentity => 'Par identité';

  @override
  String get facturationPayerSearchPhoneHint =>
      'Le numéro suffit, même partiel : « 8169 » remonte tous les payeurs concernés.';

  @override
  String get facturationPayerSearchIdentityHint =>
      'Un seul mot suffit — nom, post-nom ou prénom. Les accents sont ignorés.';

  @override
  String get facturationPayerSearchAction => 'Rechercher';

  @override
  String get facturationPayerSearchSuggestionsTitle =>
      'Déjà connus pour cet élève';

  @override
  String get facturationPayerSearchResultsTitle => 'Résultats';

  @override
  String get facturationPayerSearchResultsPlaceholder =>
      'Les payeurs correspondants s\'afficheront ici.';

  @override
  String get facturationPayerSearchEmptyTitle => 'Aucun payeur trouvé';

  @override
  String get facturationPayerSearchEmptyDescription =>
      'Aucun payeur ne correspond à ces critères. Vérifiez la saisie, ou fermez cette fenêtre pour le saisir à la main.';

  @override
  String get facturationPayerSearchErrorRetry => 'Réessayer';

  @override
  String get facturationPayerSearchOriginGuardian =>
      'Tuteur de l\'élève — n\'a encore rien payé';

  @override
  String facturationPayerSearchPaymentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versements',
      one: '1 versement',
    );
    return '$_temp0';
  }

  @override
  String facturationPayerSearchLastPaidAt(String date) {
    return 'dernier le $date';
  }

  @override
  String get facturationPayerSearchUnknownPhone => 'Numéro inconnu';

  @override
  String facturationPayerSearchSelectSemantics(String name) {
    return 'Choisir $name comme payeur';
  }

  @override
  String get facturationCreatePaymentDetailsSectionTitle =>
      'Détails du paiement';

  @override
  String get facturationCreatePaymentDetailsSectionSubtitle =>
      'Saisissez le montant reçu, la devise et la date du paiement.';

  @override
  String get facturationCreatePaymentReceivedAmountLabel => 'Montant reçu';

  @override
  String get facturationCreatePaymentReceivedAmountHint => 'Ex : 200';

  @override
  String get facturationCreatePaymentCurrencyLabel => 'Devise';

  @override
  String get facturationCreatePaymentCurrencyReadOnlyHint =>
      'Plusieurs devises détectées : valeur en lecture seule.';

  @override
  String get facturationCreatePaymentCurrencyUnavailable =>
      'Devise indisponible';

  @override
  String get facturationCreatePaymentDateLabel => 'Date du paiement';

  @override
  String get facturationCreatePaymentAllocationSectionTitle =>
      'Allocations de paiement';

  @override
  String get facturationCreatePaymentAllocationSectionSubtitle =>
      'Associez un montant à une ou plusieurs charges de l\'élève.';

  @override
  String get facturationCreatePaymentAddAllocationLabel =>
      'Ajouter une allocation';

  @override
  String get facturationCreatePaymentAllChargesPaid =>
      'Toutes les charges de cet élève sont déjà réglées.';

  @override
  String get facturationCreatePaymentChargesUnavailable =>
      'Aucune charge disponible. Revenez à la liste et recommencez.';

  @override
  String get facturationCollectPreflightMessage =>
      'Vérification des encaissements récents…';

  @override
  String get facturationCreatePaymentChargeDropdownHint =>
      'Sélectionnez une charge';

  @override
  String get facturationCreatePaymentAmountLabel => 'Montant à payer';

  @override
  String get facturationCreatePaymentAmountHint => 'Ex : 5000';

  @override
  String get facturationCreatePaymentAmountRequired =>
      'Le montant est obligatoire';

  @override
  String get facturationCreatePaymentAmountInvalid =>
      'Veuillez entrer un nombre valide';

  @override
  String get facturationCreatePaymentAmountExceedsRemaining =>
      'Le montant ne peut pas dépasser le restant à payer';

  @override
  String get facturationCreatePaymentAmountMustBePositive =>
      'Le montant doit être supérieur à zéro';

  @override
  String get facturationCreatePaymentBeforeLabel => 'Avant paiement';

  @override
  String get facturationCreatePaymentAfterLabel => 'Après paiement';

  @override
  String get facturationCreatePaymentRemoveAllocationConfirmTitle =>
      'Confirmer la suppression';

  @override
  String facturationCreatePaymentRemoveAllocationConfirmMessage(
    int allocationIndex,
  ) {
    return 'Voulez-vous vraiment supprimer l\'allocation n° $allocationIndex ? Cette action est irréversible.';
  }

  @override
  String get facturationCreatePaymentRemoveAllocationConfirmAction =>
      'Supprimer';

  @override
  String get facturationCreatePaymentSubmitLabel => 'Valider le paiement';

  @override
  String get facturationCreatePaymentNoAllocations =>
      'Ajoutez au moins une allocation pour valider le paiement.';

  @override
  String get facturationCreatePaymentConfirmTitle => 'Confirmer le paiement';

  @override
  String get facturationCreatePaymentConfirmMessage =>
      'Cette opération est irréversible. Confirmez-vous l\'enregistrement de ce paiement ?';

  @override
  String get facturationCreatePaymentConfirmCancel => 'Annuler';

  @override
  String get facturationCreatePaymentConfirmValidate => 'Confirmer';

  @override
  String get facturationCreatePaymentCloseConfirmTitle =>
      'Fermer l\'encaissement ?';

  @override
  String get facturationCreatePaymentCloseConfirmMessage =>
      'Les informations saisies seront perdues si vous fermez maintenant.';

  @override
  String get facturationCreatePaymentCloseConfirmAction => 'Fermer';

  @override
  String get facturationCreatePaymentCloseConfirmCancel =>
      'Continuer la saisie';

  @override
  String get facturationCreatePaymentSuccessMessage =>
      'Paiement enregistré avec succès.';

  @override
  String get facturationCreatePaymentExpectedLabel => 'Montant attendu';

  @override
  String get facturationCreatePaymentPaidLabel => 'Déjà payé';

  @override
  String get facturationCreatePaymentRemainingLabel => 'Restant';

  @override
  String get facturationCreatePaymentStatusLabel => 'Statut';

  @override
  String get facturationCreatePaymentChargeImpactTitle =>
      'Impact sur la charge';

  @override
  String facturationCreatePaymentChargeRemainingHelper(String remainingAmount) {
    return 'Restant sur cette charge : $remainingAmount';
  }

  @override
  String get facturationCreatePaymentPayAllAction => 'Tout payer';

  @override
  String get facturationCreatePaymentDistributionTrackerIdle =>
      'Saisissez au moins une allocation pour calculer le total paiements.';

  @override
  String facturationCreatePaymentFooterTotalPayments(String allocatedAmount) {
    return 'Total paiements : $allocatedAmount';
  }

  @override
  String get facturationCreatePaymentNetworkError =>
      'Vérifiez votre connexion et réessayez.';

  @override
  String get facturationCreatePaymentNotFoundError =>
      'La ressource demandée est introuvable.';

  @override
  String get facturationCreatePaymentValidationError =>
      'Les données saisies sont invalides. Vérifiez le formulaire.';

  @override
  String get facturationCreatePaymentUnauthorizedError =>
      'Vous n\'êtes pas autorisé à effectuer cette opération.';

  @override
  String get facturationCreatePaymentInvalidCredentialsError =>
      'Vos identifiants ne permettent pas d\'enregistrer ce paiement.';

  @override
  String get facturationCreatePaymentServerError =>
      'Le serveur est indisponible. Réessayez plus tard.';

  @override
  String get facturationCreatePaymentStorageError =>
      'Une erreur de stockage est survenue.';

  @override
  String get facturationCreatePaymentAuthError =>
      'Une erreur d\'authentification est survenue.';

  @override
  String get facturationCreatePaymentUnknownError =>
      'Une erreur inattendue est survenue.';

  @override
  String get facturationCreatePaymentNoChargesAvailable =>
      'Aucune charge non réglée disponible pour cet élève.';

  @override
  String get facturationCreatePaymentChargesToSettleTitle => 'Frais à régler';

  @override
  String get facturationCreatePaymentChargesToSettleSubtitle =>
      'Cochez les frais à régler et ajustez les montants.';

  @override
  String get facturationCreatePaymentAllFeesSettled =>
      'Tous les frais sont déjà soldés.';

  @override
  String facturationCreatePaymentChargeDue(String amount) {
    return 'Dû $amount';
  }

  @override
  String facturationCreatePaymentChargePaid(String amount) {
    return 'Déjà payé $amount';
  }

  @override
  String facturationCreatePaymentChargeRemaining(String amount) {
    return 'Restant $amount';
  }

  @override
  String get finFeesSubMenu => 'Frais et échéances';

  @override
  String finFeesOvertitle(String year) {
    return 'Finances · année scolaire $year';
  }

  @override
  String get finFeesTitle => 'Frais et échéances';

  @override
  String get finFeesSubtitle =>
      'Ce que coûte une classe sur l\'année, et quand chaque tranche doit être payée.';

  @override
  String get finFeesViewByClass => 'Par classe';

  @override
  String get finFeesViewGrid => 'Grille de l\'école';

  @override
  String get finFeesViewsA11y => 'Vue du barème';

  @override
  String get finFeesGridIntro =>
      'Toutes les classes de l\'école et leurs frais. Touchez un montant pour le modifier, une case vide pour ajouter le frais à la classe.';

  @override
  String get finFeesPrintClass => 'Imprimer pour les parents';

  @override
  String get finFeesPrintGrid => 'Imprimer la grille tarifaire';

  @override
  String get finFeesNewFee => 'Nouveau frais';

  @override
  String get finFeesCycle => 'Cycle';

  @override
  String get finFeesClass => 'Classe';

  @override
  String get finFeesNeedsNetwork =>
      'Réseau requis : le barème s\'enregistre en ligne.';

  @override
  String get finFeesPrintNeedsNetwork =>
      'Réseau requis : la pièce est composée par le serveur.';

  @override
  String get finFeesOfflineNote =>
      'Hors ligne : dernier barème connu. Le modifier et l\'imprimer demandent le réseau.';

  @override
  String get finFeesMarkerTotal => 'Total de l\'année';

  @override
  String finFeesMarkerTotalDetail(int fees, int installments) {
    String _temp0 = intl.Intl.pluralLogic(
      installments,
      locale: localeName,
      other: '$installments échéances',
      one: '1 échéance',
      zero: 'aucune échéance',
    );
    return '$fees frais · $_temp0';
  }

  @override
  String get finFeesMarkerEnrollment => 'À payer à l\'inscription';

  @override
  String get finFeesMarkerEnrollmentDetail => 'avant l\'entrée en classe';

  @override
  String finFeesMarkerDue(String date) {
    return 'Déjà échu au $date';
  }

  @override
  String get finFeesMarkerDueDetail => 'exigible d\'un élève à jour';

  @override
  String get finFeesMarkerNext => 'Prochaine échéance';

  @override
  String finFeesMarkerNextDetail(String fee, int rank, String amount) {
    return '$fee · tranche $rank · $amount';
  }

  @override
  String get finFeesYearOver => 'année terminée';

  @override
  String finFeesMarkerA11y(String label, String value, String detail) {
    return '$label : $value. $detail. Toucher pour retrouver le frais.';
  }

  @override
  String finFeesPanelTitle(String level) {
    return 'Frais · $level';
  }

  @override
  String get finFeesPanelSubtitle =>
      'Chaque frais et son découpage en échéances';

  @override
  String get finFeesCurrencyUsd => 'dollars';

  @override
  String get finFeesCurrencyCdf => 'francs';

  @override
  String get finFeesOnce => 'en une fois';

  @override
  String finFeesInstallmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échéances',
      one: '1 échéance',
    );
    return '$_temp0';
  }

  @override
  String get finFeesDuePill => 'échu';

  @override
  String get finFeesYearTotal => 'Total de l\'année';

  @override
  String get finFeesEmptyTitle => 'Aucun frais pour cette classe';

  @override
  String get finFeesEmptyMessage => 'Créez le premier frais et son échéancier.';

  @override
  String finFeesEditFeeA11y(String fee) {
    return 'Modifier $fee';
  }

  @override
  String finFeesFoldA11y(String fee) {
    return 'Replier ou déplier $fee';
  }

  @override
  String finFeesPercent(int percent) {
    return '$percent %';
  }

  @override
  String get finFeesScheduleTitle => 'Échéancier de l\'année';

  @override
  String get finFeesScheduleSubtitle =>
      'Touchez une échéance pour retrouver son frais';

  @override
  String finFeesScheduleHover(String fee) {
    return 'Survol : « $fee »';
  }

  @override
  String get finFeesFilterAll => 'Toutes';

  @override
  String get finFeesFilterDue => 'Échues';

  @override
  String get finFeesFilterUpcoming => 'À venir';

  @override
  String finFeesCumulative(String amount) {
    return 'cumul : $amount';
  }

  @override
  String get finFeesNextPill => 'prochaine échéance';

  @override
  String finFeesInstallmentOf(int index, int count) {
    return 'Échéance $index sur $count';
  }

  @override
  String get finFeesSinglePayment => 'Paiement unique';

  @override
  String get finFeesPayable => 'exigible';

  @override
  String get finFeesScheduleEmpty => 'Aucune échéance pour ce filtre';

  @override
  String finFeesCompareTitle(String cycle) {
    return 'Comparer les classes · $cycle';
  }

  @override
  String get finFeesCompareSubtitle =>
      'Total de chaque frais par classe ; touchez une classe pour l\'afficher';

  @override
  String get finFeesCompareFee => 'Frais';

  @override
  String get finFeesCompareTotal => 'Total';

  @override
  String finFeesGridCycleMeta(int classes, int fees) {
    String _temp0 = intl.Intl.pluralLogic(
      classes,
      locale: localeName,
      other: '$classes classes',
      one: '1 classe',
    );
    return '$_temp0 · $fees frais';
  }

  @override
  String get finFeesGridForCycle => 'Frais pour ce cycle';

  @override
  String finFeesGridCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échéances',
      one: '1 échéance',
    );
    return 'Calendrier des échéances · $_temp0';
  }

  @override
  String get finFeesGridClass => 'Classe';

  @override
  String finFeesGridInCurrency(String currency) {
    return 'en $currency';
  }

  @override
  String finFeesGridAdd(String fee, String level) {
    return 'Ajouter $fee en $level';
  }

  @override
  String get finFeesGridEmpty => 'Aucun frais dans ce cycle';

  @override
  String finFeesEditorNewEyebrow(String year) {
    return 'Nouveau frais · année $year';
  }

  @override
  String finFeesEditorEditEyebrow(String level) {
    return 'Modifier le frais · $level';
  }

  @override
  String finFeesEditorAddEyebrow(String level) {
    return 'Ajouter le frais · $level';
  }

  @override
  String get finFeesEditorName => 'Nom du frais';

  @override
  String get finFeesEditorNameHint => 'Ex. Frais d\'examen d\'État';

  @override
  String finFeesEditorTotal(String symbol) {
    return 'Montant total ($symbol)';
  }

  @override
  String get finFeesEditorNature => 'Nature du frais';

  @override
  String get finFeesEditorCurrency => 'Devise du frais';

  @override
  String get finFeesEditorUsd => '\$ · dollars';

  @override
  String get finFeesEditorCdf => 'FC · francs';

  @override
  String finFeesEditorInstallments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranches',
      one: '1 tranche',
    );
    return 'Échéances · $_temp0';
  }

  @override
  String get finFeesEditorSplit => 'Répartir à parts égales';

  @override
  String get finFeesEditorDueDate => 'Date d\'échéance';

  @override
  String finFeesEditorAmount(String symbol) {
    return 'Montant ($symbol)';
  }

  @override
  String get finFeesEditorAddInstallment => 'Ajouter une échéance';

  @override
  String finFeesEditorRemoveInstallment(int index) {
    return 'Retirer l\'échéance $index';
  }

  @override
  String get finFeesEditorTotalFirst => 'Saisissez d\'abord le total';

  @override
  String finFeesEditorRemaining(String amount) {
    return 'Il reste $amount';
  }

  @override
  String finFeesEditorExceeded(String amount) {
    return 'Dépassement de $amount';
  }

  @override
  String finFeesEditorBalanced(String amount) {
    return '✓ Échéances = total ($amount)';
  }

  @override
  String get finFeesEditorLevels => 'Pour quels niveaux ?';

  @override
  String finFeesEditorLevelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count niveaux',
      one: '1 niveau',
      zero: 'aucun niveau',
    );
    return '$_temp0';
  }

  @override
  String get finFeesEditorClasses => 'Classes';

  @override
  String get finFeesEditorClassesHint => 'Choisir une ou plusieurs classes';

  @override
  String get finFeesEditorCycleHint =>
      'Changez de cycle pour ajouter des classes d\'un autre cycle : la sélection est conservée.';

  @override
  String finFeesEditorRemoveLevel(String level) {
    return 'Retirer $level';
  }

  @override
  String get finFeesEditorScope => 'Appliquer la modification à';

  @override
  String get finFeesEditorScopeIdentity =>
      'Le nom, la nature et la devise valent pour toutes les classes de ce frais ; ce choix ne règle que l\'échéancier.';

  @override
  String finFeesEditorScopeLevel(String level) {
    return '$level seulement';
  }

  @override
  String finFeesEditorScopeCycle(String cycle, int count) {
    return 'Toutes les classes du $cycle ($count)';
  }

  @override
  String get finFeesEditorRetro =>
      'La modification vaut aussi pour les élèves déjà inscrits : leurs montants changent.';

  @override
  String get finFeesEditorRetroNew =>
      'Les élèves déjà inscrits sur les niveaux choisis seront facturés de ce frais dès l\'enregistrement.';

  @override
  String get finFeesEditorRetroLower =>
      'Un montant baisse : ce qui a déjà été payé en trop passe sur la prochaine tranche ouverte de la même devise, sinon il devient un remboursement à faire.';

  @override
  String get finFeesEditorDelete => 'Supprimer ce frais';

  @override
  String finFeesEditorDeleteTitle(String fee, String level) {
    return 'Supprimer « $fee » de $level ?';
  }

  @override
  String get finFeesEditorDeleteMessage =>
      'Les paiements déjà reçus pour ce frais restent dans la caisse.';

  @override
  String get finFeesEditorDeleteRetro =>
      'Les tranches pas encore payées sont retirées des élèves ; un acompte déjà versé passe sur la prochaine tranche ouverte de la même devise, sinon il devient un remboursement à faire.';

  @override
  String get finFeesEditorKeep => 'Garder le frais';

  @override
  String get finFeesEditorConfirmDelete => 'Supprimer';

  @override
  String get finFeesEditorCancel => 'Annuler';

  @override
  String get finFeesEditorSave => 'Enregistrer';

  @override
  String get finFeesEditorCreate => 'Créer le frais';

  @override
  String get finFeesEditorAdd => 'Ajouter le frais';

  @override
  String get finFeesEditorClose => 'Fermer';

  @override
  String get finFeesErrName => 'Donnez un nom au frais.';

  @override
  String get finFeesErrTotal => 'Indiquez le montant total.';

  @override
  String get finFeesErrDate => 'Chaque échéance doit avoir une date.';

  @override
  String finFeesErrOutOfYear(String year) {
    return 'Les dates doivent tomber dans l\'année $year.';
  }

  @override
  String get finFeesErrOrder =>
      'Les échéances doivent se suivre dans le temps.';

  @override
  String get finFeesErrAmount => 'Chaque échéance doit avoir un montant.';

  @override
  String finFeesErrSum(String sum, String total) {
    return 'La somme des échéances ($sum) doit égaler le total ($total).';
  }

  @override
  String get finFeesErrLevels => 'Choisissez au moins un niveau.';

  @override
  String get finFeesErrCurrencyLocked =>
      'Ce frais a déjà été facturé : sa devise ne peut plus changer.';

  @override
  String get finFeesErrCodeLocked =>
      'Ce frais a déjà été facturé : sa nature ne peut plus changer.';

  @override
  String get finFeesErrRanks =>
      'Les échéances doivent être numérotées de 1 à la dernière, sans trou ni doublon.';

  @override
  String get finFeesErrYearRequired =>
      'L\'année scolaire du frais manque. Fermez la fenêtre, puis recommencez.';

  @override
  String get finFeesErrUnknownLevel =>
      'Une des classes choisies n\'existe plus sur le serveur. Synchronisez, puis recommencez.';

  @override
  String get finFeesErrDuplicateLevel =>
      'Une classe est choisie deux fois. Retirez le doublon.';

  @override
  String get finFeesErrNetwork =>
      'Pas de réseau : la saisie est conservée. Réessayez une fois connecté.';

  @override
  String get finFeesErrForbidden =>
      'Votre compte ne permet pas de modifier le barème.';

  @override
  String get finFeesErrSession =>
      'Votre session a expiré : reconnectez-vous. La saisie est conservée.';

  @override
  String get finFeesErrNotFound =>
      'Ce frais n\'existe plus sur le serveur. Fermez la fenêtre pour relire le barème.';

  @override
  String get finFeesErrServer =>
      'Le serveur n\'a pas pu enregistrer. La saisie est conservée.';

  @override
  String finFeesErrIncident(String code) {
    return 'Code incident : $code';
  }

  @override
  String finFeesSaved(String fee) {
    return '« $fee » est enregistré.';
  }

  @override
  String finFeesCreated(String fee) {
    return '« $fee » est créé.';
  }

  @override
  String finFeesDeleted(String fee, String level) {
    return '« $fee » est retiré de $level.';
  }

  @override
  String get finFeesArchived =>
      'Déjà facturé : il est archivé et ses tranches non payées sont retirées des élèves.';

  @override
  String finFeesTouched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count créances d\'élèves mises à jour',
      one: '1 créance d\'élève mise à jour',
    );
    return '$_temp0';
  }

  @override
  String finFeesIssued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count créances émises pour des élèves déjà inscrits',
      one: '1 créance émise pour un élève déjà inscrit',
    );
    return '$_temp0';
  }

  @override
  String finFeesCarried(String amount) {
    return 'Reporté sur la tranche suivante : $amount';
  }

  @override
  String finFeesRefunds(String amount) {
    return 'Remboursements à faire : $amount';
  }

  @override
  String get finFeesLoading => 'Chargement du barème';

  @override
  String get finFeesLoadErrorTitle => 'Barème illisible';

  @override
  String get finFeesLoadErrorMessage =>
      'Le barème enregistré sur la tablette n\'a pas pu être lu.';

  @override
  String get finFeesNetworkTitle => 'Barème indisponible hors ligne';

  @override
  String get finFeesNetworkMessage =>
      'Connectez la tablette une première fois pour télécharger le barème.';

  @override
  String get finFeesForbiddenTitle => 'Accès refusé';

  @override
  String get finFeesForbiddenMessage =>
      'Votre compte ne permet pas de consulter le barème. Contactez l\'administrateur.';

  @override
  String get finFeesSessionTitle => 'Session expirée';

  @override
  String get finFeesSessionMessage => 'Reconnectez-vous pour continuer.';

  @override
  String get finFeesRetry => 'Réessayer';

  @override
  String get finFeesReconnect => 'Se reconnecter';

  @override
  String finFeesClassSheetTitle(String level) {
    return 'Barème · $level';
  }

  @override
  String get finFeesGridSheetTitle => 'Grille tarifaire de l\'école';

  @override
  String finFeesDocEyebrow(String year) {
    return 'Année scolaire $year';
  }

  @override
  String get finFeesPrintFailed => 'Le serveur n\'a pas pu composer la pièce.';

  @override
  String get finFeesPrintForbidden =>
      'Votre compte ne permet pas d\'imprimer cette pièce.';

  @override
  String get finFeesPrintBusy =>
      'Le serveur compose déjà un long document : réessayez dans un instant.';

  @override
  String finFeesLongDay(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dayString = dayDateFormat.format(day);

    return '$dayString';
  }

  @override
  String finFeesMonthYear(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.yMMMM(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$dayString';
  }

  @override
  String finFeesMonthShort(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.MMM(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$dayString';
  }

  @override
  String boutiqueTenderCurrency(String due) {
    return 'Le client règle $due en';
  }

  @override
  String get boutiqueTenderReceivedLabel => 'Reçu au comptoir';

  @override
  String boutiqueTenderShortfall(String amount) {
    return 'Il manque · $amount';
  }

  @override
  String boutiqueTenderChangeDue(String amount) {
    return 'Monnaie à rendre · $amount';
  }

  @override
  String get facturationCreatePaymentTenderCurrency => 'Le parent règle en';

  @override
  String get facturationCreatePaymentTenderAmountLabel => 'Reçu en caisse';

  @override
  String facturationCreatePaymentChangeDue(String amount) {
    return 'Monnaie à rendre · $amount';
  }

  @override
  String get facturationCreatePaymentAmountToSettleLabel => 'Montant à régler';

  @override
  String facturationCreatePaymentGroupRemainingTranches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tranches restantes',
      one: '1 tranche restante',
    );
    return '$_temp0';
  }

  @override
  String get facturationCreatePaymentGroupAmountLabel => 'Montant réglé';

  @override
  String get facturationCreatePaymentGroupAmountHint =>
      'Ce que le parent règle sur ce frais';

  @override
  String facturationCreatePaymentGroupVentilation(String detail) {
    return 'Ventilation : $detail';
  }

  @override
  String facturationCreatePaymentGroupVentilationItem(
    String label,
    String amount,
  ) {
    return '$label $amount';
  }

  @override
  String get facturationCreatePaymentGroupExpandAction =>
      'Détailler les tranches';

  @override
  String get facturationCreatePaymentGroupCollapseAction =>
      'Replier les tranches';

  @override
  String get facturationCreatePaymentSettleAllAction => 'Tout solder';

  @override
  String facturationCreatePaymentAmountClampedWarning(String amount) {
    return 'Montant ramené au restant dû ($amount).';
  }

  @override
  String facturationCreatePaymentRemainingAfter(String amount) {
    return 'Restant après : $amount';
  }

  @override
  String get facturationCreatePaymentSettledChip => 'Soldé';

  @override
  String get facturationCreatePaymentTotalToCollect => 'Total à encaisser';

  @override
  String get facturationSettlementLabel => 'Le parent règle en';

  @override
  String get exchangeRateSettingsTitle => 'Taux de change du guichet';

  @override
  String get exchangeRateSettingsSubtitle =>
      'Le taux proposé au caissier quand un parent règle dans une autre monnaie. Chaque enregistrement crée un palier : les versements déjà encaissés gardent le leur.';

  @override
  String get exchangeRateSettingsFromLabel => '1 unité de';

  @override
  String get exchangeRateSettingsToLabel => 'vaut, en';

  @override
  String get exchangeRateSettingsValueLabel => 'Taux';

  @override
  String get exchangeRateSettingsSave => 'Enregistrer le taux';

  @override
  String get exchangeRateSettingsSaved => 'Taux enregistré.';

  @override
  String get exchangeRateSettingsNone =>
      'Aucun taux paramétré : au guichet, chaque frais se règle dans sa propre devise.';

  @override
  String exchangeRateSettingsCurrent(String base, String value, String quote) {
    return 'En vigueur : 1 $base = $value $quote';
  }

  @override
  String get facturationSettlementPerCharge => 'Chaque frais';

  @override
  String get facturationSettlementRateLabel => 'Taux du jour';

  @override
  String get facturationSettlementCountedLabel => 'Montant compté';

  @override
  String facturationSettlementCountedHint(String expected) {
    return 'Conversion : $expected';
  }

  @override
  String facturationSettlementCountedMismatch(String expected) {
    return 'Écart trop grand avec la conversion ($expected). Ajustez le montant ou le taux.';
  }

  @override
  String get facturationSettlementRateEdit => 'Modifier';

  @override
  String get facturationSettlementRateFieldLabel => 'Taux appliqué';

  @override
  String facturationSettlementRateHint(String quote, String base) {
    return '$quote pour 1 $base';
  }

  @override
  String facturationSettlementRateDiverges(String reference) {
    return 'Ce taux s\'écarte de celui de l\'école ($reference). L\'encaissement reste possible ; il sera signalé.';
  }

  @override
  String get facturationSettlementNoRate =>
      'Aucun taux paramétré : le règlement se fait dans la devise de chaque frais.';

  @override
  String facturationSettlementDerived(String amount) {
    return 'soit $amount';
  }

  @override
  String get facturationCreatePaymentToPerceive => 'À percevoir';

  @override
  String facturationCreatePaymentImputes(String amount) {
    return 'impute $amount';
  }

  @override
  String facturationCreatePaymentCollectAmountAction(String amount) {
    return 'Encaisser $amount';
  }

  @override
  String facturationCreatePaymentConfirmCollectTitle(String amount) {
    return 'Encaisser $amount ?';
  }

  @override
  String facturationCreatePaymentConfirmSentence(
    String amount,
    String student,
    String payer,
  ) {
    return 'Vous allez encaisser $amount pour $student, réglé par $payer.';
  }

  @override
  String facturationCreatePaymentConfirmSentenceNoPayer(
    String amount,
    String student,
  ) {
    return 'Vous allez encaisser $amount pour $student.';
  }

  @override
  String get facturationCreatePaymentConfirmDistributionTitle => 'Répartition';

  @override
  String get facturationCollectStepConfirm => 'Confirmation';

  @override
  String get facturationCollectStepResult => 'Résultat';

  @override
  String get facturationCollectSimulateFailure => 'Simuler un échec';

  @override
  String get facturationCollectProcessing => 'Enregistrement du paiement…';

  @override
  String get facturationCollectSuccessTitle => 'Paiement enregistré';

  @override
  String facturationCollectReceiptChip(String code) {
    return 'Reçu n° $code';
  }

  @override
  String get facturationCollectErrorTitle => 'Échec de l\'encaissement';

  @override
  String get facturationCollectErrorNoDebit => 'Aucun montant n\'a été débité.';

  @override
  String facturationCollectIncidentChip(String code) {
    return 'Code incident : $code';
  }

  @override
  String get facturationCollectEditAction => 'Modifier';

  @override
  String get facturationCollectRetryAction => 'Réessayer';

  @override
  String get attendanceHeroTitle => 'Présences';

  @override
  String get attendanceHeroSubtitle =>
      'Consultez les présences par classe et date pour un suivi quotidien fiable.';

  @override
  String get attendanceHeroChipClass => 'Recherche par classe';

  @override
  String get attendanceHeroChipDate => 'Filtre par date';

  @override
  String get attendanceEmptyStudentsTitle => 'Aucun élève dans cette classe';

  @override
  String get attendanceEmptyStudentsDescription =>
      'Cette classe ne contient encore aucun élève. Ajoutez des élèves depuis la Composition des classes pour pouvoir faire l\'appel.';

  @override
  String get attendanceEmptyOpenComposition => 'Ouvrir la Composition';

  @override
  String get attendanceDateTooltip => 'Choisir la date des présences';

  @override
  String get attendanceErrorRetry => 'Réessayer';

  @override
  String get attendanceErrorReconnect => 'Se reconnecter';

  @override
  String get attendanceErrorContactAdmin => 'Contacter l\'administrateur';

  @override
  String get attendanceErrorNetworkTitle => 'Pas de connexion';

  @override
  String get attendanceErrorNetworkMessage =>
      'Vous semblez hors-ligne. Vérifiez votre connexion internet, puis relancez l\'appel.';

  @override
  String get attendanceErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get attendanceErrorUnauthorizedMessage =>
      'Votre session a expiré. Reconnectez-vous pour reprendre l\'appel.';

  @override
  String get attendanceErrorForbiddenTitle => 'Accès refusé';

  @override
  String get attendanceErrorForbiddenMessage =>
      'Vous n\'avez pas les droits requis pour consulter les présences de cette classe.';

  @override
  String get attendanceErrorServerTitle => 'Erreur du serveur';

  @override
  String get attendanceErrorServerMessage =>
      'Une erreur est survenue de notre côté. Réessayez dans un instant.';

  @override
  String attendanceErrorIncidentCode(String code) {
    return 'Code incident : $code';
  }

  @override
  String get attendanceErrorUnknownTitle => 'Chargement impossible';

  @override
  String get attendanceErrorUnknownMessage =>
      'Une erreur inattendue est survenue lors du chargement de l\'appel.';

  @override
  String get absenceReasonSickness => 'Maladie';

  @override
  String get absenceReasonFamilyEmergency => 'Raison familiale';

  @override
  String get absenceReasonPersonal => 'Personnel';

  @override
  String get absenceReasonUnknown => 'Non justifiée';

  @override
  String get absenceReasonVacation => 'Vacances';

  @override
  String get absenceReasonUnderGraduateLeave => 'Congé d\'études';

  @override
  String get absenceReasonMarriageLeave => 'Congé de mariage';

  @override
  String get absenceReasonParentalLeave => 'Congé parental';

  @override
  String get absenceReasonWorkLeave => 'Congé professionnel';

  @override
  String get absenceReasonUnjustified => 'Absence non justifiée';

  @override
  String get absenceReasonOther => 'Autre';

  @override
  String get absenceReasonUnsupported => 'Motif non reconnu';

  @override
  String get bootstrapContextUnavailableTitle =>
      'Contexte d\'inscription indisponible';

  @override
  String get bootstrapContextUnavailableMessage =>
      'Les données bootstrap (année scolaire / école) sont absentes. Veuillez vous déconnecter puis vous reconnecter pour recharger la configuration.';

  @override
  String get signOutAction => 'Se déconnecter';

  @override
  String get disciplinaryDetailBackLabel => 'Retour aux disciplines';

  @override
  String get disciplinaryFollowUpTitle => 'Suivi disciplinaire';

  @override
  String get disciplinaryHeroTitle => 'Détail du dossier disciplinaire';

  @override
  String get disciplinaryHeroChipCases => 'Cas disciplinaires';

  @override
  String get disciplinaryDetailContextErrorTitle =>
      'Contexte de détail indisponible';

  @override
  String get disciplinaryDetailContextErrorMessage =>
      'Les informations nécessaires pour afficher ce détail ne sont pas disponibles. Revenez à la liste puis relancez la consultation.';

  @override
  String get disciplinaryTabCasesLabel => 'Cas disciplinaires';

  @override
  String get disciplinaryTabAttendanceHistoryLabel => 'Historique de présences';

  @override
  String get presenceStatusPresent => 'Présent';

  @override
  String get presenceStatusJustified => 'Absence justifiée';

  @override
  String get presenceStatusUnjustified => 'Absence injustifiée';

  @override
  String get presenceSummaryTitle => 'Synthèse de présence';

  @override
  String presenceSummaryA11yLabel(int rate) {
    return 'Synthèse de présence, taux $rate %';
  }

  @override
  String get presenceKpiRate => 'Taux de présence';

  @override
  String presenceRateValue(int rate) {
    return '$rate %';
  }

  @override
  String presenceSchoolDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours scolaires',
      one: '1 jour scolaire',
      zero: '0 jour scolaire',
    );
    return '$_temp0';
  }

  @override
  String get presenceDistributionA11yLabel =>
      'Répartition des jours par statut';

  @override
  String presencePresentOutOfTotal(int present, int total) {
    return '$present jours présents sur $total';
  }

  @override
  String get presenceAbsenceListTitle => 'Détail des absences';

  @override
  String presenceAbsenceDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get presencePerfectTitle => 'Assiduité parfaite';

  @override
  String get presencePerfectMessage => 'Aucune absence sur cette période.';

  @override
  String get presenceLoadingA11yLabel =>
      'Chargement de la synthèse de présence…';

  @override
  String get presencePeriodWeek => 'Semaine';

  @override
  String get presencePeriodMonth => 'Mois';

  @override
  String get presencePeriodYear => 'Année';

  @override
  String get presencePeriodFilterA11yLabel => 'Période d\'assiduité';

  @override
  String get presenceEmptyTitle => 'Aucun jour scolaire';

  @override
  String get presenceEmptyMessage =>
      'Aucun jour scolaire sur cette période. Choisissez une autre période pour consulter l\'assiduité.';

  @override
  String presenceRangeYear(String name) {
    return 'Année scolaire $name';
  }

  @override
  String presenceRangeMonth(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String presenceRangeWeek(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Semaine du $dateString';
  }

  @override
  String get presenceOfflineSyncPendingTitle => 'Synchronisation en cours';

  @override
  String get presenceOfflineSyncPendingMessage =>
      'Les données locales de présence ne sont pas encore complètes pour calculer une statistique fiable. Réessayez dans un instant.';

  @override
  String get disciplinaryUnknownValue => '-';

  @override
  String get disciplinaryCaseCreateAction => 'Nouveau cas';

  @override
  String get disciplinaryCaseCreateCtaSubtitle =>
      'Documentez un nouvel incident disciplinaire pour cet élève.';

  @override
  String disciplinaryCasesSummary(int total, int open) {
    return '$total cas enregistrés - $open ouverts';
  }

  @override
  String get disciplinaryCasesTableTitleColumn => 'Titre';

  @override
  String get disciplinaryCasesTableStatusColumn => 'Statut';

  @override
  String get disciplinaryCasesTableActionColumn => 'Actions';

  @override
  String get disciplinaryCasesDateUnavailable => 'Date non disponible';

  @override
  String get disciplinaryCaseViewLabel => 'Voir le cas';

  @override
  String get disciplinaryCasesLoadingMessage =>
      'Chargement des cas disciplinaires...';

  @override
  String get disciplinaryCasesEmptyMessage =>
      'Aucun cas disciplinaire pour cet élève.';

  @override
  String get disciplinaryCaseViewDialogTitle => 'Détail du cas disciplinaire';

  @override
  String get disciplinaryCaseViewDialogSectionTitle => 'Informations du cas';

  @override
  String get disciplinaryCaseViewDialogTitleField => 'Titre';

  @override
  String get disciplinaryCaseViewDialogStatusField => 'Statut';

  @override
  String get disciplinaryCaseViewDialogContentField => 'Contenu';

  @override
  String get disciplinaryCaseViewDialogLoadingMessage =>
      'Chargement du détail du cas...';

  @override
  String get disciplinaryCaseViewDialogErrorMessage =>
      'Impossible de charger le détail du cas';

  @override
  String get disciplinaryCaseCreateDialogTitle => 'Créer un cas disciplinaire';

  @override
  String get disciplinaryCaseCreateDialogTitleField => 'Titre du cas';

  @override
  String get disciplinaryCaseCreateDialogTitleHint =>
      'Décrivez brièvement le cas';

  @override
  String get disciplinaryCaseCreateDialogContentField => 'Contenu';

  @override
  String get disciplinaryCaseCreateDialogContentHint =>
      'Détails du cas disciplinaire';

  @override
  String get disciplinaryCaseCreateDialogCaseDateField => 'Date du cas';

  @override
  String get disciplinaryCaseCreateDialogCaseDateHint => 'Sélectionner la date';

  @override
  String get disciplinaryCaseCreateDialogSubmitAction => 'Créer le cas';

  @override
  String get disciplinaryCaseCreateDialogCreatingMessage =>
      'Création en cours...';

  @override
  String get disciplinaryCaseCreateDialogSuccessMessage =>
      'Cas disciplinaire créé avec succès.';

  @override
  String get disciplinaryCaseCreateDialogRequiredFieldError =>
      'Ce champ est obligatoire.';

  @override
  String get disciplinaryCasesNetworkError =>
      'Vérifiez votre connexion internet puis réessayez.';

  @override
  String get disciplinaryCasesNotFound => 'Aucun cas disciplinaire trouvé.';

  @override
  String get disciplinaryCasesValidationError =>
      'Les données demandées sont invalides.';

  @override
  String get disciplinaryCasesUnauthorizedError =>
      'Vous n\'êtes pas autorisé à consulter ces cas.';

  @override
  String get disciplinaryCasesInvalidCredentialsError =>
      'Vos identifiants ne permettent pas d\'accéder aux cas.';

  @override
  String get disciplinaryCasesServerError =>
      'Le serveur est indisponible. Réessayez plus tard.';

  @override
  String get disciplinaryCasesStorageError =>
      'Une erreur de stockage local est survenue.';

  @override
  String get disciplinaryCasesAuthError =>
      'Une erreur d\'authentification empêche le chargement des cas.';

  @override
  String get disciplinaryCasesUnknownError =>
      'Une erreur inattendue est survenue.';

  @override
  String get disciplinaryCaseStatusOpen => 'Ouvert';

  @override
  String get disciplinaryCaseStatusInProgress => 'En cours';

  @override
  String get disciplinaryCaseStatusClosed => 'Clôturé';

  @override
  String get disciplinaryCaseStatusUnknown => 'Inconnu';

  @override
  String get disciplinarySeverityMinor => 'Mineure';

  @override
  String get disciplinarySeverityMajor => 'Majeure';

  @override
  String get disciplinarySeveritySerious => 'Grave';

  @override
  String get disciplinarySeverityUnknown => 'Non précisée';

  @override
  String get disciplinaryCategoryDisruptiveBehavior =>
      'Comportement perturbateur';

  @override
  String get disciplinaryCategoryLateness => 'Retard';

  @override
  String get disciplinaryCategoryRepeatedLateness => 'Retard répété';

  @override
  String get disciplinaryCategoryUnjustifiedAbsence => 'Absence injustifiée';

  @override
  String get disciplinaryCategoryInsolence => 'Insolence';

  @override
  String get disciplinaryCategoryCheating => 'Tricherie';

  @override
  String get disciplinaryCategoryFighting => 'Bagarre';

  @override
  String get disciplinaryCategoryDressCodeViolation => 'Tenue non conforme';

  @override
  String get disciplinaryCategoryTalkingInClass => 'Bavardage en classe';

  @override
  String get disciplinaryCategoryUnknown => 'Autre';

  @override
  String get disciplinarySanctionOralWarning => 'Avertissement oral';

  @override
  String get disciplinarySanctionWrittenWarning => 'Avertissement écrit';

  @override
  String get disciplinarySanctionDetention => 'Retenue';

  @override
  String get disciplinarySanctionParentsSummoned => 'Convocation des parents';

  @override
  String get disciplinarySanctionTemporaryExclusion => 'Exclusion temporaire';

  @override
  String get disciplinarySanctionDisciplinaryCouncil => 'Conseil de discipline';

  @override
  String get disciplinarySanctionPermanentExclusion => 'Exclusion définitive';

  @override
  String get disciplinarySanctionUnknown => 'Aucune sanction';

  @override
  String disciplinaryCaseSeverityChip(String severity) {
    return 'Gravité $severity';
  }

  @override
  String get disciplinaryAdvanceTakeCharge => 'Prendre en charge';

  @override
  String get disciplinaryAdvanceClose => 'Clôturer';

  @override
  String get disciplinaryStatusOfflinePending => 'Pris en charge';

  @override
  String get disciplinaryStatusOfflineResolved => 'Résolu';

  @override
  String get disciplinaryStatusOfflineDismissed => 'Classé sans suite';

  @override
  String get disciplinaryAdvanceResolve => 'Résoudre';

  @override
  String get disciplinaryAdvanceDismiss => 'Classer sans suite';

  @override
  String get disciplinaryCaseResolvedLabel => 'Dossier résolu';

  @override
  String get disciplinaryCaseDismissedLabel => 'Classé sans suite';

  @override
  String get disciplinaryCaseClosedLabel => 'Dossier clôturé';

  @override
  String disciplinaryCommentsCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
      zero: '0 commentaire',
    );
    return '$_temp0';
  }

  @override
  String get disciplinaryCommentsDialogTitle => 'Commentaires';

  @override
  String get disciplinaryCommentsEmpty => 'Aucun commentaire pour l\'instant.';

  @override
  String get disciplinaryCommentAddHint => 'Ajouter un commentaire…';

  @override
  String get disciplinaryCommentAddAction => 'Ajouter';

  @override
  String get disciplinaryCommentsCloseAction => 'Fermer';

  @override
  String get disciplinaryFreshnessSynced => 'À jour';

  @override
  String get disciplinaryFreshnessLocal => 'Poste local';

  @override
  String disciplinaryCasesCountPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cas',
      one: '1 cas',
      zero: '0 cas',
    );
    return '$_temp0';
  }

  @override
  String disciplinaryCasesOpenPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ouverts',
      one: '1 ouvert',
      zero: '0 ouvert',
    );
    return '$_temp0';
  }

  @override
  String disciplinaryCasesGravePill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count graves',
      one: '1 grave',
      zero: '0 grave',
    );
    return '$_temp0';
  }

  @override
  String get disciplinaryCasesEmptyTitle => 'Aucun cas de discipline';

  @override
  String get disciplinaryCasesEmptyDescription =>
      'Aucun incident enregistré pour cet élève. Tout va bien.';

  @override
  String get disciplinaryFieldCategory => 'Catégorie';

  @override
  String get disciplinaryFieldSeverity => 'Gravité';

  @override
  String get disciplinaryFieldSanction => 'Sanction';

  @override
  String get disciplinaryStatusAtCreationLabel => 'Statut à l\'ouverture';

  @override
  String get disciplinaryStatusAtCreationHint =>
      'Le cas sera créé Ouvert. Vous le ferez ensuite évoluer depuis la fiche.';

  @override
  String get disciplinaryErrorNetworkTitle => 'Pas de connexion';

  @override
  String get disciplinaryErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get disciplinaryErrorForbiddenTitle => 'Accès refusé';

  @override
  String get disciplinaryErrorServerTitle => 'Erreur du serveur';

  @override
  String get disciplinaryErrorUnknownTitle => 'Chargement impossible';

  @override
  String get disciplinaryErrorRetry => 'Réessayer';

  @override
  String get disciplinaryErrorReconnect => 'Se reconnecter';

  @override
  String get disciplinaryErrorContactAdmin => 'Contacter l\'administrateur';

  @override
  String get enrollmentStatusPreRegistered => 'Pré-inscrit';

  @override
  String get statusPaid => 'Payé';

  @override
  String get statusPartial => 'Partiel';

  @override
  String get statusOverdue => 'En retard';

  @override
  String get statusPresent => 'Présent';

  @override
  String get statusAbsentJustified => 'Justifié';

  @override
  String get statusAbsentUnjustified => 'Absent';

  @override
  String get statusSynced => 'À jour';

  @override
  String get statusPartiallySynced => 'Partiellement à jour';

  @override
  String get statusSyncing => 'Synchro…';

  @override
  String get statusOffline => 'Hors ligne';

  @override
  String get statusPendingUpload => 'À envoyer';

  @override
  String get statusSyncConflict => 'Conflit';

  @override
  String get statusAuthRequired => 'Reconnexion requise';

  @override
  String get syncLastSyncJustNow => 'À l\'instant';

  @override
  String syncLastSyncMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count min',
      one: 'Il y a 1 min',
      zero: 'Il y a 0 min',
    );
    return '$_temp0';
  }

  @override
  String syncLastSyncHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count h',
      one: 'Il y a 1 h',
      zero: 'Il y a 0 h',
    );
    return '$_temp0';
  }

  @override
  String syncLastSyncDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count jours',
      one: 'Il y a 1 jour',
      zero: 'Il y a 0 jour',
    );
    return '$_temp0';
  }

  @override
  String get syncRowSynced => 'Synchronisé avec le serveur';

  @override
  String get syncRowPending => 'En attente de synchronisation';

  @override
  String get syncRowError =>
      'Refusée par le serveur — ne repartira pas d\'elle-même';

  @override
  String get syncErrorsTitle => 'Écritures en échec';

  @override
  String get syncErrorsSubtitle =>
      'Ces enregistrements ont été refusés par le serveur. Ils ne repartiront pas d\'eux-mêmes.';

  @override
  String get syncErrorsRetry => 'Réessayer';

  @override
  String get syncErrorsRetryAll => 'Tout réessayer';

  @override
  String get syncErrorsEmptyLabel => 'Aucune écriture en échec';

  @override
  String get syncErrorsEmptyDescription =>
      'Tout ce qui a été saisi est parti ou attend son tour.';

  @override
  String get syncErrorsLoadFailedTitle => 'Liste indisponible';

  @override
  String get syncErrorsLoadFailedMessage =>
      'Impossible de lire la file d\'envoi locale.';

  @override
  String get syncErrorsNotReplayable =>
      'Cet appel ne peut pas être renvoyé tel quel : la liste des absences a pu changer depuis. Rouvrez la journée concernée et revalidez-la.';

  @override
  String get syncErrorsClose => 'Fermer';

  @override
  String syncErrorsQueuedAt(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString à $timeString';
  }

  @override
  String get syncHeldAwaitingPermission =>
      'Un droit a été retiré à ce compte : l\'écriture est conservée et repartira quand il sera rétabli.';

  @override
  String get syncAggregateEnrollment => 'Inscription';

  @override
  String get syncAggregatePayment => 'Paiement';

  @override
  String get syncAggregateSaleReceipt => 'Reçu de vente';

  @override
  String get syncAggregatePaymentReceipt => 'Reçu d\'un paiement';

  @override
  String get syncAggregateAttendance => 'Présence';

  @override
  String get syncAggregateDisciplinaryCase => 'Cas disciplinaire';

  @override
  String get syncAggregateNotesBatch => 'Lot de notes';

  @override
  String get syncAggregateEvaluation => 'Évaluation';

  @override
  String get syncAggregateClassroomTransfer => 'Transfert de classe';

  @override
  String get offlineQueuedGeneric =>
      'Enregistré — en attente de synchronisation';

  @override
  String get offlinePaymentQueued =>
      'Paiement enregistré — en attente de synchronisation';

  @override
  String get offlineEnrollmentQueued =>
      'Inscription enregistrée — en attente de synchronisation';

  @override
  String get offlineDisciplinaryCaseQueued =>
      'Cas disciplinaire enregistré — en attente de synchronisation';

  @override
  String get offlineDisciplinaryCaseUpdatedQueued =>
      'Cas mis à jour — en attente de synchronisation';

  @override
  String get offlineWriteError => 'Échec de l\'enregistrement local';

  @override
  String get previous => 'Précédent';

  @override
  String get next => 'Continuer';

  @override
  String get componentGalleryTitle => 'Galerie de composants';

  @override
  String get enrollmentStatsDashboardTitle =>
      'Vue d\'ensemble – Année scolaire';

  @override
  String get enrollmentStatsPeriodYear => 'Année';

  @override
  String get enrollmentStatsPeriodMonth => 'Mois';

  @override
  String get enrollmentStatsPeriodWeek => 'Semaine';

  @override
  String get enrollmentStatsKpiTotal => 'Total';

  @override
  String get enrollmentStatsKpiFirst => 'Premières inscriptions';

  @override
  String get enrollmentStatsKpiRe => 'Réinscriptions';

  @override
  String get enrollmentStatsKpiPre => 'Pré-inscriptions';

  @override
  String get enrollmentStatsKpiInProgress => 'En cours';

  @override
  String get enrollmentStatsSectionEvolution => 'Évolution';

  @override
  String get enrollmentStatsSectionCycle => 'Par cycle';

  @override
  String get enrollmentStatsSectionGender => 'Par genre';

  @override
  String get enrollmentStatsSectionEvolutionEnrollments =>
      'Evolution des Inscritions';

  @override
  String get enrollmentStatsSectionLevelDistribution =>
      'Répartition des effectifs par classe';

  @override
  String get enrollmentStatsSectionGenderEvolution => 'Evolution par genre';

  @override
  String get enrollmentStatsGenderMale => 'Garçons';

  @override
  String get enrollmentStatsGenderFemale => 'Filles';

  @override
  String get enrollmentStatsGenderOther => 'Autre';

  @override
  String get enrollmentStatsNoData => 'Aucune donnée pour cette période';

  @override
  String get enrollmentStatsLoadingError =>
      'Impossible de charger les statistiques';

  @override
  String get enrollmentStatsRetry => 'Réessayer';

  @override
  String get enrollmentStatsStudents => 'élèves';

  @override
  String enrollmentStatsPercent(int percent) {
    return '$percent %';
  }

  @override
  String get enrollmentStatsPeriodWeekCurrent => 'Cette semaine';

  @override
  String get enrollmentStatsPeriodMonthCurrent => 'Ce mois';

  @override
  String get enrollmentStatsPeriodYearCurrent => 'Cette année';

  @override
  String get enrollmentStatsSchoolYearUnavailable =>
      'Année scolaire indisponible';

  @override
  String enrollmentStatsHeaderA11yLabel(String schoolYear) {
    return 'Tableau de bord des inscriptions, année scolaire $schoolYear';
  }

  @override
  String enrollmentStatsPeriodFilterA11yLabel(String selectedPeriod) {
    return 'Filtre temporel des statistiques d\'inscription, période active : $selectedPeriod';
  }

  @override
  String enrollmentStatsContextSchoolYear(String schoolYear) {
    return 'Vue d\'ensemble — Année scolaire $schoolYear';
  }

  @override
  String get classesStatsDashboardTitle =>
      'Vue d\'ensemble Classes — Année scolaire';

  @override
  String get classesStatsSchoolYearUnavailable => 'Année scolaire indisponible';

  @override
  String classesStatsHeaderA11yLabel(String schoolYear) {
    return 'Tableau de bord des classes, année scolaire $schoolYear';
  }

  @override
  String get classesStatsKpiTotalStudents => 'TOTAL ELEVES';

  @override
  String get classesStatsKpiActiveGirls => 'TOTAL FILLES';

  @override
  String get classesStatsKpiActiveBoys => 'GARCONS';

  @override
  String get classesStatsKpiInactiveStudents => 'TOTAL ELEVES INACTIFS';

  @override
  String get classesStatsSectionCycleDistribution =>
      'Répartition des actifs par cycle';

  @override
  String classesStatsSectionLevelDistribution(String cycleCode) {
    return 'Répartition des niveaux — $cycleCode';
  }

  @override
  String get classesStatsSectionClassroomDetail => 'Détail des classes';

  @override
  String get classesStatsDetailColumnClassroom => 'Classe';

  @override
  String get classesStatsDetailColumnCycle => 'Cycle';

  @override
  String get classesStatsDetailColumnLevel => 'Niveau';

  @override
  String get classesStatsDetailColumnTotal => 'Total';

  @override
  String get classesStatsDetailColumnGirls => 'Filles';

  @override
  String get classesStatsDetailColumnBoys => 'Garçons';

  @override
  String get classesStatsNoData =>
      'Aucune donnée disponible pour cette période';

  @override
  String get classesStatsKpiBandA11yLabel =>
      'Bandeau des indicateurs clés classes';

  @override
  String get classesStatsCycleChartA11yLabel =>
      'Graphique de répartition des élèves actifs par cycle';

  @override
  String classesStatsLevelChartA11yLabel(String cycleCode) {
    return 'Graphique de répartition des élèves actifs par niveau pour le cycle $cycleCode';
  }

  @override
  String get classesStatsDetailA11yLabel =>
      'Tableau détaillé des classes avec effectifs par genre';

  @override
  String get classesStatsLoadingA11yLabel =>
      'Chargement des statistiques classes en cours';

  @override
  String get classesStatsErrorTitle => 'Erreur de chargement';

  @override
  String get classesStatsRetry => 'Réessayer';

  @override
  String get classesStatsRetryHint =>
      'Relancer le chargement des statistiques classes';

  @override
  String classesStatsErrorA11yLabel(String message) {
    return 'Erreur de chargement des statistiques classes : $message';
  }

  @override
  String get classesStatsNetworkError =>
      'Impossible de charger les statistiques classes. Vérifiez votre connexion internet.';

  @override
  String get classesStatsNotFoundError =>
      'Aucune statistique classes disponible.';

  @override
  String get classesStatsValidationError =>
      'Les paramètres demandés sont invalides.';

  @override
  String get classesStatsUnauthorizedError =>
      'Vous n\'êtes pas autorisé à consulter ces statistiques.';

  @override
  String get classesStatsInvalidCredentialsError =>
      'Session invalide, reconnectez-vous.';

  @override
  String get classesStatsServerError =>
      'Le serveur est indisponible pour le moment.';

  @override
  String get classesStatsStorageError =>
      'Une erreur locale empêche l\'affichage des statistiques.';

  @override
  String get classesStatsAuthError =>
      'Une erreur d\'authentification empêche le chargement des statistiques.';

  @override
  String get classesStatsUnknownError =>
      'Une erreur inattendue est survenue lors du chargement des statistiques.';

  @override
  String get financeStatsRetry => 'Réessayer';

  @override
  String get financeStatsNetworkError =>
      'Impossible de charger les statistiques finance. Vérifiez votre connexion internet.';

  @override
  String get financeStatsNotFoundError =>
      'Aucune statistique finance disponible.';

  @override
  String get financeStatsValidationError =>
      'Les paramètres demandés sont invalides.';

  @override
  String get financeStatsUnauthorizedError =>
      'Vous n\'êtes pas autorisé à consulter ces statistiques.';

  @override
  String get financeStatsInvalidCredentialsError =>
      'Session invalide, reconnectez-vous.';

  @override
  String get financeStatsServerError =>
      'Le serveur est indisponible pour le moment.';

  @override
  String get financeStatsStorageError =>
      'Une erreur locale empêche l\'affichage des statistiques.';

  @override
  String get financeStatsAuthError =>
      'Une erreur d\'authentification empêche le chargement des statistiques.';

  @override
  String get financeStatsUnknownError =>
      'Une erreur inattendue est survenue lors du chargement des statistiques.';

  @override
  String get financeStatsErrorNetworkTitle => 'Connexion indisponible';

  @override
  String get financeStatsErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get financeStatsErrorForbiddenTitle => 'Accès refusé';

  @override
  String get financeStatsErrorServerTitle => 'Chargement impossible';

  @override
  String get financeStatsErrorReconnect => 'Se reconnecter';

  @override
  String financeStatsErrorIncidentCode(String code) {
    return 'Code d\'incident : $code';
  }

  @override
  String get financeDashboardTabsA11yLabel =>
      'Onglets du tableau de bord Finances';

  @override
  String get financeDashboardTabRecoveryLabel => 'Recouvrement';

  @override
  String get financeDashboardTabRecoveryDescription =>
      'Ce qu\'il reste à encaisser cette année';

  @override
  String get financeDashboardTabTillLabel => 'Caisse';

  @override
  String get financeDashboardTabTillDescription =>
      'Ce qui est entré dans le tiroir';

  @override
  String financeTillRateValue(String base, String value, String quote) {
    return '1 $base = $value $quote';
  }

  @override
  String get financeTillRateNone => 'Aucun taux paramétré';

  @override
  String financeTillRateA11yLabel(String rate) {
    return 'Taux du jour : $rate';
  }

  @override
  String get financeTillRateNoneA11yLabel =>
      'Taux du jour : aucun taux paramétré';

  @override
  String get enrollmentResults => 'Résultats';

  @override
  String get sort => 'Trier';

  @override
  String get switchToTableView => 'Passer à la vue tableau';

  @override
  String get switchToGridView => 'Passer à la vue grille';

  @override
  String get enrollmentViewTable => 'Tableau';

  @override
  String get enrollmentViewGrid => 'Grille';

  @override
  String get enrollmentResultsA11yLabel => 'Résultats d\'inscriptions';

  @override
  String get dataTableSortAscending => 'Tri croissant';

  @override
  String get dataTableSortDescending => 'Tri décroissant';

  @override
  String get dataTableSortNone => 'Tri non appliqué';

  @override
  String openDetailsForStudent(String studentName) {
    return 'Ouvrir la fiche de $studentName';
  }

  @override
  String removeFilterNamed(String filter) {
    return 'Retirer le filtre $filter';
  }

  @override
  String get attendanceOverviewEyebrow => 'Disciplines · Présences';

  @override
  String get attendanceOverviewTitle => 'Tableau de bord';

  @override
  String get attendanceOverviewContextSchoolYear => 'Année scolaire';

  @override
  String get attendanceOverviewContextWindow => 'Fenêtre';

  @override
  String get attendanceOverviewContextGeneratedAt => 'Généré le';

  @override
  String get attendanceOverviewContextA11yLabel =>
      'Contexte des statistiques de présence';

  @override
  String get attendanceOverviewKpiPresence => 'Taux de présence';

  @override
  String get attendanceOverviewKpiJustified => 'Absences justifiées';

  @override
  String get attendanceOverviewKpiUnjustified => 'Absences non justifiées';

  @override
  String get attendanceOverviewKpiRecordedDays => 'Jours enregistrés';

  @override
  String attendanceOverviewRateValue(String rate) {
    return '$rate %';
  }

  @override
  String attendanceOverviewStudentDays(String count) {
    return '$count élève-jours';
  }

  @override
  String get attendanceOverviewKpiBandA11yLabel =>
      'Indicateurs clés de présence';

  @override
  String get attendanceOverviewSplitTitle => 'Répartition présence / absences';

  @override
  String get attendanceOverviewSplitSumHint => 'somme = 100 %';

  @override
  String get attendanceOverviewSplitPresence => 'Présence';

  @override
  String get attendanceOverviewSplitJustified => 'Absences justifiées';

  @override
  String get attendanceOverviewSplitUnjustified => 'Absences non justifiées';

  @override
  String attendanceOverviewSplitA11yLabel(
    String presence,
    String justified,
    String unjustified,
  ) {
    return 'Présence $presence %, justifiées $justified %, non justifiées $unjustified %';
  }

  @override
  String get attendanceOverviewEvolutionTitle =>
      'Évolution du taux de présence';

  @override
  String get attendanceOverviewEvolutionHintMonth => 'par mois';

  @override
  String get attendanceOverviewEvolutionHintWeek => 'par semaine';

  @override
  String get attendanceOverviewEvolutionHintDay => 'par jour';

  @override
  String attendanceOverviewEvolutionTarget(String rate) {
    return 'Objectif $rate %';
  }

  @override
  String get attendanceOverviewReasonsTitle => 'Motifs d\'absence';

  @override
  String get attendanceOverviewReasonsHint => 'école';

  @override
  String get attendanceOverviewReasonsCenterLabel => 'absences';

  @override
  String get attendanceOverviewReasonUnjustified => 'Non justifié';

  @override
  String get attendanceOverviewReasonUnjustifiedNote => 'UNKNOWN/null';

  @override
  String get attendanceOverviewWeekdayTitle => 'Absences par jour';

  @override
  String get attendanceOverviewWeekdayHint => 'Lun → Ven';

  @override
  String get attendanceWeekdayMon => 'Lun';

  @override
  String get attendanceWeekdayTue => 'Mar';

  @override
  String get attendanceWeekdayWed => 'Mer';

  @override
  String get attendanceWeekdayThu => 'Jeu';

  @override
  String get attendanceWeekdayFri => 'Ven';

  @override
  String get attendanceOverviewTopAbsentTitle =>
      'Classes les plus absentéistes';

  @override
  String get attendanceOverviewTopAbsentHint => 'top 5';

  @override
  String get attendanceOverviewByClassTitle => 'Présence par classe';

  @override
  String get attendanceOverviewColClass => 'Classe';

  @override
  String get attendanceOverviewColLevel => 'Niveau';

  @override
  String get attendanceOverviewColPresence => 'Présence';

  @override
  String get attendanceOverviewColJustified => 'Justif.';

  @override
  String get attendanceOverviewColUnjustified => 'Non justif.';

  @override
  String get attendanceOverviewColDistribution => 'Répartition';

  @override
  String get attendanceOverviewEmptyTitle => 'Aucune donnée de présence';

  @override
  String get attendanceOverviewEmptyDescription =>
      'Aucun appel n\'a été enregistré sur la fenêtre. Les statistiques apparaîtront dès le premier appel saisi.';

  @override
  String get attendanceOverviewEmptyAction => 'Faire l\'appel';

  @override
  String get attendanceOverviewLoadingA11yLabel =>
      'Chargement du tableau de bord des présences';

  @override
  String get dossierTabsA11yLabel => 'Onglets du dossier élève';

  @override
  String get dossierTabDisciplineLabel => 'Discipline';

  @override
  String get dossierTabDisciplineDescription => 'Cas, sanctions & suivi';

  @override
  String get dossierTabPresenceLabel => 'Présence';

  @override
  String get dossierTabPresenceDescription => 'Absences & retards';

  @override
  String dossierOpenCasesChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cas ouverts',
      one: '1 cas ouvert',
      zero: '0 cas ouvert',
    );
    return '$_temp0';
  }

  @override
  String get dossierNoOpenCases => 'Aucun cas ouvert';

  @override
  String get genderOther => 'Autre';

  @override
  String get scheduleErrorNoTeacher =>
      'Aucun enseignant n\'est lié à votre compte.';

  @override
  String get scheduleErrorConflict =>
      'Ce créneau est déjà occupé (enseignant ou classe).';

  @override
  String get scheduleErrorGeneric =>
      'Une erreur est survenue lors du chargement de l\'emploi du temps.';

  @override
  String get scheduleEmpty => 'Aucune séance planifiée.';

  @override
  String get scheduleEyebrow => 'Cours';

  @override
  String get scheduleTitle => 'Mon emploi du temps';

  @override
  String get scheduleViewWeek => 'Semaine';

  @override
  String get scheduleViewDay => 'Jour';

  @override
  String get scheduleViewToggleSemantics =>
      'Basculer entre la vue Semaine et la vue Jour';

  @override
  String get scheduleWeekTitle => 'Semaine type';

  @override
  String scheduleLoadSummary(int count, double hours) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '$count séance',
      zero: '$count séances',
    );
    return '$_temp0 · $hoursString h de cours';
  }

  @override
  String get scheduleToday => 'auj.';

  @override
  String get scheduleTodaySemantics => 'Aujourd\'hui';

  @override
  String get scheduleBreak => 'Récréation';

  @override
  String get scheduleLoadingSemantics => 'Chargement de l\'emploi du temps';

  @override
  String get scheduleEmptyDescription =>
      'Aucun créneau n\'est planifié pour vous cette semaine. L\'emploi du temps est géré par la direction des études.';

  @override
  String get scheduleEmptyDayTitle => 'Aucun cours ce jour';

  @override
  String scheduleEmptyDayDescription(String day) {
    return 'Aucune séance n\'est planifiée le $day.';
  }

  @override
  String get scheduleWeekdayLongMon => 'Lundi';

  @override
  String get scheduleWeekdayLongTue => 'Mardi';

  @override
  String get scheduleWeekdayLongWed => 'Mercredi';

  @override
  String get scheduleWeekdayLongThu => 'Jeudi';

  @override
  String get scheduleWeekdayLongFri => 'Vendredi';

  @override
  String get scheduleWeekdayLongSat => 'Samedi';

  @override
  String get scheduleWeekdayShortMon => 'Lun.';

  @override
  String get scheduleWeekdayShortTue => 'Mar.';

  @override
  String get scheduleWeekdayShortWed => 'Mer.';

  @override
  String get scheduleWeekdayShortThu => 'Jeu.';

  @override
  String get scheduleWeekdayShortFri => 'Ven.';

  @override
  String get scheduleWeekdayShortSat => 'Sam.';

  @override
  String get scheduleErrorNetworkTitle => 'Connexion interrompue';

  @override
  String get scheduleErrorNetworkMessage =>
      'Impossible de joindre le serveur. Vérifiez votre connexion, puis réessayez.';

  @override
  String get scheduleErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get scheduleErrorUnauthorizedMessage =>
      'Votre session a expiré. Reconnectez-vous pour consulter l\'emploi du temps.';

  @override
  String get scheduleErrorForbiddenTitle => 'Accès refusé';

  @override
  String get scheduleErrorForbiddenMessage =>
      'Vous n\'avez pas les droits pour consulter cet emploi du temps. Contactez l\'administrateur.';

  @override
  String get scheduleErrorServerTitle => 'Erreur serveur';

  @override
  String get scheduleErrorServerMessage =>
      'Une erreur est survenue côté serveur. Réessayez dans un instant.';

  @override
  String get scheduleErrorUnknownTitle => 'Une erreur est survenue';

  @override
  String get scheduleErrorUnknownMessage =>
      'Impossible de charger l\'emploi du temps pour le moment. Réessayez.';

  @override
  String get scheduleErrorRetry => 'Réessayer';

  @override
  String get scheduleErrorReconnect => 'Se reconnecter';

  @override
  String get scheduleErrorContactAdmin => 'Contacter l\'administrateur';

  @override
  String scheduleErrorIncidentCode(String code) {
    return 'Code incident : $code';
  }

  @override
  String get menuResultats => 'Résultats';

  @override
  String get subMenuResultatsClasse => 'Résultats par classe';

  @override
  String get resultatsFieldClassroom => 'Classe';

  @override
  String get resultatsErrorRetry => 'Réessayer';

  @override
  String get resultatsErrorReconnect => 'Se reconnecter';

  @override
  String get resultatsErrorContactAdmin => 'Contacter l\'administrateur';

  @override
  String resultatsErrorIncidentCode(String code) {
    return 'Code incident : $code';
  }

  @override
  String get resultatsErrorNetworkTitle => 'Connexion interrompue';

  @override
  String get resultatsErrorNetworkMessage =>
      'Vérifiez votre connexion internet puis réessayez.';

  @override
  String get resultatsErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get resultatsErrorUnauthorizedMessage =>
      'Votre session a expiré. Reconnectez-vous pour continuer.';

  @override
  String get resultatsErrorForbiddenTitle => 'Accès refusé';

  @override
  String get resultatsErrorForbiddenMessage =>
      'Vous n\'avez pas les droits requis pour consulter ces résultats.';

  @override
  String get resultatsErrorServerTitle => 'Erreur serveur';

  @override
  String get resultatsErrorServerMessage =>
      'Une erreur est survenue de notre côté. Réessayez dans un instant.';

  @override
  String get resultatsErrorUnknownTitle => 'Une erreur est survenue';

  @override
  String get resultatsErrorUnknownMessage =>
      'Un problème inattendu est survenu. Réessayez.';

  @override
  String get syncErrorsOtherAccountTitle => 'En attente d\'un autre compte';

  @override
  String syncErrorsOtherAccountNamed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count écritures en attente de $name',
      one: '$count écriture en attente de $name',
    );
    return '$_temp0';
  }

  @override
  String syncErrorsOtherAccountAnonymous(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count écritures en attente d\'un autre compte',
      one: '$count écriture en attente d\'un autre compte',
    );
    return '$_temp0';
  }

  @override
  String syncErrorsOtherAccountOldest(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'la plus ancienne du $dateString';
  }

  @override
  String get syncErrorsOtherAccountHint =>
      'Elles repartiront à sa reconnexion sur cette tablette.';

  @override
  String syncErrorsForeignEntry(String name) {
    return 'Écriture de $name — elle devra la reprendre depuis cette liste, sur sa propre session.';
  }

  @override
  String get syncErrorsForeignEntryAnonymous =>
      'Écriture d\'un autre compte — elle devra être reprise depuis sa propre session.';

  @override
  String get syncSheetStatusTitle => 'État de la synchronisation';

  @override
  String get syncSheetStatusSubtitle =>
      'Ce que cette tablette n\'a pas reçu, et les écritures que le serveur a refusées — celles-ci ne repartiront pas d\'elles-mêmes.';

  @override
  String get syncIncompleteReadTitle => 'Certaines données ne descendent pas';

  @override
  String get syncIncompleteReadDescription =>
      'La dernière mise à jour n\'a pas tout ramené. Des écrans peuvent donc paraître vides sans l\'être vraiment. Rien de ce que vous avez saisi n\'est perdu. Si cela dure, votre administrateur peut vérifier les accès de votre compte.';

  @override
  String get syncIncompleteReadRetriableDescription =>
      'La dernière mise à jour s\'est interrompue avant d\'avoir tout ramené. Des écrans peuvent donc paraître vides sans l\'être vraiment. Rien de ce que vous avez saisi n\'est perdu.';

  @override
  String get syncIncompleteReadRetry => 'Réessayer';

  @override
  String get syncReadDiagnosticsTitle => 'Flux en défaut';

  @override
  String get syncReadDiagnosticsHint =>
      'Visible des super-administrateurs seulement. Transmettez ces lignes au support.';

  @override
  String get syncReadDiagnosticFailed => 'Échec';

  @override
  String get syncReadDiagnosticBlocked => 'Bloqué par un flux en échec';

  @override
  String get syncReadDiagnosticForbidden => 'Droit manquant';

  @override
  String get syncReadDiagnosticNotPulled =>
      'Annoncé par le serveur, non tiré par cette version';

  @override
  String syncReadDiagnosticLine(String resource, String cause) {
    return '$resource — $cause';
  }

  @override
  String syncReadDiagnosticLineWithDetail(
    String resource,
    String cause,
    String detail,
  ) {
    return '$resource — $cause : $detail';
  }

  @override
  String get syncErrorsHeldTitle => 'En attente';

  @override
  String get syncErrorsHeldSubtitle =>
      'Ces écritures sont conservées et repartiront dès que leur condition sera levée.';

  @override
  String get documentViewerPrintLabel => 'Imprimer';

  @override
  String get documentViewerShareLabel => 'Partager';

  @override
  String get documentViewerDownloadLabel => 'Télécharger';

  @override
  String get documentViewerCloseLabel => 'Fermer';

  @override
  String get documentViewerActionFailed =>
      'L\'action n\'a pas pu aboutir sur cet appareil.';

  @override
  String get documentViewerRenderFailedTitle => 'Aperçu indisponible';

  @override
  String get documentViewerRenderFailedMessage =>
      'Le document est bien là, mais cet appareil n\'a pas pu en afficher les pages. Vous pouvez tout de même l\'imprimer ou le partager.';

  @override
  String get recouvrementRelanceListTitle => 'Liste de relance';

  @override
  String get editiqueViewerReceiptTitle => 'Reçu de paiement';

  @override
  String get editiqueViewerLoadingTitle => 'Préparation du document…';

  @override
  String get editiqueViewerLoadingMessage =>
      'Le serveur produit la pièce. Cela peut prendre quelques secondes.';

  @override
  String get editiqueViewerActionFailed =>
      'L\'action n\'a pas pu aboutir sur cet appareil.';

  @override
  String editiqueViewerDocumentNumberLabel(String number) {
    return 'Pièce n° $number';
  }

  @override
  String get editiqueErrorNetworkTitle => 'Pas de connexion';

  @override
  String get editiqueErrorNetworkMessage =>
      'Le document est produit par le serveur. Reconnectez-vous puis réessayez — rien n\'a été émis.';

  @override
  String get editiqueErrorUncertainTitle => 'Résultat indéterminé';

  @override
  String get editiqueErrorUncertainMessage =>
      'Le serveur n\'a pas répondu à temps. La pièce a peut-être été émise : vérifiez avant d\'en générer une nouvelle.';

  @override
  String get editiqueErrorSessionExpiredTitle => 'Session expirée';

  @override
  String get editiqueErrorSessionExpiredMessage =>
      'Reconnectez-vous pour reprendre l\'émission du document.';

  @override
  String get editiqueErrorForbiddenTitle => 'Accès refusé';

  @override
  String get editiqueErrorForbiddenMessage =>
      'Vous n\'avez pas les droits nécessaires pour éditer cette pièce.';

  @override
  String get editiqueErrorNotFoundTitle => 'Document indisponible';

  @override
  String get editiqueErrorNotFoundMessage =>
      'Le serveur ne trouve pas les éléments nécessaires à cette pièce.';

  @override
  String get editiqueErrorInvalidTitle => 'Émission impossible';

  @override
  String get editiqueErrorInvalidMessage =>
      'Le serveur a refusé la demande. Vérifiez le dossier avant de réessayer.';

  @override
  String get editiqueErrorServerTitle => 'Erreur du serveur';

  @override
  String get editiqueErrorServerMessage =>
      'La pièce n\'a pas pu être produite. Réessayez dans un instant.';

  @override
  String get editiqueErrorRetryLabel => 'Réessayer';

  @override
  String get editiqueErrorReconnectLabel => 'Se reconnecter';

  @override
  String get editiqueViewerStatementTitle => 'Relevé de compte';

  @override
  String get editiqueViewerAttestationTitle => 'Attestation d\'inscription';

  @override
  String get editiqueViewerNotePerceptionTitle => 'Note de perception';

  @override
  String get editiqueViewerClearanceTitle => 'Quitus financier';

  @override
  String editiqueErrorServerDetailLabel(String detail) {
    return 'Motif renvoyé par le serveur : $detail';
  }

  @override
  String get facturationDetailStatementLabel => 'Relevé de compte';

  @override
  String get facturationDetailStatementNoChargesHint =>
      'Aucun frais sur l\'année : le relevé ne peut pas être produit.';

  @override
  String get facturationDetailStatementPendingSyncHint =>
      'Élève pas encore synchronisé : le relevé sera disponible après la prochaine synchronisation.';

  @override
  String get facturationDetailStatementOfflineHint =>
      'Hors connexion : le relevé est produit par le serveur.';

  @override
  String get facturationDetailStatementConfirmTitle =>
      'Générer un relevé de compte ?';

  @override
  String get facturationDetailStatementConfirmMessage =>
      'Le serveur produira une nouvelle pièce numérotée, datée de maintenant. Les relevés déjà remis restent valides — ils ne sont pas remplacés.';

  @override
  String get facturationDetailStatementConfirmAction => 'Générer';

  @override
  String get facturationDetailStatementConfirmCancel => 'Annuler';

  @override
  String get menuDocuments => 'Documents';

  @override
  String get subMenuDocumentsStudent => 'Documents de l\'élève';

  @override
  String get documentsSearchTitle => 'Documents de l\'élève';

  @override
  String get documentsSearchHelpBanner =>
      'Recherchez un élève précis, ou toute une classe, puis ouvrez son catalogue de pièces.';

  @override
  String get documentsSearchCycleLabel => 'Cycle';

  @override
  String get documentsSearchLevelLabel => 'Niveau';

  @override
  String get documentsSearchLevelPlaceholder => 'Choisissez d\'abord un cycle';

  @override
  String get documentsSearchInvitationTitle =>
      'Trouvez l\'élève, ouvrez ses documents';

  @override
  String get documentsSearchInvitationMessage =>
      'Attestation d\'inscription, note de perception, reçu de paiement, relevé de compte et quitus financier : les pièces émissibles pour un élève.';

  @override
  String get documentsEmptyTitle => 'Aucun élève trouvé';

  @override
  String get documentsNoResultsDescription =>
      'Aucun élève inscrit cette année ne correspond à ces critères.';

  @override
  String get documentsOpenCatalogLabel => 'Ouvrir les documents';

  @override
  String get documentsCatalogEyebrow => 'Documents';

  @override
  String get documentsCatalogUnknownStudent => 'Élève';

  @override
  String get documentsGroupScolariteTitle => 'Scolarité';

  @override
  String get documentsGroupScolariteSubtitle => 'Dossier d\'inscription';

  @override
  String get documentsGroupFinancesTitle => 'Finances';

  @override
  String get documentsGroupFinancesSubtitle =>
      'Perception, reçus et attestations de règlement';

  @override
  String get documentsNatureArchivedLabel => 'Figé';

  @override
  String get documentsNatureTimestampedLabel => 'Horodaté';

  @override
  String get documentsHintAttestation =>
      'Pièce archivée : la redemander re-sert exactement le même document, sous le même numéro.';

  @override
  String get documentsHintNotePerception =>
      'Document comptable immuable, émis une seule fois par élève et par année.';

  @override
  String get documentsHintReceipt =>
      'Un reçu par versement. Il s\'émet depuis Comptes élèves, au moment de l\'encaissement.';

  @override
  String get documentsHintStatement =>
      'Photo du compte à l\'instant de la demande : chaque émission produit une nouvelle pièce numérotée.';

  @override
  String get documentsHintClearance =>
      'Atteste que l\'élève est en règle à la date de la demande. Non archivé, renuméroté à chaque émission.';

  @override
  String get documentsActionEmitLabel => 'Émettre';

  @override
  String get documentsActionConsultLabel => 'Consulter';

  @override
  String get documentsActionGenerateLabel => 'Générer maintenant';

  @override
  String get documentsActionBusyLabel => 'Génération…';

  @override
  String get documentsActionFailedNotice =>
      'La génération a échoué. Le document n\'a pas été produit.';

  @override
  String get documentsBlockedPendingSyncNotice =>
      'Élève pas encore synchronisé : la pièce sera disponible après la prochaine synchronisation.';

  @override
  String get documentsBlockedEnrollmentPendingSyncNotice =>
      'Dossier pas encore synchronisé : l\'attestation sera disponible après la prochaine synchronisation.';

  @override
  String get documentsBlockedMissingEnrollmentNotice =>
      'Dossier introuvable depuis ce lien : rouvrez la fiche depuis la liste des élèves.';

  @override
  String get documentsBlockedOfflineNotice =>
      'Hors connexion : cette pièce est produite par le serveur.';

  @override
  String documentsConfirmGenerateTitle(String document) {
    return 'Générer : $document ?';
  }

  @override
  String get documentsConfirmGenerateMessage =>
      'Le serveur produira une nouvelle pièce numérotée, datée de maintenant. Les pièces déjà remises restent valides — elles ne sont pas remplacées.';

  @override
  String get documentsConfirmClearanceWarning =>
      'Le quitus est émis quel que soit le solde : un élève qui n\'est pas en règle recevra une pièce portant la mention « NON EN RÈGLE ».';

  @override
  String get documentsConfirmGenerateAction => 'Générer';

  @override
  String get documentsConfirmGenerateCancel => 'Annuler';

  @override
  String documentsLastIssueSubtitle(String date, String reference) {
    return 'Dernière émission $date · réf. $reference';
  }

  @override
  String documentsCancelledNotice(String date) {
    return 'Pièce annulée le $date par l\'établissement.';
  }

  @override
  String documentsCancelledWithReasonNotice(String date, String reason) {
    return 'Pièce annulée le $date par l\'établissement — $reason';
  }

  @override
  String get facturationPaymentCancelledBadge => 'Versement annulé';

  @override
  String facturationReceiptCancelledNotice(String date) {
    return 'Reçu annulé le $date par l\'établissement.';
  }

  @override
  String facturationReceiptCancelledWithReasonNotice(
    String date,
    String reason,
  ) {
    return 'Reçu annulé le $date par l\'établissement — $reason';
  }

  @override
  String get ticketDocumentTitle => 'Ticket de perception';

  @override
  String get ticketProvisionalMention => 'provisoire';

  @override
  String get ticketReferenceLabel => 'Réf.';

  @override
  String get ticketDateLabel => 'Date :';

  @override
  String get ticketEnteredAtLabel => 'Saisi le';

  @override
  String get ticketEditionLabel => 'Édition :';

  @override
  String get ticketVerifyNotice => 'Scannez pour vérifier ce reçu';

  @override
  String get ticketPayerLabel => 'PAYEUR :';

  @override
  String get ticketPhoneLabel => 'Tél.';

  @override
  String get ticketCashierLabel => 'Caissier :';

  @override
  String get ticketSchoolPhoneLabel => 'Tél. Promoteur :';

  @override
  String get ticketTillPhoneLabel => 'Tél. caisse :';

  @override
  String get ticketStudentLabel => 'Élève :';

  @override
  String get ticketMatriculationLabel => 'Matricule :';

  @override
  String get ticketAnnualMatriculationLabel => 'Mat. annuel :';

  @override
  String get ticketClassroomLabel => 'Classe :';

  @override
  String get ticketAmountReceivedLabel => 'Montant reçu';

  @override
  String get ticketAllocationsLabel => 'Répartition';

  @override
  String get ticketRateLabel => 'Taux';

  @override
  String get ticketDerivedAmountPrefix => 'soit';

  @override
  String get ticketAdvanceLabel => 'Avance (non imputée)';

  @override
  String get ticketBalanceLabel => 'Solde de ces frais après ce versement';

  @override
  String get ticketBalanceTotalLabel => 'Total';

  @override
  String get ticketHistoryLabel => 'Historique des paiements';

  @override
  String get ticketHistoryTotalLabel => 'Total versé';

  @override
  String get ticketThanksNotice => 'Nous vous remercions pour votre confiance.';

  @override
  String get ticketEditorNotice => 'Reçu édité par ETEELO CONNECT';

  @override
  String get ticketEditorSite => 'eteeloconnect.com';

  @override
  String get ticketKeepNotice =>
      'Conservez ce ticket jusqu\'à la remise de votre reçu définitif.';

  @override
  String get ticketSignatureLabel => 'Signature du caissier';

  @override
  String get ticketPrintLabel => 'Imprimer le ticket de perception';

  @override
  String get ticketPrintFailed =>
      'Impression indisponible : le ticket n\'a pas pu être produit.';

  @override
  String get ticketAwaitingNumber =>
      'Le reçu n\'a pas encore son numéro : le ticket sortira après la synchronisation, depuis « Tickets à imprimer ».';

  @override
  String get ticketCancellationTitle => 'Ticket d\'annulation';

  @override
  String get ticketCancellationReceiptLabel => 'Reçu n°';

  @override
  String get ticketCancellationMark => 'Annulé';

  @override
  String get ticketCancellationIssuedAtLabel => 'Émis le :';

  @override
  String get ticketCancellationAmountLabel => 'Montant annulé :';

  @override
  String get ticketCancellationCancelledAtLabel => 'Annulé le :';

  @override
  String get ticketCancellationReasonLabel => 'Motif :';

  @override
  String get ticketCancellationDetailLabel => 'Précision :';

  @override
  String get ticketCancellationCashReturnedLabel => 'Argent rendu :';

  @override
  String get ticketCancellationYes => 'Oui';

  @override
  String get ticketCancellationNo => 'Non';

  @override
  String get ticketCancellationByLabel => 'Par :';

  @override
  String get ticketsToPrintEyebrow => 'Finances';

  @override
  String get ticketsToPrintTitle => 'Tickets à imprimer';

  @override
  String get ticketsToPrintBack => 'Retour';

  @override
  String get ticketsToPrintIntroTitle => 'Les tickets de ce poste';

  @override
  String get ticketsToPrintIntroMessage =>
      'Les versements saisis sur ce poste dont le ticket n\'est pas encore imprimé.';

  @override
  String get ticketsToPrintReadyHint =>
      'Cochez les tickets, vérifiez l\'aperçu, puis imprimez.';

  @override
  String get ticketsToPrintPaperOutTitle =>
      'Les tickets sont-ils bien sortis ?';

  @override
  String get ticketsToPrintPaperOutMessage =>
      'L\'application ne sait pas si l\'imprimante a vraiment sorti le papier. Confirmez pour les retirer de la liste.';

  @override
  String get ticketsToPrintPaperOutYes => 'Oui, retirer de la liste';

  @override
  String get ticketsToPrintPaperOutNo => 'Non, les garder';

  @override
  String ticketsToPrintReadySection(int count) {
    return 'Prêts à imprimer ($count)';
  }

  @override
  String ticketsToPrintAwaitingSection(int count) {
    return 'Numéro attendu ($count)';
  }

  @override
  String get ticketsToPrintAwaitingHint =>
      'Ils deviendront imprimables après la synchronisation, avec le numéro définitif de leur reçu.';

  @override
  String get ticketsToPrintSelectAll => 'Tout cocher';

  @override
  String ticketsToPrintPrintAction(int count) {
    return 'Imprimer ($count)';
  }

  @override
  String get ticketsToPrintRefresh => 'Actualiser';

  @override
  String get ticketsToPrintEmptyTitle => 'Aucun ticket en attente';

  @override
  String get ticketsToPrintEmptyDescription =>
      'Tous les tickets de ce poste sont imprimés.';

  @override
  String get ticketsToPrintLoadErrorTitle => 'File des tickets illisible';

  @override
  String get ticketsToPrintLoadErrorMessage =>
      'La liste des tickets à imprimer n\'a pas pu être lue sur cet appareil.';

  @override
  String get ticketsToPrintRetry => 'Réessayer';

  @override
  String get ticketsToPrintKindReceipt => 'Ticket de caisse';

  @override
  String get ticketsToPrintKindCancellation => 'Ticket d\'annulation';

  @override
  String get ticketsToPrintNumberPending => 'Numéro attendu';

  @override
  String get ticketsToPrintUnknownStudent => 'Élève pas encore synchronisé';

  @override
  String get ticketsToPrintReceiptMissing =>
      'Reçu non scellé par le serveur : la tablette le redemande.';

  @override
  String get ticketsToPrintRetryReceipt => 'Relancer';

  @override
  String get ticketsToPrintRetryPending =>
      'Reçu pas encore récupéré : la tablette réessaiera à la prochaine synchronisation.';

  @override
  String ticketsToPrintLastProblem(String problem) {
    return 'Dernier échec : $problem';
  }

  @override
  String ticketsToPrintDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets imprimés',
      one: '1 ticket imprimé',
    );
    return '$_temp0';
  }

  @override
  String ticketsToPrintStopped(String problem) {
    return 'Impression arrêtée : $problem Les tickets restants sont toujours cochés.';
  }

  @override
  String ticketsToPrintSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tickets écartés : ils ne sont plus imprimables pour l\'instant et restent dans la file.',
      one:
          '1 ticket écarté : il n\'est plus imprimable pour l\'instant et reste dans la file.',
    );
    return '$_temp0';
  }

  @override
  String ticketsToPrintBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets prêts à imprimer',
      one: '1 ticket prêt à imprimer',
    );
    return '$_temp0';
  }

  @override
  String get ticketsToPrintBannerAction => 'Voir les tickets';

  @override
  String get paymentCancelTicketPrint => 'Imprimer le ticket d\'annulation';

  @override
  String get paymentCancelTicketReprint => 'Réimprimer le ticket d\'annulation';

  @override
  String get paymentCancelTicketWaiting =>
      'Le ticket d\'annulation sera prêt dès que le serveur aura enregistré l\'annulation…';

  @override
  String get paymentCancelTicketDeferred =>
      'Ticket d\'annulation à imprimer après la synchronisation, depuis « Tickets à imprimer ».';

  @override
  String get facturationCollectReceiptWaiting =>
      'Attribution du numéro du reçu…';

  @override
  String get facturationCollectTicketDeferred =>
      'Ticket à imprimer après la synchronisation, depuis « Tickets à imprimer ». Le parent recevra son reçu par WhatsApp si un numéro est enregistré.';

  @override
  String get ticketRefusedUnknownStudent =>
      'Impression refusée : le nom de l\'élève n\'est pas connu de cette tablette. Le versement est bien enregistré — réimprimez après la prochaine synchronisation.';

  @override
  String get ticketCutNotice => 'Découpez le long du cadre.';

  @override
  String get ticketPrinterPickerTitle => 'Choisir l\'imprimante';

  @override
  String get ticketPrinterUnnamed => 'Imprimante sans nom';

  @override
  String get ticketCopiesLabel => 'Exemplaires';

  @override
  String get ticketCopiesDecrease => 'Un exemplaire de moins';

  @override
  String get ticketCopiesIncrease => 'Un exemplaire de plus';

  @override
  String get ticketPrinterProblemPermission =>
      'Permission « Appareils à proximité » refusée — impression PDF à la place.';

  @override
  String get ticketPrinterProblemBluetoothOff =>
      'Bluetooth éteint — impression PDF à la place.';

  @override
  String get ticketPrinterProblemNoPrinter =>
      'Aucune imprimante appairée — impression PDF à la place.';

  @override
  String get ticketPrinterProblemUnreachable =>
      'Imprimante injoignable, éteinte ou hors de portée — impression PDF à la place.';

  @override
  String get ticketPrinterCausePermission =>
      'l\'autorisation « Appareils à proximité » n\'est pas accordée à l\'application.';

  @override
  String get ticketPrinterCauseBluetoothOff => 'le Bluetooth est éteint.';

  @override
  String get ticketPrinterCauseNoPrinter =>
      'aucune imprimante n\'est appairée à cette tablette.';

  @override
  String get ticketPrinterCauseUnreachable =>
      'l\'imprimante est injoignable, éteinte ou hors de portée.';

  @override
  String ticketSentToPrinter(String printer) {
    return 'Ticket envoyé sur $printer.';
  }

  @override
  String ticketsPrinterUsed(String printer) {
    return 'Imprimante : $printer.';
  }

  @override
  String get subMenuTicketPrinter => 'Imprimante de tickets';

  @override
  String ticketPrinterPermissionMissing(String permissions) {
    return 'Il manque l\'autorisation « Appareils à proximité » ($permissions) : sans elle, aucun ticket ne part sur l\'imprimante.';
  }

  @override
  String get ticketPrinterPermissionAllow => 'Autoriser';

  @override
  String get ticketPrinterPermissionOpenSettings =>
      'Ouvrir les réglages Android';

  @override
  String get ticketPrinterPermissionManagedHint =>
      'Tablette gérée par une console de gestion de parc : accordez ces permissions dans la politique de l\'application (« Automatically granted »), Android ne les demandera pas.';

  @override
  String get finPrinterOvertitle => 'Finances · impression';

  @override
  String get finPrinterSubtitle =>
      'Où sortent les tickets de cet appareil, en combien d\'exemplaires et sous quel numéro.';

  @override
  String get finPrinterSystem => 'Celle du poste';

  @override
  String get finPrinterSystemDetail => 'choisie au moment d\'imprimer';

  @override
  String get finPrinterReadyDetail => 'les tickets y partent sans question';

  @override
  String get finPrinterTodoDetail => 'à régler ci-dessous';

  @override
  String get finPrinterToAllow => 'À autoriser';

  @override
  String get finPrinterBluetoothOff => 'Bluetooth éteint';

  @override
  String get finPrinterNonePaired => 'Aucune appairée';

  @override
  String get finPrinterUnreadable => 'Liste illisible';

  @override
  String get finPrinterToChoose => 'À choisir';

  @override
  String get finPrinterCopiesDevice => 'réglage de cet appareil';

  @override
  String get finPrinterCopiesDefault => 'réglage par défaut';

  @override
  String finPrinterTill(String code) {
    return 'Caisse $code';
  }

  @override
  String get finPrinterNotEnrolled => 'Non enregistrée';

  @override
  String get finPrinterRevoked => 'Révoquée';

  @override
  String get finPrinterProvisional => 'numéros provisoires';

  @override
  String get finPrinterPanelHint =>
      'Celle de ce guichet, parmi les imprimantes appairées.';

  @override
  String get finPrinterSystemPanelHint => 'Celle que propose le poste.';

  @override
  String get finPrinterReload => 'Relire la liste';

  @override
  String get finPrinterTestNothing =>
      'Rien n\'est sorti ? Vérifiez que l\'imprimante est allumée et qu\'elle a du papier.';

  @override
  String get finPrinterCopiesPanelHint =>
      'Enregistré dès que vous changez le nombre.';

  @override
  String get finPrinterBookPanelHint =>
      'Le code de caisse et le numéro officiel de chaque reçu.';

  @override
  String get finPrinterRegistryPanelHint =>
      'Les caisses enregistrées, chacune avec son code.';

  @override
  String get ticketPrinterTitle => 'Imprimante';

  @override
  String get ticketPrinterChoose =>
      'Choisissez l\'imprimante de ce guichet : les tickets y partiront sans question.';

  @override
  String ticketPrinterGone(String printer) {
    return 'L\'imprimante retenue ($printer) n\'est plus appairée. Choisissez-en une autre.';
  }

  @override
  String get ticketPrinterPairHint =>
      'Aucune imprimante n\'est appairée : appairez-la dans les réglages Bluetooth d\'Android, puis revenez ici.';

  @override
  String get ticketPrinterBluetoothOffHint =>
      'Le Bluetooth est éteint : allumez-le pour voir les imprimantes.';

  @override
  String get ticketPrinterUnreachableHint =>
      'La liste des imprimantes n\'a pas pu se lire.';

  @override
  String get ticketPrinterTestPrint => 'Imprimer un ticket d\'essai';

  @override
  String ticketPrinterTestSent(String printer) {
    return 'Ticket d\'essai envoyé sur $printer.';
  }

  @override
  String ticketPrinterTestFailed(String cause) {
    return 'Le ticket d\'essai n\'est pas parti : $cause';
  }

  @override
  String get ticketPrinterTestHeading => 'TICKET D\'ESSAI';

  @override
  String get ticketPrinterTestBody =>
      'Cette imprimante est prête pour les tickets.';

  @override
  String get ticketCopiesDefaultTitle => 'Exemplaires par défaut';

  @override
  String get ticketCopiesDefaultHint =>
      'Chaque ticket sort en ce nombre d\'exemplaires. Pour un ticket précis, le nombre se change au moment d\'imprimer.';

  @override
  String get ticketPrinterSpoolerNote =>
      'Sur ce poste, les tickets passent par l\'imprimante du système : seul le nombre d\'exemplaires se règle ici.';

  @override
  String get ticketPrinterLoading => 'Lecture des réglages d\'impression';

  @override
  String get ticketCopiesUseSchool => 'Reprendre le réglage de l\'école';

  @override
  String boutiqueReceiptPrintedOn(String printer) {
    return 'Ticket imprimé sur $printer.';
  }

  @override
  String get paymentAnomalyBannerTitle => 'Trop-perçu à arbitrer';

  @override
  String get paymentAnomalyBannerFallback =>
      'Un encaissement dépasse le reste dû.';

  @override
  String get paymentAnomalyAcknowledgeLabel => 'Traité';

  @override
  String paymentAnomalyOthersPending(int count) {
    return '$count autre(s) en attente';
  }

  @override
  String get documentsBlockedEnrollmentUnreadableNotice =>
      'Dossier illisible sur cette tablette : l\'attestation n\'est pas disponible ici.';

  @override
  String get boutiqueEyebrow => 'Boutique ▸ Achats';

  @override
  String get boutiqueTitle => 'Caisse';

  @override
  String get boutiqueSubtitle =>
      'Vente au comptant d\'articles de l\'école. Aucune dette, aucun reste.';

  @override
  String get boutiqueSearchPlaceholder => 'Chercher un article ou un code…';

  @override
  String get boutiqueFilterAll => 'Toutes';

  @override
  String get boutiqueFamilyUniforme => 'Uniforme';

  @override
  String get boutiqueFamilyFournitures => 'Fournitures';

  @override
  String get boutiqueFamilyActivites => 'Activités';

  @override
  String get boutiqueFamilyActes => 'Actes';

  @override
  String boutiqueArticleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '$count article',
    );
    return '$_temp0';
  }

  @override
  String boutiqueInCartBadge(int count) {
    return '$count au panier';
  }

  @override
  String get boutiqueLevelBadge => 'par niveau';

  @override
  String boutiquePriceRange(String min, String max) {
    return '$min – $max';
  }

  @override
  String get boutiqueGridReminder =>
      'Les prix viennent toujours de la grille du catalogue. À la caisse, on désigne un élève ou un niveau — jamais un montant.';

  @override
  String get boutiqueCartTitle => 'Panier';

  @override
  String get boutiqueCartEmpty =>
      'Panier vide. Touchez un article pour l\'ajouter.';

  @override
  String get boutiqueCartClear => 'Vider le panier';

  @override
  String get boutiqueTotalLabel => 'Total à encaisser';

  @override
  String get boutiqueCollectAction => 'Encaisser en espèces';

  @override
  String get boutiquePriceUnresolved => 'Prix à résoudre';

  @override
  String get boutiqueLevelRequired => 'Niveau requis…';

  @override
  String get boutiqueBeneficiaryPlaceholder => 'Bénéficiaire';

  @override
  String get boutiqueSizeLabel => 'Taille';

  @override
  String boutiqueLineMeta(String unitPrice, int quantity) {
    return '$unitPrice × $quantity';
  }

  @override
  String get boutiquePayerSection => 'Payeur';

  @override
  String get boutiquePayerKnownBadge => 'Payeur connu';

  @override
  String get boutiquePayerPhoneLabel => 'Téléphone';

  @override
  String get boutiquePayerLastNameLabel => 'Nom';

  @override
  String get boutiquePayerMiddleNameLabel => 'Post-nom';

  @override
  String get boutiquePayerFirstNameLabel => 'Prénom';

  @override
  String get boutiquePayerOptionalNotice =>
      'Ces informations sont facultatives : une vente peut être encaissée sans nommer le payeur. Renseignées, elles figurent sur le reçu.';

  @override
  String get boutiquePayerUnknownNotice =>
      'Numéro inconnu — ce payeur sera enregistré au répertoire avec la vente.';

  @override
  String get boutiqueBlockersPrefix => 'À compléter :';

  @override
  String get boutiqueBlockerEmptyCart => 'Panier vide';

  @override
  String get boutiqueBlockerPhoneIncomplete => 'Téléphone incomplet';

  @override
  String boutiqueBlockerLinesWithoutLevel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes sans niveau',
      one: '$count ligne sans niveau',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueBlockerMixedCurrency => 'Devises mélangées';

  @override
  String get boutiqueEmptyCatalogTitle => 'Aucun article au catalogue';

  @override
  String get boutiqueEmptyCatalogMessage =>
      'La boutique n\'a pas encore d\'article. Créez-en un dans le catalogue pour pouvoir encaisser une vente.';

  @override
  String get boutiqueWithheldCatalogTitle => 'Catalogue non communiqué';

  @override
  String get boutiqueWithheldCatalogMessage =>
      'Votre compte n\'a pas le droit de lire le catalogue de la boutique. Demandez-le à la direction : sans lui, aucun article ne peut être vendu depuis ce poste.';

  @override
  String get boutiqueNoMatchTitle => 'Aucun article ne correspond';

  @override
  String boutiqueNoMatchMessage(String query, String family) {
    return 'Rien pour « $query » dans « $family ». Élargissez la recherche.';
  }

  @override
  String boutiqueNoMatchMessageAll(String query) {
    return 'Rien pour « $query ». Élargissez la recherche.';
  }

  @override
  String get boutiqueResetFilters => 'Réinitialiser les filtres';

  @override
  String boutiqueUnsellableNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count articles de ce catalogue ne sont pas vendables depuis cette version de l\'application.',
      one:
          '$count article de ce catalogue n\'est pas vendable depuis cette version de l\'application.',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueErrorNetworkTitle => 'Pas de connexion';

  @override
  String get boutiqueErrorNetwork =>
      'Le catalogue n\'a pas pu être lu. Le panier en cours est conservé : une coupure ne fait pas perdre une vente en composition.';

  @override
  String get boutiqueErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get boutiqueErrorUnauthorized =>
      'Reconnectez-vous pour reprendre la caisse. Le panier est conservé.';

  @override
  String get boutiqueErrorForbiddenTitle => 'Accès refusé';

  @override
  String get boutiqueErrorForbidden =>
      'Votre compte n\'a pas les droits requis pour tenir la caisse boutique. Contactez la direction.';

  @override
  String get boutiqueErrorServerTitle => 'Catalogue illisible';

  @override
  String get boutiqueErrorServer =>
      'Le catalogue local n\'a pas pu être lu. Réessayez ; s\'il ne revient pas, une synchronisation le reconstruira.';

  @override
  String get boutiqueErrorRetry => 'Réessayer';

  @override
  String get boutiqueErrorReconnect => 'Se reconnecter';

  @override
  String boutiqueErrorIncidentCode(String code) {
    return 'Code incident : $code';
  }

  @override
  String get boutiqueBeneficiaryEyebrow => 'Bénéficiaire de la ligne';

  @override
  String get boutiqueBeneficiaryTitle => 'Désigner un élève';

  @override
  String get boutiqueBeneficiaryHint =>
      'Le niveau de l\'élève résout le prix automatiquement — vous ne saisissez jamais de montant.';

  @override
  String get boutiqueBeneficiarySearchLabel => 'Nom, post-nom ou prénom';

  @override
  String get boutiqueBeneficiarySearchPlaceholder => 'ex. Dylan Ndombo';

  @override
  String get boutiqueBeneficiaryTooShort =>
      'Tapez au moins 2 lettres, ou passez par « Par niveau ».';

  @override
  String boutiqueBeneficiaryNoResult(String query) {
    return 'Aucun élève ne correspond à « $query ». Vérifiez l\'orthographe ou cherchez par niveau.';
  }

  @override
  String get boutiqueBeneficiaryPickLevel =>
      'Choisissez un niveau pour voir ses élèves.';

  @override
  String get boutiqueBeneficiaryLevelEmpty =>
      'Aucun élève inscrit à ce niveau.';

  @override
  String get boutiqueBeneficiaryNotSynced =>
      'Inscription pas encore synchronisée — vendez au niveau, sans bénéficiaire : le prix est le même.';

  @override
  String get boutiqueBeneficiaryNoLevel =>
      'Cette inscription ne porte pas de niveau — vendez au niveau, sans bénéficiaire.';

  @override
  String get boutiqueBeneficiaryLoadFailed =>
      'La liste des élèves n\'a pas pu être lue.';

  @override
  String boutiquePayerDirectoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ventes',
      one: '$count vente',
    );
    return 'Déjà au répertoire · $_temp0';
  }

  @override
  String get boutiquePayerUse => 'Utiliser';

  @override
  String get boutiqueConfirmEyebrow => 'Encaissement comptant';

  @override
  String get boutiqueConfirmTitle => 'Confirmer la vente';

  @override
  String get boutiqueSaleDateLabel => 'Date de la vente';

  @override
  String get boutiqueSaleDateBackdated =>
      'Vente antidatée — la date figurera sur le ticket.';

  @override
  String get boutiqueConfirmDate => 'Date';

  @override
  String get boutiqueConfirmPayer => 'Payeur';

  @override
  String get boutiqueConfirmPhone => 'Téléphone';

  @override
  String get boutiqueConfirmArticles => 'Articles';

  @override
  String get boutiqueConfirmMethod => 'Moyen';

  @override
  String get boutiqueConfirmMethodCash => 'Espèces';

  @override
  String get boutiqueConfirmAmountReceived => 'Montant reçu';

  @override
  String get boutiqueConfirmNotice =>
      'Le total est payé en une fois : pas de paiement partiel, pas de créance boutique.';

  @override
  String get boutiqueConfirmNewPayerPrefix =>
      'Ce payeur est nouveau : son numéro et son identité entrent au répertoire avec la vente.';

  @override
  String get boutiqueConfirmOfflineSuffix =>
      'Hors ligne : la vente est enregistrée, et le ticket s\'imprimera depuis sa fiche une fois le reçu scellé à la synchronisation.';

  @override
  String get boutiqueConfirmCancel => 'Annuler';

  @override
  String boutiqueConfirmAction(String total) {
    return 'Encaisser $total';
  }

  @override
  String boutiqueSaleRecorded(String total) {
    return 'Vente encaissée · $total';
  }

  @override
  String get boutiqueSaleFailed =>
      'La vente n\'a pas pu être enregistrée. Rien n\'a été encaissé — réessayez.';

  @override
  String get editiqueViewerSaleReceiptTitle => 'Reçu de vente';

  @override
  String get documentsHintSaleReceipt =>
      'Reçu d\'une vente de la boutique. Il ne concerne ni le minerval ni les frais scolaires, et se retrouve depuis la caisse — pas depuis le dossier d\'un élève.';

  @override
  String get boutiqueTicketTitle => 'Reçu de vente — Boutique';

  @override
  String get boutiqueTicketAwaitingNumber =>
      'Le reçu de cette vente n\'a pas encore son numéro : le ticket s\'imprimera après la synchronisation.';

  @override
  String get boutiqueTicketArticlesLabel => 'Articles';

  @override
  String get boutiqueTicketTotalLabel => 'Total';

  @override
  String get boutiqueTicketRemainingLabel => 'Reste à payer';

  @override
  String get boutiqueTicketBeneficiaryPrefix => 'pour';

  @override
  String get boutiqueTicketSizePrefix => 'T.';

  @override
  String get boutiqueTicketUnitSuffix => '/u';

  @override
  String get boutiqueTicketNoRefundNotice =>
      'Aucun remboursement après remise de l\'article.';

  @override
  String boutiqueReceiptBannerTitle(String total) {
    return 'Vente encaissée · $total';
  }

  @override
  String get boutiqueReceiptBannerAwaiting =>
      'Reçu en cours de scellement : le ticket s\'imprime dès son numéro.';

  @override
  String get boutiqueReceiptBannerDeferred =>
      'Reçu pas encore scellé : le ticket s\'imprimera depuis la fiche de la vente, après la synchronisation.';

  @override
  String boutiqueReceiptBannerSealed(String reference) {
    return '$reference · scellé';
  }

  @override
  String get boutiqueReceiptPrint => 'Imprimer';

  @override
  String get boutiqueReceiptNewSale => 'Nouvelle vente';

  @override
  String get boutiqueReceiptPrintFailed =>
      'Le ticket n\'a pas pu être imprimé. La vente est enregistrée — vous pouvez réessayer.';

  @override
  String get boutiqueReceiptPrinted => 'Ticket imprimé.';

  @override
  String get boutiqueOpenCart => 'Voir le panier';

  @override
  String boutiqueOpenCartWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '$count article',
    );
    return 'Voir le panier, $_temp0';
  }

  @override
  String get boutiqueCartPageEyebrow => 'Boutique ▸ Panier';

  @override
  String get boutiqueBackToCatalog => 'Retour au catalogue';

  @override
  String get boutiqueAddToCart => 'Ajouter au panier';

  @override
  String boutiqueAddOneMore(String article) {
    return 'Ajouter un $article';
  }

  @override
  String boutiqueRemoveOne(String article) {
    return 'Retirer un $article';
  }

  @override
  String get boutiqueSuccessTitle => 'Vente encaissée';

  @override
  String boutiqueSuccessMessage(String total) {
    return 'Le client a payé $total en espèces. Remettez-lui son ticket.';
  }

  @override
  String get boutiqueSuccessDone => 'Terminer';

  @override
  String boutiqueHistoryArticleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '$count article',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueHistoryPendingBadge => 'En attente';

  @override
  String get boutiqueHistoryPayerUnknown => 'Payeur non renseigné';

  @override
  String boutiqueHistorySaleTime(String time, String reference) {
    return '$time · $reference';
  }

  @override
  String get boutiqueHistoryErrorServerTitle => 'Vente illisible';

  @override
  String get boutiqueHistoryErrorServer =>
      'La vente n\'a pas pu être relue sur ce poste. Réessayez ; elle n\'est pas perdue — elle est écrite en base, c\'est sa relecture qui a échoué.';

  @override
  String get boutiqueHistoryErrorNetwork =>
      'Une vente se relit en local et n\'a pas besoin du réseau. Réessayez ; si elle ne revient pas, c\'est la base locale qui est en cause.';

  @override
  String get boutiqueDashboardEyebrow => 'Boutique ▸ Tableau de bord';

  @override
  String get boutiqueDashboardTitle => 'Tableau de bord';

  @override
  String boutiqueDashboardSubtitleDay(String day) {
    return 'Ventes au comptant du $day';
  }

  @override
  String boutiqueDashboardSubtitleToday(String day) {
    return 'Ventes au comptant d\'aujourd\'hui · $day';
  }

  @override
  String boutiqueDashboardSubtitleRange(int days, String from, String to) {
    return 'Ventes au comptant sur $days jours · du $from au $to';
  }

  @override
  String get dashboardPeriodToday => 'Aujourd\'hui';

  @override
  String get dashboardPeriodWeek => 'Cette semaine';

  @override
  String get dashboardPeriodMonth => 'Ce mois';

  @override
  String get dashboardPeriodYear => 'Année';

  @override
  String get dashboardPeriodCustom => 'Période précise';

  @override
  String get dashboardRangeFieldFrom => 'Du';

  @override
  String get dashboardRangeFieldTo => 'Au';

  @override
  String get dashboardPeriodA11y => 'Période du tableau de bord';

  @override
  String get boutiqueDashboardOpenTill => 'Ouvrir la caisse';

  @override
  String boutiqueDashboardCachedBadge(String date) {
    return 'Hors ligne — chiffres du $date';
  }

  @override
  String boutiqueDashboardProvisionalNotice(int count, String amounts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets provisoires en attente de synchronisation',
      one: '1 ticket provisoire en attente de synchronisation',
      zero: 'Aucun ticket provisoire',
    );
    return '$_temp0 — encaissés sur ce poste pour $amounts. Ils ne sont pas encore comptés ici : ils le seront une fois reçus par le serveur, avec leur reçu scellé.';
  }

  @override
  String boutiqueDashboardTopRank(int rank, String label) {
    return '$rank. $label';
  }

  @override
  String boutiqueDashboardQuoted(String text) {
    return '« $text »';
  }

  @override
  String get boutiqueDashboardRefresh => 'Actualiser';

  @override
  String get boutiqueDashboardKpiRevenue => 'Recettes';

  @override
  String get boutiqueDashboardKpiSales => 'Ventes';

  @override
  String get boutiqueDashboardKpiAverageBasket => 'Panier moyen';

  @override
  String get boutiqueDashboardKpiArticles => 'Articles vendus';

  @override
  String boutiqueDashboardKpiPrevious(String amounts) {
    return 'vs $amounts la période précédente';
  }

  @override
  String boutiqueDashboardKpiDelta(String delta) {
    return '$delta vs période précédente';
  }

  @override
  String get boutiqueDashboardKpiNoComparable =>
      'Pas de période comparable avant la rentrée';

  @override
  String get boutiqueDashboardKpiNone => '—';

  @override
  String get boutiqueDashboardChartHourly => 'Recettes heure par heure';

  @override
  String get boutiqueDashboardChartDaily => 'Recettes jour par jour';

  @override
  String get boutiqueDashboardChartMonthly => 'Recettes mois par mois';

  @override
  String get boutiqueDashboardChartSubtitle =>
      'Ce qui a été vendu, au jour de la vente';

  @override
  String boutiqueDashboardChartA11y(
    String title,
    int count,
    String amount,
    String label,
  ) {
    return '$title : $count barres, maximum $amount ($label)';
  }

  @override
  String boutiqueDashboardHourLabel(int hour) {
    return '$hour h';
  }

  @override
  String get boutiqueDashboardCurrencyA11y => 'Devise affichée';

  @override
  String get boutiqueDashboardFamiliesTitle => 'Par famille';

  @override
  String get boutiqueDashboardFamiliesSubtitle =>
      'Ce que pèse chaque famille du catalogue';

  @override
  String boutiqueDashboardFamilyMeta(int percent, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
      zero: 'aucun article',
    );
    return '$percent % du total · $_temp0';
  }

  @override
  String get boutiqueDashboardFamilyUnknown => 'Autre';

  @override
  String get boutiqueDashboardTopTitle => 'Articles les plus vendus';

  @override
  String get boutiqueDashboardTopSubtitle =>
      'Classés par quantité · touchez un article pour voir les élèves';

  @override
  String boutiqueDashboardTopQuantity(int count) {
    return '× $count';
  }

  @override
  String boutiqueDashboardTopA11y(String article) {
    return 'Voir les élèves ayant reçu $article';
  }

  @override
  String get boutiqueDashboardFooterNote =>
      'Les ventes boutique sont réglées comptant : elles n\'entrent ni dans l\'attendu ni dans le taux de recouvrement, et n\'apparaissent pas sur le relevé de l\'élève.';

  @override
  String get boutiqueDashboardEmptyTitleToday => 'Aucune vente aujourd\'hui';

  @override
  String boutiqueDashboardEmptyTitleDay(String day) {
    return 'Aucune vente le $day';
  }

  @override
  String boutiqueDashboardEmptyTitleRange(int days) {
    return 'Aucune vente sur $days jours';
  }

  @override
  String get boutiqueDashboardEmptyWiden =>
      'Rien d\'encaissé sur cette période. Élargissez la période ou ouvrez la caisse pour enregistrer une vente.';

  @override
  String get boutiqueDashboardEmptyFirst =>
      'Les ventes apparaîtront ici dès le premier reçu.';

  @override
  String get boutiqueDashboardErrorServerTitle => 'Chiffres indisponibles';

  @override
  String get boutiqueDashboardErrorServer =>
      'Le serveur n\'a pas pu calculer les chiffres de la boutique. Réessayez ; aucune vente n\'est perdue.';

  @override
  String get boutiqueDashboardErrorNetwork =>
      'Les chiffres de la boutique se calculent sur le serveur, et aucune photo n\'est encore gardée sur ce poste. Réessayez une fois la connexion revenue.';

  @override
  String get boutiqueBeneficiariesTitle => 'Élèves concernés';

  @override
  String boutiqueBeneficiariesSubtitleAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
      zero: 'aucun élève',
    );
    return 'Bénéficiaires des achats · $_temp0';
  }

  @override
  String boutiqueBeneficiariesSubtitleArticle(String article, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
      zero: 'aucun élève',
    );
    return 'Ont reçu « $article » · $_temp0';
  }

  @override
  String get boutiqueBeneficiariesSearchLabel => 'Élève';

  @override
  String get boutiqueBeneficiariesSearchHint => 'Chercher un élève…';

  @override
  String get boutiqueBeneficiariesArticleLabel => 'Article';

  @override
  String get boutiqueBeneficiariesClassLabel => 'Classe';

  @override
  String get boutiqueBeneficiariesAllArticles => 'Tous les articles';

  @override
  String get boutiqueBeneficiariesAllClasses => 'Toutes les classes';

  @override
  String get boutiqueBeneficiariesNoClass => 'Sans classe';

  @override
  String boutiqueBeneficiariesLastPurchase(String classLabel, String date) {
    return '$classLabel · dernier achat $date';
  }

  @override
  String boutiqueBeneficiariesArticleChip(int quantity, String label) {
    return '$quantity× $label';
  }

  @override
  String boutiqueBeneficiariesSizes(String sizes) {
    return 'T. $sizes';
  }

  @override
  String boutiqueBeneficiariesShowAll(int count) {
    return 'Voir les $count élèves';
  }

  @override
  String get boutiqueBeneficiariesCollapse => 'Réduire';

  @override
  String get boutiqueBeneficiariesLoadMore => 'Charger la suite';

  @override
  String get boutiqueBeneficiariesLoadMoreOffline =>
      'Connexion perdue : la suite de la liste n\'a pas pu être chargée.';

  @override
  String get boutiqueBeneficiariesLoadMoreForbidden =>
      'Vous n\'avez plus accès à cette liste : la suite n\'a pas été chargée.';

  @override
  String get boutiqueBeneficiariesLoadMoreUnauthorized =>
      'Session expirée : reconnectez-vous pour charger la suite.';

  @override
  String get boutiqueBeneficiariesLoadMoreFailed =>
      'La suite de la liste n\'a pas pu être chargée.';

  @override
  String boutiqueBeneficiariesWalkIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count achats sans élève désigné (niveau choisi à la caisse) ne sont pas listés ici.',
      one:
          '1 achat sans élève désigné (niveau choisi à la caisse) n\'est pas listé ici.',
      zero: 'Aucun achat sans élève désigné.',
    );
    return '$_temp0';
  }

  @override
  String boutiqueBeneficiariesPartial(int count) {
    return 'Hors ligne : recherche faite sur les $count élèves gardés sur ce poste, la liste complète reviendra avec le réseau.';
  }

  @override
  String get boutiqueBeneficiariesEmptyTitle => 'Aucun élève ne correspond';

  @override
  String boutiqueBeneficiariesEmptyFiltered(String filters) {
    return 'Aucun élève ne correspond sur cette période : $filters.';
  }

  @override
  String get boutiqueBeneficiariesEmptyNone =>
      'Aucun achat de la période ne désigne un élève.';

  @override
  String get boutiqueBeneficiariesReset => 'Réinitialiser les filtres';

  @override
  String get boutiqueLatestSalesColumnDate => 'Date';

  @override
  String get boutiqueLatestSalesColumnReceipt => 'Reçu';

  @override
  String get boutiqueLatestSalesColumnAmount => 'Montant';

  @override
  String get boutiqueLatestSalesOpen => 'Revoir la vente';

  @override
  String get boutiqueBeneficiariesColumnStudent => 'Élève';

  @override
  String get boutiqueBeneficiariesColumnArticles => 'Articles reçus';

  @override
  String get boutiqueBeneficiariesColumnLastPurchase => 'Dernier achat';

  @override
  String get boutiqueBeneficiariesColumnAmount => 'Montant';

  @override
  String get boutiqueSalesTitle => 'Ventes de la période';

  @override
  String boutiqueSalesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ventes',
      one: '$count vente',
      zero: 'Aucune vente',
    );
    return '$_temp0 — touchez-en une pour la revoir ou la réimprimer';
  }

  @override
  String get boutiqueSalesFilterLabel => 'Filtrer par';

  @override
  String get boutiqueSalesFilterSemantics => 'Critère de filtre des ventes';

  @override
  String get boutiqueSalesFilterFamily => 'Type d\'article';

  @override
  String get boutiqueSalesFilterClass => 'Classe';

  @override
  String get boutiqueSalesAllFamilies => 'Tous les types';

  @override
  String get boutiqueSalesAllClasses => 'Toutes les classes';

  @override
  String get boutiqueSalesColumnStudents => 'Élève(s)';

  @override
  String boutiqueSalesPayer(String name) {
    return 'Payeur : $name';
  }

  @override
  String get boutiqueSalesAnonymous => 'Vente anonyme';

  @override
  String get boutiqueSalesStudentUnknown => 'Élève introuvable';

  @override
  String get boutiqueSalesNoClass => 'Sans classe';

  @override
  String get boutiqueSalesReceiptPending => 'Reçu non émis';

  @override
  String boutiqueSalesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ventes',
      one: '$count vente',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueSalesUnit => 'ventes';

  @override
  String get boutiqueSalesEmptyTitle => 'Aucune vente';

  @override
  String get boutiqueSalesEmptyNone => 'Aucune vente sur cette période.';

  @override
  String boutiqueSalesEmptyFiltered(String filter) {
    return 'Aucune vente de la période pour « $filter ».';
  }

  @override
  String get boutiqueSalesReset => 'Retirer le filtre';

  @override
  String boutiqueSalesProvisionalNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ventes pas encore envoyées n\'apparaissent ni ici ni dans le PDF.',
      one: '$count vente pas encore envoyée n\'apparaît ni ici ni dans le PDF.',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueSalesReportDownload => 'Télécharger le PDF';

  @override
  String get boutiqueSalesReportTooltip =>
      'Toutes les ventes de la période, filtre compris, en PDF';

  @override
  String get boutiqueSalesReportPreparing => 'Préparation…';

  @override
  String get boutiqueSalesReportWaiting => 'Patientez…';

  @override
  String get boutiqueSalesReportTitle => 'Ventes de la boutique';

  @override
  String boutiqueSalesReportBusy(int seconds) {
    return 'Un rapport est déjà en préparation. Réessayez dans $seconds s.';
  }

  @override
  String get boutiqueSalesReportForbidden =>
      'Vous n\'avez pas accès aux ventes de la boutique.';

  @override
  String boutiqueSalesReportTooLarge(int lines, int cap) {
    return '$lines ventes, au-delà des $cap du rapport : resserrez la période ou ajoutez un filtre.';
  }

  @override
  String get boutiqueSalesReportFailed =>
      'Le rapport des ventes n\'a pas pu être préparé.';

  @override
  String get boutiqueLatestSalesNewSale => 'Nouvelle vente';

  @override
  String get boutiqueClearEyebrow => 'Boutique ▸ Panier';

  @override
  String get boutiqueClearTitle => 'Vider le panier ?';

  @override
  String get boutiqueClearMessage =>
      'Les lignes composées et l\'identité du payeur seront effacées. Rien n\'a encore été encaissé — il n\'y a donc rien à annuler côté argent.';

  @override
  String boutiqueClearLinesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '$count article',
    );
    return '$_temp0 au panier';
  }

  @override
  String boutiqueClearPayerSummary(String payer) {
    return 'Payeur saisi : $payer';
  }

  @override
  String get boutiqueClearCancel => 'Garder le panier';

  @override
  String get boutiqueClearConfirm => 'Vider';

  @override
  String get boutiqueSuccessEyebrow => 'Boutique ▸ Encaissement';

  @override
  String get boutiqueSaleDetailEyebrow => 'Boutique ▸ Vente';

  @override
  String get boutiqueSaleDetailTitle => 'Détail de la vente';

  @override
  String get boutiqueSaleDetailBack => 'Retour au tableau de bord';

  @override
  String get boutiqueSaleDetailPayer => 'Payeur';

  @override
  String get boutiqueSaleDetailPhone => 'Téléphone';

  @override
  String get boutiqueSaleDetailSoldAt => 'Encaissée le';

  @override
  String get boutiqueSaleDetailCollectedBy => 'Encaissé par';

  @override
  String get boutiqueSaleDetailCollectedByUnknown => 'Caissier non renseigné';

  @override
  String get boutiqueSaleDetailReceipt => 'Reçu';

  @override
  String get boutiqueSaleDetailLines => 'Articles vendus';

  @override
  String get boutiqueSaleDetailStudents => 'Élèves servis';

  @override
  String get boutiqueSaleDetailStudentUnknown =>
      'Élève introuvable sur cette tablette';

  @override
  String get boutiqueSaleDetailStudentNoClass => 'Classe inconnue';

  @override
  String boutiqueSaleDetailBeneficiary(String name) {
    return 'pour $name';
  }

  @override
  String boutiqueSaleDetailSizePrefix(String size) {
    return 'Taille $size';
  }

  @override
  String get boutiqueSaleDetailPrintTicket => 'Imprimer le ticket';

  @override
  String get boutiqueSaleDetailReprintTicket => 'Réimprimer le ticket';

  @override
  String boutiqueSaleDetailTicketPrintedAt(String date) {
    return 'Ticket imprimé le $date';
  }

  @override
  String get boutiqueSaleDetailTicketAwaitingNumber =>
      'Le ticket s\'imprimera dès que le reçu aura son numéro.';

  @override
  String get boutiqueSaleDetailTicketNeverPrinted =>
      'Ticket jamais imprimé depuis cette tablette.';

  @override
  String get boutiqueSaleDetailOpenReceipt => 'Ouvrir le reçu scellé';

  @override
  String get boutiqueSaleDetailReceiptPending =>
      'Le reçu sera scellé à la synchronisation : le ticket s\'imprime avec son numéro.';

  @override
  String get boutiqueSaleDetailClaimReceipt => 'Réclamer le reçu scellé';

  @override
  String get boutiqueSaleDetailClaimReceiptFailed =>
      'Le reçu n\'a pas pu être réclamé. Le ticket fait foi, et la réclamation peut être refaite sans risque.';

  @override
  String get boutiqueSaleDetailReceiptNumberMissing =>
      'Le reçu est scellé mais son numéro n\'a pas été communiqué : la référence ci-dessus reste provisoire. Réclamez-le pour obtenir le numéro définitif.';

  @override
  String get boutiqueSaleDetailReceiptTitle => 'Reçu de vente';

  @override
  String get boutiqueSaleDetailNotFoundTitle => 'Vente introuvable';

  @override
  String get boutiqueSaleDetailNotFound =>
      'Cette vente n\'est plus dans la base locale de cet établissement. Rien n\'est perdu côté serveur si elle y était déjà partie.';

  @override
  String get boutiqueSaleDetailPendingNotice =>
      'Cette vente n\'est pas encore partie au serveur. Elle partira à la prochaine synchronisation, sans intervention.';

  @override
  String get enrollmentDuplicateDialogEyebrow => 'Vérification';

  @override
  String get enrollmentDuplicateDialogTitle =>
      'Cet élève existe peut-être déjà';

  @override
  String get enrollmentDuplicateDialogMessage =>
      'Un élève portant les mêmes informations figure déjà dans nos données. Vérifiez qu\'il ne s\'agit pas du même enfant avant de poursuivre.';

  @override
  String enrollmentDuplicateIdentityLine(String name, String dateOfBirth) {
    return '$name · né(e) le $dateOfBirth';
  }

  @override
  String get enrollmentDuplicateSourceCurrentYear =>
      'Dossier de l\'année en cours';

  @override
  String get enrollmentDuplicateSourcePreviousYear =>
      'Élève de l\'an dernier — relève de la Réinscription';

  @override
  String enrollmentDuplicateOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'et $count autres élèves',
      one: 'et $count autre élève',
    );
    return '$_temp0';
  }

  @override
  String get enrollmentDuplicateFixAction => 'Corriger la saisie';

  @override
  String get enrollmentDuplicateContinueAction => 'Continuer quand même';

  @override
  String get enrollmentDashboardErrorNetworkTitle => 'Pas de connexion';

  @override
  String get enrollmentDashboardErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get enrollmentDashboardErrorForbiddenTitle => 'Accès refusé';

  @override
  String get enrollmentDashboardErrorServerTitle => 'Chargement impossible';

  @override
  String get enrollmentDashboardErrorRetry => 'Réessayer';

  @override
  String enrollmentDashboardErrorIncidentCode(String code) {
    return 'Code incident : $code';
  }

  @override
  String get enrollmentDashboardNetworkError =>
      'Vérifiez votre connexion internet, puis réessayez.';

  @override
  String get enrollmentDashboardNotFoundError =>
      'Aucune statistique n\'est disponible pour cette année scolaire.';

  @override
  String get enrollmentDashboardValidationError =>
      'La fenêtre demandée est invalide.';

  @override
  String get enrollmentDashboardUnauthorizedError =>
      'Vous n\'avez pas le droit de consulter le pilotage des inscriptions. Contactez votre administrateur.';

  @override
  String get enrollmentDashboardInvalidCredentialsError =>
      'Votre session a expiré. Reconnectez-vous pour continuer.';

  @override
  String get enrollmentDashboardServerError =>
      'Le serveur n\'a pas pu répondre. Réessayez dans un instant.';

  @override
  String get enrollmentDashboardStorageError =>
      'Les données locales n\'ont pas pu être lues.';

  @override
  String get enrollmentDashboardAuthError => 'L\'authentification a échoué.';

  @override
  String get enrollmentDashboardUnknownError =>
      'Une erreur inattendue est survenue.';

  @override
  String get enrollmentDashboardLevelTitle => 'Répartition par niveau';

  @override
  String enrollmentDashboardLevelSubtitle(String when) {
    return 'Où sont allés les élèves inscrits $when';
  }

  @override
  String enrollmentDashboardLevelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count niveaux concernés',
      one: '1 niveau concerné',
    );
    return '$_temp0';
  }

  @override
  String get enrollmentDashboardLevelToday => 'aujourd\'hui';

  @override
  String get enrollmentDashboardCycleTitle => 'Par cycle';

  @override
  String get recouvrementFeePickerLabel => 'Frais retenus';

  @override
  String get recouvrementFeePickerA11yLabel =>
      'Frais retenus — sélection multiple, au moins un';

  @override
  String recouvrementFeeChipLockedA11y(String fee) {
    return '$fee — seul frais retenu, ne peut pas être décoché';
  }

  @override
  String get recouvrementScopeLabel => 'Périmètre';

  @override
  String get recouvrementScopeAll => 'Tout l\'établissement';

  @override
  String get recouvrementExpectedLabel => 'Attendu sur ces frais';

  @override
  String get recouvrementExpectedMixedSubline =>
      'Deux devises — jamais additionnées';

  @override
  String get recouvrementCollectedLabel => 'Perçu à ce jour';

  @override
  String get recouvrementRemainingLabel => 'Reste à percevoir';

  @override
  String recouvrementSettledSubline(int count, int percent) {
    return '$count élèves ont tout soldé, soit $percent % de l\'effectif';
  }

  @override
  String get recouvrementNothingPaidLabel => 'N\'ont rien payé';

  @override
  String get recouvrementNothingPaidSubline => 'Cible de relance prioritaire';

  @override
  String get recouvrementPartialLabel => 'Paiement partiel';

  @override
  String get recouvrementPartialSubline => 'Un geste a déjà été fait';

  @override
  String get recouvrementNoAmountDash => '—';

  @override
  String recouvrementContextLine(int count) {
    return '$count élèves concernés · tous les indicateurs de cette page portent sur les frais cochés';
  }

  @override
  String recouvrementRateLine(String rate) {
    return 'taux du jour 1 \$ = $rate FC';
  }

  @override
  String get recouvrementRateMissing => 'aucun taux du jour n\'est posé';

  @override
  String get recouvrementFiguresA11yLabel => 'Chiffres clés du recouvrement';

  @override
  String get recouvrementRatesTitle => 'Taux de recouvrement par frais';

  @override
  String get recouvrementRatesSubtitleOne =>
      'Un seul frais retenu · le taux se lit dans sa devise';

  @override
  String recouvrementRatesSubtitleMany(int count) {
    return '$count frais retenus · chaque devise se lit séparément — longueur de la barre = poids du frais, remplissage = ce qui est perçu';
  }

  @override
  String recouvrementRatesGroupHeader(String paid, String expected, int rate) {
    return '$paid sur $expected · $rate % recouvrés';
  }

  @override
  String recouvrementRatesGroupHeaderNoExpectation(String paid) {
    return '$paid perçus · rien n\'était dû dans cette devise';
  }

  @override
  String recouvrementRateRemaining(String amount) {
    return 'reste $amount';
  }

  @override
  String recouvrementRateExpected(String amount) {
    return '$amount attendus';
  }

  @override
  String get recouvrementRateNoExpectation => 'aucun frais dû';

  @override
  String get recouvrementRatesA11yLabel =>
      'Taux de recouvrement par frais et par devise';

  @override
  String recouvrementRateBarA11y(String fee, int rate, String amount) {
    return '$fee : $rate % recouvrés, il reste $amount';
  }

  @override
  String recouvrementCurrencyGroupTitle(String currency) {
    return 'Frais en $currency';
  }

  @override
  String recouvrementUnbilledNote(int count) {
    return '$count inscrits ne portent aucun de ces frais';
  }

  @override
  String get recouvrementSimulationTitle => 'Simulation de renvoi';

  @override
  String get recouvrementSimulationSubtitle =>
      'Rien n\'est appliqué — appliquer un renvoi passe par les Inscriptions, dossier par dossier';

  @override
  String get recouvrementSimulationWho => 'On renvoie les élèves qui…';

  @override
  String get recouvrementCriterionNoPayment => 'N\'ont rien payé';

  @override
  String get recouvrementCriterionNotSettled => 'N\'ont pas tout soldé';

  @override
  String get recouvrementCriterionBelowThreshold => 'Ont payé moins que…';

  @override
  String get recouvrementThresholdLabel => 'Montant plancher';

  @override
  String recouvrementThresholdMixedWarning(String currency) {
    return 'Le plancher est comparé en équivalent $currency : la sélection mêle deux devises. C\'est un arbitrage, pas une mesure.';
  }

  @override
  String get recouvrementThresholdNoRate =>
      'Aucun taux du jour n\'est posé : la comparaison est impossible en sélection mixte.';

  @override
  String recouvrementCriticalLabel(int percent) {
    return 'Seuil de groupe ingérable : $percent % de l\'effectif';
  }

  @override
  String recouvrementCriticalA11y(int percent) {
    return '$percent % de l\'effectif';
  }

  @override
  String get recouvrementSimHeadcount => 'Effectif aujourd\'hui';

  @override
  String get recouvrementSimHeadcountSubline =>
      'élèves concernés par ces frais';

  @override
  String get recouvrementSimTargeted => 'Élèves visés';

  @override
  String get recouvrementSimRemaining => 'Effectif restant';

  @override
  String recouvrementSimRemainingSubline(int percent) {
    return '$percent % de l\'effectif conservé';
  }

  @override
  String get recouvrementSimCritical => 'Groupes ingérables';

  @override
  String get recouvrementSimTableGroup => 'Groupe';

  @override
  String get recouvrementSimTableHeadcount => 'Effectif';

  @override
  String get recouvrementSimTableLeaving => 'À renvoyer';

  @override
  String get recouvrementSimTableRemaining => 'Restants';

  @override
  String get recouvrementSimTableKept => 'Effectif conservé';

  @override
  String get recouvrementSimTableVerdict => 'Verdict';

  @override
  String get recouvrementVerdictManageable => 'Tenable';

  @override
  String get recouvrementVerdictFragile => 'Fragile';

  @override
  String get recouvrementVerdictCritical => 'Ingérable';

  @override
  String recouvrementSimFootNothingLost(String missing) {
    return 'Ces élèves n\'ont rien versé : le renvoi ne ferait perdre aucune recette, mais il abandonne définitivement $missing.';
  }

  @override
  String recouvrementSimFootWithLoss(String lost, String missing) {
    return 'Le renvoi rendrait sans objet $lost déjà encaissés, et abandonnerait $missing jamais versés.';
  }

  @override
  String get recouvrementSimA11yLabel =>
      'Simulation de renvoi — aucune écriture';

  @override
  String recouvrementSimRowA11y(String group, int kept, String verdict) {
    return '$group : $kept % de l\'effectif conservé, $verdict';
  }

  @override
  String get recouvrementRelanceListPreparing => 'Préparation de la liste…';

  @override
  String recouvrementRelanceListBusy(int seconds) {
    return 'Un document est déjà en préparation sur ce serveur — réessayez dans $seconds s';
  }

  @override
  String recouvrementRelanceListTooLarge(int lines, int cap) {
    return '$lines lignes pour un plafond de $cap : resserrez le périmètre ou le critère.';
  }

  @override
  String recouvrementRelanceListUnknownStudents(int count) {
    return '$count élèves de cette liste ne sont pas rattachés à cette école pour cette année.';
  }

  @override
  String get recouvrementRelanceListInconsistent =>
      'La liste n\'a pas pu être établie : certaines lignes se contredisent. Rafraîchissez l\'écran.';

  @override
  String get recouvrementRelanceListForbidden =>
      'Vous n\'avez pas le droit d\'éditer une liste nominative.';

  @override
  String get recouvrementRelanceListFailed =>
      'La liste n\'a pas pu être établie.';

  @override
  String recouvrementRelanceListA11y(String group) {
    return 'Éditer la liste nominative de $group';
  }

  @override
  String get recouvrementInsightWorstFeeTitle => 'Le frais le plus en retard';

  @override
  String recouvrementInsightWorstFeeBody(String fee, int rate, String amount) {
    return '$fee plafonne à $rate % de recouvrement : $amount manquent encore. C\'est le frais à contrôler groupe par groupe.';
  }

  @override
  String get recouvrementInsightControlAction => 'Contrôler les élèves';

  @override
  String get recouvrementInsightSpreadTitle => 'Écart entre groupes';

  @override
  String recouvrementInsightSpreadBody(
    int bestRate,
    String bestGroup,
    int worstRate,
    String worstGroup,
  ) {
    return 'L\'écart va de $bestRate % ($bestGroup) à $worstRate % ($worstGroup). Un écart de cette ampleur relève plus de la pratique de relance que de la capacité des familles.';
  }

  @override
  String get recouvrementInsightSimulationTitle => 'Ce que dit la simulation';

  @override
  String recouvrementInsightSimulationSafe(int remaining, int percent) {
    return 'La mesure resterait tenable partout : $remaining élèves resteraient, soit $percent % de l\'effectif conservé.';
  }

  @override
  String recouvrementInsightSimulationCritical(int count, int percent) {
    return 'Le renvoi ferait passer $count groupes sous $percent % de l\'effectif. Une relance échelonnée y coûte moins cher qu\'une classe vidée.';
  }

  @override
  String get recouvrementEmptyResultDescription =>
      'Personne ne porte ces frais dans ce périmètre : ils n\'ont pas encore été générés, ou ils ne s\'appliquent pas ici. Changez la sélection ou le cycle.';

  @override
  String get recouvrementRelanceListNotDeployed =>
      'Cette version du serveur ne sait pas encore établir de liste de relance. Le reste du tableau de bord fonctionne : il se lit sur l\'appareil.';

  @override
  String recouvrementCallListTitle(String group) {
    return 'Élèves visés — $group';
  }

  @override
  String recouvrementCallListSubtitle(int count, String criterion) {
    return '$count élèves · $criterion';
  }

  @override
  String get recouvrementCallListStudent => 'Élève';

  @override
  String get recouvrementCallListDue => 'Dû';

  @override
  String get recouvrementCallListPaid => 'Payé';

  @override
  String get recouvrementCallListRemaining => 'Reste';

  @override
  String recouvrementCallListUnnamed(String id) {
    return 'Élève $id';
  }

  @override
  String get recouvrementCallListUnnamedNote =>
      'Certains élèves ne figurent plus aux inscriptions : ils gardent leur dette, et le document les nommera depuis le référentiel.';

  @override
  String get recouvrementCallListEmit => 'Éditer la liste à signer';

  @override
  String get recouvrementCallListClose => 'Fermer';

  @override
  String get recouvrementCallListEmpty => 'Aucun élève visé dans ce groupe.';

  @override
  String get feeControlFeeLoading => 'Lecture de la grille…';

  @override
  String get feeControlFeesLabel => 'Frais contrôlés';

  @override
  String get feeControlFeesA11yLabel =>
      'Frais contrôlés — sélection multiple, au moins un';

  @override
  String get feeControlSituationLabel => 'Situation recherchée';

  @override
  String get feeControlSituationThreshold => 'A payé au moins…';

  @override
  String get feeControlSituationUpToDate => 'À jour';

  @override
  String get feeControlThresholdMixedWarning =>
      'Les frais retenus ne partagent pas la même devise : un montant plancher unique n\'aurait pas de sens. Ne gardez qu\'une devise.';

  @override
  String get feeControlColumnStudent => 'Élève';

  @override
  String feeControlResultTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
      zero: 'aucun élève',
    );
    return 'Résultat · $_temp0';
  }

  @override
  String get feeControlResultOrder => 'trié du moins avancé au plus avancé';

  @override
  String feeControlCriteriaThreshold(String amount) {
    return 'Plancher : $amount';
  }

  @override
  String get feeControlSelectPage => 'Sélectionner la page';

  @override
  String get feeControlDeselectPage => 'Désélectionner la page';

  @override
  String get feeControlMarkedBadge => 'à renvoyer';

  @override
  String get feeControlSummaryCollected => 'Encaissé sur ces frais';

  @override
  String feeControlSummaryCollectedOn(String expected) {
    return 'sur $expected dus';
  }

  @override
  String feeControlSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves sélectionnés',
      one: '1 élève sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get feeControlCallListAction => 'Liste d\'appel';

  @override
  String get feeControlMarkAction => 'Marquer à renvoyer';

  @override
  String get feeControlDeselectAction => 'Désélectionner';

  @override
  String feeControlMarkedTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves marqués « à renvoyer »',
      one: '1 élève marqué « à renvoyer »',
    );
    return '$_temp0';
  }

  @override
  String get feeControlMarkedNote =>
      'Ces marques sont enregistrées et partagées entre les postes. Une marque se lève seule dès que l\'élève est en ordre sous sa question ; une promesse de paiement la suspend jusqu\'à sa date. Rien n\'est notifié aux familles.';

  @override
  String get feeControlMarkedClear => 'Lever toutes les marques';

  @override
  String get feeControlMarkedCleared => 'Marques levées.';

  @override
  String feeControlMarkedDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves marqués « à renvoyer ».',
      one: '1 élève marqué « à renvoyer ».',
    );
    return '$_temp0';
  }

  @override
  String feeControlSheetDossier(String code) {
    return 'Dossier $code';
  }

  @override
  String feeControlSheetPaidOf(String paid, String expected, int percent) {
    return '$paid sur $expected · $percent %';
  }

  @override
  String feeControlSheetRemaining(String amount) {
    return 'reste $amount';
  }

  @override
  String get feeControlSheetNoExpectation =>
      'Aucun montant attendu sur ce frais';

  @override
  String get feeControlSheetMixedNote =>
      'Chaque frais se solde dans sa propre devise : les lignes ne s\'additionnent pas.';

  @override
  String get feeControlSheetOpenRecord => 'Ouvrir la fiche complète';

  @override
  String get feeControlSheetUnmark => 'Lever la marque';

  @override
  String feeControlSheetMarked(String name) {
    return '$name marqué « à renvoyer ».';
  }

  @override
  String feeControlSheetUnmarked(String name) {
    return 'Marque de $name levée.';
  }

  @override
  String get feeControlCallSheetTitle => 'Contrôle des frais scolaires';

  @override
  String feeControlCallSheetIssuedOn(String date) {
    return 'Établi le $date';
  }

  @override
  String feeControlCallSheetRate(String rate) {
    return 'Taux appliqué : $rate';
  }

  @override
  String get feeControlCallSheetNumber => 'N°';

  @override
  String get feeControlCallSheetSignature => 'Signature du parent';

  @override
  String get feeControlCallSheetVisaCollector => 'Visa du percepteur';

  @override
  String get feeControlCallSheetVisaDirection => 'Visa de la direction';

  @override
  String get feeControlCallSheetFailed =>
      'La feuille d\'appel n\'a pas pu être préparée.';

  @override
  String get feeControlEmptyWiden => 'Voir tous les élèves';

  @override
  String get feeControlEmptyBilling => 'Ouvrir les comptes élèves';

  @override
  String get menuExpenses => 'Dépenses';

  @override
  String get subMenuExpenseRegister => 'Frais de fonctionnement';

  @override
  String get subMenuExpenseQueue => 'Validations';

  @override
  String get accueilModuleExpenseDescription =>
      'Ce que l\'école décaisse : le registre des frais de fonctionnement et son tableau de bord.';

  @override
  String get expenseNewAction => 'Nouvelle dépense';

  @override
  String get expenseOpenRegister => 'Ouvrir le registre';

  @override
  String get expenseShowWholeMonth => 'Voir le mois entier';

  @override
  String get expenseResetFilters => 'Réinitialiser les filtres';

  @override
  String get expenseTypeUnknown => 'Type inconnu';

  @override
  String get expenseNoSupplier => '—';

  @override
  String get expenseNoValue => '—';

  @override
  String get expenseNumberPending => 'N° en attente';

  @override
  String get expenseStatusTitle => 'Statut';

  @override
  String get expenseStatusAll => 'Toutes';

  @override
  String get expenseStatusPending => 'En attente';

  @override
  String get expenseStatusApproved => 'Approuvée';

  @override
  String get expenseStatusPaid => 'Payée';

  @override
  String get expenseStatusRefused => 'Refusée';

  @override
  String get expenseStatusRetracted => 'Retirée';

  @override
  String get expenseSyncRejected => 'À corriger';

  @override
  String get expenseTypesTitle => 'Types de dépense';

  @override
  String get expenseTypesShowAll => 'tout afficher';

  @override
  String expenseTypeChipA11y(String type, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses',
      one: '1 dépense',
      zero: 'aucune dépense',
    );
    return '$type : $_temp0 sur la période';
  }

  @override
  String get expenseSearchLabel => 'Rechercher';

  @override
  String get expenseSearchPlaceholder =>
      'intitulé, fournisseur, n° de dépense…';

  @override
  String get expenseGranularityDay => 'Jour';

  @override
  String get expenseGranularityWeek => 'Semaine';

  @override
  String get expenseGranularityMonth => 'Mois';

  @override
  String get expenseGranularitySchoolYear => 'Année';

  @override
  String get expensePeriodGranularityA11y => 'Taille de la période';

  @override
  String get expensePeriodPrevious => 'Période précédente';

  @override
  String get expensePeriodNext => 'Période suivante';

  @override
  String get expensePeriodBackToCurrent => 'Revenir à la période en cours';

  @override
  String get expensePeriodToday => 'Aujourd\'hui';

  @override
  String get expensePeriodYesterday => 'Hier';

  @override
  String get expensePeriodDay => 'Journée';

  @override
  String get expensePeriodThisWeek => 'Cette semaine';

  @override
  String get expensePeriodLastWeek => 'Semaine dernière';

  @override
  String get expensePeriodWeek => 'Semaine';

  @override
  String get expensePeriodThisMonth => 'Ce mois-ci';

  @override
  String get expensePeriodLastMonth => 'Mois dernier';

  @override
  String get expensePeriodMonth => 'Mois';

  @override
  String get expensePeriodThisSchoolYear => 'Cette année scolaire';

  @override
  String get expensePeriodLastSchoolYear => 'Année scolaire précédente';

  @override
  String get expensePeriodSchoolYear => 'Année scolaire';

  @override
  String expensePeriodWeekRange(String from, String to) {
    return 'du $from au $to';
  }

  @override
  String expensePeriodSchoolYearRange(String start, String end) {
    return '$start-$end';
  }

  @override
  String expensePeriodDemonstrative(String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'day': 'cette journée',
      'week': 'cette semaine',
      'month': 'ce mois-ci',
      'other': 'cette année scolaire',
    });
    return '$_temp0';
  }

  @override
  String expensePreviousPeriod(String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'day': 'la veille',
      'week': 'la semaine précédente',
      'month': 'le mois précédent',
      'other': 'l\'année scolaire précédente',
    });
    return '$_temp0';
  }

  @override
  String expenseKpiApprovedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses accordées',
      one: '1 dépense accordée',
      zero: 'aucune dépense accordée',
    );
    return '$_temp0';
  }

  @override
  String get expenseKpiTotalSpent => 'Total dépensé';

  @override
  String get expenseKpiRemaining => 'Restant à payer';

  @override
  String get expenseKpiRecorded => 'Dépenses enregistrées';

  @override
  String expenseKpiAverage(String amount) {
    return 'soit $amount en moyenne';
  }

  @override
  String get expenseKpiMainType => 'Poste principal';

  @override
  String get expenseKpiMainTypeNone => 'aucune dépense';

  @override
  String expenseKpiMainTypeShare(String amount, int percent) {
    return '$amount · $percent % du total';
  }

  @override
  String expenseVariation(String variation, String previous) {
    return '$variation % vs $previous';
  }

  @override
  String expenseVariationElapsed(String variation, String previous) {
    return '$variation % vs $previous, à durée égale';
  }

  @override
  String expenseDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses',
      one: '1 dépense',
      zero: 'aucune dépense',
    );
    return '$_temp0';
  }

  @override
  String expenseUsdEquivalent(String amount) {
    return '≈ $amount';
  }

  @override
  String expenseUsdEquivalentOfDay(String amount) {
    return '≈ $amount au taux du jour';
  }

  @override
  String expenseShowMore(int count, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses',
      one: '1 dépense',
    );
    String _temp1 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining restantes',
      one: '1 restante',
    );
    return 'Afficher $_temp0 de plus ($_temp1)';
  }

  @override
  String expenseEmptyPeriodTitle(String period) {
    return 'Aucune dépense sur $period';
  }

  @override
  String expenseEmptyPeriodMessage(String detail) {
    return 'Rien n\'a été décaissé sur $detail. Enregistrez une dépense, ou changez de période.';
  }

  @override
  String get expenseEmptySearchTitle => 'Aucune dépense ne correspond';

  @override
  String expenseEmptySearchMessage(String detail) {
    return 'Les filtres actifs ne laissent rien passer sur $detail. Élargissez la recherche ou enregistrez la dépense manquante.';
  }

  @override
  String expenseDashboardEmptyMessage(String detail) {
    return 'Rien n\'a été décaissé sur $detail. Élargissez la période ou enregistrez la dépense manquante.';
  }

  @override
  String get expenseErrorStorageTitle => 'Registre illisible';

  @override
  String get expenseErrorStorage =>
      'Le registre des dépenses n\'a pas pu être lu sur cet appareil. Réessayez ; si le problème persiste, contactez l\'assistance.';

  @override
  String get expenseErrorNetworkTitle => 'Connexion impossible';

  @override
  String get expenseErrorNetwork =>
      'Le serveur n\'a pas pu être joint. Vérifiez la connexion, puis réessayez.';

  @override
  String get expenseErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get expenseErrorUnauthorized =>
      'Votre session a expiré. Reconnectez-vous pour consulter le registre.';

  @override
  String get expenseErrorForbiddenTitle => 'Accès refusé';

  @override
  String get expenseErrorForbidden =>
      'Le registre des dépenses n\'est pas ouvert à votre compte. Adressez-vous à l\'administrateur de l\'école.';

  @override
  String get expenseErrorRetry => 'Réessayer';

  @override
  String get expenseErrorReconnect => 'Se reconnecter';

  @override
  String expenseErrorIncidentCode(String code) {
    return 'Code incident : $code';
  }

  @override
  String get expenseActionDuplicate => 'Dupliquer';

  @override
  String get expenseActionEdit => 'Modifier';

  @override
  String get expenseActionDelete => 'Supprimer';

  @override
  String get expenseDialogClose => 'Fermer';

  @override
  String expenseToastCreated(String amount) {
    return 'Demande déposée · $amount — en attente de décision.';
  }

  @override
  String expenseToastUpdated(String name) {
    return 'Dépense $name modifiée.';
  }

  @override
  String expenseToastWithdrawn(String name) {
    return 'Dépense $name supprimée.';
  }

  @override
  String expenseToastRestored(String name) {
    return 'Dépense $name restaurée.';
  }

  @override
  String get expenseToastUndo => 'Annuler';

  @override
  String get expenseWriteFailed =>
      'La dépense n\'a pas pu être enregistrée sur cet appareil. Réessayez.';

  @override
  String get expenseFundingCash => 'Caisse principale';

  @override
  String get expenseFundingBank => 'Banque';

  @override
  String get expenseFundingMobileMoney => 'Mobile money';

  @override
  String get expenseRejectedUnknownType =>
      'le type de dépense n\'existe pas pour cette école';

  @override
  String get expenseRejectedDateInFuture =>
      'la date de la dépense est dans le futur';

  @override
  String get expenseRejectedPaidOnInFuture =>
      'la date de règlement est dans le futur';

  @override
  String get expenseRejectedForbidden =>
      'votre compte n\'a pas le droit d\'enregistrer cette dépense';

  @override
  String get expenseRejectedGeneric => 'la dépense n\'a pas été acceptée';

  @override
  String expenseDetailEyebrow(String number) {
    return 'Dépense $number';
  }

  @override
  String get expenseDetailEyebrowPending => 'Dépense · n° en attente';

  @override
  String get expenseDetailType => 'Type';

  @override
  String get expenseDetailSupplier => 'Fournisseur / bénéficiaire';

  @override
  String get expenseDetailFunding => 'Source de fonds';

  @override
  String get expenseDetailRecordedBy => 'Enregistrée par';

  @override
  String get expenseDetailDate => 'Date de la dépense';

  @override
  String get expenseDetailPaidOn => 'Payée le';

  @override
  String get expenseDetailNumber => 'Numéro';

  @override
  String get expenseDetailNumberPending => 'En attente de synchronisation';

  @override
  String get expenseDetailNoDescription => 'Aucune description enregistrée.';

  @override
  String expenseDetailRejected(String reason) {
    return 'Refusée par le serveur : $reason. Modifiez la dépense pour la corriger.';
  }

  @override
  String get expenseChainRequested => 'Demandée';

  @override
  String get expenseChainAwaiting => 'en attente';

  @override
  String get expenseChainNeverPaid => 'ne sera pas payée';

  @override
  String get expenseSituationDecide =>
      'À vous de décider : approuver ou refuser avec motif.';

  @override
  String get expenseSituationAwaitingDecision =>
      'En attente d\'une décision du validateur.';

  @override
  String expenseRefusalReasonBy(String decider) {
    return 'Motif du refus — $decider';
  }

  @override
  String get expenseGestureApprove => 'Approuver';

  @override
  String get expenseGestureRefuse => 'Refuser';

  @override
  String get expenseGesturePay => 'Marquer payée';

  @override
  String get expenseGestureRetract => 'Retirer';

  @override
  String get expenseGestureResubmit => 'Corriger et renvoyer';

  @override
  String get expenseGestureReopen => 'Annuler la décision';

  @override
  String get expenseGestureRemind => 'Relancer';

  @override
  String get expenseGestureComment => 'Envoyer';

  @override
  String get expenseRefusalTitle => 'Refuser la demande';

  @override
  String get expenseRefusalReasonLabel => 'Motif du refus (obligatoire)';

  @override
  String get expenseRefusalReasonHint =>
      'Dites au demandeur ce qui manque ou ce qui bloque — il pourra corriger et renvoyer.';

  @override
  String get expenseRefusalReasonMissing =>
      'Un refus sans motif laisse le demandeur sans issue.';

  @override
  String get expenseRefusalConfirm => 'Confirmer le refus';

  @override
  String get expenseRefusalSuggestionQuote =>
      'Devis manquant : joindre au moins deux offres avant de réengager la dépense.';

  @override
  String get expenseRefusalSuggestionAmount =>
      'Montant trop élevé pour ce poste ce mois-ci — à replanifier au trimestre suivant.';

  @override
  String get expenseRefusalSuggestionDuplicate =>
      'Dépense déjà couverte par une ligne enregistrée la semaine dernière.';

  @override
  String expenseToastApproved(String name) {
    return 'Demande $name approuvée.';
  }

  @override
  String expenseToastRefused(String name) {
    return 'Demande $name refusée.';
  }

  @override
  String expenseToastPaid(String name) {
    return 'Dépense $name marquée payée.';
  }

  @override
  String expenseToastRetracted(String name) {
    return 'Demande $name retirée.';
  }

  @override
  String expenseToastResubmitted(String name) {
    return 'Demande $name renvoyée en attente de décision.';
  }

  @override
  String expenseToastReopened(String name) {
    return 'Décision annulée : $name repart en attente.';
  }

  @override
  String expenseToastReminded(String name) {
    return 'Relance envoyée pour $name.';
  }

  @override
  String expenseToastCommented(String name) {
    return 'Message ajouté au fil de $name.';
  }

  @override
  String get expenseGestureVisa => 'Viser';

  @override
  String get expenseGestureFlag => 'Signaler';

  @override
  String get expenseGestureCancelDeclaration => 'Annuler la déclaration';

  @override
  String expenseToastVisaed(String name) {
    return '$name est visée.';
  }

  @override
  String expenseToastFlagged(String name) {
    return '$name est signalée.';
  }

  @override
  String expenseToastDeclarationCancelled(String name) {
    return 'La déclaration $name est annulée.';
  }

  @override
  String get expenseModeLabel => 'Cette dépense est';

  @override
  String get expenseModeSemantics => 'Mode de la dépense';

  @override
  String get expenseModeDeclaration => 'Déjà payée';

  @override
  String get expenseModeAuthorization => 'Pour autorisation';

  @override
  String get expenseModeDeclarationHint =>
      'L\'argent est déjà sorti : vous la déclarez avec la photo du bon, et le promoteur la visera ensuite. Pour demander l\'accord avant de payer, choisissez « Pour autorisation ».';

  @override
  String get expenseModeAuthorizationHint =>
      'Une demande, accordée avant d\'être payée. Si l\'argent est déjà sorti, choisissez « Déjà payée ».';

  @override
  String get expenseDisbursedNowNotice =>
      'Payée maintenant : l\'heure du décaissement est celle de l\'enregistrement. Elle ne se modifie pas.';

  @override
  String expenseDisbursedRedeclaredNotice(String date, String time) {
    return 'Payée le $date à $time : l\'heure du décaissement d\'origine est reprise.';
  }

  @override
  String get expenseVoucherLabel => 'Photo du bon';

  @override
  String get expenseVoucherAdd => 'Ajouter la photo du bon';

  @override
  String get expenseVoucherReplace => 'Remplacer la photo';

  @override
  String get expenseVoucherRequired =>
      'La photo du bon est obligatoire pour déclarer.';

  @override
  String expenseVoucherSize(int size) {
    return '$size Ko';
  }

  @override
  String get expenseVoucherCaptureTitle => 'Bon de sortie';

  @override
  String get expenseDeclarationNoteLabel => 'Accord reçu';

  @override
  String get expenseDeclarationNotePlaceholder =>
      'Accord du promoteur par WhatsApp, de vive voix…';

  @override
  String get expenseFormDeclareTitle => 'Déclarer une dépense';

  @override
  String get expenseFormDeclareSubtitle =>
      'Une dépense déjà payée, que le promoteur visera.';

  @override
  String get expenseFormDeclareSubmit => 'Déclarer';

  @override
  String expenseToastDeclared(String amount) {
    return 'Dépense déclarée : $amount.';
  }

  @override
  String get expenseDeclareFailed =>
      'La déclaration n\'a pas pu être enregistrée sur cet appareil.';

  @override
  String expenseDeclaredAfterDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Déclarée $days jours après le décaissement',
      one: 'Déclarée 1 jour après le décaissement',
    );
    return '$_temp0';
  }

  @override
  String get expenseFlagTitle => 'Signaler cette déclaration';

  @override
  String get expenseFlagDialogHint =>
      'La dépense reste payée et comptée en caisse. Le motif s\'affiche sur la fiche, pour la caissière.';

  @override
  String get expenseFlagReasonLabel => 'Motif du signalement';

  @override
  String get expenseFlagReasonHint => 'Ce qui ne va pas, pour la caissière';

  @override
  String get expenseFlagReasonMissing =>
      'Le motif est obligatoire pour signaler.';

  @override
  String get expenseFlagConfirm => 'Signaler';

  @override
  String get expenseFlagSuggestionQuote => 'Montant supérieur au devis';

  @override
  String get expenseFlagSuggestionVoucher => 'Bon illisible ou incomplet';

  @override
  String get expenseFlagSuggestionApproval =>
      'Aucun accord donné pour cette dépense';

  @override
  String get expenseVisaPending => 'À viser';

  @override
  String get expenseVisaVisaed => 'Visée';

  @override
  String get expenseVisaFlagged => 'Signalée';

  @override
  String get expenseVisaFilterTitle => 'Visa';

  @override
  String get expenseVisaFilterAll => 'Toutes';

  @override
  String get expenseStatusCancelled => 'Annulée';

  @override
  String get expenseSyncToRegularize => 'À régulariser';

  @override
  String get expenseVoucherMissingTitle => 'Pas de photo du bon';

  @override
  String get expenseVoucherMissing =>
      'Le serveur n\'a pas de photo pour cette déclaration.';

  @override
  String get expenseVoucherPdf => 'Bon en PDF';

  @override
  String get expenseVisaNeedsVoucher =>
      'La photo du bon doit avoir été chargée sur cette tablette avant de viser.';

  @override
  String expenseFlaggedNote(String reason) {
    return 'Signalée : $reason';
  }

  @override
  String get expenseToRegularizeNote =>
      'Le serveur a refusé cette déclaration : l\'argent est sorti, mais il n\'est pas enregistré. Redéclarez-la.';

  @override
  String get expenseCancelBlockedNote =>
      'La journée de caisse est close : cette sortie ne s\'annule plus ici, elle se corrige par un ajustement de caisse.';

  @override
  String get expenseActionRedeclare => 'Redéclarer';

  @override
  String get expenseQueueTabRequests => 'Demandes';

  @override
  String get expenseQueueTabVisa => 'À viser';

  @override
  String expenseQueueTabVisaCount(int count) {
    return 'À viser · $count';
  }

  @override
  String get expenseQueueVisaEmptyTitle => 'Rien à viser';

  @override
  String get expenseQueueVisaEmpty => 'Toutes les déclarations sont visées.';

  @override
  String get expenseGestureRefused =>
      'Ce geste n\'est plus possible sur cette demande : son état a changé.';

  @override
  String get expenseThreadComposerLabel => 'Ajouter un commentaire';

  @override
  String get expenseThreadComposerHint =>
      'Une précision, une question au demandeur, une consigne de paiement…';

  @override
  String get expenseThreadPending => 'en attente d\'envoi';

  @override
  String get expenseThreadSendFailed =>
      'Le message n\'a pas pu être écrit sur cet appareil. Réessayez.';

  @override
  String get expenseQueueTitle => 'Validations des demandes';

  @override
  String get expenseQueueSubtitle =>
      'La file des demandes en attente, de la plus ancienne à la plus récente.';

  @override
  String get expenseQueueWaitingToday => 'aujourd\'hui';

  @override
  String expenseQueueWaitingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'depuis $count jours',
      one: 'depuis 1 jour',
    );
    return '$_temp0';
  }

  @override
  String expenseQueueReminderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count relances',
      one: '1 relance',
    );
    return '$_temp0';
  }

  @override
  String expenseQueueDepositedOn(String date) {
    return 'Déposée le $date';
  }

  @override
  String get expenseQueueYou => 'vous';

  @override
  String expenseQueueMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count msg',
      one: '1 msg',
    );
    return '$_temp0';
  }

  @override
  String get expenseQueueSelectAll => 'Tout sélectionner';

  @override
  String get expenseQueueSortTitle => 'Trier par';

  @override
  String get expenseQueueSortAge => 'Ancienneté';

  @override
  String get expenseQueueSortAmount => 'Montant';

  @override
  String get expenseQueueSortRequester => 'Demandeur';

  @override
  String get expenseQueueOrderNote =>
      'Le retard se voit en premier : la file s\'ouvre sur la demande qui attend depuis le plus longtemps.';

  @override
  String get expenseQueueReadOnlyNote =>
      'Vous voyez la file mais ne décidez pas. Sur vos propres demandes, vous pouvez encore corriger, retirer ou relancer.';

  @override
  String get expenseQueueStatPending => 'En attente de décision';

  @override
  String expenseQueueStatPendingSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes — rien n\'est engagé tant que rien n\'est décidé',
      one: '1 demande — rien n\'est engagé tant que rien n\'est décidé',
      zero: 'aucune demande',
    );
    return '$_temp0';
  }

  @override
  String get expenseQueueStatOverdue => 'Attendent depuis 5 jours ou plus';

  @override
  String expenseQueueStatOverdueSub(int days) {
    return 'la plus ancienne attend depuis $days jours';
  }

  @override
  String get expenseQueueStatNoOverdue => 'aucun retard';

  @override
  String get expenseQueueStatReminded => 'Demandes relancées';

  @override
  String get expenseQueueStatRemindedSub => 'le demandeur attend une réponse';

  @override
  String get expenseQueueStatNoReminder => 'aucune relance';

  @override
  String get expenseQueueStatApproved => 'Approuvées, à payer';

  @override
  String expenseQueueStatApprovedSub(String amount) {
    return '$amount déjà accordés';
  }

  @override
  String get expenseQueueEmptyTitle => 'La file est vide';

  @override
  String get expenseQueueEmptyMessage =>
      'Aucune demande n\'attend de décision : tout ce qui a été déposé a été tranché.';

  @override
  String expenseQueueEmptyWithApproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses approuvées restent',
      one: '1 dépense approuvée reste',
    );
    return 'Aucune demande n\'attend de décision. $_temp0 à payer.';
  }

  @override
  String get expenseQueueOpenRequest => 'Ouvrir la demande';

  @override
  String get expenseQueueOpenRegister => 'Ouvrir le registre';

  @override
  String expenseQueueSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes sélectionnées',
      one: '1 demande sélectionnée',
    );
    return '$_temp0';
  }

  @override
  String get expenseQueueDeselect => 'Désélectionner';

  @override
  String get expenseQueueApproveBatch => 'Approuver en lot';

  @override
  String get expenseQueueRefuseBatch => 'Refuser en lot';

  @override
  String expenseQueueBatchReasonLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Motif commun du refus — $count demandes',
      one: 'Motif du refus — 1 demande',
    );
    return '$_temp0';
  }

  @override
  String get expenseQueueBatchReasonHint =>
      'Le même motif sera inscrit dans chaque fil, avec votre nom et la date.';

  @override
  String expenseQueueBatchConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confirmer le refus de $count demandes',
      one: 'Confirmer le refus',
    );
    return '$_temp0';
  }

  @override
  String expenseQueueBatchDone(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count demandes traitées',
      one: '1 demande traitée',
    );
    return '$_temp0 · $amount';
  }

  @override
  String expenseQueueBatchPartial(int done, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done demandes traitées',
      one: '1 demande traitée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed n\'ont pas pu l\'être',
      one: '1 n\'a pas pu l\'être',
    );
    return '$_temp0 — $_temp1.';
  }

  @override
  String get expenseQueueBatchNone =>
      'Aucune demande n\'a pu être traitée : leur état a changé.';

  @override
  String get expenseQueueApprovedTitle => 'Approuvées, en attente de paiement';

  @override
  String expenseQueueApprovedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses accordées',
      one: '1 dépense accordée',
    );
    return '$_temp0 — le paiement se constate ici ou depuis la fiche.';
  }

  @override
  String expenseQueueApprovedOn(String date, String name) {
    return 'approuvée le $date par $name';
  }

  @override
  String get expenseQueueApprovedUndated =>
      'approuvée — décideur non encore connu de ce poste';

  @override
  String expenseQueueSeeAllApproved(int count) {
    return 'Voir les $count dépenses approuvées dans le registre';
  }

  @override
  String get expenseRejectedAlreadyDecided => 'un collègue avait déjà tranché';

  @override
  String get expenseRejectedSelfApproval =>
      'on n\'approuve pas sa propre demande';

  @override
  String get expenseRejectedNotOwner => 'ce geste est réservé au demandeur';

  @override
  String get expenseRejectedReasonRequired => 'un refus exige son motif';

  @override
  String get expenseRejectedOutOfOrder =>
      'un geste antérieur n\'est pas encore parti';

  @override
  String get expenseRejectedStaffAdvanceForbidden =>
      'une avance au personnel demande l\'accès à la paie';

  @override
  String get expenseRejectedStaffAdvanceDetails =>
      'il manque l\'agent de l\'avance ou le mois de sa première retenue';

  @override
  String get expenseRejectedStaffAdvanceInvalid =>
      'avance invalide : échéances ou mois de première retenue';

  @override
  String get expenseRejectedStaffAdvanceLocked =>
      'une avance accordée ou payée ne se modifie plus';

  @override
  String get expenseRejectedStaffAdvancePaid =>
      'une avance payée ne se retire ni ne se supprime';

  @override
  String get expenseRejectedAdvanceMonthLocked =>
      'la paie de la première retenue est déjà fermée : payez de nouveau sur un mois suivant';

  @override
  String get expenseRejectedAdvanceDeducted =>
      'une retenue de cette avance est déjà figée';

  @override
  String get expenseRejectedAdvanceSignature =>
      'la reconnaissance de dette signée est requise pour une avance en espèces';

  @override
  String get expenseRejectedAdvanceProof =>
      'mois de première retenue passé, ou référence de paiement trop courte';

  @override
  String get expenseRejectedAdvanceCurrency =>
      'la devise de l\'avance n\'est pas celle du contrat de l\'agent';

  @override
  String get expenseRejectedAdvanceNoContract =>
      'l\'agent n\'a pas de contrat qui le paie';

  @override
  String expenseDetailGestureRejected(String reason) {
    return 'Geste refusé par le serveur : $reason. La demande est restée telle qu\'elle était.';
  }

  @override
  String get expenseThreadRejected => 'non envoyé';

  @override
  String get expenseThreadTitle => 'Fil de la demande';

  @override
  String expenseThreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
      zero: 'aucun message',
    );
    return '$_temp0';
  }

  @override
  String get expenseThreadEmpty =>
      'Aucun message pour l\'instant — chaque décision s\'inscrira ici.';

  @override
  String get expenseThreadUnreadable =>
      'Le fil n\'a pas pu être lu sur ce poste.';

  @override
  String get expenseActDeposit => 'Demande déposée';

  @override
  String get expenseActReminder => 'Relance';

  @override
  String get expenseActApproval => 'Approbation';

  @override
  String get expenseActRefusal => 'Refus';

  @override
  String get expenseActPayment => 'Paiement constaté';

  @override
  String get expenseActRetraction => 'Demande retirée';

  @override
  String get expenseActReopening => 'Décision annulée';

  @override
  String get expenseActCorrection => 'Demande corrigée et renvoyée';

  @override
  String get expenseActEdit => 'Demande modifiée';

  @override
  String get expenseActDeclaration => 'Dépense déclarée';

  @override
  String get expenseActVisa => 'Visa';

  @override
  String get expenseActFlag => 'Signalement';

  @override
  String get expenseFormCreateTitle =>
      'Enregistrer une dépense de fonctionnement';

  @override
  String get expenseFormCreateSubtitle =>
      'Ce que l\'école a décaissé : un intitulé, un type, un montant, un statut.';

  @override
  String get expenseFormEditEyebrow => 'Modifier la dépense';

  @override
  String expenseFormEditSubtitle(String number) {
    return 'Dépense $number';
  }

  @override
  String get expenseFormTitle => 'Intitulé de la dépense';

  @override
  String get expenseFormTitlePlaceholder => 'ex. Facture SNEL — août';

  @override
  String get expenseFormTitleRequired =>
      'Un intitulé est nécessaire pour retrouver la dépense.';

  @override
  String get expenseFormDescription => 'Description (facultative)';

  @override
  String get expenseFormDescriptionPlaceholder =>
      'Précisions utiles au contrôle : période couverte, bénéficiaire, référence de facture…';

  @override
  String get expenseFormType => 'Type';

  @override
  String get expenseFormDate => 'Date de la dépense';

  @override
  String get expenseFormAmount => 'Montant';

  @override
  String get expenseFormAmountPlaceholderCdf => 'ex. 250 000';

  @override
  String get expenseFormAmountPlaceholderUsd => 'ex. 120';

  @override
  String get expenseFormAmountRequired =>
      'Indiquez le montant réellement décaissé.';

  @override
  String get expenseFormCurrency => 'Devise d\'engagement';

  @override
  String expenseFormUsdHint(String amount, String rate) {
    return '≈ $amount au taux du jour ($rate pour 1 \$) — le montant enregistré reste en francs.';
  }

  @override
  String get expenseFormFunding => 'Source de fonds';

  @override
  String get expenseFormFundingNote =>
      'La source de fonds est enregistrée pour la traçabilité, mais elle ne débite pas encore le solde de caisse du module Finances.';

  @override
  String get expenseFormSupplier => 'Fournisseur / bénéficiaire (facultatif)';

  @override
  String get expenseFormSupplierPlaceholder => 'ex. SNEL, Librairie Papyrus…';

  @override
  String get expenseFormNoTypes =>
      'Les types de dépense ne sont pas encore descendus sur cet appareil. Synchronisez, puis réessayez.';

  @override
  String expenseAdvancePayTitle(String amount) {
    return 'Décaisser l\'avance · $amount';
  }

  @override
  String expenseAdvancePayApprovedBy(String name) {
    return 'Accordée par $name';
  }

  @override
  String expenseAdvancePayMode(String mode) {
    return 'Mode : $mode';
  }

  @override
  String get expenseAdvancePayAcknowledged =>
      'L\'agent a signé la reconnaissance de dette';

  @override
  String get expenseAdvancePayReference =>
      'Référence de l\'opération (6 caractères au moins)';

  @override
  String get expenseAdvancePayFirstMonth => 'Première retenue sur la paie de';

  @override
  String expenseAdvancePayConfirm(String amount) {
    return 'Décaisser $amount';
  }

  @override
  String get expenseFormCancel => 'Annuler';

  @override
  String get expenseFormSaveCreate => 'Enregistrer la dépense';

  @override
  String get expenseFormSaveEdit => 'Enregistrer les modifications';

  @override
  String get expenseEvolutionTitle => 'Évolution des dépenses';

  @override
  String expenseEvolutionByMonth(String detail) {
    return 'Mois par mois, sur l\'année scolaire $detail';
  }

  @override
  String expenseEvolutionByDayOf(String detail) {
    return 'Jour par jour, sur $detail';
  }

  @override
  String expenseEvolutionByDay(String detail) {
    return 'Jour par jour, $detail';
  }

  @override
  String expenseEvolutionLastSevenDays(String detail) {
    return 'Les sept jours jusqu\'au $detail';
  }

  @override
  String get expenseEvolutionNoRate =>
      'Aucun taux du jour n\'est publié : des montants en francs et en dollars ne s\'additionnent pas, l\'évolution n\'est donc pas tracée. Les totaux par devise restent dans les chiffres clés.';

  @override
  String expenseEvolutionNoteRate(String rate) {
    return 'Chaque barre additionne les décaissements de la période, lus en dollars au taux du jour ($rate pour 1 \$). Les montants enregistrés, eux, restent dans leur devise d\'engagement.';
  }

  @override
  String expenseEvolutionA11y(String detail) {
    return 'Évolution des dépenses, $detail';
  }

  @override
  String expenseMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'janv.',
      '2': 'févr.',
      '3': 'mars',
      '4': 'avr.',
      '5': 'mai',
      '6': 'juin',
      '7': 'juil.',
      '8': 'août',
      '9': 'sept.',
      '10': 'oct.',
      '11': 'nov.',
      'other': 'déc.',
    });
    return '$_temp0';
  }

  @override
  String expenseWeekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'lun.',
      '2': 'mar.',
      '3': 'mer.',
      '4': 'jeu.',
      '5': 'ven.',
      '6': 'sam.',
      'other': 'dim.',
    });
    return '$_temp0';
  }

  @override
  String get expenseBreakdownTitle => 'Répartition par type';

  @override
  String get expenseBreakdownSubtitle =>
      'Part de chaque poste dans le total décaissé';

  @override
  String get expenseTopTypesTitle => 'Les 5 postes les plus coûteux';

  @override
  String get expenseTopTypesSubtitle =>
      'Touchez un poste pour l\'ouvrir dans le registre';

  @override
  String expenseTopTypeA11y(String type) {
    return 'Ouvrir $type dans le registre';
  }

  @override
  String get expenseSharesByCountNote =>
      'Sans taux du jour publié, les postes se comparent par nombre de dépenses : des francs et des dollars ne s\'additionnent pas.';

  @override
  String expensePercent(int percent) {
    return '$percent %';
  }

  @override
  String get expenseInsightWhereTitle => 'Où part l\'argent';

  @override
  String expenseInsightWhereBody(String types, int percent) {
    return 'Les trois premiers postes ($types) pèsent $percent % du total. C\'est là que se joue toute négociation de coût.';
  }

  @override
  String expenseInsightWhereByCount(String types) {
    return 'Les postes les plus fréquents : $types. Sans taux publié, leur poids en argent ne se compare pas d\'une devise à l\'autre.';
  }

  @override
  String expenseInsightWhereNone(String period) {
    return 'Aucun poste n\'a encore été mouvementé sur $period.';
  }

  @override
  String get expenseInsightRemainingTitle => 'Ce qui reste à régler';

  @override
  String expenseInsightUnpaidBody(int count, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses attendent encore paiement',
      one: '1 dépense attend encore paiement',
    );
    return '$_temp0, pour $amount. La plus ancienne date du $date.';
  }

  @override
  String expenseInsightAllPaid(String period) {
    return 'Tout ce qui a été engagé sur $period a été payé. Aucun arriéré fournisseur.';
  }

  @override
  String get expenseInsightCurrencyTitle => 'Lecture bi-devise';

  @override
  String expenseInsightCurrencyBody(
    String francs,
    String dollars,
    String rate,
  ) {
    return '$francs ont été décaissés en francs et $dollars en dollars. Le total affiché est une lecture en dollars au taux du jour ($rate pour 1 \$), pas une conversion comptable.';
  }

  @override
  String get expenseInsightNoRateBody =>
      'Aucun taux du jour n\'est publié : chaque montant reste dans sa devise et les totaux ne s\'additionnent pas. Le taux se publie en Configuration.';

  @override
  String expenseJoin(String first, String second) {
    return '$first · $second';
  }

  @override
  String expenseReadingWithPair(String reading, String pair) {
    return '$reading ($pair)';
  }

  @override
  String expenseRateNote(String rate) {
    return 'Montants lus en dollars au taux du jour : $rate pour 1 \$. Une lecture, pas une conversion comptable — chaque dépense reste dans sa devise.';
  }

  @override
  String get paymentCorrectionEntryTitle => 'Une erreur sur ce versement ?';

  @override
  String get paymentCorrectionEntryHint =>
      'Un versement n\'est jamais modifié ni supprimé : il est annulé, et un nouveau prend sa place. Fonctionne hors ligne.';

  @override
  String get paymentCorrectionCancelAction => 'Annuler le versement';

  @override
  String get paymentCorrectionCorrectAction => 'Corriger';

  @override
  String get paymentCorrectionReasonLabel => 'Motif';

  @override
  String get paymentCorrectionReasonRefunded => 'Argent rendu au payeur';

  @override
  String get paymentCorrectionReasonDuplicate => 'Double saisie';

  @override
  String get paymentCorrectionReasonWrongDevice => 'Mauvaise tablette';

  @override
  String get paymentCorrectionReasonWrongAmount => 'Mauvais montant';

  @override
  String get paymentCorrectionReasonWrongAllocation => 'Mauvaises tranches';

  @override
  String get paymentCorrectionReasonWrongStudent => 'Mauvais élève';

  @override
  String get paymentCorrectionReasonOther => 'Autre';

  @override
  String get paymentCorrectionDetailLabel => 'Précisions (facultatif)';

  @override
  String get paymentCorrectionDetailRequiredLabel => 'Précisez le motif';

  @override
  String get paymentCorrectionCashMovedLabel =>
      'De l\'argent a réellement changé de main';

  @override
  String get paymentCorrectionCashMovedHint =>
      'À cocher seulement si de l\'argent a été rendu ou reçu. Une faute de frappe ne déplace pas d\'argent.';

  @override
  String get paymentCorrectionCancelTitle => 'Annuler un versement';

  @override
  String get paymentCorrectionCancelIntro =>
      'À utiliser quand le versement n\'aurait pas dû exister. S\'il existe mais qu\'il est faux, utilisez plutôt Corriger.';

  @override
  String get paymentCorrectionCancelConsequence =>
      'Le versement sort des soldes et ses tranches sont rouvertes. Il reste visible dans la liste, barré.';

  @override
  String get paymentCorrectionBack => 'Retour';

  @override
  String get paymentCorrectionSavedOnTablet =>
      'Enregistré sur la tablette. Le geste partira seul à la prochaine synchronisation.';

  @override
  String get paymentCorrectionCancelledDone => 'Versement annulé';

  @override
  String get paymentCorrectionCorrectedDone => 'Versement corrigé';

  @override
  String paymentCorrectionFailed(String reason) {
    return 'La correction n\'a pas été enregistrée : $reason';
  }

  @override
  String get paymentCorrectionCorrectEyebrow => 'Corriger un versement';

  @override
  String get paymentCorrectionOriginLabel =>
      'Versement d\'origine · sera annulé';

  @override
  String get paymentCorrectionSubmit => 'Annuler et remplacer';

  @override
  String paymentCorrectionConfirmTitle(String amount) {
    return 'Remplacer par $amount ?';
  }

  @override
  String get paymentCorrectionConfirmNotice =>
      'Le versement d\'origine sera annulé, et celui-ci le remplacera.';

  @override
  String paymentCorrectionGap(String amount) {
    return 'Écart avec l\'origine : $amount';
  }

  @override
  String get paymentCorrectionNoChange =>
      'Modifiez au moins un élément. Sinon, c\'est Annuler le bon geste.';

  @override
  String get paymentCorrectionLoadFailed =>
      'Ce versement ne peut pas être corrigé depuis cette tablette.';

  @override
  String get paymentCorrectionPendingBadge => 'Annulé · à synchroniser';

  @override
  String get paymentCorrectionLocalBadge => 'Annulé sur la tablette';

  @override
  String get paymentCorrectionRejectedBadge => 'Correction refusée';

  @override
  String get paymentCorrectionReplacementBadge => 'Remplace un versement';

  @override
  String paymentCorrectionPendingNotice(String reason) {
    return 'Annulation en attente de synchronisation. Motif : $reason';
  }

  @override
  String paymentCorrectionLocalNotice(String reason) {
    return 'Annulé sur cette tablette. Motif : $reason';
  }

  @override
  String paymentCorrectionRejectedNotice(String code) {
    return 'La correction a été refusée ($code). Le versement compte de nouveau.';
  }

  @override
  String get paymentCorrectionAlreadyCorrectedNotice =>
      'Ce versement a déjà été corrigé depuis un autre poste. Le remplaçant saisi ici a été retiré : si son ticket a été remis, il n\'a plus de valeur.';

  @override
  String get paymentCorrectionReplacementNotice =>
      'Ce versement annule et remplace un versement corrigé.';

  @override
  String paymentServerCancelledNotice(String date) {
    return 'Versement annulé le $date.';
  }

  @override
  String paymentServerCancelledByNotice(String date, String name) {
    return 'Versement annulé le $date par $name.';
  }

  @override
  String paymentCancellationMotive(String motive) {
    return 'Motif : $motive';
  }

  @override
  String get paymentCorrectionStudentLabel => 'Élève';

  @override
  String get paymentCorrectionChangeStudent => 'Changer';

  @override
  String get paymentCorrectionRestoreStudent => 'Rétablir';

  @override
  String get paymentCorrectionStudentSearchLabel =>
      'Rechercher un élève : nom, post-nom ou prénom';

  @override
  String get paymentCorrectionStudentNoResult =>
      'Aucun élève ne correspond. Vérifiez l\'orthographe.';

  @override
  String paymentCorrectionMovedFrom(String name) {
    return 'Le versement sera déplacé depuis $name.';
  }

  @override
  String paymentCorrectionTargetSettled(String name) {
    return 'Tous les frais de $name sont soldés. Choisissez un autre élève, ou utilisez Annuler.';
  }

  @override
  String get paymentCorrectionTargetLoadFailed =>
      'Les frais de cet élève n\'ont pas pu être lus.';

  @override
  String get facturationPaymentPrintTicketPrimary => 'Imprimer le ticket';

  @override
  String get documentCaptureScan => 'Numériser';

  @override
  String get documentCaptureScanHint => 'Photographier la pièce avec la caméra';

  @override
  String get documentCaptureImportImage => 'Importer une photo';

  @override
  String get documentCaptureImportImageHint =>
      'Choisir une image déjà sur la tablette';

  @override
  String get documentCaptureImportPdf => 'Importer un PDF';

  @override
  String get documentCaptureImportPdfHint =>
      'Choisir un PDF déjà sur la tablette';

  @override
  String documentCaptureLimits(int maxMegabytes) {
    return 'JPEG, PNG ou PDF · $maxMegabytes Mo au plus';
  }

  @override
  String get documentCaptureCameraUnavailable =>
      'La caméra n\'est pas disponible sur cette tablette. Importez un fichier à la place.';

  @override
  String documentCaptureTooLarge(int maxMegabytes) {
    return 'Ce fichier dépasse $maxMegabytes Mo. Choisissez-en un plus léger.';
  }

  @override
  String get documentCaptureUnsupported =>
      'Seuls les fichiers JPEG, PNG et PDF sont acceptés.';

  @override
  String get documentCaptureReadError =>
      'Le fichier n\'a pas pu être lu. Réessayez.';

  @override
  String get staffFileTitle => 'Fichier du personnel';

  @override
  String get staffFileSubtitle =>
      'Tous les agents de l\'école : enseignants, administratifs et personnel d\'appui.';

  @override
  String get staffSearchLabel => 'Rechercher';

  @override
  String get staffSearchPlaceholder =>
      'Nom, post-nom, prénom, matricule ou fonction';

  @override
  String get staffCategoryLabel => 'Catégorie';

  @override
  String get staffCategoryAll => 'Toutes catégories';

  @override
  String get staffCategoryTeacher => 'Enseignant';

  @override
  String get staffCategoryAdministrative => 'Administratif';

  @override
  String get staffCategorySupport => 'Appui';

  @override
  String get collectionViewLabel => 'Affichage';

  @override
  String get collectionViewGrid => 'Cartes';

  @override
  String get collectionViewList => 'Liste';

  @override
  String get staffContractLabel => 'Contrat';

  @override
  String get staffContractPermanent => 'Permanent';

  @override
  String get staffContractVacataire => 'Vacataire';

  @override
  String get staffContractConventionne => 'Conventionné';

  @override
  String get staffContractNone => 'Contrat à poser';

  @override
  String get staffDossierComplete => 'Dossier complet';

  @override
  String staffDossierProgress(int done, int total) {
    return '$done/$total pièces';
  }

  @override
  String get staffNumberPending => 'Matricule en attente';

  @override
  String get recordSyncSynced => 'Synchronisé';

  @override
  String get recordSyncPending => 'Sur la tablette';

  @override
  String get recordSyncFailed => 'Échec d\'envoi';

  @override
  String get staffTableAgent => 'Agent';

  @override
  String get staffTableJob => 'Fonction';

  @override
  String get staffTableDossier => 'Dossier';

  @override
  String get staffTableSync => 'Synchro';

  @override
  String get staffEmptyFileTitle => 'Aucun agent dans le fichier';

  @override
  String get staffEmptyFileMessage =>
      'Les agents apparaîtront ici dès qu\'ils seront enregistrés.';

  @override
  String get staffEmptySearchTitle => 'Aucun agent trouvé';

  @override
  String get staffEmptySearchMessage =>
      'Aucun agent ne correspond à ces critères.';

  @override
  String get staffResetFilters => 'Réinitialiser les filtres';

  @override
  String get staffErrorNetworkTitle => 'Pas de connexion';

  @override
  String get staffErrorNetwork =>
      'Le réseau manque. Réessayez une fois la connexion revenue.';

  @override
  String get staffErrorStorageTitle => 'Lecture impossible';

  @override
  String get staffErrorStorage =>
      'Le fichier du personnel n\'a pas pu être lu sur cette tablette. Réessayez ; si le problème persiste, contactez le support.';

  @override
  String get staffErrorForbiddenTitle => 'Accès refusé';

  @override
  String get staffErrorForbidden =>
      'Votre profil ne permet pas de consulter les dossiers du personnel.';

  @override
  String get staffErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get staffErrorUnauthorized =>
      'Les saisies hors ligne restent sur la tablette ; reconnectez-vous pour les envoyer.';

  @override
  String get staffErrorRetry => 'Réessayer';

  @override
  String get staffErrorReconnect => 'Se reconnecter';

  @override
  String staffErrorIncidentCode(String code) {
    return 'Code incident : $code';
  }

  @override
  String get staffAgentNew => 'Nouvel agent';

  @override
  String staffAgentStepEyebrow(int step, int total) {
    return 'Nouvel agent · étape $step sur $total';
  }

  @override
  String get staffAgentEditEyebrow => 'Modification du profil';

  @override
  String get staffStepIdentity => 'Identité & contacts';

  @override
  String get staffStepAddress => 'Adresse';

  @override
  String get staffStepJob => 'Poste & contrat';

  @override
  String get staffStepDocuments => 'Diplômes & pièces';

  @override
  String get staffBlockIdentification => 'Identification';

  @override
  String get staffBlockIdentificationHint =>
      'Tels qu\'écrits sur la pièce d\'identité';

  @override
  String get staffBlockContacts => 'Contacts';

  @override
  String get staffFieldLastName => 'Nom';

  @override
  String get staffFieldMiddleName => 'Post-nom';

  @override
  String get staffFieldFirstName => 'Prénom';

  @override
  String get staffFieldSex => 'Sexe';

  @override
  String get staffSexMale => 'Masculin';

  @override
  String get staffSexFemale => 'Féminin';

  @override
  String get staffFieldBirthDate => 'Date de naissance';

  @override
  String get staffFieldPhone => 'Téléphone';

  @override
  String get staffFieldEmail => 'E-mail';

  @override
  String get staffFieldStaffNumber => 'Matricule';

  @override
  String get staffBlockAddress => 'Adresse de résidence';

  @override
  String get staffBlockAddressHint =>
      'District, commune puis quartier — le code postal est déduit';

  @override
  String get staffFieldCity => 'Ville';

  @override
  String get staffFieldDistrict => 'District';

  @override
  String get staffFieldMunicipality => 'Commune';

  @override
  String get staffFieldNeighborhood => 'Quartier';

  @override
  String get staffFieldAddress => 'Complément';

  @override
  String get staffFieldAddressPlaceholder => 'N° et avenue, repère…';

  @override
  String get staffPickDistrictFirst => 'Choisissez d\'abord un district';

  @override
  String get staffPickMunicipalityFirst => 'Choisissez d\'abord une commune';

  @override
  String get staffBlockJob => 'Poste';

  @override
  String get staffBlockJobHint => 'Ce que l\'agent fait à l\'école';

  @override
  String get staffFieldCategory => 'Catégorie';

  @override
  String get staffFieldGrade => 'Grade';

  @override
  String get staffFieldGradeHint => 'Ex. L2, G3, A2';

  @override
  String get staffFieldJob => 'Fonction';

  @override
  String get staffPickCategoryFirst => 'Choisissez d\'abord une catégorie';

  @override
  String get staffFieldEntryDate => 'Date d\'entrée';

  @override
  String staffSeniority(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years ans d\'ancienneté',
      one: '1 an d\'ancienneté',
      zero: 'Moins d\'un an d\'ancienneté',
    );
    return '$_temp0';
  }

  @override
  String get staffFieldBranches => 'Matières';

  @override
  String get staffBranchAdd => 'Ajouter une matière';

  @override
  String get staffBranchPlaceholder => 'Ex. Mathématiques';

  @override
  String get staffBranchAddAction => 'Ajouter';

  @override
  String get staffValueNotSet => 'Non renseigné';

  @override
  String get staffBlockDiplomas => 'Diplômes';

  @override
  String get staffBlockDiplomasHint => 'Du plus élevé au plus ancien';

  @override
  String get staffBlockDiplomasCreateHint =>
      'Facultatif maintenant — le dossier peut être complété plus tard';

  @override
  String get staffFieldDiplomaLevel => 'Niveau';

  @override
  String get staffFieldDiplomaTitle => 'Intitulé';

  @override
  String get staffFieldDiplomaInstitution => 'Établissement';

  @override
  String get staffFieldDiplomaYear => 'Année';

  @override
  String get staffDiplomaAdd => 'Ajouter un diplôme';

  @override
  String get staffDiplomaRemove => 'Retirer ce diplôme';

  @override
  String get staffDiplomasNone => 'Aucun diplôme déclaré';

  @override
  String get staffFieldRequired => 'Champ requis';

  @override
  String get staffFieldPhoneIncomplete =>
      'Numéro incomplet (+243 et 9 chiffres)';

  @override
  String get staffFieldEmailInvalid => 'Adresse e-mail invalide';

  @override
  String get staffFieldDateInFuture => 'La date ne peut pas être dans le futur';

  @override
  String get staffFieldDiplomaIncomplete =>
      'Un diplôme doit avoir un niveau et un intitulé';

  @override
  String get staffDuplicateWarning =>
      'Un agent porte déjà ce nom complet — vérifiez qu\'il ne s\'agit pas d\'un doublon.';

  @override
  String staffErrorsToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count champs à corriger',
      one: '1 champ à corriger',
    );
    return '$_temp0';
  }

  @override
  String get staffActionPrevious => 'Précédent';

  @override
  String get staffActionNext => 'Suivant';

  @override
  String get staffActionCreate => 'Enregistrer l\'agent';

  @override
  String get staffActionCancel => 'Annuler';

  @override
  String get staffActionSave => 'Enregistrer';

  @override
  String get staffActionEdit => 'Modifier le profil';

  @override
  String get staffActionBack => 'Retour';

  @override
  String get staffActionNewAgent => 'Nouvel agent';

  @override
  String get staffActionAddFirst => 'Ajouter le premier agent';

  @override
  String get staffActionCreateFromSearch => 'Créer cet agent';

  @override
  String staffSavedCreated(String name) {
    return '$name ajouté au fichier';
  }

  @override
  String get staffSavedUpdated => 'Fiche mise à jour';

  @override
  String get staffSaveError =>
      'La fiche n\'a pas pu être enregistrée sur la tablette. Réessayez.';

  @override
  String get discardChangesTitle => 'Abandonner les modifications ?';

  @override
  String get staffDiscardMessage =>
      'Les changements apportés à la fiche seront perdus.';

  @override
  String get discardChangesConfirm => 'Abandonner';

  @override
  String get discardChangesKeep => 'Continuer la saisie';

  @override
  String get discardChangesMessage => 'Ce que vous avez saisi sera perdu.';

  @override
  String get evalSaisieDiscardMessage =>
      'Les notes saisies et non enregistrées seront perdues.';

  @override
  String get boutiqueCartDiscardMessage => 'Le panier en cours sera vidé.';

  @override
  String get communicationEditorDiscardMessage =>
      'Le communiqué en cours de rédaction n\'est pas enregistré. Vos modifications seront perdues.';

  @override
  String get staffBlockContract => 'Contrat';

  @override
  String get staffBlockContractHint =>
      'Un nouveau contrat prend la suite du précédent à sa date d\'effet ; le précédent reste dans l\'historique.';

  @override
  String get staffContractAdd => 'Nouveau contrat';

  @override
  String get staffContractAddTitle => 'Nouveau contrat';

  @override
  String get staffContractAddSubmit => 'Poser le contrat';

  @override
  String get staffContractCorrect => 'Corriger';

  @override
  String get staffContractCorrectTitle => 'Corriger une période';

  @override
  String get staffContractCorrectSubmit => 'Remplacer la période';

  @override
  String get staffContractCancelOnly => 'Annuler seulement';

  @override
  String get staffInitialContractHint =>
      'Facultatif : choisissez un statut pour poser le contrat avec la fiche. Sans statut, l\'agent est enregistré « contrat à poser ».';

  @override
  String get staffInitialContractNoRight =>
      'Le contrat sera posé par la personne qui gère la paie, une fois la fiche enregistrée.';

  @override
  String get staffContractSectionKind => 'Statut';

  @override
  String get staffContractSectionPay => 'Rémunération';

  @override
  String get staffContractSectionPeriod => 'Période';

  @override
  String get staffContractPayPending =>
      'Choisissez d\'abord un statut : la rémunération en dépend.';

  @override
  String get staffContractPayModeHint =>
      'À l\'heure : un taux par heure prestée. Forfait mensuel : un montant fixe chaque mois.';

  @override
  String get staffContractPeriodHint =>
      'Sans date de fin, il reste en vigueur jusqu\'au contrat suivant.';

  @override
  String staffContractRecap(String summary) {
    return 'Sera posé : $summary';
  }

  @override
  String get staffInitialContractSkip => 'Enregistrer sans contrat';

  @override
  String get staffContractNoneYet =>
      'Aucun contrat : l\'agent est « contrat à poser ».';

  @override
  String get staffContractCurrent => 'En vigueur';

  @override
  String staffContractFrom(String from) {
    return 'Depuis le $from';
  }

  @override
  String staffContractBetween(String from, String to) {
    return 'Du $from au $to';
  }

  @override
  String staffContractRejected(String reason) {
    return 'Refusé par le serveur : $reason';
  }

  @override
  String get staffContractAmountRequired =>
      'Le montant est obligatoire pour ce contrat.';

  @override
  String get staffContractAmountInvalid => 'Montant invalide.';

  @override
  String get staffContractSecopeRequired =>
      'Le matricule SECOPE est obligatoire.';

  @override
  String get staffContractEndBeforeStart => 'La fin précède le début.';

  @override
  String get staffContractReasonRequired => 'Dites ce qui était faux.';

  @override
  String get staffContractPermanentHint => 'Salarié de l\'école, payé au mois.';

  @override
  String get staffContractVacataireHint =>
      'Payé aux heures ou au forfait mensuel.';

  @override
  String get staffContractConventionneHint =>
      'Pris en charge par l\'État (SECOPE), prime locale possible.';

  @override
  String get staffContractSaved => 'Contrat enregistré sur la tablette.';

  @override
  String get staffContractSaveFailed =>
      'Le contrat n\'a pas pu être enregistré.';

  @override
  String get staffFieldPayMode => 'Mode de paiement';

  @override
  String get staffPayModeHourly => 'À l\'heure';

  @override
  String get staffPayModeFlat => 'Forfait mensuel';

  @override
  String get staffFieldEffectiveFrom => 'Prend effet le';

  @override
  String get staffFieldEndsOn => 'Se termine le (facultatif)';

  @override
  String get staffFieldSalary => 'Salaire mensuel';

  @override
  String get staffFieldHourlyRate => 'Taux horaire';

  @override
  String get staffFieldMonthlyFlat => 'Forfait mensuel';

  @override
  String get staffFieldBonusCurrency => 'Devise de la prime';

  @override
  String get staffFieldCurrency => 'Devise';

  @override
  String get staffFieldSecope => 'Matricule SECOPE';

  @override
  String get staffFieldBonus => 'Prime locale (facultative)';

  @override
  String get staffFieldCorrectionReason => 'Motif de la correction';

  @override
  String staffPaySalary(String amount) {
    return 'Salaire : $amount';
  }

  @override
  String staffPayHourlyRate(String amount) {
    return 'Taux horaire : $amount';
  }

  @override
  String staffPayMonthlyFlat(String amount) {
    return 'Forfait : $amount';
  }

  @override
  String staffPaySecope(String number) {
    return 'SECOPE : $number';
  }

  @override
  String staffPayBonus(String amount) {
    return 'Prime : $amount';
  }

  @override
  String get staffBlockDossier => 'Pièces du dossier';

  @override
  String get staffBlockDossierHint =>
      'Celles que le contrat exige, puis les autres';

  @override
  String get staffDossierUnknown =>
      'Le référentiel des pièces n\'est pas encore arrivé sur la tablette.';

  @override
  String get staffDocumentRequired => 'Exigée';

  @override
  String get staffDocumentOptional => 'Facultative';

  @override
  String get staffDocumentMissing => 'À verser';

  @override
  String staffDocumentFiled(String date) {
    return 'Versée le $date';
  }

  @override
  String staffDocumentRejected(String reason) {
    return 'Refusée : $reason';
  }

  @override
  String get staffDocumentWaitingMember => 'Attend l\'envoi de la fiche';

  @override
  String get staffDocumentPending => 'En attente d\'envoi';

  @override
  String get staffDocumentView => 'Voir';

  @override
  String get staffDocumentAdd => 'Verser';

  @override
  String get staffDocumentReplace => 'Remplacer';

  @override
  String staffDocumentCaptureTitle(String label) {
    return 'Verser : $label';
  }

  @override
  String get staffDocumentSaved => 'Pièce enregistrée sur la tablette.';

  @override
  String get staffDocumentSaveFailed =>
      'La pièce n\'a pas pu être enregistrée.';

  @override
  String get staffDocumentOpenFailed =>
      'Pièce indisponible : elle n\'est pas sur la tablette et le serveur ne l\'a pas rendue.';

  @override
  String get staffDocumentOpenOffline =>
      'Hors ligne : cette pièce n\'est pas encore sur la tablette.';

  @override
  String get staffDocumentOpenForbidden =>
      'Ce compte n\'a pas le droit de lire cette pièce.';

  @override
  String get staffDocumentOpenCorrupt =>
      'La pièce reçue ne correspond pas à son empreinte : elle n\'est ni montrée ni gardée.';

  @override
  String get staffSaveNoSession =>
      'Aucune session ouverte : reconnectez-vous pour enregistrer.';

  @override
  String get staffDossierLoading => 'Chargement des pièces du dossier';

  @override
  String get staffContractCancelConfirmTitle => 'Annuler cette période ?';

  @override
  String get staffContractCancelConfirmMessage =>
      'Elle sortira du calcul, sans remplaçant. Le geste part au serveur et ne se défait pas depuis la tablette.';

  @override
  String get staffContractCancelConfirmKeep => 'Revenir';

  @override
  String get staffFileNotYetSynced =>
      'Le fichier du personnel n\'a pas encore été reçu sur cette tablette. Vous pouvez déjà créer des agents : les autres apparaîtront à la prochaine connexion.';

  @override
  String get accueilStaffAttendanceShort => 'Pointage';

  @override
  String get staffAttendanceTabAgent => 'Fiche mensuelle';

  @override
  String presenceMarkBadgeToMark(int count) {
    return '$count à pointer';
  }

  @override
  String get presenceMarkBadgeValidated => 'Validé';

  @override
  String get presenceMarkBadgeToClose => 'À clôturer';

  @override
  String get presenceMarkBadgeClosed => 'Clôturé';

  @override
  String get staffAttendanceEyebrowToday => 'Registre du jour';

  @override
  String get staffAttendanceEyebrowPast => 'Registre — jour passé';

  @override
  String get presenceMarkGoToday => 'Aujourd\'hui';

  @override
  String get presenceMarkPreviousDay => 'Jour précédent';

  @override
  String get presenceMarkPickDay => 'Choisir un jour';

  @override
  String get presenceMarkReviewUnmarked => 'Voir dans le registre';

  @override
  String presenceMarkUnmarkedListTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes pas encore pointées',
      one: '1 personne pas encore pointée',
    );
    return '$_temp0';
  }

  @override
  String get presenceMarkUnmarkedKeep => 'Les laisser à pointer';

  @override
  String get presenceMarkUnmarkedMarkPresent => 'Les marquer présents';

  @override
  String get presenceMarkUnmarkedChoiceLabel => 'Que faire des non-pointés ?';

  @override
  String get presenceMarkUnmarkedChoiceHint =>
      'Choisissez d\'abord le sort des non-pointés.';

  @override
  String get presenceMarkLeaveConfirm => 'Quitter sans valider';

  @override
  String get presenceMarkLeaveStay => 'Rester';

  @override
  String get presenceMarkLeaveEyebrow => 'Avant de partir';

  @override
  String get presenceMarkLeaveValidate => 'Valider et quitter';

  @override
  String presenceMarkBulkLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pointer les $count non-pointés',
      one: 'Pointer 1 non-pointé',
    );
    return '$_temp0';
  }

  @override
  String get presenceMarkBulkPresent => 'Présents à l\'heure';

  @override
  String get presenceMarkBulkAbsent => 'Absents';

  @override
  String get presenceMarkBulkEyebrow => 'Pointage en masse';

  @override
  String presenceMarkBulkAbsentTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marquer $count personnes absentes ?',
      one: 'Marquer 1 personne absente ?',
    );
    return '$_temp0';
  }

  @override
  String get presenceMarkBulkAbsentBody =>
      'Seuls les non-pointés affichés sont concernés ; chaque absence restera à justifier une par une.';

  @override
  String get presenceMarkBulkAbsentConfirm => 'Marquer absents';

  @override
  String staffAttendanceLeaveTitle(String day) {
    return 'Le rapport du $day n\'est pas validé';
  }

  @override
  String staffAttendanceLeaveMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vos pointages sont enregistrés. Tant que le rapport n\'est pas validé, la journée reste modifiable. $count agents ne sont pas encore pointés.',
      one:
          'Vos pointages sont enregistrés. Tant que le rapport n\'est pas validé, la journée reste modifiable. 1 agent n\'est pas encore pointé.',
      zero:
          'Vos pointages sont enregistrés. Tant que le rapport n\'est pas validé, la journée reste modifiable.',
    );
    return '$_temp0';
  }

  @override
  String classPresenceLeaveTitle(String day, String classroom) {
    return 'L\'appel du $day · $classroom n\'est pas validé';
  }

  @override
  String classPresenceLeaveMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vos pointages sont gardés sur la tablette ; l\'appel ne part qu\'à la validation. $count élèves ne sont pas encore pointés.',
      one:
          'Vos pointages sont gardés sur la tablette ; l\'appel ne part qu\'à la validation. 1 élève n\'est pas encore pointé.',
      zero:
          'Vos pointages sont gardés sur la tablette ; l\'appel ne part qu\'à la validation.',
    );
    return '$_temp0';
  }

  @override
  String get presenceMarkNextDay => 'Jour suivant';

  @override
  String presenceMarkSettingsPill(String start, int tolerance) {
    return 'Début $start · tolérance $tolerance min';
  }

  @override
  String presenceMarkProgress(int marked, int total) {
    return '$marked / $total';
  }

  @override
  String presenceMarkOnTablet(int count) {
    return '$count sur la tablette';
  }

  @override
  String get staffAttendanceValidateReport => 'Valider le rapport';

  @override
  String get presenceMarkFilterAll => 'Tous';

  @override
  String get presenceMarkFilterPresent => 'Présents';

  @override
  String get presenceMarkFilterLate => 'Retards';

  @override
  String get presenceMarkFilterAbsent => 'Absents';

  @override
  String get presenceMarkStatusNone => 'À pointer';

  @override
  String get presenceMarkStatusPresent => 'Présent';

  @override
  String get presenceMarkStatusLate => 'En retard';

  @override
  String get presenceMarkStatusAbsent => 'Absent';

  @override
  String get staffAttendanceSearchLabel => 'Rechercher un agent';

  @override
  String get staffAttendanceSearchPlaceholder =>
      'Nom, post-nom, prénom, fonction';

  @override
  String get presenceMarkLegendGrid =>
      'Touchez une carte : Présent › En retard › Absent';

  @override
  String get presenceMarkLegendList =>
      'Touchez un statut (retouchez-le pour l’effacer)';

  @override
  String presenceMarkToJustify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incidents à justifier',
      one: '1 incident à justifier',
    );
    return '$_temp0';
  }

  @override
  String presenceMarkLateDetail(int minutes, String start) {
    return '+$minutes min après $start';
  }

  @override
  String get presenceMarkAbsenceJustified => 'Absence justifiée';

  @override
  String get presenceMarkAbsenceUnjustified => 'Absence non justifiée';

  @override
  String get presenceMarkOnTime => 'Arrivé(e) à l’heure';

  @override
  String get presenceMarkOnTimeShort => 'À l’heure';

  @override
  String get presenceMarkNotMarked => 'Non pointé';

  @override
  String get presenceMarkDeparture => 'Départ';

  @override
  String get presenceMarkArrival => 'Arrivée';

  @override
  String get presenceMarkJustify => 'Justifier';

  @override
  String get presenceMarkRetry => 'Réessayer';

  @override
  String get presenceMarkClearTooltip =>
      'Effacer le statut (remettre à pointer)';

  @override
  String get presenceMarkClearHint =>
      'Toucher de nouveau pour effacer le statut';

  @override
  String get staffAttendanceHourlyBadge => 'VAC · H';

  @override
  String presenceMarkHours(int hours) {
    return '$hours h';
  }

  @override
  String get staffAttendanceHoursLess => 'Une heure de moins';

  @override
  String get staffAttendanceHoursMore => 'Une heure de plus';

  @override
  String get staffAttendanceColAgent => 'Agent';

  @override
  String get presenceMarkColStatus => 'Statut';

  @override
  String get staffAttendanceColTimes => 'Arrivée · départ';

  @override
  String get staffAttendanceColHours => 'Heures';

  @override
  String get presenceMarkColLate => 'Retard · justification';

  @override
  String presenceMarkTimeArrivalTitle(String name) {
    return 'Heure d’arrivée — $name';
  }

  @override
  String presenceMarkTimeDepartureTitle(String name) {
    return 'Heure de départ — $name';
  }

  @override
  String get presenceMarkTimeField => 'Heure (HH:MM)';

  @override
  String get presenceMarkTimeInvalid =>
      'Saisissez une heure entre 00:00 et 23:59.';

  @override
  String get presenceMarkTimeNow => 'Maintenant';

  @override
  String get presenceMarkTimeStart => 'Début des cours';

  @override
  String presenceMarkTimePlus(int minutes) {
    return '+$minutes min';
  }

  @override
  String get presenceMarkTimeClear => 'Effacer le départ';

  @override
  String presenceMarkPreviewLate(int minutes, String start, int tolerance) {
    return 'Classé en retard de $minutes min (début $start, tolérance $tolerance min)';
  }

  @override
  String presenceMarkPreviewOnTime(String until) {
    return 'Classé présent à l’heure (jusqu’à $until)';
  }

  @override
  String get presenceMarkCancel => 'Annuler';

  @override
  String get presenceMarkSave => 'Enregistrer';

  @override
  String presenceMarkJustifyTitle(String name) {
    return 'Justifier — $name';
  }

  @override
  String get presenceMarkReasonLabel => 'Motif';

  @override
  String get staffAttendanceReasonIllness => 'Maladie';

  @override
  String get staffAttendanceReasonTransport => 'Transport / embouteillage';

  @override
  String get staffAttendanceReasonBereavement => 'Deuil';

  @override
  String get staffAttendanceReasonFamily => 'Raison familiale';

  @override
  String get staffAttendanceReasonMission => 'Mission de service';

  @override
  String get staffAttendanceReasonTraining => 'Formation';

  @override
  String get staffAttendanceReasonOther => 'Autre';

  @override
  String get presenceMarkNoteLabel => 'Précision';

  @override
  String get presenceMarkNotePlaceholder =>
      'ex. certificat médical remis demain';

  @override
  String get presenceMarkRemoveJustification => 'Retirer la justification';

  @override
  String get presenceMarkSettingsTitle => 'Réglages du pointage';

  @override
  String get presenceMarkSettingsStart => 'Heure de début des cours';

  @override
  String get presenceMarkSettingsTolerance => 'Tolérance';

  @override
  String presenceMarkMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String presenceMarkSettingsRule(String until, String start) {
    return 'Une arrivée après $until est un retard, compté depuis $start.';
  }

  @override
  String get presenceMarkSettingsComing => 'S’applique aux pointages à venir.';

  @override
  String get staffAttendanceReportTitle => 'Valider le rapport du jour';

  @override
  String get presenceMarkReportUnmarkedReminder =>
      'Laissés à pointer, ils seront comptés présents par défaut à la clôture du mois.';

  @override
  String presenceMarkReportUnjustified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retards ou absences sans justification',
      one: '1 retard ou absence sans justification',
    );
    return '$_temp0';
  }

  @override
  String get staffAttendanceReportLock =>
      'La validation verrouille la journée : il faudra rouvrir le rapport pour corriger un pointage.';

  @override
  String get staffAttendanceReportConfirm => 'Valider';

  @override
  String get staffAttendanceValidatedTitle =>
      'Rapport journalier validé — pointages verrouillés';

  @override
  String get presenceMarkValidatedBadge => 'Validé';

  @override
  String presenceMarkValidatedBy(String name, String when) {
    return 'Par $name · $when';
  }

  @override
  String get presenceMarkReopen => 'Rouvrir';

  @override
  String get staffAttendanceMonthClosedBanner =>
      'Mois clôturé — pointages verrouillés';

  @override
  String get staffAttendanceAgentPicker => 'Rechercher · Prénom Nom';

  @override
  String get presenceMarkPreviousMonth => 'Mois précédent';

  @override
  String get presenceMarkNextMonth => 'Mois suivant';

  @override
  String get presenceMarkCurrentMonth => 'Revenir au mois en cours';

  @override
  String get presenceMarkKpiPresences => 'Présences';

  @override
  String presenceMarkKpiRatio(int value, int days) {
    return '$value / $days';
  }

  @override
  String get presenceMarkKpiLates => 'Retards';

  @override
  String presenceMarkKpiLatesDetail(int minutes, int unjustified) {
    return '$minutes min · $unjustified non justifiés';
  }

  @override
  String get presenceMarkKpiAbsences => 'Absences';

  @override
  String presenceMarkKpiAbsencesDetail(int justified, int unjustified) {
    return '$justified J · $unjustified NJ';
  }

  @override
  String get presenceMarkKpiNotMarked => 'Non pointés';

  @override
  String get staffAttendanceKpiHours => 'Heures prestées';

  @override
  String get presenceMarkIncidentsTitle => 'Retards et absences du mois';

  @override
  String get presenceMarkNoIncidents => 'Aucun retard ni absence ce mois-ci.';

  @override
  String get presenceMarkUnjustified => 'Non justifié';

  @override
  String presenceMarkHolidayTitle(String month) {
    return 'Vacances — $month';
  }

  @override
  String get presenceMarkHolidayMessage => 'Aucun jour de classe ce mois-ci.';

  @override
  String get staffAttendanceRecapColContract => 'Contrat';

  @override
  String get staffAttendanceRecapColHours => 'Heures vac.';

  @override
  String get staffAttendanceRecapColSync => 'Synchro';

  @override
  String get presenceMarkTotalRate => 'Taux de présence';

  @override
  String get staffAttendanceTotalHours => 'Heures de vacation';

  @override
  String get presenceMarkTotalUnjustified => 'Absences non justifiées';

  @override
  String get presenceMarkTotalNotMarked => 'Jours non pointés';

  @override
  String get staffAttendanceClose => 'Clôturer le mois';

  @override
  String staffAttendanceCloseTitle(String month) {
    return 'Clôturer $month ?';
  }

  @override
  String staffAttendanceCloseHours(String hours) {
    return '$hours de vacation, que la Paie relit dans les pointages';
  }

  @override
  String staffAttendanceCloseAbsences(int count) {
    return '$count absences non justifiées, signalées sur le bulletin';
  }

  @override
  String staffAttendanceCloseLates(int minutes) {
    return '$minutes min de retard, à titre indicatif';
  }

  @override
  String staffAttendanceCloseNotMarked(int count) {
    return '$count jours-agent sans pointage : un jour non pointé d\'un vacataire vaut 0 h payée';
  }

  @override
  String get presenceMarkCloseIrreversible =>
      'La clôture verrouille le mois : elle ne se rouvre pas depuis la tablette.';

  @override
  String get staffAttendanceCloseConfirm => 'Clôturer';

  @override
  String get staffAttendanceEmptyTitle => 'Aucun agent à pointer';

  @override
  String get staffAttendanceEmptyMessage =>
      'Le fichier du personnel est vide sur cette tablette.';

  @override
  String get staffAttendanceOpenStaffFile => 'Ouvrir le fichier du personnel';

  @override
  String get staffAttendanceEmptyFilterTitle => 'Aucun agent dans ce filtre';

  @override
  String get presenceMarkAllMarked => 'Tout le monde est pointé';

  @override
  String get presenceMarkShowAll => 'Tout afficher';

  @override
  String get staffAttendanceRecapEmptyFilter => 'Aucun agent trouvé';

  @override
  String staffAttendanceToastRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents marqués présents',
      one: '1 agent marqué présent',
    );
    return '$_temp0';
  }

  @override
  String staffAttendanceToastRemainingAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents marqués absents',
      one: '1 agent marqué absent',
    );
    return '$_temp0';
  }

  @override
  String staffAttendanceResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents',
      one: '1 agent',
    );
    return '$_temp0';
  }

  @override
  String presenceMarkToastCleared(String name) {
    return '$name remis à pointer';
  }

  @override
  String presenceMarkToastJustified(String name) {
    return 'Justification enregistrée — $name';
  }

  @override
  String presenceMarkToastJustificationRemoved(String name) {
    return 'Justification retirée — $name';
  }

  @override
  String get staffAttendanceToastSettings => 'Réglages enregistrés';

  @override
  String get staffAttendanceToastValidated => 'Rapport journalier validé';

  @override
  String get staffAttendanceToastReopened =>
      'Rapport rouvert : la journée se modifie à nouveau';

  @override
  String get staffAttendanceToastDayFrozen =>
      'Rapport du jour validé — rouvrez-le pour modifier un pointage';

  @override
  String get staffAttendanceToastMonthFrozen =>
      'Mois clôturé : ses pointages ne se modifient plus';

  @override
  String staffAttendanceToastClosed(String month) {
    return '$month clôturé';
  }

  @override
  String get presenceMarkToastWriteFailed =>
      'Le pointage n’a pas pu être enregistré sur la tablette.';

  @override
  String get staffAttendanceRefusedDayLocked => 'Refusé : jour déjà validé';

  @override
  String get staffAttendanceRefusedMonthClosed => 'Refusé : mois clos';

  @override
  String get staffAttendanceRefused => 'Envoi refusé';

  @override
  String get staffAttendanceForbidden =>
      'Seuls la direction et le préfet ou le censeur (compte administration académique) pointent le personnel.';

  @override
  String get staffAttendanceValidationRefused =>
      'La validation du rapport a été refusée par le serveur : le jour reste modifiable. Validez-le à nouveau une fois la cause levée.';

  @override
  String presenceMarkHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String get presenceMarkReasonRequired => 'Motif *';

  @override
  String get presenceMarkDismiss => 'Fermer';

  @override
  String presenceMarkStartTooLate(String latest) {
    return 'Les cours commencent au plus tard à $latest.';
  }

  @override
  String get subMenuPayroll => 'Paie';

  @override
  String get payrollTabLedger => 'Livre de paie';

  @override
  String get payrollArrearsTitle => 'Arriérés de salaire';

  @override
  String get payrollArrearsDebt => 'Dette salariale';

  @override
  String get payrollArrearsDeferred => 'Différé décidé';

  @override
  String get payrollArrearsUnpaid => 'Impayés et acomptes';

  @override
  String get payrollArrearsOldest => 'Plus ancien';

  @override
  String payrollArrearsAge(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'il y a $months mois',
      one: 'il y a 1 mois',
      zero: 'ce mois',
    );
    return '$_temp0';
  }

  @override
  String get payrollArrearsColMonths => 'Mois concernés';

  @override
  String get payrollArrearsColDue => 'Dû';

  @override
  String get payrollArrearsColAge => 'Ancienneté';

  @override
  String payrollArrearsSince(String month, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'il y a $months mois',
      one: 'il y a 1 mois',
      zero: 'ce mois',
    );
    return '$month · $_temp0';
  }

  @override
  String get payrollArrearsPriority => 'En priorité';

  @override
  String get payrollArrearsLate => 'En retard';

  @override
  String get payrollArrearsOriginDeferred => 'Différé décidé';

  @override
  String get payrollArrearsOriginUnpaid => 'Non payé';

  @override
  String get payrollArrearsOriginPartial => 'Acompte partiel';

  @override
  String get payrollArrearsFilterDeferred => 'Différés décidés';

  @override
  String get payrollArrearsFilterUnpaid => 'Impayés';

  @override
  String get payrollArrearsFilterPriority => 'En priorité';

  @override
  String get payrollArrearsEmpty => 'Aucun arriéré de salaire';

  @override
  String payrollArrearsAgentTitle(String name, String amount) {
    return '$name · $amount dus';
  }

  @override
  String payrollArrearsNetPaid(String net, String paid) {
    return 'Net $net · versé $paid';
  }

  @override
  String payrollArrearsRate(int rate) {
    return 'Versé à $rate %';
  }

  @override
  String payrollArrearsFixed(String amount) {
    return 'Montant fixe $amount';
  }

  @override
  String get payrollArrearsPayAll => 'Tout';

  @override
  String get payrollArrearsPayOldest => 'Le plus ancien';

  @override
  String payrollArrearsPay(String amount) {
    return 'Verser $amount';
  }

  @override
  String get payrollArrearsPrioritize => 'À solder en priorité';

  @override
  String get payrollArrearsUnprioritize => 'Retirer la priorité';

  @override
  String get subMenuPayrollArrears => 'Arriérés de salaire';

  @override
  String payrollArrearsBanner(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arriérés de salaire · $count agents · $amount dus par l\'école',
      one: 'Arriérés de salaire · 1 agent · $amount dus par l\'école',
    );
    return '$_temp0';
  }

  @override
  String get payrollArrearsBannerAction => 'Traiter les arriérés';

  @override
  String get payrollStatementPrint => 'Imprimer l\'état de paie';

  @override
  String payrollStatementFileName(String month) {
    return 'etat-de-paie-$month';
  }

  @override
  String get payrollPhaseDraft => 'Brouillon';

  @override
  String get payrollPhaseSubmitting => 'Soumission envoyée';

  @override
  String get payrollPhaseSubmitted => 'Soumise';

  @override
  String get payrollPhaseReturning => 'Renvoi envoyé';

  @override
  String get payrollPhaseValidating => 'Validation envoyée';

  @override
  String get payrollPhaseValidated => 'Validée';

  @override
  String get payrollPhaseReopening => 'Réouverture envoyée';

  @override
  String get payrollPhasePaid => 'Versée';

  @override
  String get payrollCircuitPrepared => 'Préparée';

  @override
  String get payrollCircuitSubmitted => 'Soumise';

  @override
  String get payrollCircuitValidated => 'Validée';

  @override
  String get payrollCircuitPaid => 'Versée';

  @override
  String get payrollBarDraftWrite =>
      'Préparez la paie puis soumettez-la à la direction.';

  @override
  String get payrollBarDraftRead => 'Paie en préparation par l\'économe.';

  @override
  String get payrollBarSubmittedManage => 'La paie attend votre validation.';

  @override
  String get payrollBarSubmittedWrite =>
      'En attente de validation par la direction.';

  @override
  String payrollBarValidated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paie verrouillée · $count versements restants',
      one: 'Paie verrouillée · 1 versement restant',
      zero: 'Paie verrouillée',
    );
    return '$_temp0';
  }

  @override
  String get payrollBarPaid => 'Tous les salaires sont versés.';

  @override
  String get payrollBarInFlight =>
      'Le geste partira à la prochaine synchronisation ; la paie change d\'état à sa confirmation par le serveur.';

  @override
  String get payrollActionSubmit => 'Soumettre à la direction';

  @override
  String get payrollActionReturn => 'Renvoyer';

  @override
  String get payrollActionValidate => 'Valider et verrouiller';

  @override
  String get payrollActionReopen => 'Rouvrir';

  @override
  String get payrollActionDiffuse => 'Diffuser les bulletins';

  @override
  String payrollReturnedBanner(String reason) {
    return 'Renvoyée par la direction : « $reason »';
  }

  @override
  String get payrollBlockerPrevious =>
      'La paie du mois précédent doit d\'abord être validée.';

  @override
  String payrollBlockerAttendance(String month) {
    return 'Clôturez d\'abord le pointage de $month.';
  }

  @override
  String get payrollBlockerDisbursed =>
      'Un salaire a déjà été versé : la paie ne se rouvre plus.';

  @override
  String payrollAttendanceUnverifiable(String month) {
    return 'Clôture du pointage de $month non vérifiable hors ligne : le serveur tranchera.';
  }

  @override
  String get payrollKpiGross => 'Masse brute';

  @override
  String payrollKpiAgents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents',
      one: '1 agent',
    );
    return '$_temp0';
  }

  @override
  String get payrollKpiAdvances => 'Avances déduites';

  @override
  String payrollKpiAdvancesDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count échéances',
      one: '1 échéance',
      zero: 'Aucune échéance',
    );
    return '$_temp0';
  }

  @override
  String payrollKpiNetToPay(String toPay, String deferred) {
    return 'À verser $toPay · $deferred en arriéré';
  }

  @override
  String get payrollKpiNet => 'Net à payer';

  @override
  String payrollKpiPaid(int paid, int total) {
    return 'Versé $paid / $total';
  }

  @override
  String payrollAttendanceSignalDeducted(
    String month,
    int absences,
    int lates,
  ) {
    return 'Pointage de $month : $absences absences non justifiées et $lates retards — les absences non justifiées sont retenues au prorata des jours ouvrés.';
  }

  @override
  String payrollAttendanceSignal(String month, int absences, int lates) {
    return 'Pointage de $month : $absences absences non justifiées et $lates retards — affichés à titre indicatif, aucune retenue.';
  }

  @override
  String payrollAttendanceSignalOpen(String month) {
    return 'Le pointage de $month n\'est pas encore clos : absences et heures compteront à sa clôture.';
  }

  @override
  String get payrollColAgent => 'Agent';

  @override
  String get payrollColBase => 'Base';

  @override
  String get payrollColOvertime => 'H. sup';

  @override
  String get payrollColAllowance => 'Alloc.';

  @override
  String payrollLineToPay(String amount) {
    return 'verser $amount';
  }

  @override
  String payrollLineToPayFixed(String amount) {
    return 'verser $amount · fixe';
  }

  @override
  String get payrollColDeductions => 'Retenues';

  @override
  String get payrollColAdvance => 'Avance';

  @override
  String get payrollColNet => 'Net';

  @override
  String get payrollColAttendance => 'Pointage';

  @override
  String get payrollColPayout => 'Versement';

  @override
  String payrollHoursOf(String hours, String month) {
    return '$hours h en $month';
  }

  @override
  String get payrollNotApplicable => 'n/a';

  @override
  String payrollCarried(String amount) {
    return 'report $amount';
  }

  @override
  String payrollSignalAbsences(int count) {
    return '$count abs';
  }

  @override
  String payrollSignalLates(int count) {
    return '$count ret';
  }

  @override
  String get payrollSignalNone => 'RAS';

  @override
  String get payrollSignalHint => 'Pointage du mois';

  @override
  String get payrollPayAfterValidation => 'Après validation';

  @override
  String get payrollPay => 'Verser';

  @override
  String get payrollToPay => 'À verser';

  @override
  String get payrollNothingToPay => 'Rien à verser';

  @override
  String get payrollTotal => 'Total';

  @override
  String get payrollFilterAll => 'Tous';

  @override
  String get payrollFilterUnpaid => 'Non payés';

  @override
  String get payrollFilterPartial => 'Partiels';

  @override
  String get payrollFilterSettled => 'Soldés';

  @override
  String get payrollSearchHint => 'Rechercher un agent';

  @override
  String payrollZeroHours(String month, String names) {
    return 'Vacataires à 0 h en $month : $names. Vérifiez le pointage avant de soumettre.';
  }

  @override
  String payrollWithoutContract(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count agents sans contrat — posez leur contrat dans le fichier du personnel.',
      one:
          '1 agent sans contrat — posez son contrat dans le fichier du personnel.',
    );
    return '$_temp0';
  }

  @override
  String get payrollOpenStaffFile => 'Ouvrir le fichier du personnel';

  @override
  String get payrollRegularizeTitle => 'Versements à régulariser';

  @override
  String get payrollRegularizeHint =>
      'L\'argent est sorti, mais le serveur a refusé de l\'enregistrer. Rien n\'est effacé : traitez chaque ligne avec la direction.';

  @override
  String payrollRegularizeRow(
    String name,
    String amount,
    String month,
    String reason,
  ) {
    return '$name · $amount · $month — $reason';
  }

  @override
  String get payrollRefusedReopened => 'paie rouverte depuis';

  @override
  String get payrollRefusedExceeds => 'au-delà du reste dû';

  @override
  String get payrollRefusedDouble => 'double versement';

  @override
  String payrollRefusedOther(String code) {
    return 'refusé ($code)';
  }

  @override
  String get payrollSave => 'Enregistrer';

  @override
  String get payrollCancel => 'Annuler';

  @override
  String get payrollConfirm => 'Confirmer';

  @override
  String get payrollClose => 'Fermer';

  @override
  String get payrollReasonLabel => 'Motif *';

  @override
  String payrollPayoutEyebrow(String month) {
    return 'Politique de versement · $month';
  }

  @override
  String get payrollPayoutTitle => 'Quelle part du net verser ce mois ?';

  @override
  String payrollPayoutRate(int rate) {
    return '$rate %';
  }

  @override
  String get payrollPayoutOther => 'Autre taux (0 à 100)';

  @override
  String get payrollPayoutReason => 'Motif';

  @override
  String get payrollPayoutDue => 'Net dû';

  @override
  String get payrollPayoutToPay => 'À verser';

  @override
  String get payrollPayoutDeferred => 'En arriéré';

  @override
  String get payrollPayoutFixedKept =>
      'Les agents à montant fixe gardent leur montant.';

  @override
  String payrollPayoutApply(int rate) {
    return 'Appliquer $rate %';
  }

  @override
  String payrollPayoutBarActive(int rate, int reduced) {
    String _temp0 = intl.Intl.pluralLogic(
      reduced,
      locale: localeName,
      other:
          'Ce mois, l\'école verse $rate % du net · $reduced agents en versement réduit',
      one:
          'Ce mois, l\'école verse $rate % du net · 1 agent en versement réduit',
      zero: 'Ce mois, l\'école verse $rate % du net',
    );
    return '$_temp0';
  }

  @override
  String payrollPayoutBarDetail(String toPay, String due, String deferred) {
    return 'À verser $toPay sur $due dus · $deferred deviendront des arriérés à la validation';
  }

  @override
  String payrollPayoutBarReason(String reason) {
    return '« $reason »';
  }

  @override
  String get payrollPayoutBarFull => 'Versement intégral du net';

  @override
  String get payrollPayoutBarEdit => 'Modifier le taux';

  @override
  String get payrollPayoutBarSet => 'Fixer un taux de versement';

  @override
  String get payrollConfirmFixedDeductions =>
      'Retenues (absences, IPR/CNSS, PC/E)';

  @override
  String payrollConfirmToPay(int rate) {
    return 'À verser ce mois ($rate %)';
  }

  @override
  String get payrollConfirmDeferred => 'Inscrit en arriéré';

  @override
  String payrollConfirmDeferredWarning(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents',
      one: '1 agent',
    );
    return '$amount seront inscrits comme arriérés dus à $_temp0.';
  }

  @override
  String get payrollAdvanceRequestEyebrow => 'Nouvelle demande de dépense';

  @override
  String get payrollAdvanceRequestNote =>
      'La demande part en validation et rejoint la file Dépenses ▸ Validations ; rien n\'est versé ni retenu avant approbation et décaissement.';

  @override
  String get payrollAdvanceRequestSubmit => 'Déposer la demande';

  @override
  String payrollAdvanceCircuitTitle(int count) {
    return 'Dans le circuit de dépense · $count';
  }

  @override
  String get payrollAdvanceCircuitOpen => 'Ouvrir les validations';

  @override
  String get payrollAdvanceCircuitVia => 'via Dépenses';

  @override
  String get payrollAdvanceCircuitToApprove => 'À valider';

  @override
  String get payrollAdvanceCircuitToPay => 'À décaisser';

  @override
  String get payrollPayoutOtherInvalid => 'Un taux de 0 à 100.';

  @override
  String get payrollVarsTitle => 'Éléments variables';

  @override
  String get payrollVarsBase => 'Base';

  @override
  String get payrollVarsOvertime => 'Heures supplémentaires';

  @override
  String get payrollVarsRate => 'Taux horaire';

  @override
  String payrollVarsRateHint(String rate) {
    return 'Vide : $rate';
  }

  @override
  String get payrollVarsChildren => 'Enfants à charge';

  @override
  String payrollVarsAllowance(int children, String unit, String amount) {
    return '$children × $unit = $amount';
  }

  @override
  String get payrollVarsAdvances => 'Avances — gérées dans l\'onglet Avances';

  @override
  String get payrollVarsChildcare =>
      'Prise en charge des enfants (PC/E) du mois';

  @override
  String get payrollVarsChildcareShort => 'Prise en charge enfants (PC/E)';

  @override
  String payrollVarsAbsence(int days) {
    return 'Absence non justifiée · $days j';
  }

  @override
  String get payrollVarsLegal => 'IPR & CNSS';

  @override
  String get payrollVarsPayout => 'Versement ce mois';

  @override
  String payrollVarsPayoutRate(int rate) {
    return 'Taux du mois · $rate %';
  }

  @override
  String get payrollVarsPayoutFixed => 'Montant fixe pour cet agent';

  @override
  String get payrollVarsFixedAmount => 'Verser au plus';

  @override
  String get payrollVarsFixedReason => 'Motif';

  @override
  String payrollVarsPayoutPreview(String toPay, String deferred) {
    return 'À verser $toPay · En arriéré $deferred';
  }

  @override
  String get payrollVarsNoOvertime =>
      'Un vacataire n\'a pas d\'heures supplémentaires.';

  @override
  String payrollSubmitTitle(String month) {
    return 'Soumettre la paie de $month ?';
  }

  @override
  String payrollValidateTitle(String month) {
    return 'Valider et verrouiller la paie de $month ?';
  }

  @override
  String get payrollValidateWarning =>
      'Plus aucun montant ne pourra changer. Le serveur recalcule : s\'il trouve d\'autres chiffres, rien n\'est validé.';

  @override
  String get payrollSubmitOffline =>
      'Hors ligne, la direction la verra après la synchronisation.';

  @override
  String get payrollReturnTitle => 'Renvoyer la paie à l\'économe';

  @override
  String payrollReopenTitle(String month) {
    return 'Rouvrir la paie de $month';
  }

  @override
  String get payrollReopenHint =>
      'Les montants redeviennent modifiables ; les bulletins déjà scellés seront remplacés à la revalidation.';

  @override
  String get payrollStaleTitle => 'Le serveur a trouvé d\'autres chiffres';

  @override
  String get payrollStaleBody =>
      'Rien n\'a été enregistré. Les montants ont changé depuis cet écran : un autre poste, un contrat corrigé, un pointage clos.';

  @override
  String get payrollStaleSeen => 'Vu sur cette tablette';

  @override
  String get payrollStaleServer => 'Calculé par le serveur';

  @override
  String payrollStaleMembers(String names) {
    return 'Agents qui diffèrent : $names';
  }

  @override
  String get payrollStaleRefresh => 'Synchroniser puis revoir';

  @override
  String get payrollStaleBanner =>
      'La dernière soumission ou validation a été refusée : les chiffres ont changé.';

  @override
  String get payrollStaleOpen => 'Comparer';

  @override
  String payrollGestureRefused(String reason) {
    return 'Le serveur a refusé le geste : $reason';
  }

  @override
  String get payrollSettleNet => 'Net à payer du mois';

  @override
  String get payrollSettlePaid => 'Déjà versé';

  @override
  String get payrollSettleRemaining => 'Reste à payer';

  @override
  String payrollTrancheRank(int rank) {
    return 'n° $rank';
  }

  @override
  String payrollPayAmount(String currency) {
    return 'Montant ($currency)';
  }

  @override
  String get payrollPayPlanned => 'Part décidée du mois';

  @override
  String get payrollPayAllRemaining => 'Tout le reste';

  @override
  String payrollPayShare(int share) {
    return '$share % du net';
  }

  @override
  String get payrollPaySettles => 'Ce versement solde le salaire.';

  @override
  String payrollPayLeaves(String amount) {
    return 'Acompte : il restera $amount.';
  }

  @override
  String get payrollPayAbovePlan =>
      'Au-delà de la part décidée ce mois : la direction avait prévu moins.';

  @override
  String payrollSettledCount(int count) {
    return 'Soldé · $count versements';
  }

  @override
  String payrollPartialLeft(String amount) {
    return 'Partiel · reste $amount';
  }

  @override
  String payrollDeferredLeft(String amount) {
    return 'Différé · arriéré $amount';
  }

  @override
  String get payrollPayTitle => 'Verser le salaire';

  @override
  String get payrollPayNet => 'Net à verser';

  @override
  String get payrollModeCash => 'Espèces';

  @override
  String get payrollModeMobile => 'Mobile money';

  @override
  String get payrollModeBank => 'Virement';

  @override
  String get payrollPaySigned => 'L\'agent a signé l\'état d\'émargement';

  @override
  String get payrollPayCashHelp =>
      'Remettez le montant exact, en billets, contre signature.';

  @override
  String get payrollOperatorMpesa => 'M-Pesa';

  @override
  String get payrollOperatorOrange => 'Orange Money';

  @override
  String get payrollOperatorAirtel => 'Airtel Money';

  @override
  String get payrollPayPhone => 'Numéro';

  @override
  String get payrollPayReference => 'Référence de la transaction';

  @override
  String get payrollPayBankName => 'Banque';

  @override
  String get payrollPayBankAccount => 'Compte';

  @override
  String get payrollPayBankReference => 'Référence du virement';

  @override
  String payrollPaidOn(String date) {
    return 'Versé le $date';
  }

  @override
  String get payrollPayCancel => 'Annuler ce versement';

  @override
  String get payrollAdvanceTitle => 'Accorder une avance';

  @override
  String get payrollAdvanceNew => 'Nouvelle avance';

  @override
  String get payrollAdvanceAgent => 'Agent *';

  @override
  String get payrollAdvanceAmount => 'Montant *';

  @override
  String get payrollAdvanceMode => 'Versée en';

  @override
  String get payrollAdvanceReason => 'Motif *';

  @override
  String get payrollAdvanceReasonDetail => 'Précision';

  @override
  String get payrollReasonMedical => 'Frais médicaux';

  @override
  String get payrollReasonSchooling => 'Scolarité des enfants';

  @override
  String get payrollReasonRent => 'Loyer';

  @override
  String get payrollReasonBereavement => 'Deuil';

  @override
  String get payrollReasonTransport => 'Transport';

  @override
  String get payrollReasonOther => 'Autre';

  @override
  String get payrollAdvanceInstallments => 'Remboursement';

  @override
  String get payrollAdvanceOnce => 'En une fois';

  @override
  String payrollAdvanceOver(int count) {
    return 'Sur $count mois';
  }

  @override
  String payrollAdvanceFirstMonth(String month) {
    return 'Première échéance : $month';
  }

  @override
  String payrollAdvanceFirstMonthNext(String month) {
    return 'La paie de $month n\'est plus en brouillon : la première échéance tombe le mois suivant.';
  }

  @override
  String payrollAdvancePreview(int count, String amount, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déductions de $amount à partir de $month',
      one: '1 déduction de $amount en $month',
    );
    return '$_temp0';
  }

  @override
  String get payrollAdvanceCancel => 'Annuler cette avance';

  @override
  String get payrollAdvancesOutstanding => 'Encours à rembourser';

  @override
  String get payrollAdvancesThisMonth => 'Retenu ce mois';

  @override
  String get payrollAdvancesSettled => 'Soldées';

  @override
  String get payrollAdvancesFilterOngoing => 'En remboursement';

  @override
  String get payrollAdvancesFilterSettled => 'Soldées';

  @override
  String get payrollAdvancesFilterAll => 'Toutes';

  @override
  String get payrollAdvanceColGranted => 'Accordée le';

  @override
  String get payrollAdvanceColAmount => 'Montant';

  @override
  String get payrollAdvanceColSchedule => 'Échéancier';

  @override
  String get payrollAdvanceColRepayment => 'Remboursement';

  @override
  String get payrollAdvanceColStatus => 'Statut';

  @override
  String payrollAdvanceSchedule(int count, String amount, String month) {
    return '$count × $amount dès $month';
  }

  @override
  String payrollAdvanceDeducted(String amount) {
    return 'Déduit $amount';
  }

  @override
  String payrollAdvanceRemaining(String amount) {
    return 'Reste $amount';
  }

  @override
  String payrollAdvanceStatusInstallment(int rank, int count) {
    return 'Échéance $rank/$count';
  }

  @override
  String get payrollAdvanceStatusUpcoming => 'À venir';

  @override
  String get payrollAdvanceStatusSettled => 'Soldée';

  @override
  String get payrollAdvanceStatusCancelled => 'Annulée';

  @override
  String get payrollAdvanceStatusRefused => 'Refusée';

  @override
  String get payrollAdvancesEmpty => 'Aucune avance accordée';

  @override
  String get payrollAdvancesEmptyFilter => 'Aucune avance dans ce filtre';

  @override
  String get payrollProfileTitle => 'Profil de paie';

  @override
  String get payrollProfileChildren => 'Enfants à charge';

  @override
  String get payrollProfileMode => 'Mode de versement préféré';

  @override
  String get payrollProfileOperator => 'Opérateur';

  @override
  String get payrollProfilePhone => 'Numéro de versement';

  @override
  String get payrollSettingsDivisor => 'Heures d\'un mois plein';

  @override
  String get payrollSettingsMultiplier => 'Majoration des heures sup. (%)';

  @override
  String payrollSettingsCurrency(String currency) {
    return 'En $currency';
  }

  @override
  String get payrollSettingsAllowance => 'Allocation par enfant';

  @override
  String get payrollSettingsDefaultRate => 'Taux d\'heure sup. par défaut';

  @override
  String get payrollSettingsStep => 'Arrondi du taux au pas de';

  @override
  String get payrollSettingsAbsenceDeduction =>
      'Retenir les absences non justifiées';

  @override
  String get payrollSettingsIpr => 'Forfait IPR par agent payé';

  @override
  String get payrollSettingsCnss => 'CNSS (‰ de la base)';

  @override
  String get payrollSettingsEligible => 'Statuts qui ouvrent les allocations';

  @override
  String get payrollPayslipTitle => 'Bulletin de paie';

  @override
  String get payrollPayslipProvisional => 'Provisoire — non validée';

  @override
  String get payrollPayslipStaffNumber => 'Matricule';

  @override
  String get payrollPayslipJob => 'Fonction';

  @override
  String get payrollPayslipContract => 'Contrat';

  @override
  String payrollPayslipContractFrom(String kind, String date) {
    return '$kind du $date';
  }

  @override
  String get payrollPayslipGrade => 'Grade';

  @override
  String get payrollPayslipWorkedDays => 'Jours prestés';

  @override
  String payrollPayslipWorkedDaysValue(int days, int divisor) {
    return '$days jrs / $divisor';
  }

  @override
  String get payrollPayslipIprCnss => 'IPR & CNSS';

  @override
  String get payrollPayslipAbsence => 'Absence non justifiée';

  @override
  String payrollPayslipAbsenceDays(int days) {
    return '$days j';
  }

  @override
  String get payrollPayslipSalaryAdvance => 'Avance sur salaire';

  @override
  String get payrollPayslipLoan => 'Remboursement prêt';

  @override
  String get payrollPayslipChildcare => 'Prise en charge enfant du personnel';

  @override
  String get payrollPayslipDeductionsTotal => 'Total retenues (B)';

  @override
  String payrollPayslipAttendanceDeducted(
    String month,
    int absences,
    int justified,
    int lates,
    int minutes,
  ) {
    return 'Pointage de $month : $absences absences non justifiées, $justified justifiées, $lates retards ($minutes min) — les absences non justifiées sont retenues au prorata des jours ouvrés.';
  }

  @override
  String get payrollPayslipGains => 'Gains';

  @override
  String get payrollPayslipBase => 'Salaire de base';

  @override
  String payrollPayslipOvertime(String hours, String rate) {
    return 'Heures sup. $hours h × $rate';
  }

  @override
  String payrollPayslipAllowance(int children, String unit) {
    return 'Allocations familiales $children × $unit';
  }

  @override
  String get payrollPayslipGross => 'Total brut';

  @override
  String get payrollPayslipDeductions => 'Retenues';

  @override
  String payrollPayslipAdvance(int rank, int count) {
    return 'Avance — échéance $rank/$count';
  }

  @override
  String payrollPayslipCarried(String amount) {
    return '$amount reportés';
  }

  @override
  String get payrollPayslipNet => 'Net à payer';

  @override
  String get payrollPayslipNoLegal => 'Paie nette, sans retenue légale';

  @override
  String payrollPayslipAttendance(
    String month,
    int absences,
    int justified,
    int lates,
    int minutes,
  ) {
    return 'Pointage de $month : $absences absences non justifiées, $justified justifiées, $lates retards ($minutes min) — sans incidence sur le montant.';
  }

  @override
  String payrollPayslipPayment(String detail) {
    return 'Versement : $detail';
  }

  @override
  String get payrollPayslipSignAgent => 'Bénéficiaire';

  @override
  String get payrollPayslipSignBursar => 'Caissier(e)';

  @override
  String get payrollPayslipSignHead => 'Vu et approuvé par le DG';

  @override
  String get payrollPayslipDownload => 'Télécharger le PDF';

  @override
  String get payrollPayslipWhatsapp => 'Envoyer par WhatsApp';

  @override
  String get payrollPayslipAll => 'Tous les bulletins (PDF)';

  @override
  String payrollPayslipOpenedWhatsapp(String date) {
    return 'Ouvert dans WhatsApp le $date';
  }

  @override
  String payrollPayslipPosition(int index, int count) {
    return '$index / $count';
  }

  @override
  String get payrollPayslipNoPhone => 'Aucun numéro pour cet agent.';

  @override
  String payrollPayslipWhatsappMessageV2(
    String name,
    String month,
    String school,
    String gross,
    String deductions,
    String total,
    String days,
    String net,
    String paid,
    String rest,
  ) {
    return 'Bonjour $name, votre bulletin de paie de $month ($school) : brut $gross ; retenues $deductions ; total retenues $total ; $days ; net $net ; perçu $paid ; reste $rest.';
  }

  @override
  String get payrollEmptyStaff => 'Aucun agent à payer';

  @override
  String get payrollEmptyStaffHint =>
      'Le livre se remplit avec les contrats du fichier du personnel.';

  @override
  String get payrollEmptyMonth => 'Aucune paie pour ce mois';

  @override
  String get payrollEmptyFilter => 'Aucun agent dans ce filtre';

  @override
  String get payrollEmptyAllPaid =>
      'Tous les salaires de ce filtre sont versés';

  @override
  String get payrollShowAll => 'Tout afficher';

  @override
  String get payrollCurrentMonth => 'Mois en cours';

  @override
  String get payrollNotYetSynced =>
      'La paie n\'a pas encore été téléchargée sur cette tablette ; ce qui s\'affiche peut être incomplet.';

  @override
  String payrollToastPayoutPolicy(String rate) {
    return 'Taux de versement du mois : $rate %';
  }

  @override
  String get payrollToastArrearsPrioritized => 'Arriéré à solder en priorité';

  @override
  String get payrollToastArrearsUnprioritized => 'Priorité retirée';

  @override
  String payrollToastAdvanceRequested(String amount) {
    return 'Demande de $amount déposée · en attente de validation';
  }

  @override
  String get payrollAdvanceExpenseTitle => 'Avance au personnel';

  @override
  String payrollToastVariables(String name) {
    return 'Éléments variables enregistrés — $name';
  }

  @override
  String get payrollToastSubmitted =>
      'Soumission enregistrée — elle part à la prochaine synchronisation';

  @override
  String get payrollToastValidated =>
      'Validation enregistrée — la paie sera verrouillée à la confirmation du serveur';

  @override
  String get payrollToastReturned => 'Paie renvoyée à l\'économe';

  @override
  String get payrollToastReopened => 'Réouverture enregistrée';

  @override
  String payrollToastPaid(String amount, String name) {
    return '$amount versés à $name';
  }

  @override
  String get payrollToastPayCancelled => 'Versement annulé';

  @override
  String payrollToastAdvance(String amount, String name) {
    return 'Avance de $amount accordée à $name';
  }

  @override
  String get payrollToastAdvanceCancelled => 'Avance annulée';

  @override
  String get payrollToastProfile => 'Profil de paie enregistré';

  @override
  String get payrollToastSettings => 'Barème de paie enregistré';

  @override
  String get payrollToastWriteFailed => 'L\'écriture a échoué sur la tablette.';

  @override
  String get payrollToastShared => 'Bulletin ouvert dans WhatsApp';

  @override
  String get payrollToastDownloaded => 'Bulletin téléchargé';

  @override
  String get payrollToastOffline =>
      'Le bulletin scellé se télécharge en ligne.';

  @override
  String get payrollRuleNotEditable => 'La paie n\'est plus en brouillon.';

  @override
  String get payrollRuleWrongPhase =>
      'Ce geste ne part pas de l\'état actuel de la paie.';

  @override
  String get payrollRuleReasonRequired => 'Le motif est obligatoire.';

  @override
  String get payrollRuleWorkedDaysOutOfRange =>
      'Les jours prestés vont de 0 au nombre de jours du mois.';

  @override
  String get payrollRuleOvertimeNotAllowed =>
      'Un vacataire n\'a pas d\'heures supplémentaires.';

  @override
  String get payrollRuleInvalidAmount => 'Montant invalide.';

  @override
  String get payrollRuleInvalidInstallments =>
      'Une avance se rembourse en 1 à 4 mois.';

  @override
  String get payrollRuleMonthLocked =>
      'La paie de ce mois est déjà soumise ou validée.';

  @override
  String get payrollRuleNoContract =>
      'Cet agent n\'a pas de contrat qui le paie ce mois-là.';

  @override
  String get payrollRuleAlreadyDeducted =>
      'Une échéance de cette avance est déjà retenue : elle ne s\'annule plus.';

  @override
  String get payrollRuleNotValidated =>
      'La paie doit être validée par le serveur avant tout versement.';

  @override
  String get payrollRuleNothingToDisburse => 'Rien à verser pour cet agent.';

  @override
  String get payrollRuleExceedsBalance =>
      'Ce versement dépasse ce qui reste dû sur ce salaire.';

  @override
  String get payrollRuleFollowsExpense =>
      'Cette avance est née d\'une dépense : elle se gère dans les Dépenses.';

  @override
  String get payrollRuleAdvanceTypeMissing =>
      'Le type de dépense « Avance au personnel » n\'est pas encore disponible.';

  @override
  String get payrollRuleAlreadyDisbursed =>
      'Ce salaire est déjà entièrement versé.';

  @override
  String get payrollRuleSignatureRequired =>
      'Faites signer l\'état d\'émargement.';

  @override
  String get payrollRuleMobileDetails =>
      'Choisissez l\'opérateur et saisissez un numéro complet.';

  @override
  String get payrollRuleInvalidReference =>
      'La référence compte au moins 6 caractères.';

  @override
  String get payrollRuleBankDetails =>
      'Saisissez la banque et la référence du virement.';

  @override
  String get payrollDecrease => 'Moins';

  @override
  String get payrollIncrease => 'Plus';

  @override
  String get payrollToastDownloadFailed =>
      'Le bulletin n\'a pas pu être téléchargé.';

  @override
  String get payrollToastRenderBusy =>
      'Le serveur compose déjà un long document : réessayez dans un instant.';

  @override
  String payrollPayslipFileName(String month) {
    return 'bulletin-$month';
  }

  @override
  String payrollPayslipsFileName(String month) {
    return 'bulletins-$month';
  }

  @override
  String get payrollPayslipSealed => 'Bulletin scellé';

  @override
  String get payrollAwaitingFrozen =>
      'Paie validée : ses montants figés arrivent à la prochaine synchronisation. Aucun versement avant.';

  @override
  String get payrollAdvanceNeedAgent => 'Choisissez l\'agent.';

  @override
  String get payrollAdvanceNeedReason => 'Choisissez le motif.';

  @override
  String payrollAdvanceAmountIn(String symbol) {
    return 'Montant * ($symbol)';
  }

  @override
  String payrollTotalIn(String currency) {
    return 'Total · $currency';
  }

  @override
  String get payrollRuleLaterLocked =>
      'Un mois plus récent est déjà soumis ou validé.';

  @override
  String get payrollRuleMonthOutOfRange =>
      'Ce mois est hors de la période de paie de l\'école.';

  @override
  String get payrollRuleInvalidData =>
      'Saisie refusée par le serveur : vérifiez-la.';

  @override
  String get payrollRuleAlreadyCancelled => 'Déjà annulé.';

  @override
  String get payrollRuleForbidden =>
      'Votre compte n\'a pas le droit de faire ce geste.';

  @override
  String get payrollRuleParentRefused =>
      'La fiche de l\'agent a été refusée : elle n\'arrivera jamais au serveur.';

  @override
  String get payrollAdvanceStatusCarried => 'Reportée';

  @override
  String get absenceReasonMedicalAppointment => 'Rendez-vous médical';

  @override
  String get absenceReasonTransport => 'Problème de transport';

  @override
  String get absenceReasonBereavement => 'Deuil';

  @override
  String get absenceReasonBadWeather => 'Intempéries';

  @override
  String get classPresencePickClass => 'Choisir la classe';

  @override
  String get classPresencePickerEyebrow => 'Présences';

  @override
  String classPresenceClassMeta(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$level · $_temp0';
  }

  @override
  String classPresenceStudentsShort(int count) {
    return '$count él.';
  }

  @override
  String get classPresenceNoClassTitle =>
      'Choisissez la classe dont vous faites l\'appel';

  @override
  String get classPresenceNoClassMessage =>
      'L\'appel se fait par classe, depuis la tablette — même sans réseau.';

  @override
  String get classPresenceNoClassesTitle => 'Aucune classe sur la tablette';

  @override
  String get classPresenceNoClassesMessage =>
      'Les classes de l\'année arrivent avec la synchronisation.';

  @override
  String classPresenceEyebrowToday(String classroom) {
    return 'Appel du jour · $classroom';
  }

  @override
  String classPresenceEyebrowPast(String classroom) {
    return 'Appel — jour passé · $classroom';
  }

  @override
  String get classPresenceAllMarked => 'Toute la classe est pointée';

  @override
  String get classPresenceValidate => 'Valider l\'appel';

  @override
  String get classPresenceSearchLabel => 'Rechercher un élève';

  @override
  String get classPresenceSearchPlaceholder => 'Nom, post-nom, prénom';

  @override
  String get classPresenceColStudent => 'Élève';

  @override
  String classPresenceSubtitle(String firstName, int number, String classroom) {
    return '$firstName · N° $number · $classroom';
  }

  @override
  String get classPresenceEmptyFilterTitle => 'Aucun élève dans ce filtre';

  @override
  String classPresenceReportTitle(String classroom) {
    return 'Valider l\'appel — $classroom';
  }

  @override
  String classPresenceReportUnmarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count élèves non pointés seront marqués présents à l\'heure de début',
      one: '1 élève non pointé sera marqué présent à l\'heure de début',
    );
    return '$_temp0';
  }

  @override
  String get classPresenceReportLock =>
      'La validation verrouille la journée : il faudra rouvrir l\'appel pour modifier une présence. Une justification s\'ajoute sans rouvrir.';

  @override
  String get classPresenceValidatedTitle =>
      'Appel validé — présences verrouillées';

  @override
  String classPresenceUpdatedBy(String name, String when) {
    return 'Par $name · mis à jour le $when';
  }

  @override
  String classPresenceUpdatedAt(String when) {
    return 'Mis à jour le $when';
  }

  @override
  String get classPresenceMonthClosedBanner =>
      'Mois clôturé — présences verrouillées';

  @override
  String get classPresenceReopenPastHint =>
      'Seuls le préfet et le directeur de discipline rouvrent l\'appel d\'un jour passé.';

  @override
  String classPresenceRefused(String reason) {
    return 'L\'envoi de l\'appel a été refusé : $reason';
  }

  @override
  String classPresenceToastRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves marqués présents',
      one: '1 élève marqué présent',
    );
    return '$_temp0';
  }

  @override
  String classPresenceToastRemainingAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves marqués absents',
      one: '1 élève marqué absent',
    );
    return '$_temp0';
  }

  @override
  String classPresenceResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$_temp0';
  }

  @override
  String classPresenceToastValidated(String classroom) {
    return 'Appel de la $classroom validé';
  }

  @override
  String get classPresenceToastReopened =>
      'Appel rouvert : la journée se modifie à nouveau';

  @override
  String get classPresenceToastRetried => 'Envoi relancé';

  @override
  String get classPresenceToastDayFrozen =>
      'Appel validé — rouvrez l\'appel pour modifier une présence';

  @override
  String get classPresenceToastDayFrozenNoAmend =>
      'Appel validé — seuls le préfet et le directeur de discipline peuvent le rouvrir';

  @override
  String get classPresenceToastMonthFrozen =>
      'Mois clôturé : ses présences ne se modifient plus';

  @override
  String get classPresenceToastForbidden =>
      'Seuls le titulaire, le préfet et le directeur de discipline font l\'appel.';

  @override
  String get classPresenceToastUnsupported =>
      'Un motif de cette journée est inconnu de cette tablette : mettez l\'application à jour avant de modifier l\'appel.';

  @override
  String get classPresenceTabRegister => 'Registre du jour';

  @override
  String classPresenceTabRegisterSubtitle(int marked, int total) {
    return '$marked / $total élèves';
  }

  @override
  String get classPresenceStudentListTitle => 'Élèves de la classe';

  @override
  String get classPresenceStudentListFilter => 'Filtrer les élèves';

  @override
  String get classPresenceTabStudent => 'Fiche mensuelle';

  @override
  String classPresenceTabStudentSubtitle(String month) {
    return 'Par élève · $month';
  }

  @override
  String get classPresenceTabRecap => 'Récapitulatif du mois';

  @override
  String get classPresenceTabRecapSubtitle => 'Totaux → dossiers & bulletin';

  @override
  String get classPresenceTabRecapSubtitleClosed => 'Transmis aux dossiers';

  @override
  String get classPresenceStudentPickerPlaceholder => 'Rechercher · Prénom Nom';

  @override
  String get classPresenceStudentSheetTitle => 'Fiche mensuelle de présence';

  @override
  String get classPresenceGirl => 'Fille';

  @override
  String get classPresenceBoy => 'Garçon';

  @override
  String get classPresenceToWatch => 'À surveiller';

  @override
  String classPresenceKpiRate(int rate) {
    return '$rate %';
  }

  @override
  String get classPresenceRegisterComplete => 'Registre complet';

  @override
  String classPresenceRecapEyebrow(String classroom) {
    return 'Récapitulatif · $classroom';
  }

  @override
  String classPresenceRecapDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de classe',
      one: '1 jour de classe',
      zero: 'Aucun jour de classe',
    );
    return '$_temp0';
  }

  @override
  String classPresenceRecapStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$_temp0';
  }

  @override
  String get classPresenceTotalLates => 'Retards';

  @override
  String classPresenceLatesValue(int count, int minutes) {
    return '$count · $minutes min';
  }

  @override
  String get classPresenceTotalToWatch => 'Élèves à surveiller';

  @override
  String get classPresenceFilterToWatch => 'À surveiller';

  @override
  String get classPresenceFilterPerfect => 'Assiduité parfaite';

  @override
  String get classPresenceColRate => 'Taux';

  @override
  String get classPresenceColSync => 'Synchro';

  @override
  String get classPresenceRecapLegend =>
      'NJ = non justifiée · J = justifiée · ● à surveiller : 2 absences NJ ou taux < 85 % · touchez une ligne pour ouvrir la fiche';

  @override
  String get classPresenceRecapEmptyFilter => 'Aucun élève trouvé';

  @override
  String get classPresenceClose => 'Clôturer le mois';

  @override
  String classPresenceCloseTitle(String month) {
    return 'Clôturer $month ?';
  }

  @override
  String classPresenceCloseFreeze(String classroom) {
    return 'Les appels de la $classroom se figent : plus aucune présence du mois ne se modifie, justification comprise.';
  }

  @override
  String classPresenceCloseAbsences(int unjustified, int justified) {
    return '$unjustified absences non justifiées et $justified justifiées restent dans la fiche Présence de chaque élève.';
  }

  @override
  String classPresenceCloseToWatch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves à surveiller, signalés dans le récapitulatif',
      one: '1 élève à surveiller, signalé dans le récapitulatif',
      zero: 'Aucun élève à surveiller',
    );
    return '$_temp0';
  }

  @override
  String classPresenceCloseNotMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count jours-élève sans appel seront traités comme présents par défaut',
      one: '1 jour-élève sans appel sera traité comme présent par défaut',
    );
    return '$_temp0';
  }

  @override
  String get classPresenceCloseConfirm => 'Clôturer';

  @override
  String get classPresenceCloseNotEnded =>
      'Le mois en cours se clôture une fois terminé.';

  @override
  String classPresenceClosedOn(String when) {
    return 'Mois clôturé le $when — présences verrouillées';
  }

  @override
  String classPresenceCloseRefused(String reason) {
    return 'La clôture a été refusée : $reason';
  }

  @override
  String classPresenceToastClosed(String month, String classroom) {
    return '$month clôturé · $classroom';
  }

  @override
  String classPresenceCloseOpenDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count journées sont en cours de saisie ou rouvertes : validez-les avant de clôturer le mois.',
      one:
          '1 journée est en cours de saisie ou rouverte : validez-la avant de clôturer le mois.',
    );
    return '$_temp0';
  }

  @override
  String get classPresenceToastRaced =>
      'Cet appel vient d\'être modifié ailleurs : la journée a été relue, refaites votre geste.';

  @override
  String presenceMarkRetryTooltip(String reason) {
    return '$reason — Réessayer';
  }

  @override
  String classPresenceRecapDaysToDate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours de classe à ce jour',
      one: '1 jour de classe à ce jour',
      zero: 'Aucun jour de classe à ce jour',
    );
    return '$_temp0';
  }

  @override
  String get photoEyebrow => 'Photo de l\'élève';

  @override
  String get photoReviewEyebrow => 'Vérifier & recadrer';

  @override
  String photoDialogSemantics(String name) {
    return 'Photo de $name';
  }

  @override
  String get photoCaptureTip =>
      'Visage dans l\'ovale · fond uni · bonne lumière';

  @override
  String get photoSessionTip => 'Visage dans l\'ovale · Espace pour déclencher';

  @override
  String get photoCameraStarting => 'Activation de la caméra…';

  @override
  String get photoCameraAllowHint =>
      'Si le navigateur ou la tablette le demande, autorisez la caméra.';

  @override
  String get photoImport => 'Importer';

  @override
  String get photoShutter => 'Prendre la photo';

  @override
  String get photoSwitchCamera => 'Changer de caméra';

  @override
  String get photoClose => 'Fermer';

  @override
  String get photoRetake => 'Reprendre';

  @override
  String get photoOtherFile => 'Autre fichier';

  @override
  String get photoUse => 'Utiliser cette photo';

  @override
  String get photoZoom => 'Zoom';

  @override
  String get photoSaving => 'Enregistrement de la photo…';

  @override
  String get photoSaved => 'Photo enregistrée';

  @override
  String get photoSavedMessage =>
      'Elle remplace désormais les initiales, et partira au serveur dès que le réseau le permet.';

  @override
  String get photoCameraBlockedTitle => 'Caméra bloquée';

  @override
  String get photoCameraBlockedMessage =>
      'Autorisez-la dans les réglages, ou importez une photo.';

  @override
  String get photoCameraBlockedWebMessage =>
      'Autorisez la caméra pour ce site (icône à gauche de l\'adresse), puis réessayez ; ou importez une photo.';

  @override
  String get photoCameraInsecureTitle => 'Connexion non sécurisée';

  @override
  String get photoCameraInsecureMessage =>
      'Le navigateur n\'ouvre la caméra que sur une adresse en https. Ouvrez l\'application en https, ou importez une photo.';

  @override
  String get photoNoCameraTitle => 'Aucune caméra détectée';

  @override
  String get photoNoCameraMessage =>
      'Importez une photo depuis un fichier ou la galerie.';

  @override
  String get photoBadFileTitle => 'Fichier non pris en charge';

  @override
  String get photoBadFileMessage =>
      'Choisissez une image JPG ou PNG de 8 Mo maximum.';

  @override
  String get photoImportAction => 'Importer une photo';

  @override
  String get photoSaveFailedTitle => 'Photo non enregistrée';

  @override
  String get photoSaveFailedMessage =>
      'La tablette n\'a pas pu la garder. La photo est conservée : réessayez.';

  @override
  String get photoRetry => 'Réessayer';

  @override
  String get photoTake => 'Prendre';

  @override
  String get photoOptional => 'Facultatif';

  @override
  String get photoCrop => 'Recadrer';

  @override
  String get photoRemove => 'Retirer';

  @override
  String get photoRemoveConfirm => 'Retirer la photo ?';

  @override
  String get photoRemoveConfirmMessage =>
      'Les initiales seront affichées à la place.';

  @override
  String get photoNo => 'Non';

  @override
  String get photoCancel => 'Annuler';

  @override
  String get photoManagedBySecretariat => 'Gérée par le secrétariat';

  @override
  String get photoDraftPending => 'Enregistrée avec l\'étape';

  @override
  String get photoPendingSync => 'En attente d\'envoi';

  @override
  String get photoRejected => 'Photo refusée par le serveur';

  @override
  String get photoMenuRetake => 'Reprendre la photo';

  @override
  String get photoMenuImport => 'Importer un fichier';

  @override
  String get photoMenuRemove => 'Retirer la photo';

  @override
  String get photoAddTooltip => 'Ajouter une photo';

  @override
  String get photoRecapMissing => 'Non renseignée — facultatif';

  @override
  String get photoRecapAdded => 'Ajoutée';

  @override
  String get photoSessionButton => 'Séance photo';

  @override
  String get photoSessionChooseClass => 'Choisir la classe';

  @override
  String photoSessionMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sans photo',
      one: '1 sans photo',
    );
    return '$_temp0';
  }

  @override
  String photoSessionStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$_temp0';
  }

  @override
  String photoSessionComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return 'Classe complète · $_temp0';
  }

  @override
  String get photoSessionOnlyMissing => 'Uniquement les élèves sans photo';

  @override
  String photoSessionStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return 'Commencer · $_temp0';
  }

  @override
  String get photoSessionPickClass => 'Choisissez une classe';

  @override
  String get photoSessionAllDoneTitle => 'Toute la classe a sa photo';

  @override
  String get photoSessionAllDoneMessage => 'Refaire les photos reste possible.';

  @override
  String get photoSessionIncludeAll => 'Inclure toute la classe';

  @override
  String photoSessionProgress(int index, int total) {
    return 'ÉLÈVE $index SUR $total';
  }

  @override
  String get photoSessionSkip => 'Passer';

  @override
  String get photoSessionAbsent => 'Absent';

  @override
  String get photoSessionImportForStudent =>
      'Importer un fichier pour cet élève';

  @override
  String get photoSessionImportInstead =>
      'La séance continue : importez une photo pour chaque élève.';

  @override
  String get photoSessionFlash => 'Photo prise · élève suivant…';

  @override
  String get photoSessionFlashQueued =>
      'Photo mise en file — envoi au retour du réseau';

  @override
  String get photoSessionFinish => 'Terminer';

  @override
  String photoSessionHandled(int done, int total) {
    return '$done / $total';
  }

  @override
  String photoSessionQueueTitle(String className) {
    return 'File · $className';
  }

  @override
  String photoSessionQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'Aucune photo',
    );
    return '$_temp0';
  }

  @override
  String get photoStatusTodo => 'À photographier';

  @override
  String get photoStatusSending => 'Envoi…';

  @override
  String get photoStatusDone => 'Photographié';

  @override
  String get photoStatusQueued => 'En file';

  @override
  String get photoStatusAbsent => 'Absent';

  @override
  String get photoStatusSkipped => 'Passé';

  @override
  String photoSessionOfflineBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos en file',
      one: '1 photo en file',
    );
    return 'Hors connexion — $_temp0 sur ce poste. Envoi automatique au retour du réseau ; continuez la séance.';
  }

  @override
  String photoSessionDoneTitle(String className) {
    return 'Séance terminée · $className';
  }

  @override
  String get photoSessionDoneCount => 'Photographiés';

  @override
  String get photoSessionAbsentCount => 'Absents';

  @override
  String get photoSessionSkippedCount => 'Passés';

  @override
  String photoSessionResume(int count) {
    return 'Reprendre absents & passés ($count)';
  }

  @override
  String photoSessionPendingWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos en attente d\'envoi',
      one: '1 photo en attente d\'envoi',
    );
    return '$_temp0 — ne videz pas le cache de ce poste.';
  }

  @override
  String get photoSessionLoadErrorTitle => 'Classes indisponibles';

  @override
  String get photoSessionLoadErrorMessage =>
      'Les classes de l\'année n\'ont pas pu être lues sur ce poste.';

  @override
  String get photoCropUnavailable =>
      'La photo d\'origine n\'est pas sur ce poste : reconnectez-vous pour la recadrer.';

  @override
  String get subMenuCourseProgramme => 'Mes cours';

  @override
  String get programmeBackToCourses => 'Mes cours';

  @override
  String programmeChapitresCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
      zero: 'Aucun chapitre',
    );
    return '$_temp0';
  }

  @override
  String programmeSeancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances prévues',
      one: '1 séance prévue',
      zero: 'Aucune séance prévue',
    );
    return '$_temp0';
  }

  @override
  String programmeEvaluationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count évaluations',
      one: '1 évaluation',
      zero: 'Aucune évaluation',
    );
    return '$_temp0';
  }

  @override
  String get programmeProgressTitle => 'Avancement du programme';

  @override
  String programmeProgressDone(int done, int total) {
    return '$done/$total chapitres terminés';
  }

  @override
  String programmeProgressDetail(int enCours, int aVenir) {
    return '$enCours en cours · $aVenir à venir';
  }

  @override
  String programmeProgressA11y(int percent) {
    return 'Avancement : $percent %';
  }

  @override
  String get programmeChapitresTitle => 'Chapitres';

  @override
  String get programmeChapitresSubtitle => 'dans l\'ordre de progression';

  @override
  String get chapitreStatutPlanifie => 'Planifié';

  @override
  String get chapitreStatutEnCours => 'En cours';

  @override
  String get chapitreStatutTermine => 'Terminé';

  @override
  String chapitreRowSeances(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances',
      one: '1 séance',
      zero: 'Aucune séance',
    );
    return '$_temp0';
  }

  @override
  String chapitreRowObjectifs(int done, int total) {
    return '$done/$total objectifs';
  }

  @override
  String chapitreRowBlocs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocs de contenu',
      one: '1 bloc de contenu',
      zero: 'Aucun bloc',
    );
    return '$_temp0';
  }

  @override
  String chapitreRowEvaluations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count évaluations',
      one: '1 évaluation',
      zero: 'Aucune évaluation',
    );
    return '$_temp0';
  }

  @override
  String chapitreRowNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return '$_temp0';
  }

  @override
  String get chapitreActionMoveUp => 'Monter';

  @override
  String get chapitreActionMoveDown => 'Descendre';

  @override
  String get chapitreActionEdit => 'Modifier';

  @override
  String get chapitreActionDelete => 'Supprimer';

  @override
  String get chapitreActionMore => 'Plus d\'actions';

  @override
  String chapitreActionOpen(int numero, String titre) {
    return 'Ouvrir le chapitre $numero : $titre';
  }

  @override
  String get programmeFabNewChapitre => 'Nouveau chapitre';

  @override
  String get programmeEmptyTitle => 'Programme vide';

  @override
  String get programmeEmptyMessage =>
      'Ce cours n\'a pas encore de chapitre. Découpez le programme annuel en chapitres pour suivre l\'avancement et rattacher les évaluations.';

  @override
  String get programmeEmptyAction => 'Créer un chapitre';

  @override
  String get programmeEmptyReadOnlyMessage =>
      'Ce cours n\'a pas encore de chapitre.';

  @override
  String get programmeLoadingA11yLabel => 'Chargement du programme';

  @override
  String get programmeErrorTitle => 'Programme illisible';

  @override
  String get programmeErrorMessage =>
      'Le programme n\'a pas pu être lu sur cette tablette.';

  @override
  String get programmeDeleteTitle => 'Supprimer le chapitre ?';

  @override
  String programmeDeleteMessage(String titre) {
    return '« $titre » sera retiré du programme. Les évaluations qui y étaient rattachées restent en place, mais perdent ce rattachement.';
  }

  @override
  String get programmeDeleteConfirm => 'Supprimer';

  @override
  String get programmeChapitreDeleted => 'Chapitre supprimé';

  @override
  String get programmeWriteFailed =>
      'L\'enregistrement a échoué sur la tablette.';

  @override
  String get syncAggregateChapitre => 'Chapitre du programme';

  @override
  String get syncAggregateChapitreOrdre => 'Ordre des chapitres';

  @override
  String get syncAggregateChapitreNote => 'Note de séance';

  @override
  String get syncAggregateChapitreRessource => 'Ressource de chapitre';

  @override
  String documentCaptureLimitsWithWord(int maxMegabytes) {
    return 'JPEG, PNG, PDF ou Word · $maxMegabytes Mo au plus';
  }

  @override
  String get documentCaptureImportFile => 'Importer un fichier';

  @override
  String get documentCaptureImportFileHint =>
      'Un PDF ou un document Word déjà sur la tablette';

  @override
  String get chapitreFormNewTitle => 'Nouveau chapitre';

  @override
  String get chapitreFormEditTitle => 'Modifier le chapitre';

  @override
  String chapitreFormEyebrow(String branche, String classe) {
    return '$branche — $classe';
  }

  @override
  String get chapitreFormGroupIdentification => 'Identification';

  @override
  String get chapitreFormGroupPedagogie => 'Pédagogie';

  @override
  String get chapitreFormGroupPlanification => 'Planification';

  @override
  String get chapitreFormAdd => 'Ajouter';

  @override
  String get chapitreFormTitreLabel => 'Titre du chapitre';

  @override
  String get chapitreFormTitreHint => 'Ex. Fractions et décimaux';

  @override
  String get chapitreFormTitreRequired =>
      'Le titre du chapitre est obligatoire.';

  @override
  String get chapitreFormTitreTooShort => 'Au moins 3 caractères.';

  @override
  String get chapitreFormResumeLabel => 'Résumé';

  @override
  String get chapitreFormResumeHint =>
      'Ce que couvre le chapitre, en une ou deux phrases';

  @override
  String get chapitreFormObjectifsLabel => 'Objectifs d\'apprentissage';

  @override
  String get chapitreFormObjectifHint =>
      'Ex. Résoudre une équation du 1er degré';

  @override
  String get chapitreFormObjectifRemove => 'Retirer cet objectif';

  @override
  String get chapitreFormStrategiesLabel => 'Stratégies d\'intervention';

  @override
  String get chapitreFormStrategyHint =>
      'Autre stratégie (ex. Tutorat entre pairs)';

  @override
  String get chapitreStrategy1 => 'Exposé magistral';

  @override
  String get chapitreStrategy2 => 'Démonstration au tableau';

  @override
  String get chapitreStrategy3 => 'Travail en groupe';

  @override
  String get chapitreStrategy4 => 'Apprentissage par problèmes';

  @override
  String get chapitreStrategy5 => 'Questionnement dialogué';

  @override
  String get chapitreStrategy6 => 'Exercices gradués';

  @override
  String get chapitreStrategy7 => 'Pédagogie différenciée';

  @override
  String get chapitreStrategy8 => 'Remédiation';

  @override
  String get chapitreStrategy9 => 'Jeu de rôle';

  @override
  String get chapitreStrategy10 => 'Sortie / observation de terrain';

  @override
  String get chapitreFormRessourcesLabel => 'Ressources éducatives';

  @override
  String get ressourceEditorEmpty =>
      'Joindre un document, un lien ou une référence de manuel';

  @override
  String get ressourceTypeRadioLabel => 'Type de ressource';

  @override
  String get ressourceTypeDocument => 'Document';

  @override
  String get ressourceTypeLien => 'Lien';

  @override
  String get ressourceTypeManuel => 'Manuel';

  @override
  String get ressourceNomLabel => 'Intitulé';

  @override
  String get ressourceNomHintDocument => 'Ex. Fiche d\'exercices n°2';

  @override
  String get ressourceNomHintLien => 'Ex. Vidéo — les fractions expliquées';

  @override
  String get ressourceNomHintManuel => 'Ex. Mathématiques 7e — Éd. CRP';

  @override
  String get ressourceUrlLabel => 'Adresse (URL)';

  @override
  String get ressourceUrlInvalid =>
      'Adresse invalide — elle doit commencer par http:// ou https://';

  @override
  String get ressourceReferenceLabel => 'Référence (pages, chapitre)';

  @override
  String get ressourceReferenceHint => 'Ex. p. 42 à 57';

  @override
  String get ressourceChooseFile => 'Choisir un fichier';

  @override
  String get ressourceReplaceFile => 'Remplacer le fichier';

  @override
  String ressourceFileHint(int maxMegabytes) {
    return 'PDF, Word, image — $maxMegabytes Mo max';
  }

  @override
  String get ressourceCaptureTitle => 'Document du chapitre';

  @override
  String get ressourceAddConfirm => 'Ajouter la ressource';

  @override
  String get ressourceRemove => 'Retirer la ressource';

  @override
  String ressourceDetail(String type, String detail) {
    return '$type · $detail';
  }

  @override
  String get chapitreFormStatutLabel => 'État d\'avancement';

  @override
  String get chapitreFormSousPeriodeLabel => 'Rattachement';

  @override
  String get chapitreFormSousPeriodeNone => 'Non rattaché';

  @override
  String get chapitreFormSeancesLabel => 'Nombre de séances prévues';

  @override
  String get chapitreFormSeancesInvalid => 'Nombre invalide.';

  @override
  String get chapitreFormRequiredLegend =>
      'Champ obligatoire — le reste peut être complété plus tard.';

  @override
  String get chapitreFormCreate => 'Créer le chapitre';

  @override
  String get chapitreFormSave => 'Enregistrer';

  @override
  String programmeChapitreCreated(String titre) {
    return 'Chapitre « $titre » créé';
  }

  @override
  String programmeChapitreUpdated(String titre) {
    return 'Chapitre « $titre » mis à jour';
  }

  @override
  String get ressourceKeepFailed =>
      'Une ressource n\'a pas pu être gardée sur la tablette.';

  @override
  String get chapitreDetailEyebrow => 'Chapitre';

  @override
  String chapitreChipObjectifs(int done, int total) {
    return '$done/$total objectifs atteints';
  }

  @override
  String chapitreQuickStatut(String label) {
    return 'Marquer « $label »';
  }

  @override
  String get chapitreSectionObjectifs => 'Objectifs';

  @override
  String get chapitreSectionStrategies => 'Stratégies d\'intervention';

  @override
  String get chapitreSectionNotes => 'Notes de cours';

  @override
  String get chapitreSectionRessources => 'Ressources';

  @override
  String get chapitreSectionEvaluations => 'Évaluations liées';

  @override
  String get chapitreObjectifsEmpty =>
      'Aucun objectif défini — ajoutez-en via « Modifier ».';

  @override
  String get chapitreStrategiesEmpty =>
      'Aucune stratégie définie — précisez comment ce chapitre sera enseigné.';

  @override
  String get chapitreNotesEmpty =>
      'Aucune note pour ce chapitre. Consignez ici ce qui s\'est passé en séance.';

  @override
  String get chapitreRessourcesEmpty => 'Aucune ressource attachée.';

  @override
  String get chapitreEvaluationsEmpty =>
      'Aucune évaluation ne porte sur ce chapitre.';

  @override
  String get chapitreNoteAdd => 'Ajouter une note';

  @override
  String get chapitreNoteHint =>
      'Observation de séance, rappel, point à reprendre…';

  @override
  String chapitreNoteDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get chapitreNoteDelete => 'Supprimer la note';

  @override
  String get chapitreNoteAdded => 'Note de cours ajoutée';

  @override
  String get chapitreNoteDeleted => 'Note supprimée';

  @override
  String get chapitreNoteUndo => 'Annuler';

  @override
  String chapitreRessourceOpen(String nom) {
    return 'Ouvrir $nom';
  }

  @override
  String get chapitreRessourceNotPreviewable =>
      'Ce type de fichier ne s\'ouvre pas sur la tablette.';

  @override
  String get chapitreRessourceUnavailable =>
      'Le fichier n\'a pas pu être ouvert. Vérifiez la connexion, puis réessayez.';

  @override
  String chapitreEvaluationLine(DateTime date, String max) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString · /$max pts';
  }

  @override
  String get chapitreBlankTitle => 'Chapitre non renseigné';

  @override
  String get chapitreBlankMessage =>
      'Ce chapitre n\'a ni objectif, ni note, ni ressource. Complétez-le pour en garder la trace d\'une année sur l\'autre.';

  @override
  String get chapitreBlankAction => 'Compléter le chapitre';

  @override
  String get chapitreErrorTitle => 'Chapitre illisible';

  @override
  String get chapitreErrorMessage =>
      'Ce chapitre n\'a pas pu être lu sur cette tablette. Il a peut-être été supprimé.';

  @override
  String get chapitreLoadingA11yLabel => 'Chargement du chapitre';

  @override
  String get chapitreAwaitingDownloadHint =>
      'Ce chapitre se télécharge ; il pourra être modifié une fois synchronisé.';

  @override
  String get chapitreContenuSaved => 'Contenu enregistré';

  @override
  String get chapitreSectionContenu => 'Contenu du cours';

  @override
  String get contenuWrite => 'Rédiger';

  @override
  String get contenuDone => 'Terminer';

  @override
  String get contenuEmpty =>
      'Rédigez le contenu du chapitre : sections, notions, points à retenir, exemples.';

  @override
  String get contenuStart => 'Rédiger le contenu';

  @override
  String get contenuAddBloc => 'Ajouter un bloc';

  @override
  String get blocTypeTitre => 'Titre';

  @override
  String get blocTypeParagraphe => 'Paragraphe';

  @override
  String get blocTypeListe => 'Liste';

  @override
  String get blocTypeEncadre => 'À retenir';

  @override
  String get blocTypeExemple => 'Exemple';

  @override
  String get blocLabelTitre => 'Titre de section';

  @override
  String get blocLabelListe => 'Liste à puces';

  @override
  String get blocLabelExemple => 'Exemple / exercice';

  @override
  String get blocHintTitre => 'Titre de la section';

  @override
  String get blocHintParagraphe => 'Rédigez le paragraphe';

  @override
  String get blocHintListe => 'Un élément par ligne';

  @override
  String get blocHintEncadre => 'Ce que l\'élève doit retenir.';

  @override
  String get blocHintExemple => 'Décrivez l\'exemple ou l\'exercice.';

  @override
  String get blocMoveUp => 'Monter le bloc';

  @override
  String get blocMoveDown => 'Descendre le bloc';

  @override
  String get blocDelete => 'Supprimer le bloc';

  @override
  String contenuTooManyBlocs(int max) {
    return 'Le contenu est limité à $max blocs.';
  }

  @override
  String get contenuTooHeavy =>
      'Le contenu est trop long pour être enregistré : raccourcissez-le.';

  @override
  String get ressourceUrlHint => 'https://…';

  @override
  String chapitreFormObjectifLabel(int numero) {
    return 'Objectif $numero';
  }

  @override
  String get suspensionBadge => 'Désactivé';

  @override
  String get suspensionToggleLabel => 'Afficher les désactivés';

  @override
  String get suspensionStartSelection => 'Désactiver des élèves';

  @override
  String get suspensionCancel => 'Annuler';

  @override
  String suspensionSelectStudent(String name) {
    return 'Sélectionner $name';
  }

  @override
  String get suspensionDialogEyebrow => 'Suspension temporaire';

  @override
  String suspensionDialogTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Désactiver $count élèves',
      one: 'Désactiver l\'élève',
    );
    return '$_temp0';
  }

  @override
  String suspensionDialogInfoLead(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Effet aujourd\'hui, $dateString.';
  }

  @override
  String get suspensionDialogInfoBody =>
      'L\'élève sort des listes d\'appel, de la saisie des notes et de la facturation à venir. Dossier, notes et paiements déjà enregistrés sont conservés — réactivation possible à tout moment.';

  @override
  String get suspensionReasonLabel => 'Motif (facultatif)';

  @override
  String get suspensionReasonNone => 'Aucun motif';

  @override
  String get suspensionReasonMedical => 'Raison médicale';

  @override
  String get suspensionReasonFamily => 'Convenance familiale';

  @override
  String get suspensionReasonDisciplinary => 'Mesure disciplinaire';

  @override
  String get suspensionReasonProlongedAbsence => 'Absence prolongée';

  @override
  String get suspensionReasonOther => 'Autre';

  @override
  String get suspensionPrecisionLabel => 'Précision (facultative)';

  @override
  String get suspensionPrecisionHint => 'ex. retour prévu après les congés';

  @override
  String suspensionConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Désactiver $count élèves',
      one: 'Désactiver',
    );
    return '$_temp0';
  }

  @override
  String get suspensionBusy => 'Désactivation…';

  @override
  String suspensionDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves désactivés',
      one: 'Élève désactivé',
    );
    return '$_temp0';
  }

  @override
  String get suspensionWriteFailed =>
      'Rien n\'a été modifié : la tablette n\'a pas pu enregistrer le geste. Votre saisie est conservée.';

  @override
  String suspensionStudentsSummary(int count, String names) {
    return '$count élèves · $names';
  }

  @override
  String suspensionClassLabel(String name) {
    return 'Classe $name';
  }

  @override
  String suspensionSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'depuis le $dateString';
  }

  @override
  String reactivationDialogTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Réactiver $count élèves',
      one: 'Réactiver l\'élève',
    );
    return '$_temp0';
  }

  @override
  String get reactivationSinceLabel => 'Désactivé le';

  @override
  String get reactivationReasonLabel => 'Motif';

  @override
  String get reactivationInfo =>
      'L\'élève réapparaît dès maintenant dans sa classe, les appels, la saisie des notes et la facturation.';

  @override
  String get reactivationConfirm => 'Réactiver';

  @override
  String get reactivationBusy => 'Réactivation…';

  @override
  String reactivationDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves réactivés',
      one: 'Élève réactivé',
    );
    return '$_temp0';
  }

  @override
  String suspensionDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String suspensionBannerHeadline(
    DateTime date,
    String reason,
    String precision,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    String _temp0 = intl.Intl.selectLogic(reason, {
      'none': '',
      'other': ' · $reason',
    });
    String _temp1 = intl.Intl.selectLogic(precision, {
      'none': '',
      'other': ' — $precision',
    });
    return 'Élève désactivé depuis le $dateString$_temp0$_temp1.';
  }

  @override
  String get suspensionBannerEffects =>
      'Masqué des appels, de la saisie des notes et de la facturation à venir.';

  @override
  String get suspensionBannerRefused =>
      'La réactivation a été refusée par le serveur : l\'élève reste désactivé. Réessayez, ou contactez l\'administrateur.';

  @override
  String suspensionMemberAction(String name) {
    return 'Désactiver $name';
  }

  @override
  String suspensionDoneClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves désactivés · retirés de l\'effectif',
      one: 'Élève désactivé · retiré de l\'effectif',
    );
    return '$_temp0';
  }

  @override
  String get suspensionNoEnrollment =>
      'Le dossier d\'inscription de cet élève n\'est pas sur la tablette : synchronisez avant de le désactiver.';

  @override
  String suspendedSectionTitle(int count) {
    return 'Élèves désactivés · $count';
  }

  @override
  String get suspendedSectionSubtitle =>
      'Hors effectif des classes tant qu\'ils ne sont pas réactivés.';

  @override
  String suspendedMemberLine(
    String firstName,
    String classroom,
    DateTime date,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$firstName · $classroom · depuis le $dateString';
  }

  @override
  String get editiqueViewerSheetTitle => 'Fiche d\'inscription';

  @override
  String get documentsHintSheet =>
      'Le dossier d\'inscription signé : identité, scolarité, tuteurs et frais. Une seule fiche en vigueur ; une correction du dossier en scelle une nouvelle.';

  @override
  String get enrollmentSheetAction => 'Fiche d\'inscription';

  @override
  String get enrollmentSheetOfflineNone =>
      'Hors ligne : aucune fiche d\'inscription n\'est gardée sur la tablette pour cet élève.';

  @override
  String suspensionReasonLine(String reason, String precision) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'none': '—',
      'other': '$reason',
    });
    String _temp1 = intl.Intl.selectLogic(precision, {
      'none': '',
      'other': ' · $precision',
    });
    return '$_temp0$_temp1';
  }

  @override
  String suspensionBadgeTooltip(String reason, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    String _temp0 = intl.Intl.selectLogic(reason, {
      'none': '',
      'other': '$reason · ',
    });
    return '${_temp0}depuis le $dateString';
  }

  @override
  String get resultatsErrorSuspendedTitle => 'Élève désactivé';

  @override
  String get resultatsErrorSuspendedMessage =>
      'Ses résultats ne sont pas calculés tant qu\'il est désactivé. Réactivez-le depuis sa fiche d\'inscription pour les retrouver.';

  @override
  String get journalDateEyebrow => 'Date';

  @override
  String journalHeaderDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get journalTodayMarker => '● aujourd\'hui';

  @override
  String get journalPreviousDay => 'Jour précédent';

  @override
  String get journalNextDay => 'Jour suivant';

  @override
  String get journalToday => 'Aujourd\'hui';

  @override
  String journalCounterValue(int filled, int total) {
    return '$filled/$total';
  }

  @override
  String journalCounterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'séances renseignées',
      one: 'séance renseignée',
    );
    return '$_temp0';
  }

  @override
  String journalPageNumber(int number) {
    return 'N° $number';
  }

  @override
  String get journalColumnHour => 'Heure';

  @override
  String get journalColumnBranch => 'Branche';

  @override
  String get journalColumnCb => 'C.B';

  @override
  String get journalColumnCbTooltip => 'Compétence de base';

  @override
  String get journalColumnObjectif => 'Objectif d\'apprentissage';

  @override
  String get journalColumnContenu => 'Contenu';

  @override
  String get journalColumnContenuSub => 'Matière / Sujet';

  @override
  String get journalColumnStrategie => 'Stratégie d\'intervention';

  @override
  String get journalColumnRessources => 'Ressources';

  @override
  String get journalColumnEvaluation => 'Évaluation';

  @override
  String get journalColumnObservation => 'Observation';

  @override
  String journalRank(int rank) {
    String _temp0 = intl.Intl.pluralLogic(
      rank,
      locale: localeName,
      other: '${rank}e',
      one: '1re',
    );
    return '$_temp0';
  }

  @override
  String journalSlotRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String journalBreak(String start, String end) {
    return '$start – $end · Récréation';
  }

  @override
  String get journalStatusFilled => 'Renseignée';

  @override
  String get journalStatusToPrepare => 'À préparer';

  @override
  String get journalStatusMissing => 'Non renseignée';

  @override
  String get journalStatusRejected => 'À corriger';

  @override
  String journalChapterTag(int number, int seance) {
    return 'Chap. $number · séance $seance';
  }

  @override
  String journalChapterTagShort(int number) {
    return 'Chap. $number';
  }

  @override
  String get journalOffTimetable => 'Hors emploi du temps actuel';

  @override
  String journalLineSemantics(
    String rank,
    String subject,
    String classroom,
    String status,
  ) {
    return '$rank heure, $subject $classroom, $status';
  }

  @override
  String journalCourseTitle(String subject, String classroom) {
    return '$subject · $classroom';
  }

  @override
  String get journalEmptyCell => '—';

  @override
  String get journalEmptyTitle => 'Aucun cours ce jour';

  @override
  String journalEmptyMessage(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Aucune séance n\'est prévue à l\'emploi du temps le $dateString. Le journal se remplit à partir de vos séances du jour.';
  }

  @override
  String journalEmptyNext(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Aller au $dateString';
  }

  @override
  String get journalLoading => 'Chargement du journal';

  @override
  String get journalHelp =>
      'Touchez une séance pour la remplir. Rattachez-la à un chapitre du programme pour en reprendre le contenu.';

  @override
  String get journalErrorTitle => 'Journal illisible';

  @override
  String get journalErrorMessage =>
      'Le journal n\'a pas pu être lu sur cette tablette. Réessayez.';

  @override
  String journalEntryEyebrow(String rank, String slot, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$rank heure · $slot · $dateString';
  }

  @override
  String journalEntryTitle(String subject, String classroom) {
    return '$subject — $classroom';
  }

  @override
  String get journalChapterLabel => 'Chapitre du programme';

  @override
  String get journalChapterNone => '— Hors programme / séance libre';

  @override
  String journalChapterOption(int number, String title, String statut) {
    return '$number. $title ($statut)';
  }

  @override
  String get journalChapterHelpLinked =>
      'Objectif, contenu, stratégies et ressources sont repris du chapitre ; ajustez-les librement.';

  @override
  String get journalChapterHelpFree =>
      'Séance hors programme : elle ne compte pas dans l\'avancement du programme.';

  @override
  String get journalChapterHelpEmpty =>
      'Ce cours n\'a pas encore de chapitre : créez-le dans Cours ▸ Mes cours.';

  @override
  String get journalChapterApply => 'Reprendre du chapitre';

  @override
  String get journalFieldCbLabel => 'C.B — Compétence de base';

  @override
  String get journalFieldContenuLabel => 'Contenu — matière / sujet';

  @override
  String get journalPlaceholderObjectif => 'Être capable de…';

  @override
  String get journalPlaceholderRessources => 'Manuel p. 42, tableau…';

  @override
  String get journalPlaceholderObservation => 'À compléter après la séance…';

  @override
  String get journalRequiredObjectif => 'Indiquez l\'objectif de la séance.';

  @override
  String get journalRequiredContenu => 'Indiquez le contenu de la séance.';

  @override
  String get journalClear => 'Vider la séance';

  @override
  String get journalSave => 'Enregistrer';

  @override
  String journalSaved(String rank) {
    return 'Séance de $rank heure enregistrée';
  }

  @override
  String get journalCleared => 'Séance vidée';

  @override
  String get journalSaveFailed =>
      'La séance n\'a pas pu être enregistrée sur la tablette. Réessayez.';

  @override
  String journalRejectedNotice(String code) {
    return 'Le serveur a refusé cette saisie ($code). Corrigez-la, puis enregistrez à nouveau.';
  }

  @override
  String get subMenuClassJournal => 'Journal de classe';

  @override
  String get journalTeachersTitle => 'Professeurs';

  @override
  String get journalTeacherFilter => 'Filtrer les professeurs';

  @override
  String get journalTeacherLabel => 'Professeur';

  @override
  String get journalTeacherPlaceholder => 'Choisir un professeur';

  @override
  String get journalPickTeacherTitle => 'Choisissez un professeur';

  @override
  String get journalPickTeacherMessage =>
      'Son journal de classe s\'affiche ici, jour par jour, en lecture seule.';

  @override
  String get journalEntryNotFilled => 'Séance pas encore renseignée.';

  @override
  String get journalClose => 'Fermer';

  @override
  String get journalNoTeacherTitle => 'Aucun professeur';

  @override
  String get journalNoTeacherMessage =>
      'L\'école n\'a encore aucun professeur enregistré : il n\'y a pas de journal à lire.';

  @override
  String journalEntryEyebrowNoSlot(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Créneau retiré · $dateString';
  }

  @override
  String get journalSavedNoSlot => 'Séance enregistrée';

  @override
  String journalLineSemanticsNoSlot(
    String subject,
    String classroom,
    String status,
  ) {
    return 'Créneau retiré, $subject $classroom, $status';
  }

  @override
  String journalFieldSemantics(String label, String value) {
    return '$label : $value';
  }

  @override
  String get journalRejectedNoticeNoCode =>
      'Le serveur a refusé cette saisie. Corrigez-la, puis enregistrez à nouveau.';

  @override
  String get journalChapterUnavailable =>
      'Chapitre indisponible sur cette tablette';

  @override
  String get menuCommunication => 'Communication';

  @override
  String get subMenuAnnouncements => 'Communiqués';

  @override
  String get accueilModuleCommunicationDescription =>
      'Informez les parents par WhatsApp : réunions, fermetures, rappels de paiement.';

  @override
  String get communicationListSubtitle =>
      'Rédigez les communiqués aux parents et diffusez-les maintenant ou à l\'heure choisie.';

  @override
  String get communicationCategoryInfo => 'Information';

  @override
  String get communicationCategoryUrgent => 'Urgent';

  @override
  String get communicationCategoryEvent => 'Événement';

  @override
  String get communicationCategoryAdministrative => 'Administratif';

  @override
  String get communicationStatusDraft => 'Brouillon';

  @override
  String get communicationStatusScheduled => 'Programmé';

  @override
  String get communicationStatusSent => 'Envoyé';

  @override
  String get communicationStatusFailed => 'Échec d\'envoi';

  @override
  String get communicationStatusCancelled => 'Annulé';

  @override
  String get communicationGroupDrafts => 'Brouillons';

  @override
  String get communicationGroupScheduled => 'Programmés';

  @override
  String get communicationGroupSent => 'Envoyés';

  @override
  String get communicationGroupFailed => 'Échecs';

  @override
  String communicationGroupHeader(String label, int count) {
    return '$label · $count';
  }

  @override
  String get communicationChannelWhatsapp => 'WhatsApp';

  @override
  String get communicationVariableStudent => 'Nom de l\'élève';

  @override
  String get communicationVariableClassroom => 'Classe';

  @override
  String get communicationVariableAmount => 'Montant dû';

  @override
  String get communicationAudienceSchool => 'Toute l\'école';

  @override
  String communicationAudienceLevelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count niveaux',
      one: '1 niveau',
    );
    return '$_temp0';
  }

  @override
  String communicationAudienceClassroomsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 classe',
    );
    return '$_temp0';
  }

  @override
  String communicationAudienceStudentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$_temp0';
  }

  @override
  String get communicationAudienceRecovery => 'Liste du recouvrement';

  @override
  String communicationRecoveryFees(String fees) {
    return 'Frais : $fees';
  }

  @override
  String communicationRecoveryTab(String tab) {
    return 'Liste « $tab »';
  }

  @override
  String communicationRecoveryRule(String rule) {
    return 'En ordre : l\'élève qui $rule';
  }

  @override
  String get communicationRecoveryHint =>
      'La liste vient du tableau de bord du recouvrement. Elle est recalculée à l\'envoi : une famille qui a payé entre-temps ne reçoit rien.';

  @override
  String get communicationDeliveriesTitle => 'Communiqués reçus';

  @override
  String get communicationDeliveriesEmpty =>
      'Aucun communiqué envoyé pour cet élève.';

  @override
  String get communicationDeliveriesMore => 'Voir plus';

  @override
  String get communicationDeliveriesReminder => 'Relance';

  @override
  String get communicationDeliveriesParent => 'Parent';

  @override
  String get communicationDeliveriesWhatsappPending => 'WhatsApp en attente';

  @override
  String get communicationDeliveriesWhatsappAccepted => 'WhatsApp remis';

  @override
  String get communicationDeliveriesWhatsappFailed => 'WhatsApp en échec';

  @override
  String get communicationDeliveriesPortal => 'Portail';

  @override
  String get communicationAudienceOverdue => 'Retards de paiement';

  @override
  String communicationReachSentShort(int reached, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$reached messages sur $total',
      one: '$reached message sur 1',
    );
    return '$_temp0';
  }

  @override
  String get communicationToday => 'aujourd\'hui';

  @override
  String get communicationTomorrow => 'demain';

  @override
  String get communicationYesterday => 'hier';

  @override
  String communicationDayAtTime(String day, String time) {
    return '$day · $time';
  }

  @override
  String communicationDatePlanned(String when) {
    return 'Prévu $when';
  }

  @override
  String communicationDateEdited(String when) {
    return 'Modifié $when';
  }

  @override
  String get communicationSearchLabel => 'Rechercher';

  @override
  String get communicationSearchPlaceholder =>
      'Rechercher dans les titres et messages';

  @override
  String get communicationFilterStatus => 'Statut';

  @override
  String get communicationFilterCategory => 'Catégorie';

  @override
  String communicationFilterShown(int shown, int total) {
    return '$shown sur $total';
  }

  @override
  String communicationFilterClear(int count) {
    return 'Effacer ($count)';
  }

  @override
  String get communicationFilterClearAll => 'Effacer les filtres';

  @override
  String get communicationUntitled => 'Sans titre';

  @override
  String get communicationLoading => 'Chargement des communiqués';

  @override
  String get communicationErrorNetworkTitle => 'Connexion impossible';

  @override
  String get communicationErrorNetwork =>
      'Les communiqués se lisent en ligne. Vérifiez la connexion de la tablette, puis réessayez.';

  @override
  String get communicationErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get communicationErrorUnauthorized =>
      'Reconnectez-vous pour continuer.';

  @override
  String get communicationErrorForbiddenTitle => 'Accès refusé';

  @override
  String get communicationErrorForbidden =>
      'Votre compte n\'a pas accès aux communiqués. Si c\'est une erreur, contactez l\'administrateur.';

  @override
  String get communicationErrorServerTitle => 'Le serveur n\'a pas répondu';

  @override
  String get communicationErrorServer =>
      'Une erreur est survenue côté serveur. Réessayez dans un instant.';

  @override
  String get communicationErrorContactAdmin => 'Contacter l\'administrateur';

  @override
  String get communicationErrorReconnect => 'Se reconnecter';

  @override
  String get communicationRetry => 'Réessayer';

  @override
  String communicationErrorIncident(String code) {
    return 'Code incident : $code';
  }

  @override
  String get communicationEmptyTitle => 'Aucun communiqué pour l\'instant';

  @override
  String get communicationEmptyMessage =>
      'Rédigez un premier communiqué pour informer les parents : réunion, fermeture, rappel de paiement…';

  @override
  String get communicationEmptyFilteredTitle =>
      'Aucun communiqué ne correspond';

  @override
  String get communicationEmptyFilteredMessage =>
      'Modifiez la recherche ou retirez des filtres.';

  @override
  String get communicationNew => 'Nouveau communiqué';

  @override
  String get communicationFromTemplate => 'Partir d\'un modèle';

  @override
  String get communicationTemplateButton => 'Modèle';

  @override
  String communicationDateShort(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String communicationClock(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$timeString';
  }

  @override
  String communicationDateSent(String when) {
    return 'Envoyé $when';
  }

  @override
  String get communicationBackToList => 'Communiqués';

  @override
  String get communicationEditTitle => 'Modifier le communiqué';

  @override
  String get communicationSectionContent => 'Contenu';

  @override
  String get communicationSectionContentHint => 'Ce que les parents liront';

  @override
  String get communicationSectionDiffusion => 'Diffusion';

  @override
  String get communicationSectionDiffusionHint => 'Par où, et quand';

  @override
  String get communicationCategoryLabel => 'Catégorie du communiqué';

  @override
  String get communicationTitleLabel => 'Titre';

  @override
  String get communicationTitlePlaceholder =>
      'Ex. Réunion des parents du 2e trimestre';

  @override
  String get communicationTitleRequired => 'Donnez un titre au communiqué.';

  @override
  String get communicationBodyLabel => 'Message';

  @override
  String get communicationBodyPlaceholder => 'Chers parents, …';

  @override
  String get communicationBodyHint =>
      'Les champs insérés sont remplacés pour chaque élève, au moment de l\'envoi.';

  @override
  String get communicationBodyRequired => 'Écrivez le message.';

  @override
  String get communicationBodyRefused =>
      'Le serveur a refusé ce message. Vérifiez-le, puis recommencez.';

  @override
  String communicationUnknownVariable(String tokens, String allowed) {
    return 'Champ inconnu : $tokens. Seuls $allowed sont remplacés.';
  }

  @override
  String get communicationInsert => 'Insérer';

  @override
  String get communicationAmountOnlyOverdue =>
      'Le montant dû n\'existe que dans une relance : Retards de paiement, ou liste du recouvrement.';

  @override
  String get communicationAmountMisplaced =>
      'Le montant dû n\'est connu que dans une relance (Retards de paiement, liste du recouvrement) : retirez-le, ou choisissez Retards de paiement.';

  @override
  String get communicationAmountInTitle =>
      'Le montant dû se place dans le message, pas dans le titre : le titre part en clair dans le WhatsApp.';

  @override
  String get communicationChannelsLabel => 'Canaux';

  @override
  String get communicationNoChannel =>
      'Activez au moins un canal de diffusion.';

  @override
  String get communicationSendLabel => 'Envoi';

  @override
  String get communicationSendNow => 'Maintenant';

  @override
  String get communicationSendLater => 'Programmer';

  @override
  String get communicationScheduleDate => 'Date';

  @override
  String get communicationScheduleTime => 'Heure';

  @override
  String get communicationScheduleNotFuture =>
      'Choisissez un moment dans le futur.';

  @override
  String communicationScheduleHint(String when) {
    return 'Envoi automatique $when (heure de Kinshasa).';
  }

  @override
  String communicationScheduledBanner(String when) {
    return 'Programmé $when. Modifiable jusqu\'à l\'heure d\'envoi.';
  }

  @override
  String communicationFailedBanner(String reason) {
    return 'L\'envoi programmé a échoué : $reason. Corrigez si besoin, puis envoyez ou reprogrammez.';
  }

  @override
  String get communicationFailedNoReason => 'cause non précisée';

  @override
  String get communicationNoticeReloaded =>
      'Ce communiqué a changé entre-temps : sa dernière version a été relue, votre saisie est conservée. Vérifiez, puis recommencez.';

  @override
  String get communicationNoticeLocked =>
      'Ce communiqué est déjà parti ou a été annulé : il ne se modifie plus.';

  @override
  String get communicationSaveAsTemplate => 'Enregistrer comme modèle';

  @override
  String get communicationDelete => 'Supprimer';

  @override
  String get communicationCancelSending => 'Annuler l\'envoi';

  @override
  String get communicationSaveDraft => 'Brouillon';

  @override
  String get communicationSend => 'Envoyer';

  @override
  String get communicationSchedule => 'Programmer';

  @override
  String get communicationSending => 'Envoi…';

  @override
  String get communicationKeep => 'Garder';

  @override
  String get communicationDeleteTitle => 'Supprimer ce brouillon ?';

  @override
  String get communicationDeleteMessage =>
      'Il disparaîtra de la liste. Aucun parent n\'a été prévenu.';

  @override
  String get communicationCancelSendingTitle => 'Annuler l\'envoi ?';

  @override
  String get communicationCancelSendingMessage =>
      'Le communiqué ne partira pas et disparaîtra de la liste.';

  @override
  String get communicationFailureSaveTitle =>
      'L\'enregistrement n\'a pas abouti';

  @override
  String get communicationFailureSendTitle => 'L\'envoi n\'a pas abouti';

  @override
  String get communicationFailureScheduleTitle =>
      'La programmation n\'a pas abouti';

  @override
  String get communicationFailureCancelTitle => 'L\'annulation n\'a pas abouti';

  @override
  String get communicationFailureNetwork =>
      'La tablette n\'a pas pu joindre le serveur. Votre saisie est conservée, et réessayer ne préviendra jamais deux fois les familles.';

  @override
  String get communicationFailureForbidden =>
      'Votre compte n\'a pas le droit d\'envoyer de communiqué.';

  @override
  String get communicationFailureServer =>
      'Le serveur n\'a pas pu traiter la demande. Aucun parent n\'a été notifié.';

  @override
  String get communicationRefusalChannelDisabled =>
      'WhatsApp n\'est pas encore activé pour votre école. Le brouillon reste enregistré ; l\'envoi sera possible dès l\'activation.';

  @override
  String get communicationRefusalNoRecipient =>
      'Aucun message ne peut partir : aucun tuteur de ces élèves n\'a de numéro valide.';

  @override
  String get communicationRefusalIncomplete =>
      'Le communiqué est incomplet. Vérifiez chaque section.';

  @override
  String get communicationToastDraft => 'Brouillon enregistré';

  @override
  String communicationToastScheduled(String when) {
    return 'Communiqué programmé · $when';
  }

  @override
  String get communicationToastScheduledNoDate => 'Communiqué programmé';

  @override
  String communicationToastSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Communiqué envoyé : $count messages',
      one: 'Communiqué envoyé : 1 message',
    );
    return '$_temp0';
  }

  @override
  String get communicationToastSentNoCount => 'Communiqué envoyé';

  @override
  String get communicationToastCancelled => 'Communiqué retiré de la liste';

  @override
  String get communicationSectionAudience => 'Destinataires';

  @override
  String get communicationSectionAudienceHint =>
      'Les tuteurs des élèves ciblés reçoivent chacun un message par élève';

  @override
  String get communicationAudienceModeLabel => 'Mode de ciblage';

  @override
  String get communicationAudienceModeLevels => 'Niveaux';

  @override
  String get communicationAudienceModeClassrooms => 'Classes';

  @override
  String get communicationAudienceModeStudents => 'Élèves';

  @override
  String get communicationAudienceSchoolHint =>
      'Tous les élèves inscrits de l\'année en cours, élèves désactivés exclus.';

  @override
  String get communicationAudienceNeedLevel => 'Choisissez au moins un niveau.';

  @override
  String get communicationAudienceNeedClassroom =>
      'Choisissez au moins une classe.';

  @override
  String get communicationAudienceNeedStudent =>
      'Choisissez au moins un élève.';

  @override
  String get communicationNoClassroom =>
      'Aucune classe sur cette tablette pour l\'année en cours.';

  @override
  String get communicationStudentSearchLabel => 'Rechercher un élève';

  @override
  String get communicationStudentSearchPlaceholder =>
      'Nom, post-nom, prénom ou classe (2 lettres au moins)';

  @override
  String get communicationStudentSearching => 'Recherche…';

  @override
  String communicationStudentSearchFailed(String reason) {
    return 'La recherche n\'a pas abouti. $reason';
  }

  @override
  String communicationStudentNoMatch(String query) {
    return 'Aucun élève ne correspond à « $query ».';
  }

  @override
  String get communicationStudentRemove => 'Retirer';

  @override
  String get communicationStudentUnnamed => 'Élève sélectionné';

  @override
  String get communicationOverdueFee => 'Frais';

  @override
  String get communicationOverdueAllFees => 'Tous les frais';

  @override
  String get communicationOverdueTranche => 'Tranche';

  @override
  String get communicationOverdueAllTranches => 'Toutes les tranches';

  @override
  String get communicationOverdueSince => 'Échu depuis';

  @override
  String get communicationOverdueAnyAge => 'Tout';

  @override
  String communicationOverdueMoreThan(int days) {
    return 'Plus de $days j';
  }

  @override
  String get communicationOverdueRecomputed =>
      'La liste est recalculée à l\'envoi : une famille qui a payé entre-temps ne reçoit rien.';

  @override
  String get communicationReachInvalid =>
      'Choisissez au moins un destinataire.';

  @override
  String get communicationReachLoading => 'Calcul de la portée';

  @override
  String get communicationReachFailed => 'Portée indisponible pour l\'instant.';

  @override
  String communicationReachHeadline(int reachable, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$reachable messages joignables sur $total',
      one: '$reachable message joignable sur 1',
    );
    return '$_temp0';
  }

  @override
  String communicationReachDetail(int students, int guardians) {
    String _temp0 = intl.Intl.pluralLogic(
      students,
      locale: localeName,
      other: '$students élèves',
      one: '1 élève',
    );
    String _temp1 = intl.Intl.pluralLogic(
      guardians,
      locale: localeName,
      other: '$guardians tuteurs',
      one: '1 tuteur',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String communicationReachUnreachable(int messages, int guardians) {
    String _temp0 = intl.Intl.pluralLogic(
      messages,
      locale: localeName,
      other: '$messages messages ne partiront pas',
      one: '1 message ne partira pas',
    );
    String _temp1 = intl.Intl.pluralLogic(
      guardians,
      locale: localeName,
      other: '$guardians tuteurs n\'ont',
      one: '1 tuteur n\'a',
    );
    return '$_temp0 : $_temp1 pas de numéro valide.';
  }

  @override
  String get communicationReachNoOverdue =>
      'Aucun élève en retard sur ces frais. Si vos tarifs n\'ont pas d\'échéance, aucune créance n\'est jamais en retard.';

  @override
  String get communicationPreviewTitle => 'Aperçu parent';

  @override
  String get communicationTabWrite => 'Rédiger';

  @override
  String get communicationPreviewReadingPage => 'Page de lecture';

  @override
  String get communicationPreviewSampleNote =>
      'Exemple pour une famille : les champs insérés sont remplacés pour chaque élève.';

  @override
  String get communicationPreviewChannelOff => 'Canal désactivé';

  @override
  String get communicationPreviewEmptyBody => 'Le message apparaîtra ici.';

  @override
  String communicationPreviewSignature(String school) {
    return 'La Direction · $school';
  }

  @override
  String get communicationSampleGuardian => 'Mme Kabongo';

  @override
  String get communicationSampleSchool => 'Votre école';

  @override
  String get communicationSampleStudent => 'Grâce KABONGO';

  @override
  String get communicationSampleClassroom => '6e A';

  @override
  String get communicationSampleAmount => '85 USD + 20 000 CDF';

  @override
  String communicationWhatsappTemplate(
    String guardian,
    String school,
    String student,
    String title,
  ) {
    return 'Bonjour $guardian, $school vous adresse un communiqué concernant $student : « $title ». Touchez le bouton ci-dessous pour le lire en entier.';
  }

  @override
  String get communicationWhatsappFooter => 'Envoyé via ETEELO CONNECT';

  @override
  String get communicationWhatsappButton => 'Lire le communiqué';

  @override
  String get communicationWhatsappBusiness => 'Compte professionnel';

  @override
  String get communicationConfirmEyebrow => 'Vérifier avant envoi';

  @override
  String communicationConfirmSendTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyer $count messages ?',
      one: 'Envoyer 1 message ?',
    );
    return '$_temp0';
  }

  @override
  String communicationConfirmScheduleTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Programmer $count messages ?',
      one: 'Programmer 1 message ?',
    );
    return '$_temp0';
  }

  @override
  String get communicationConfirmSendTitleUnknown => 'Envoyer ce communiqué ?';

  @override
  String get communicationConfirmScheduleTitleUnknown =>
      'Programmer ce communiqué ?';

  @override
  String get communicationConfirmRecipients => 'Destinataires';

  @override
  String communicationConfirmRecipientsValue(String audience, int students) {
    String _temp0 = intl.Intl.pluralLogic(
      students,
      locale: localeName,
      other: '$students élèves',
      one: '1 élève',
    );
    return '$audience · $_temp0';
  }

  @override
  String get communicationConfirmImmediate => 'Immédiat';

  @override
  String get communicationConfirmIrreversible =>
      'Un communiqué envoyé ne peut plus être modifié ni retiré.';

  @override
  String get communicationConfirmEdit => 'Modifier';

  @override
  String get communicationConfirmSendNow => 'Envoyer maintenant';

  @override
  String get communicationDuplicate => 'Dupliquer';

  @override
  String get communicationDetailMessages => 'Messages partis';

  @override
  String get communicationDetailPersonalised =>
      'Les champs entre accolades ont été personnalisés pour chaque élève.';

  @override
  String get subMenuAnnouncementTemplates => 'Modèles';

  @override
  String get communicationTemplatesSubtitle =>
      'Des textes prêts à réutiliser : catégorie, titre et message, avec leurs champs insérés.';

  @override
  String get communicationTemplatePickTitle => 'Partir d\'un modèle';

  @override
  String get communicationTemplatePickSubtitle =>
      'Le brouillon reprend la catégorie, le titre et le message ; l\'audience et les canaux restent à choisir.';

  @override
  String get communicationTemplatesLoading => 'Chargement des modèles';

  @override
  String get communicationTemplatesEmptyTitle => 'Aucun modèle pour l\'instant';

  @override
  String get communicationTemplatesEmptyMessage =>
      'Enregistrez les communiqués que vous envoyez souvent : rappel de paiement, réunion, fermeture…';

  @override
  String get communicationTemplateCreate => 'Créer un modèle';

  @override
  String get communicationTemplateEditTitle => 'Modifier le modèle';

  @override
  String get communicationTemplateUse => 'Utiliser';

  @override
  String get communicationTemplateEdit => 'Modifier';

  @override
  String get communicationTemplateSave => 'Enregistrer';

  @override
  String get communicationTemplateHint =>
      'Astuce : laissez des repères à compléter, comme [date] ou [lieu].';

  @override
  String get communicationTemplateSaved => 'Modèle enregistré';

  @override
  String communicationTemplateSaveFailed(String reason) {
    return 'Le modèle n\'a pas pu être enregistré. $reason';
  }

  @override
  String get communicationTemplateNeedsText =>
      'Un modèle demande un titre et un message.';

  @override
  String get communicationTemplateDeleteTitle => 'Supprimer ce modèle ?';

  @override
  String get communicationTemplateDeleteMessage =>
      'Les communiqués déjà envoyés ne sont pas touchés.';

  @override
  String get communicationTemplateDeleted => 'Modèle supprimé';

  @override
  String communicationTemplateDeleteFailed(String reason) {
    return 'Le modèle n\'a pas pu être supprimé. $reason';
  }

  @override
  String get communicationCancel => 'Annuler';

  @override
  String get communicationReasonNetwork =>
      'Vérifiez la connexion, puis recommencez.';

  @override
  String get communicationReasonForbidden => 'Votre compte n\'a pas ce droit.';

  @override
  String get communicationReasonServer =>
      'Le serveur n\'a pas pu traiter la demande. Réessayez dans un instant.';

  @override
  String communicationReachFailedBecause(String reason) {
    return 'Portée indisponible. $reason';
  }

  @override
  String communicationJoin(String first, String second) {
    return '$first · $second';
  }

  @override
  String communicationListJoin(String first, String second) {
    return '$first, $second';
  }

  @override
  String get shortcutsHelpTitle => 'Raccourcis clavier';

  @override
  String get shortcutsHelpSearch => 'Aller à la recherche';

  @override
  String get shortcutsHelpSidebar => 'Replier ou déplier le menu';

  @override
  String get shortcutsHelpCreate => 'Nouveau (dossier, dépense, communiqué)';

  @override
  String get shortcutsHelpRefresh => 'Actualiser l\'écran';

  @override
  String get shortcutsHelpPrint => 'Imprimer la pièce affichée';

  @override
  String get shortcutsHelpRows => 'Passer d\'une ligne à l\'autre';

  @override
  String get shortcutsHelpStep => 'Journée ou période précédente, suivante';

  @override
  String get shortcutsHelpOpen => 'Ouvrir la ligne';

  @override
  String get shortcutsHelpSubmit => 'Valider un formulaire';

  @override
  String get shortcutsHelpClose => 'Fermer une fenêtre';

  @override
  String get shortcutsHelpNewTab =>
      'Ouvrir un écran du menu dans un nouvel onglet (web)';

  @override
  String get shortcutsHelpThis => 'Afficher cette aide';

  @override
  String get shortcutsKeyEnter => 'Entrée';

  @override
  String get shortcutsKeyEscape => 'Échap';

  @override
  String get shortcutsKeyClick => 'clic';

  @override
  String get appUpdateAvailable =>
      'Une nouvelle version de l\'application est disponible.';

  @override
  String get appUpdateReload => 'Recharger';

  @override
  String get classesListDownloadCsv => 'Télécharger en CSV';

  @override
  String get classesListExportDownloaded => 'Export téléchargé.';

  @override
  String get classesListExportFileName => 'export-classes.csv';

  @override
  String get facturationDownloadStatementLabel => 'Télécharger le relevé';

  @override
  String get facturationChargeStatementDownloaded => 'Relevé téléchargé';

  @override
  String get facturationChargeStatementFileName => 'releve-frais.csv';

  @override
  String get localDataRecoveryTitle => 'Données locales illisibles';

  @override
  String get localDataRecoveryMessage =>
      'Les données enregistrées sur cet appareil ne peuvent plus être déchiffrées : leur clé a disparu du trousseau du système. Si le trousseau est seulement verrouillé, déverrouillez-le puis réessayez. Sinon, effacez les données locales : l\'application repartira de zéro et resynchronisera tout depuis le serveur.';

  @override
  String get localDataRecoveryRetry => 'Réessayer';

  @override
  String get localDataRecoveryReset => 'Effacer les données locales';

  @override
  String get localDataRecoveryConfirmTitle => 'Effacer les données locales ?';

  @override
  String get localDataRecoveryConfirmMessage =>
      'Les opérations saisies sur cet appareil et pas encore envoyées au serveur seront perdues. Vous devrez vous reconnecter.';

  @override
  String get localDataRecoveryConfirmCancel => 'Annuler';

  @override
  String get localDataRecoveryConfirmErase => 'Effacer';

  @override
  String get localDataRecoveryResetFailed =>
      'L\'effacement a échoué. Fermez l\'application et réessayez.';

  @override
  String get environmentBadgeDev => 'DEV';

  @override
  String get environmentBadgeStaging => 'STG';

  @override
  String get environmentBadgeProd => 'PROD';

  @override
  String get subMenuAttendanceJustifications => 'Justifications';

  @override
  String get justificationTabOpen => 'À traiter';

  @override
  String get justificationTabOpenSubtitle => 'Déposées par les parents';

  @override
  String justificationTabOpenBadge(int count) {
    return '$count en attente';
  }

  @override
  String get justificationTabDecided => 'Traitées';

  @override
  String get justificationTabDecidedSubtitle => 'Acceptées et refusées';

  @override
  String get justificationEmptyOpenTitle => 'Aucune justification à traiter';

  @override
  String get justificationEmptyDecidedTitle => 'Aucune justification traitée';

  @override
  String get justificationEmptyDescription =>
      'Les justifications d\'absence déposées par les parents depuis le portail apparaissent ici.';

  @override
  String get justificationStatusPending => 'En attente';

  @override
  String get justificationStatusSending => 'Décision en cours d\'envoi';

  @override
  String get justificationStatusAccepted => 'Acceptée';

  @override
  String get justificationStatusRejected => 'Refusée';

  @override
  String get justificationUnknownStudent => 'Élève introuvable dans la classe';

  @override
  String get justificationParentNote => 'Mot du parent';

  @override
  String get justificationSchoolNote => 'Mot de l\'école';

  @override
  String justificationSubmittedOn(String date) {
    return 'Déposée le $date';
  }

  @override
  String justificationDecidedOn(String date) {
    return 'Tranchée le $date';
  }

  @override
  String get justificationBlockedNotAnAbsence =>
      'L\'appel a été corrigé : l\'élève n\'est plus absent ce jour-là. La demande ne peut plus qu\'être refusée.';

  @override
  String get justificationBlockedMonthClosed =>
      'Le mois de l\'absence est clôturé. La demande ne peut plus qu\'être refusée.';

  @override
  String get justificationAccept => 'Accepter';

  @override
  String get justificationReject => 'Refuser';

  @override
  String get justificationCancel => 'Annuler';

  @override
  String get justificationAcceptTitle => 'Accepter la justification';

  @override
  String get justificationRejectTitle => 'Refuser la justification';

  @override
  String justificationDecisionHint(String student, String day) {
    return 'Absence de $student, $day.';
  }

  @override
  String get justificationNoteLabel => 'Mot de l\'école au parent';

  @override
  String get justificationNoteRequired =>
      'Dites au parent pourquoi la demande est refusée.';

  @override
  String get justificationNoteHelper => 'Visible par le parent sur le portail.';

  @override
  String get justificationDecisionSaved =>
      'Décision enregistrée : elle part au serveur.';

  @override
  String get justificationDecisionConflict =>
      'Cette demande a déjà été tranchée.';

  @override
  String get justificationDecisionFailed =>
      'La décision n\'a pas pu être enregistrée.';

  @override
  String justificationDecidedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count justifications ont déjà été tranchées par un autre poste : leurs décisions ont été retenues.',
      one:
          'Une justification a déjà été tranchée par un autre poste : sa décision a été retenue.',
    );
    return '$_temp0';
  }

  @override
  String get justificationAttachmentOpen => 'Voir la pièce';

  @override
  String get justificationAttachmentOffline => 'Pièce disponible en ligne';

  @override
  String get justificationAttachmentUnavailable =>
      'La pièce jointe n\'a pas pu être ouverte.';

  @override
  String get justificationAttachmentNotViewable =>
      'Ce type de pièce ne peut pas être affiché.';

  @override
  String justificationAttachmentTitle(String student) {
    return 'Pièce jointe · $student';
  }

  @override
  String get remiseSectionLabel => 'Remise';

  @override
  String get remiseModeEnClasse => 'En classe';

  @override
  String get remiseModeEnLigne => 'En ligne';

  @override
  String get remiseHeureLimiteLabel => 'Heure limite';

  @override
  String get remiseHeureLimiteHint => 'Fin de la journée';

  @override
  String get remiseHeureLimiteClear => 'Retirer l\'heure limite';

  @override
  String get remiseDepotTardifLabel => 'Accepter les dépôts en retard';

  @override
  String get remiseEnLigneHelp =>
      'Le parent dépose la copie depuis le portail, le jour du devoir au plus tard.';

  @override
  String get remiseEnClasseHelp =>
      'La copie est remise en classe ; rien n\'est déposé sur le portail.';

  @override
  String remiseAvant(String heure) {
    return 'avant $heure';
  }

  @override
  String get remiseFinDuJour => 'fin du jour';

  @override
  String get remiseRetardAccepte => 'retard accepté';

  @override
  String get remiseRejectedNotHomework =>
      'La remise ne vaut que pour un devoir : le serveur l\'a refusée sur cette évaluation.';

  @override
  String get justificationStatusUnknown => 'Statut inconnu';

  @override
  String get justificationRefusalNoAuthor =>
      'Décision non transmise : elle a été prise sans utilisateur connu. Reconnectez-vous, puis tranchez à nouveau.';

  @override
  String get justificationRefusalForbidden =>
      'Décision non transmise : le droit de modifier l\'appel vous manque.';

  @override
  String get justificationRefusalRejected =>
      'Décision refusée par le serveur. Tranchez à nouveau.';

  @override
  String get justificationRefusalNotSent =>
      'Décision non transmise après plusieurs essais. Tranchez à nouveau.';

  @override
  String get depotsSectionTitle => 'Copies déposées';

  @override
  String depotsCompteur(int rendues, int total) {
    return '$rendues / $total rendues';
  }

  @override
  String get depotEtatRendu => 'Rendu';

  @override
  String get depotEtatRenduEnRetard => 'Rendu en retard';

  @override
  String get depotEtatPasRendu => 'Pas encore rendu';

  @override
  String depotDeposeLe(String date) {
    return 'Déposée le $date';
  }

  @override
  String get depotOuvrir => 'Ouvrir la copie';

  @override
  String get depotEnLigneSeulement => 'Copie disponible en ligne';

  @override
  String get depotIndisponible => 'La copie n\'a pas pu être ouverte.';

  @override
  String get depotIllisible => 'Cette copie ne peut pas être affichée.';

  @override
  String depotViewerTitle(String student) {
    return 'Copie · $student';
  }

  @override
  String get noteCommentaireAdd => 'Ajouter un commentaire';

  @override
  String get noteCommentaireEdit => 'Modifier le commentaire';

  @override
  String get noteCommentaireNeedsNote =>
      'Saisissez d\'abord la note : le commentaire l\'accompagne.';

  @override
  String noteCommentaireTitle(String student) {
    return 'Commentaire pour $student';
  }

  @override
  String get noteCommentaireLabel => 'Commentaire';

  @override
  String get noteCommentaireHelper =>
      'Visible par les parents après publication. Videz le champ pour retirer le commentaire.';

  @override
  String get noteCommentaireSave => 'Enregistrer';

  @override
  String get noteCommentaireCancel => 'Annuler';

  @override
  String get depotIncomplete => 'Copie incomplète';

  @override
  String get depotsEmptyTitle => 'Aucun élève dans la classe';

  @override
  String get depotsEmptyDescription =>
      'Les copies déposées par les parents s\'afficheront ici, élève par élève.';

  @override
  String get publicationConfirmNotesPortal =>
      'Visibles aussi sur le portail parent, avec le commentaire de chaque note et la moyenne de la classe (à partir de 3 notes)';

  @override
  String get disciplinaryCaseVisibleToParents =>
      'Visible par les parents sur le portail : le fait, sa gravité et sa sanction. Une convocation leur apparaît comme une demande d\'entretien.';

  @override
  String get disciplinaryCommentsInternal =>
      'Interne à l\'école : les commentaires ne sont jamais montrés aux parents.';

  @override
  String get configurationSchoolPhoneOnPortal =>
      'Le téléphone de l\'école est affiché aux parents sur le portail, comme contact, avec le logo.';

  @override
  String get menuHrPersonnel => 'RH · Personnel';

  @override
  String get subMenuHrPersonnelFile => 'Fichier du personnel';

  @override
  String get accueilModuleHrPersonnelDescription =>
      'Combien d\'agents, qui ils sont, et la fiche de chacun.';

  @override
  String get hrPersonnelEyebrow => 'RH · Personnel';

  @override
  String hrDashboardSubtitle(String agents, String year) {
    return 'Qui travaille à l\'école · $agents · année $year';
  }

  @override
  String hrDashboardSubtitleNoYear(String agents) {
    return 'Qui travaille à l\'école · $agents';
  }

  @override
  String get hrDashboardActionList => 'Liste du personnel';

  @override
  String get hrDashboardActionOpenFile => 'Ouvrir le fichier';

  @override
  String hrAgentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents',
      one: '1 agent',
      zero: '0 agent',
    );
    return '$_temp0';
  }

  @override
  String hrCountWomen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count femmes',
      one: '1 femme',
      zero: '0 femme',
    );
    return '$_temp0';
  }

  @override
  String hrCountMen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hommes',
      one: '1 homme',
      zero: '0 homme',
    );
    return '$_temp0';
  }

  @override
  String hrCountSexUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non renseignés',
      one: '1 non renseigné',
    );
    return '$_temp0';
  }

  @override
  String hrJoin(String first, String second) {
    return '$first · $second';
  }

  @override
  String get hrKpiHeadcount => 'Effectif';

  @override
  String get hrKpiTeachers => 'Enseignants';

  @override
  String hrKpiTeachersSubline(int percent, int others) {
    return '$percent % · $others hors enseignement';
  }

  @override
  String get hrKpiSeniority => 'Ancienneté moyenne';

  @override
  String hrKpiSeniorityValue(String value) {
    return '$value ans';
  }

  @override
  String hrKpiSeniorityDean(String name, String seniority) {
    return 'doyen : $name · $seniority';
  }

  @override
  String get hrKpiSeniorityNone => 'aucune date d\'entrée';

  @override
  String hrKpiSeniorityExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents sans date d\'entrée, hors moyenne',
      one: '1 agent sans date d\'entrée, hors moyenne',
    );
    return '$_temp0';
  }

  @override
  String hrSeniorityYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
      zero: 'moins d\'1 an',
    );
    return '$_temp0';
  }

  @override
  String get hrSeniorityUnknown => 'entrée non renseignée';

  @override
  String hrSyncPendingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifications encore sur la tablette',
      one: '1 modification encore sur la tablette',
    );
    return '$_temp0';
  }

  @override
  String get hrSyncPendingBody =>
      'Fiches ou pièces saisies hors ligne : elles partiront au serveur au retour du réseau. Elles ne sont pas encore comptées ici — chiffres, liste et PDF sont ceux du serveur.';

  @override
  String get hrByCategoryTitle => 'Par catégorie';

  @override
  String get hrByCategoryHint => 'Touchez une ligne pour voir ces agents';

  @override
  String get hrFilterActive => 'filtre actif';

  @override
  String get hrCategoryUnknown => 'Non renseignée';

  @override
  String get hrParityTitle => 'Parité';

  @override
  String get hrParityHint => 'Femmes et hommes, par catégorie';

  @override
  String get hrParityAll => 'Tout le personnel';

  @override
  String hrParityCounts(int women, int men) {
    return '$women F · $men H';
  }

  @override
  String hrParityCountsUnknown(int women, int men, int unknown) {
    return '$women F · $men H · $unknown n.r.';
  }

  @override
  String get hrParityWomen => 'Femmes';

  @override
  String get hrParityMen => 'Hommes';

  @override
  String get hrParityUnknown => 'Non renseigné';

  @override
  String get hrRosterTitle => 'Qui sont-ils';

  @override
  String get hrRosterScopeAll => 'tout le personnel';

  @override
  String get hrRosterScopeSearch => 'recherche';

  @override
  String get hrRosterSearchLabel => 'Rechercher un agent';

  @override
  String get hrRosterSearchPlaceholder => 'Nom, fonction, matière, matricule…';

  @override
  String get hrCategoryFilterLabel => 'Catégorie';

  @override
  String hrCategoryAllCount(int count) {
    return 'Tous · $count';
  }

  @override
  String hrCategoryOptionCount(String label, int count) {
    return '$label · $count';
  }

  @override
  String get hrSortLabel => 'Ordre';

  @override
  String get hrSortName => 'Trier : nom';

  @override
  String get hrSortOldest => 'Trier : plus anciens';

  @override
  String get hrSortNewest => 'Trier : plus récents';

  @override
  String get hrRosterPdf => 'PDF';

  @override
  String get hrRosterPdfTooltip => 'Télécharger la liste affichée en PDF';

  @override
  String hrRosterSince(String date) {
    return 'depuis $date';
  }

  @override
  String hrRosterDossierTooltip(int done, int total) {
    return '$done pièce(s) sur $total au dossier';
  }

  @override
  String get hrRosterEmptyTitle => 'Aucun agent ne correspond';

  @override
  String hrRosterEmptyMessage(String scope) {
    return 'Modifiez la recherche ou retirez le filtre « $scope ».';
  }

  @override
  String get hrRosterShowAll => 'Tout afficher';

  @override
  String get hrRosterFooter => 'Touchez un agent pour ouvrir sa fiche';

  @override
  String get hrDashboardFootnote =>
      'La présence et la paie ont leurs propres modules : RH · Présences et RH · Paie.';

  @override
  String get hrDashboardEmptyTitle => 'Aucun agent dans le fichier';

  @override
  String get hrDashboardEmptyMessage =>
      'Le fichier du personnel est vide. Enregistrez le premier agent : sa fiche, son contrat et les pièces de son dossier.';

  @override
  String get hrDashboardEmptyAction => 'Ajouter un agent';

  @override
  String get hrFileSubtitle =>
      'Enseignants, administratifs et personnel d\'appui — saisis sur la tablette, synchronisés dès que le réseau revient.';

  @override
  String hrFileFooterAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents au fichier',
      one: '1 agent au fichier',
      zero: 'Aucun agent au fichier',
    );
    return '$_temp0';
  }

  @override
  String hrFileFooterFiltered(String shown, int total) {
    return '$shown sur $total';
  }

  @override
  String hrDecimal(int whole, int tenth) {
    return '$whole,$tenth';
  }

  @override
  String get hrKpiSeniorityEmpty => '—';

  @override
  String get staffTableSortAscending => 'Trié de A à Z ; touchez pour inverser';

  @override
  String get staffTableSortDescending =>
      'Trié de Z à A ; touchez pour inverser';

  @override
  String get hrSortNameDescending => 'Trier : nom (Z à A)';

  @override
  String get hrAgentNotFoundTitle => 'Agent introuvable';

  @override
  String get hrAgentNotFoundMessage =>
      'Cette fiche n\'est pas dans le fichier du personnel de la tablette : l\'agent a pu être retiré, ou le lien vient d\'une autre école.';

  @override
  String get hrAgentNotFoundAction => 'Retour au personnel';

  @override
  String get hrDashboardSubtitleBare => 'Qui travaille à l\'école';

  @override
  String get hrRosterLoading => 'Chargement de la liste du personnel';

  @override
  String get hrRosterColumnAgent => 'Agent';

  @override
  String get hrRosterColumnCategory => 'Catégorie';

  @override
  String get hrRosterColumnContract => 'Contrat';

  @override
  String get hrRosterColumnSeniority => 'Ancienneté';

  @override
  String get hrRosterColumnDossier => 'Dossier';

  @override
  String get hrRosterOpen => 'Ouvrir la fiche';

  @override
  String get hrRosterUnit => 'agents';

  @override
  String get hrStaffReportPreparing => 'Préparation…';

  @override
  String get hrStaffReportWaiting => 'Patientez…';

  @override
  String get hrStaffReportTitle => 'Liste du personnel';

  @override
  String hrStaffReportBusy(int seconds) {
    return 'Un document est déjà en préparation. Réessayez dans $seconds s.';
  }

  @override
  String get hrStaffReportForbidden =>
      'Vous n\'avez pas accès à la liste du personnel.';

  @override
  String hrStaffReportTooLarge(int lines, int cap) {
    return '$lines agents, au-delà des $cap du document : ajoutez une recherche ou une catégorie.';
  }

  @override
  String get hrStaffReportFailed =>
      'La liste du personnel n\'a pas pu être préparée.';

  @override
  String get hrDashboardErrorServerTitle => 'Le serveur n\'a pas répondu';

  @override
  String get hrDashboardErrorServer =>
      'Les chiffres du personnel n\'ont pas pu être lus au serveur. Réessayez dans un instant ; si le problème persiste, contactez le support.';

  @override
  String get hrDashboardPendingOnlyTitle => 'Rien encore sur le serveur';

  @override
  String get hrDashboardPendingOnlyMessage =>
      'Les agents saisis sur cette tablette n\'ont pas encore été reçus par le serveur : ils apparaîtront ici dès leur envoi.';

  @override
  String get hrStaffReportNoYear =>
      'Aucune année scolaire en cours : la liste ne peut pas être numérotée.';

  @override
  String get hrStaffReportSessionExpired =>
      'Session expirée : reconnectez-vous pour imprimer la liste.';

  @override
  String get presenceProfileNotEvaluated => 'Non évalué';

  @override
  String get presenceProfileAbsentee => 'Absentéiste';

  @override
  String get presenceProfileLate => 'Retardataire';

  @override
  String get presenceProfileExemplary => 'Exemplaire';

  @override
  String get presenceProfileRegular => 'Régulier';

  @override
  String get presenceProfileRuleNotEvaluated =>
      'Aucun jour pointé sur la période.';

  @override
  String get presenceProfileRuleAbsentee =>
      'Absences d’au moins 10 % des jours pointés, ou au moins 3 absences non justifiées.';

  @override
  String get presenceProfileRuleLate =>
      'Retards sur plus de 15 % des jours pointés.';

  @override
  String get presenceProfileRuleExemplary =>
      'Présent au moins 97 % des jours pointés, avec 5 % de retards au plus.';

  @override
  String get presenceProfileRuleRegular =>
      'Ni absentéiste, ni retardataire, ni exemplaire.';

  @override
  String get menuHrPresence => 'RH · Présences';

  @override
  String get subMenuHrPresenceRegister => 'Registre du jour';

  @override
  String get accueilModuleHrPresenceDescription =>
      'Qui est venu, à quelle heure, et les totaux du mois.';

  @override
  String get hrPresenceEyebrow => 'RH · Présences';

  @override
  String get hrPresenceRegisterSubtitle =>
      'Le préfet ou le censeur pointe depuis la tablette, en classe ou à l\'accueil — même sans réseau.';

  @override
  String get hrPresenceActionMark => 'Pointer';

  @override
  String get hrPresenceRefresh => 'Actualiser';

  @override
  String get hrPresenceDashboardSubtitleBare => 'Pointage du personnel';

  @override
  String hrPresenceDashboardSubtitle(String period) {
    return 'Pointage du personnel · $period';
  }

  @override
  String hrPresenceWindowRange(String from, String to) {
    return 'du $from au $to';
  }

  @override
  String hrPresenceWindowYear(String year, String to) {
    return 'année scolaire $year · au $to';
  }

  @override
  String hrPresenceWeekdayDay(String weekday, int day) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'lun.',
      '2': 'mar.',
      '3': 'mer.',
      '4': 'jeu.',
      '5': 'ven.',
      '6': 'sam.',
      'other': 'dim.',
    });
    return '$_temp0 $day';
  }

  @override
  String hrPresenceMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'janv.',
      '2': 'févr.',
      '3': 'mars',
      '4': 'avr.',
      '5': 'mai',
      '6': 'juin',
      '7': 'juil.',
      '8': 'août',
      '9': 'sept.',
      '10': 'oct.',
      '11': 'nov.',
      'other': 'déc.',
    });
    return '$_temp0';
  }

  @override
  String get hrPresenceNoValue => '—';

  @override
  String get hrPresenceKpisA11y => 'Présence du personnel sur la période';

  @override
  String get hrPresenceKpiRate => 'Taux de présence';

  @override
  String hrPresenceKpiRateSubline(int presences, int scored) {
    String _temp0 = intl.Intl.pluralLogic(
      presences,
      locale: localeName,
      other: '$presences présences',
      one: '1 présence',
      zero: '0 présence',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scored,
      locale: localeName,
      other: '$scored pointages',
      one: '1 pointage',
      zero: '0 pointage',
    );
    return '$_temp0 sur $_temp1';
  }

  @override
  String get hrPresenceKpiLate => 'Retards';

  @override
  String hrPresenceMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String hrPresenceKpiLateSubline(int minutes, int punctuality) {
    return '$minutes min · ponctualité $punctuality %';
  }

  @override
  String get hrPresenceKpiUnjustified => 'Absences non justifiées';

  @override
  String get hrPresenceKpiUnjustifiedSubline => 'signalées sur le bulletin';

  @override
  String get hrPresenceKpiJustified => 'Absences justifiées';

  @override
  String get hrPresenceKpiJustifiedSubline => 'avec un motif';

  @override
  String hrPresenceUnscoredTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours-agent non pointés',
      one: '1 jour-agent non pointé',
    );
    return '$_temp0';
  }

  @override
  String get hrPresenceUnscoredBody =>
      'Ils ne comptent ni comme présence ni comme absence : le taux est calculé sur les seuls jours pointés.';

  @override
  String get hrPresenceUnscoredAction => 'Compléter le pointage';

  @override
  String hrPresenceUnsyncedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pointages encore sur la tablette',
      one: '1 pointage encore sur la tablette',
    );
    return '$_temp0';
  }

  @override
  String get hrPresenceUnsyncedBody =>
      'Ces chiffres sont ceux du serveur : ils ne les comptent pas encore. L\'envoi se fait de lui-même dès que le réseau revient.';

  @override
  String get hrPresenceChartTitleDay => 'Présence jour par jour';

  @override
  String get hrPresenceChartTitleMonth => 'Présence mois par mois';

  @override
  String get hrPresenceChartSubtitle =>
      'Part des agents pointés présents (vert) et absents (rouge)';

  @override
  String get hrPresenceChartLegendPresent =>
      'Présents (à l\'heure ou en retard)';

  @override
  String get hrPresenceChartLegendAbsent => 'Absents';

  @override
  String get hrPresenceChartLegendEmpty => 'Non pointé';

  @override
  String get hrPresenceChartLegendNarrow =>
      'Taux de présence en % au-dessus de chaque barre';

  @override
  String hrPresenceBarDescription(
    String when,
    int presentPct,
    int presences,
    int scored,
    int absentPct,
  ) {
    return '$when · présents $presentPct % ($presences/$scored) · absents $absentPct %';
  }

  @override
  String hrPresenceBarEmpty(String when) {
    return '$when · aucun pointage';
  }

  @override
  String get hrPresenceStaffTitle => 'Assiduité par agent';

  @override
  String hrPresenceStaffSubtitle(String period) {
    return '$period · du moins au plus assidu';
  }

  @override
  String hrPresenceStaffSubtitleTap(String period) {
    return '$period · du moins au plus assidu · ouvrez un agent pour son détail';
  }

  @override
  String get hrPresenceStaffSearchLabel => 'Rechercher';

  @override
  String get hrPresenceStaffSearchPlaceholder => 'Chercher un agent…';

  @override
  String get hrPresenceStaffOpen => 'Voir le détail';

  @override
  String get hrPresenceColAgent => 'Agent';

  @override
  String get hrPresenceColJob => 'Fonction';

  @override
  String get hrPresenceColRate => 'Présence';

  @override
  String get hrPresenceColLate => 'Retards';

  @override
  String get hrPresenceColJustified => 'Abs. just.';

  @override
  String get hrPresenceColUnjustified => 'Abs. NJ';

  @override
  String hrPresenceLateCell(int count, int minutes) {
    return '$count · $minutes min';
  }

  @override
  String get hrPresenceStaffEmptyTitle => 'Aucun agent ne correspond';

  @override
  String hrPresenceStaffEmptyMessage(String text) {
    return 'Rien pour « $text ».';
  }

  @override
  String get hrPresenceStaffShowAll => 'Tout afficher';

  @override
  String get hrPresenceNoClassDaysTitle =>
      'Aucun jour de classe sur cette période';

  @override
  String get hrPresenceNoClassDaysMessage =>
      'Week-end ou vacances : rien n\'était à pointer. Choisissez une autre période.';

  @override
  String get hrPresenceNoStaffTitle => 'Aucun agent attendu';

  @override
  String get hrPresenceNoStaffMessage =>
      'Aucun contrat ne couvre cette période : il n\'y avait personne à pointer.';

  @override
  String get hrPresenceErrorServerTitle => 'Le serveur n\'a pas répondu';

  @override
  String get hrPresenceErrorServer =>
      'Les présences du personnel n\'ont pas pu être lues au serveur. Réessayez dans un instant ; si le problème persiste, contactez le support.';

  @override
  String get hrPresenceReportTitle => 'Assiduité des agents';

  @override
  String get hrPresenceReportTooltip =>
      'Télécharger ce tableau en PDF, tel qu\'affiché';

  @override
  String get hrPresenceReportForbidden =>
      'Vous n\'avez pas accès aux présences du personnel.';

  @override
  String get hrPresenceReportNoYear =>
      'Aucune année scolaire en cours : la pièce ne peut pas être numérotée.';

  @override
  String hrPresenceReportTooLarge(int lines, int cap) {
    return '$lines agents, au-delà des $cap du document : ajoutez une recherche.';
  }

  @override
  String get hrPresenceReportFailed =>
      'L\'assiduité des agents n\'a pas pu être préparée.';

  @override
  String get hrPresenceAgentTitle => 'Présence de l\'agent';

  @override
  String get hrPresenceAllAgents => 'Tous les agents';

  @override
  String get hrPresenceAgentOpenPayroll => 'Ouvrir la paie';

  @override
  String get hrPresenceAgentMonthRate => 'Présence du mois';

  @override
  String hrPresenceAgentClassDays(int classDays, int unscored) {
    String _temp0 = intl.Intl.pluralLogic(
      classDays,
      locale: localeName,
      other: '$classDays jours de classe',
      one: '1 jour de classe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unscored,
      locale: localeName,
      other: '$unscored non pointés',
      one: '1 non pointé',
      zero: 'tout pointé',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get hrPresenceAgentTrendTitle => 'Tendance sur six mois';

  @override
  String hrPresenceTrendDescription(String when, int pct) {
    return '$when · présence $pct %';
  }

  @override
  String get subMenuHrPresenceFiche => 'Fiche individuelle';

  @override
  String get hrPresenceFicheSubtitle =>
      'Choisissez un agent : son profil de présence, en vue mensuelle ou annuelle.';

  @override
  String get hrPresenceFicheListTitle => 'Personnel';

  @override
  String get hrPresenceFicheSearchPlaceholder => 'Nom, fonction ou matricule…';

  @override
  String get hrPresenceFicheEmptyMessage => 'Aucun agent pour ces critères.';

  @override
  String get hrPresenceProfilesLoading => 'Chargement des profils de présence';

  @override
  String get hrPresenceScopeA11y => 'Portée de la fiche';

  @override
  String get hrPresenceScopeMonthly => 'Mensuelle';

  @override
  String get hrPresenceScopeYearly => 'Annuelle';

  @override
  String hrPresenceYearScope(String year, String to) {
    return 'Année scolaire $year · au $to';
  }

  @override
  String hrPresenceProfileRates(String presence, String late, String absent) {
    return '$presence · $late · $absent';
  }

  @override
  String hrPresenceProfileRatesA11y(
    String presence,
    String late,
    String absent,
  ) {
    return 'Présence $presence, retards $late, absences $absent';
  }

  @override
  String get hrPresenceLegendOnTime => 'À l\'heure';

  @override
  String get hrPresenceLegendLate => 'En retard';

  @override
  String get hrPresenceLegendAbsent => 'Absent';

  @override
  String get hrPresenceLegendShare =>
      '(% des jours pointés) · la règle d\'un profil s\'affiche à l\'appui long ou au survol';

  @override
  String get hrPresenceStaffList => 'Liste du personnel';

  @override
  String get hrPresenceAgentOpenFiche => 'Ouvrir sa fiche individuelle';

  @override
  String hrPresenceProfileOf(String scope) {
    return 'Profil · $scope';
  }

  @override
  String hrPresenceScopeYearLabel(String year) {
    return 'année $year';
  }

  @override
  String hrPresenceFicheRateDetail(int presences, int scored) {
    String _temp0 = intl.Intl.pluralLogic(
      presences,
      locale: localeName,
      other: '$presences jours',
      one: '1 jour',
      zero: '0 jour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scored,
      locale: localeName,
      other: '$scored pointés',
      one: '1 pointé',
    );
    return '$_temp0 sur $_temp1';
  }

  @override
  String get hrPresenceFicheLateRate => 'Taux de retard';

  @override
  String hrPresenceFicheLateDetail(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retards',
      one: '1 retard',
      zero: 'aucun retard',
    );
    return '$_temp0 · $minutes min cumulées';
  }

  @override
  String get hrPresenceFicheAbsenceRate => 'Taux d\'absence';

  @override
  String get hrPresenceYearTitle => 'Mois par mois';

  @override
  String get hrPresenceMonthHoliday => 'Vacances scolaires';

  @override
  String get hrPresenceMonthFuture => 'À venir';

  @override
  String hrPresenceMonthScored(int scored, int classDays) {
    return '$scored/$classDays j pointés';
  }

  @override
  String get subMenuHrPresenceRecap => 'Récapitulatif';

  @override
  String get hrPresenceRecapSubtitle =>
      'Les totaux de présence du mois par agent, puis sa clôture : la paie du mois se calcule sur ces chiffres.';

  @override
  String hrPresenceRecapClassDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de classe',
      one: '1 jour de classe',
    );
    return '$_temp0';
  }

  @override
  String hrPresenceRecapClassDaysToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de classe à ce jour',
      one: '1 jour de classe à ce jour',
    );
    return '$_temp0';
  }

  @override
  String get hrPresenceRecapUnsynced => 'Encore sur la tablette';

  @override
  String get hrPresenceRecapCurrentMonth => 'Mois en cours';

  @override
  String get hrPresenceRecapNotClosed => 'Mois non clôturé';

  @override
  String get hrPresenceRecapCloseExplain =>
      'Clôturer fige les pointages du mois : la paie de ce mois pourra être calculée sur eux.';

  @override
  String hrPresenceRecapCloseFrom(String day) {
    return 'Clôture possible à partir du $day';
  }

  @override
  String get hrPresenceRecapClosedOnTablet =>
      'Clôture enregistrée sur la tablette, en attente d\'envoi';

  @override
  String hrPresenceRecapClosedBy(String when, String by) {
    return 'le $when par $by';
  }

  @override
  String hrPresenceRecapDaysWorked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours prestés',
      one: '1 jour presté',
      zero: 'aucun jour presté',
    );
    return '$_temp0';
  }

  @override
  String get hrPresenceRecapLegend =>
      'NJ = non justifiée · J = justifiée · une ligne ouvre la fiche individuelle';

  @override
  String get staffAttendanceCloseIrreversible =>
      'Seule la direction rouvre un mois clôturé, tant que sa paie n\'est pas validée.';

  @override
  String get hrPresenceNoYearTitle => 'Aucune année scolaire en cours';

  @override
  String get hrPresenceNoYearMessage =>
      'L\'école est entre deux années : la vue annuelle reviendra à l\'ouverture de la prochaine.';

  @override
  String get hrPresenceRecapCloseRefused =>
      'Le dernier geste sur ce mois (clôture ou réouverture) a été refusé par le serveur : vérifiez le mois, puis recommencez.';

  @override
  String get hrPresenceRecapRefusedForbidden =>
      'Réouverture refusée par le serveur : ce compte n\'a pas le droit de rouvrir un mois.';

  @override
  String get hrPresenceRecapRefusedPayroll =>
      'Réouverture refusée par le serveur : la paie de ce mois est validée, il ne se rouvre plus.';

  @override
  String get hrPresenceRecapRefusedOutOfYear =>
      'Réouverture refusée par le serveur : ce mois n\'appartient pas à l\'année scolaire en cours.';

  @override
  String get hrPresenceAgentNotFoundMessage =>
      'Le serveur ne connaît pas cet agent dans cette école : il a pu être retiré du fichier, ou le lien vient d\'une autre école.';

  @override
  String get hrPresenceErrorForbidden =>
      'Votre profil ne permet pas de consulter les présences du personnel.';

  @override
  String hrPresenceYearRowA11y(
    String month,
    String presence,
    String late,
    String absent,
  ) {
    return '$month : présence $presence, retards $late, absences $absent';
  }

  @override
  String get hrPresenceYearOpen => 'Voir ce mois';

  @override
  String get hrPresenceChartScrollHint =>
      'Faites glisser le graphique pour voir le début de la période';

  @override
  String get menuHrPayroll => 'RH · Paie';

  @override
  String get accueilModuleHrPayrollDescription =>
      'Le livre du mois, les avances et prêts, les arriérés et le barème.';

  @override
  String get subMenuPayrollAdvances => 'Avances & prêts';

  @override
  String get subMenuPayrollSettings => 'Configuration';

  @override
  String payrollSettingsErrorRange(int min, int max) {
    return 'Entre $min et $max';
  }

  @override
  String get payrollSettingsErrorAmount => 'Montant invalide';

  @override
  String get payrollSettingsErrorStep => 'Au moins un centime';

  @override
  String payrollSettingsInCurrency(String label, String currency) {
    return '$label · $currency';
  }

  @override
  String get payrollSettingsMonthTitle => 'Mois de salaire';

  @override
  String get payrollSettingsMonthSubtitle =>
      'Heures d\'un mois plein ; une absence non justifiée = base ÷ jours ouvrés du mois.';

  @override
  String get payrollSettingsLegalTitle => 'Retenues légales';

  @override
  String get payrollSettingsLegalSubtitle =>
      'IPR forfaitaire par agent payé, CNSS en ‰ de la base.';

  @override
  String get payrollSettingsOvertimeTitle => 'Heures supplémentaires';

  @override
  String get payrollSettingsOvertimeSubtitle =>
      'Majoration, taux par défaut et pas d\'arrondi du taux.';

  @override
  String get payrollSettingsAllowanceTitle => 'Allocations familiales';

  @override
  String get payrollSettingsAllowanceSubtitle =>
      'Montant par enfant et statuts qui y ouvrent droit.';

  @override
  String get payrollSettingsStateErrors =>
      'Corrigez les champs en rouge avant d\'enregistrer.';

  @override
  String payrollSettingsStateDirty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Modifications non enregistrées · s\'appliqueront à $count paies en cours',
      one: 'Modifications non enregistrées · s\'appliqueront à 1 paie en cours',
    );
    return '$_temp0';
  }

  @override
  String get payrollSettingsStateClean => 'Barème à jour';

  @override
  String get payrollSettingsReset => 'Rétablir les valeurs par défaut';

  @override
  String get payrollSettingsSave => 'Enregistrer le barème';

  @override
  String get payrollSettingsDiscardMessage =>
      'Les modifications du barème non enregistrées seront perdues.';

  @override
  String get payrollSettingsNotYetSynced =>
      'Le barème n\'a pas encore été téléchargé sur cette tablette : les valeurs affichées sont celles par défaut.';

  @override
  String get payrollSettingsReadOnly =>
      'Lecture seule — seule la direction modifie le barème.';

  @override
  String get payrollAdvanceApprove => 'Approuver';

  @override
  String get payrollAdvanceRefuse => 'Refuser';

  @override
  String get payrollAdvanceDisburse => 'Décaisser';

  @override
  String get payrollAdvanceWaitsDirection => 'Attend la direction';

  @override
  String get payrollAdvanceWaitsCash => 'Attend la caisse';

  @override
  String payrollAdvanceApprovedOn(String date, String name) {
    return 'approuvée le $date par $name';
  }

  @override
  String get payrollAdvanceRefuseTitle => 'Refuser la demande d\'avance';

  @override
  String get payrollAdvanceRefuseConfirm => 'Refuser la demande';

  @override
  String get payrollAdvanceRefuseHint =>
      'Le motif est transmis à l\'économe ; une nouvelle demande reste possible.';

  @override
  String payrollToastAdvanceApproved(String amount, String name) {
    return 'Demande de $amount approuvée · $name';
  }

  @override
  String payrollToastAdvanceRefused(String name) {
    return 'Demande refusée · $name — motif transmis à l\'économe';
  }

  @override
  String payrollToastAdvanceDisbursed(String amount, String name) {
    return 'Avance de $amount décaissée à $name';
  }

  @override
  String get payrollAdvancesToApprove => 'Demandes à valider';

  @override
  String get payrollAdvancesFilterRefused => 'Refusées';

  @override
  String get payrollAdvancesRefusedEmpty => 'Aucune demande refusée';

  @override
  String get payrollAdvanceColDecided => 'Tranchée le';

  @override
  String get payrollAdvanceColReason => 'Motif';

  @override
  String get payrollDashNet => 'Net à payer';

  @override
  String get payrollDashAbsence => 'Absences non justifiées';

  @override
  String get payrollDashAdvances => 'Prêts & avances';

  @override
  String get payrollDashLegal => 'IPR & CNSS';

  @override
  String get payrollDashChildcare => 'PC/E';

  @override
  String get payrollDashForecastTitle => 'Prévu et réel du mois';

  @override
  String payrollDashValidatedOn(String date) {
    return 'Paie validée le $date';
  }

  @override
  String get payrollDashDraftSubtitle =>
      'Le réel bouge encore avec le pointage et les variables';

  @override
  String get payrollDashPlanned => 'Coût prévu';

  @override
  String payrollDashLessThanPlanned(String amount, int percent) {
    return '$amount de moins que prévu (− $percent %)';
  }

  @override
  String payrollDashArrearsCarried(String arrears, String total) {
    return '+ $arrears d\'arriérés en priorité ce mois : $total à verser au total';
  }

  @override
  String get payrollDashPaid => 'Payé';

  @override
  String get payrollDashDeferred => 'Reporté';

  @override
  String get payrollDashUnpaid => 'Non payé';

  @override
  String get payrollDashNotYet => 'Pas encore versé';

  @override
  String get payrollDashPaidTitle => 'Net à payer : payé et non payé';

  @override
  String payrollDashUnpaidSummary(int partial, int unpaid) {
    return 'Partiels : $partial · Sans versement : $unpaid';
  }

  @override
  String get payrollDashNothingBeforeValidation =>
      'Rien n\'est versé avant validation.';

  @override
  String get payrollDashPrepare => 'Préparer la paie';

  @override
  String get payrollDashByMonth => 'Mois par mois';

  @override
  String get payrollDashAdvancesTitle => 'Prêts & avances';

  @override
  String payrollDashAdvancesSubtitle(int count, String due) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents remboursent',
      one: '1 agent rembourse',
    );
    return '$_temp0 · $due encore dus à l\'école';
  }

  @override
  String get payrollDashManage => 'Gérer';

  @override
  String get payrollDashFilterOngoing => 'En cours';

  @override
  String get payrollDashFilterSettled => 'Soldés';

  @override
  String get payrollDashAdvancesEmpty => 'Aucun prêt ni avance en cours';

  @override
  String payrollDashLeftOf(String amount) {
    return 'reste sur $amount';
  }

  @override
  String get payrollDashNothingThisMonth => 'rien ce mois';

  @override
  String payrollDashGrantedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'le $dateString';
  }

  @override
  String payrollDashArrearsSubtitle(String due, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents',
      one: '1 agent',
    );
    return '$due dus à $_temp0 sur des paies validées';
  }

  @override
  String payrollDashTakenThisMonth(String amount) {
    return '− $amount ce mois';
  }

  @override
  String payrollDashRepaidA11y(int percent) {
    return 'Remboursé à $percent %';
  }

  @override
  String get payrollDashArrearsTitle => 'Arriérés par salarié';

  @override
  String get payrollDashSettle => 'Solder dans la paie';

  @override
  String get payrollDashArrearsEmpty =>
      'Tous les salaires des paies validées sont versés';

  @override
  String get payrollDashPriority => 'prioritaire';

  @override
  String get payrollDashColPlanned => 'Prévu';

  @override
  String get payrollDashColDeductions => 'Retenues';

  @override
  String get payrollDashColNet => 'Net du mois';

  @override
  String get payrollDashColArrears => '+ Arriérés';

  @override
  String get payrollDashColReceived => 'Perçu';

  @override
  String get payrollDashColRemaining => 'Reste';

  @override
  String payrollDashTotal(String currency) {
    return 'Total $currency';
  }

  @override
  String get payrollDashStatusToDisburse => 'À verser';

  @override
  String get payrollDashStatusSettled => 'Soldé';

  @override
  String get payrollDashStatusPartial => 'Partiel';

  @override
  String get payrollDashStatusDue => 'À payer';

  @override
  String get payrollDashStaffTitle => 'Ce que chaque salarié perçoit';

  @override
  String payrollDashPdfFileName(String month) {
    return 'situation-de-paie-$month';
  }

  @override
  String get payrollDashProvisional =>
      'Montants provisoires : la paie n\'est pas encore validée';

  @override
  String get payrollDashPdf => 'PDF';

  @override
  String get payrollDashSearchHint => 'Rechercher un agent ou une fonction';

  @override
  String get payrollDashFilterOutstanding => 'Reste à payer';

  @override
  String get payrollDashStaffEmpty => 'Aucun agent ne correspond';

  @override
  String get payrollDashShowAll => 'Tout afficher';

  @override
  String get payrollDashOpenPayroll => 'Ouvrir la paie';

  @override
  String get payrollDashNoPayroll => 'Aucune paie pour ce mois';

  @override
  String get payrollDashCurrentMonth => 'Mois en cours';

  @override
  String get payrollDashNotTracked =>
      'Paie validée avant la v2 : ses versements n\'étaient pas saisis, rien ne s\'y suit.';

  @override
  String payrollDashMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count autres — voir Avances & prêts',
      one: '+ 1 autre — voir Avances & prêts',
    );
    return '$_temp0';
  }

  @override
  String get payrollAdvanceRetractedNote => 'Retirée par le demandeur';

  @override
  String payrollSettingsErrorLabel(int max) {
    return '$max caractères au plus';
  }

  @override
  String get payrollSettingsAdvancesTitle => 'Avances, prêts et PC/E';

  @override
  String get payrollSettingsAdvancesSubtitle =>
      'Plafond d\'une échéance (avertissement à la demande) et durée d\'un prêt.';

  @override
  String get payrollSettingsAdvanceMax =>
      'Plafond d\'une échéance (% du salaire de base)';

  @override
  String get payrollSettingsLoanMax => 'Durée maximale d\'un prêt (mois)';

  @override
  String get payrollSettingsChildcare =>
      'Retenir la PC/E (frais scolaires des enfants du personnel)';

  @override
  String get payrollSettingsEmployerTitle => 'Charges patronales';

  @override
  String get payrollSettingsEmployerSubtitle =>
      'Le coût employeur du tableau de bord ; aucune retenue sur le bulletin.';

  @override
  String get payrollSettingsCnssEmployer => 'CNSS patronale (‰ du brut)';

  @override
  String get payrollSettingsInpp => 'INPP (‰ du brut)';

  @override
  String get payrollSettingsOnem => 'ONEM (‰ du brut)';

  @override
  String get payrollSettingsPayslipTitle => 'Bulletin de paie';

  @override
  String get payrollSettingsPayslipSubtitle =>
      'Les intitulés des trois signatures ; effacer un intitulé rétablit celui du modèle papier.';

  @override
  String get payrollSettingsSignBeneficiary => 'Première signature';

  @override
  String get payrollSettingsSignDirector => 'Deuxième signature';

  @override
  String get payrollSettingsSignCashier => 'Troisième signature';

  @override
  String payrollAdvanceOverCap(int percent) {
    return 'L\'échéance dépasse $percent % du salaire mensuel : envisagez d\'étaler.';
  }

  @override
  String payrollDashEmployerCost(String amount) {
    return '+ $amount de charges employeur';
  }

  @override
  String payrollDashEmployerCostCurrent(String amount) {
    return '+ $amount de charges employeur, aux taux actuels';
  }

  @override
  String get payrollPayslipDownloadProvisional => 'Bulletin provisoire (PDF)';

  @override
  String get payrollPayslipOnlineOnly =>
      'Disponible en ligne seulement : le provisoire est rendu par le serveur.';

  @override
  String payrollPayslipPreviewFileName(String month) {
    return 'bulletin-provisoire-$month';
  }

  @override
  String get payrollToastValidatedMeanwhile =>
      'La paie vient d\'être validée : demandez désormais le bulletin scellé.';

  @override
  String get payrollToastPreviewUnsynced =>
      'Des saisies du mois attendent encore l\'envoi : le provisoire ne les montre pas.';

  @override
  String payrollMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'janv.',
      '2': 'févr.',
      '3': 'mars',
      '4': 'avr.',
      '5': 'mai',
      '6': 'juin',
      '7': 'juil.',
      '8': 'août',
      '9': 'sept.',
      '10': 'oct.',
      '11': 'nov.',
      'other': 'déc.',
    });
    return '$_temp0';
  }

  @override
  String get payrollMonthStripA11y => 'Mois de paie';

  @override
  String payrollMonthPillA11y(String month, String status) {
    return '$month · $status';
  }

  @override
  String get payrollMonthNoPayroll => 'Pas de paie';

  @override
  String payrollNoticesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres points',
      one: '1 autre point',
    );
    return '$_temp0';
  }

  @override
  String get payrollNoticesLess => 'Masquer';

  @override
  String get payrollDashErrorServerTitle => 'Le serveur n\'a pas répondu';

  @override
  String get payrollDashErrorServer =>
      'Le tableau de bord de la paie n\'a pas pu être lu au serveur. Réessayez dans un instant ; si le problème persiste, contactez le support.';

  @override
  String get payrollDashErrorForbidden =>
      'Votre compte ne lit pas la paie. Demandez ce droit à l\'administrateur de l\'école.';

  @override
  String get payrollDashRefresh => 'Actualiser';

  @override
  String payrollDashSituationAt(String date) {
    return 'Situation au $date';
  }

  @override
  String get payrollDashKpiPaid => 'Versé';

  @override
  String payrollDashKpiPaidSubline(int percent, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents soldés',
      one: '1 agent soldé',
      zero: 'aucun agent soldé',
    );
    return '$percent % du net · $_temp0 pour le mois';
  }

  @override
  String get payrollDashKpiRemaining => 'Reste dû';

  @override
  String payrollDashKpiRemainingSubline(String arrears) {
    return 'dont $arrears d\'arriérés des mois validés';
  }

  @override
  String get payrollDashKpiRemainingDraft => 'À verser après validation';

  @override
  String payrollDashByMonthSubtitle(String currency) {
    return 'Le net de chaque mois de paie, en $currency — touchez un mois pour l\'ouvrir';
  }

  @override
  String get payrollDashKpisA11y => 'Chiffres clés de la paie du mois';

  @override
  String get payrollDashSplitTitle => 'Du brut au net';

  @override
  String get payrollNoValue => '—';

  @override
  String get payrollDashRefreshOffline =>
      'Hors ligne : le tableau de bord n\'a pas été relu, les chiffres affichés sont ceux d\'avant.';

  @override
  String get payrollDashRefreshFailed =>
      'Le tableau de bord n\'a pas pu être relu ; les chiffres affichés sont ceux d\'avant.';

  @override
  String get payrollDashNotTrackedKpi => 'Non suivi avant la v2';

  @override
  String get presenceMarkPickMonth => 'Choisir un mois';

  @override
  String presenceMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'janv.',
      '2': 'févr.',
      '3': 'mars',
      '4': 'avr.',
      '5': 'mai',
      '6': 'juin',
      '7': 'juil.',
      '8': 'août',
      '9': 'sept.',
      '10': 'oct.',
      '11': 'nov.',
      'other': 'déc.',
    });
    return '$_temp0';
  }

  @override
  String get hrPresenceYearColMonth => 'Mois';

  @override
  String get hrPresenceYearColShare => 'Répartition';

  @override
  String get hrPresenceYearColPresence => 'Présence';

  @override
  String get hrPresenceYearColScored => 'Jours pointés';

  @override
  String get hrPresenceYearColProfile => 'Profil';

  @override
  String get hrPresenceYearTotal => 'Année';

  @override
  String hrPresenceCalendarLate(int minutes) {
    return '+$minutes min';
  }

  @override
  String get hrPresenceCalendarUnjustified => 'Non justifiée';

  @override
  String hrPresenceEvidenceUnjustified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count absences non justifiées',
      one: '1 absence non justifiée',
    );
    return '$_temp0 (seuil : 3)';
  }

  @override
  String hrPresenceEvidenceAbsences(int count, int scored, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count absences',
      one: '1 absence',
    );
    return '$_temp0 sur $scored jours pointés, soit $pct % (seuil : 10 %)';
  }

  @override
  String hrPresenceEvidenceLates(int count, int scored, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retards',
      one: '1 retard',
    );
    return '$_temp0 sur $scored jours pointés, soit $pct % (seuil : plus de 15 %)';
  }

  @override
  String hrPresenceEvidenceRates(int presence, int late) {
    return 'Présence $presence %, retards $late % des jours pointés';
  }

  @override
  String hrPresenceEvidenceCoverage(int scored, int classDays) {
    return '$scored jours pointés sur $classDays jours de classe';
  }

  @override
  String get presenceCalendarPending => 'à envoyer';

  @override
  String hrPresenceDaySheetTitle(String day) {
    return 'Pointage du $day';
  }

  @override
  String get hrPresenceDaySheetSaved =>
      'Chaque geste s\'enregistre sur la tablette et part au serveur dès que possible ; les taux de la fiche suivront.';

  @override
  String get hrPresenceDayReadOnlyRight =>
      'Votre compte consulte ce pointage sans pouvoir le modifier.';

  @override
  String get hrPresenceDayMonthClosed =>
      'Le mois est clos : ce jour ne se modifie plus.';

  @override
  String get hrPresenceDayValidated =>
      'Le rapport de ce jour est validé : rouvrez-le dans le registre pour le corriger.';

  @override
  String get hrPresenceDayMissing =>
      'La tablette n\'a pas encore reçu ce jour tel que le serveur le connaît. Elle le relit ; vous pouvez aussi le corriger dans le registre.';

  @override
  String get hrPresenceDayDivergent =>
      'La tablette et le serveur ne disent pas la même chose pour ce jour. Corrigez-le dans le registre, qui montre la version de la tablette.';

  @override
  String get hrPresenceDayOpenRegister => 'Ouvrir dans le registre';

  @override
  String get hrPresenceDayLoading => 'Lecture du jour sur la tablette';

  @override
  String hrPresenceDayArrival(String time) {
    return 'Arrivée $time';
  }

  @override
  String hrPresenceDayDeparture(String time) {
    return 'Départ $time';
  }

  @override
  String hrPresenceDayPendingNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours corrigés sur la tablette',
      one: '1 jour corrigé sur la tablette',
    );
    return '$_temp0 : les taux et le profil seront recalculés quand le serveur l\'aura reçu.';
  }

  @override
  String get hrPresenceProfilesReportTitle => 'Fiche individuelle du personnel';

  @override
  String get hrPresenceProfilesReportTooltip =>
      'Télécharger la liste affichée en PDF, avec ses filtres';

  @override
  String get hrPresenceProfilesReportFailed =>
      'La liste de la fiche individuelle n\'a pas pu être préparée.';

  @override
  String get hrPresenceSheetTitle => 'Fiche de présence';

  @override
  String get hrPresenceSheetTooltip =>
      'Télécharger la fiche de présence en PDF';

  @override
  String get hrPresenceSheetTooltipSealed =>
      'Télécharger la fiche de présence du mois clos : pièce scellée';

  @override
  String get hrPresenceSheetTooltipDraft =>
      'Télécharger la fiche de présence : provisoire, la période n\'est pas close';

  @override
  String get hrPresenceSheetForbidden =>
      'La fiche d\'un mois clos est une pièce scellée : il faut aussi le droit d\'émettre des documents.';

  @override
  String get hrPresenceSheetNotFound =>
      'Cet agent, ou l\'année scolaire du mois, est introuvable sur le serveur.';

  @override
  String get hrPresenceSheetFailed =>
      'La fiche de présence n\'a pas pu être préparée.';

  @override
  String get hrPresenceSheetUnsentTitle => 'Des pointages attendent l\'envoi';

  @override
  String hrPresenceSheetUnsentMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pointages de cet agent ne sont pas encore envoyés',
      one: '1 pointage de cet agent n\'est pas encore envoyé',
    );
    return '$_temp0 au serveur : la fiche ne les comptera pas.';
  }

  @override
  String get hrPresenceSheetUnsentConfirm => 'Télécharger quand même';

  @override
  String get payrollAgentTitle => 'Fiche de l\'agent';

  @override
  String get payrollAgentEyebrow => 'Situation de paie';

  @override
  String get payrollAgentPrevious => 'Agent précédent';

  @override
  String get payrollAgentNext => 'Agent suivant';

  @override
  String payrollAgentUsualPayout(String detail) {
    return 'Versement habituel · $detail';
  }

  @override
  String get payrollAgentPayoutCash => 'Espèces · caisse';

  @override
  String get payrollAgentEditProfile => 'Modifier le profil de paie';

  @override
  String get payrollAgentOwed => 'Reste dû par l\'école';

  @override
  String payrollAgentOwedMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois non soldés',
      one: '1 mois non soldé',
    );
    return '$_temp0';
  }

  @override
  String get payrollAgentOwedNone => 'Aucun arriéré';

  @override
  String get payrollAgentLoans => 'Prêts & avances en cours';

  @override
  String get payrollAgentLoansHint => 'À retenir sur les paies à venir';

  @override
  String get payrollAgentLoansNone => 'Aucun encours';

  @override
  String payrollAgentPaidYear(String year) {
    return 'Perçu en $year';
  }

  @override
  String payrollAgentPaidYearOf(int count, String due) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sur $due dus · $count mois validés',
      one: 'sur $due dus · 1 mois validé',
    );
    return '$_temp0';
  }

  @override
  String get payrollAgentPaidYearNone => 'Aucun mois validé';

  @override
  String payrollAgentUpcoming(String month) {
    return 'Net prévu · $month';
  }

  @override
  String payrollAgentMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fiches de paie · $count mois',
      one: 'Fiches de paie · 1 mois',
    );
    return '$_temp0';
  }

  @override
  String payrollAgentMonthPaid(String amount) {
    return 'perçu $amount';
  }

  @override
  String get payrollSettlementUnpaid => 'Non payé';

  @override
  String get payrollSettlementPartial => 'Partiel';

  @override
  String get payrollSettlementDeferred => 'Différé';

  @override
  String get payrollSettlementSettled => 'Soldé';

  @override
  String get payrollSettlementNothing => 'Rien à verser';

  @override
  String get payrollAgentEmpty => 'Aucune fiche de paie';

  @override
  String get payrollAgentEmptyHint =>
      'L\'agent figurera dans la paie du mois dès que son contrat sera enregistré au Fichier du personnel.';

  @override
  String get payrollLedgerOpenAgent => 'Ouvrir la fiche de l\'agent';

  @override
  String get payrollAgentPanelEyebrow => 'Fiche de paie';

  @override
  String get payrollAgentSegmentCalc => 'Détail du calcul';

  @override
  String get payrollAgentSegmentPayslip => 'Bulletin';

  @override
  String payrollAgentPayRemaining(String amount) {
    return 'Verser · reste $amount';
  }

  @override
  String get payrollAgentPayments => 'Versements';

  @override
  String get payrollAgentWhatsappAgain => 'Renvoyer par WhatsApp';

  @override
  String payrollAgentScaleFrozen(int days, String absences) {
    return 'Barème figé à la validation : $days j de référence · absences $absences.';
  }

  @override
  String payrollAgentScaleCurrent(int days, String absences) {
    return 'Barème en vigueur : $days jours ouvrés dans le mois · absences $absences.';
  }

  @override
  String get payrollAgentAbsencesDeducted => 'retenues';

  @override
  String get payrollAgentAbsencesIndicative => 'indicatives';

  @override
  String get payrollCalcGains => 'Gains';

  @override
  String get payrollCalcDeductions => 'Retenues';

  @override
  String get payrollCalcNet => 'Net';

  @override
  String get payrollCalcPayout => 'Versement';

  @override
  String get payrollCalcGross => 'Salaire brut (A)';

  @override
  String get payrollCalcDeductionsTotal => 'Total retenues (B)';

  @override
  String get payrollCalcNetToPay => 'Net à payer du mois · (A) − (B)';

  @override
  String payrollCalcAbsenceFormula(int days, String base, int divisor) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days j d\'absence',
      one: '1 j d\'absence',
    );
    return '$_temp0 · base $base ÷ $divisor j';
  }

  @override
  String payrollCalcAbsenceIndicative(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days j d\'absence',
      one: '1 j d\'absence',
    );
    return '$_temp0 · non retenus (barème de l\'école)';
  }

  @override
  String get payrollCalcAbsenceHourly => 'Payé aux heures — sans objet';

  @override
  String payrollCalcRate(int percent) {
    return 'Taux de versement du mois · $percent %';
  }

  @override
  String get payrollCalcRateFull =>
      'Taux de versement du mois · 100 % — versement intégral du net';

  @override
  String get payrollCalcFixed => 'Montant fixe';

  @override
  String get payrollCalcDeferred => 'Part non versée → arriéré';

  @override
  String get payrollCalcAfterValidation =>
      'Les versements seront possibles après validation.';

  @override
  String get payrollKpiSchoolDeductions => 'Retenues école';

  @override
  String get payrollKpiSchoolDeductionsDetail => 'Absences · IPR/CNSS · PC/E';

  @override
  String get payrollKpiLoans => 'Avances & prêts';

  @override
  String get payrollAgentLoansTitle => 'Prêts & avances';

  @override
  String get payrollAgentAdvanceSingle => 'Avance sur salaire';

  @override
  String payrollAgentAdvanceLoan(int count) {
    return 'Prêt · $count mois';
  }

  @override
  String payrollAgentNextInstallment(String amount, String month) {
    return 'Prochaine retenue : $amount sur la paie de $month';
  }

  @override
  String get payrollAgentLoansEmpty =>
      'Aucune avance ni prêt. Les demandes se font dans RH · Paie ▸ Avances & prêts.';

  @override
  String get payrollAgentArrearsTitle => 'Arriérés de salaire';

  @override
  String payrollAgentArrearPaid(String paid, String net) {
    return 'perçu $paid / $net';
  }

  @override
  String get payrollAgentArrearPriority => 'à solder en priorité';

  @override
  String get payrollAgentArrearsEmpty =>
      'Aucun arriéré : aucun mois passé n\'est en retard.';

  @override
  String get payrollAgentArrearsSettle => 'Régler les arriérés';

  @override
  String payrollAgentTotalsTitle(String year) {
    return 'Cumuls · $year';
  }

  @override
  String get payrollAgentTotalsGross => 'Salaire brut';

  @override
  String get payrollAgentTotalsIprCnss => 'IPR & CNSS';

  @override
  String get payrollAgentTotalsAbsence => 'Absences retenues';

  @override
  String get payrollAgentTotalsChildcare => 'PC/E';

  @override
  String get payrollAgentTotalsAdvances => 'Avances & prêts remboursés';

  @override
  String get payrollAgentTotalsPaid => 'Net perçu';

  @override
  String payrollAgentTotalsMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sur $count mois validés.',
      one: 'Sur 1 mois validé.',
    );
    return '$_temp0';
  }

  @override
  String get payrollAgentTotalsNet => 'Net dû';

  @override
  String payrollAgentNextInstallmentCarried(
    String amount,
    String month,
    String carried,
  ) {
    return 'Prochaine retenue : $amount sur la paie de $month · $carried reportés';
  }

  @override
  String get payrollAgentArrearsDetail => 'Voir le détail';

  @override
  String get payrollBarDraftWriteDetail =>
      'Touchez un agent pour ouvrir sa fiche ; le crayon de sa ligne ouvre directement ses éléments variables du mois.';

  @override
  String get payrollBarSubmittedManageDetail =>
      'Vérifiez le livre, puis validez-la, ou renvoyez-la à l\'économe avec un motif.';

  @override
  String get payrollBarValidatedDetail =>
      'Les montants sont figés : versez chaque agent depuis sa ligne, puis diffusez les bulletins.';

  @override
  String get payrollPayoutBarFullDetail =>
      'Si la trésorerie ne permet pas de tout payer, fixez un taux pour le mois, ou un montant fixe dans le profil de paie d\'un agent.';

  @override
  String payrollArrearsBannerDetail(String months) {
    return 'Reste à payer sur $months. Un arriéré se règle sur son mois d\'origine, depuis le registre des arriérés.';
  }

  @override
  String get payrollPayslipProvisionalBanner =>
      'Provisoire — paie non encore validée par la direction';

  @override
  String get payrollPayslipName => 'Nom et postnom';

  @override
  String get payrollPayslipGrossA => 'Salaire brut (A)';

  @override
  String get payrollPayslipAmount => 'Montant';

  @override
  String get payrollPayslipNetDue =>
      'Rémunération due (net à payer) · (A) − (B)';

  @override
  String get payrollPayslipBalancePaid => 'Montant déjà perçu';

  @override
  String get payrollPayslipBalanceRest => 'Reste à percevoir';

  @override
  String payrollPayslipBalanceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versements',
      one: '1 versement',
      zero: 'aucun versement',
    );
    return '$_temp0';
  }

  @override
  String get payrollPayslipBalanceDebt => 'dette de l\'école envers l\'agent';

  @override
  String payrollPayslipBalanceRatio(int percent) {
    return '$percent % réglé';
  }

  @override
  String get hrPresenceRecapEyebrow => 'Récapitulatif pour la paie';

  @override
  String get hrPresenceRecapRateDetail => 'hors vacataires payés à l\'heure';

  @override
  String get hrPresenceRecapColAbsences => 'Absences et retards';

  @override
  String hrPresenceRecapUnjustified(int count) {
    return '$count NJ';
  }

  @override
  String hrPresenceRecapJustified(int count) {
    return '$count J';
  }

  @override
  String get hrPresenceRecapNoAbsence => 'Aucune';

  @override
  String hrPresenceRecapLates(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retards · $minutes min',
      one: '1 retard · $minutes min',
    );
    return '$_temp0';
  }

  @override
  String hrPresenceRecapTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Total · $count agents',
      one: 'Total · 1 agent',
    );
    return '$_temp0';
  }

  @override
  String staffAttendanceToastMonthReopened(String month) {
    return '$month rouvert';
  }

  @override
  String get hrPresenceRecapReopen => 'Rouvrir le mois';

  @override
  String hrPresenceRecapReopenTitle(String month) {
    return 'Rouvrir $month ?';
  }

  @override
  String get hrPresenceRecapReopenCancel => 'Annuler';

  @override
  String get hrPresenceRecapReopenReason => 'Motif de la réouverture';

  @override
  String get hrPresenceRecapReopenReasonRequired => 'Le motif est obligatoire.';

  @override
  String get hrPresenceRecapReopenHelper =>
      'Consigné avec le geste. Les jours validés le restent : rouvrez le jour à corriger, puis reclôturez. La fiche de présence du mois est annulée.';

  @override
  String get hrPresenceRecapReopenedOnTablet =>
      'Réouverture enregistrée sur la tablette, en attente d\'envoi';

  @override
  String get payrollPayslipUnjustifiedLabel => 'Absences non justifiées';

  @override
  String payrollPayslipAbsenceDaysValue(int absences, int days) {
    return '$absences j NJ sur $days jours ouvrés';
  }

  @override
  String hrPresenceRecapCost(String month) {
    return 'Coût de la paie de $month';
  }

  @override
  String hrPresenceRecapCostPlanned(String next) {
    return 'Prévu · versée début $next · hors charges patronales';
  }

  @override
  String get hrPresenceRecapCostFrozen => 'Paie validée : chiffres figés';

  @override
  String get hrPresenceRecapDeduction => 'Retenue pour absences';

  @override
  String hrPresenceRecapDeductionDetail(int days) {
    return '÷ $days jours ouvrés';
  }

  @override
  String get hrPresenceRecapColGross => 'Brut prévu';

  @override
  String get hrPresenceRecapColDeduction => 'Retenue';

  @override
  String get hrPresenceRecapColGrossAfter => 'Brut après absences';

  @override
  String hrPresenceRecapHourlyRate(String hours, String rate) {
    return '$hours × $rate';
  }

  @override
  String get hrPresenceRecapPaidHourly => 'payé à l\'heure';

  @override
  String hrPresenceRecapDeductionDays(int days, String rate) {
    return '$days j × $rate';
  }

  @override
  String get hrPresenceRecapWithDeduction => 'Avec retenue';

  @override
  String hrPresenceRecapLegendPay(int days) {
    return 'Retenue = salaire de base ÷ $days jours ouvrés du mois × jours NJ · brut avant IPR, CNSS et avances, hors charges patronales';
  }

  @override
  String hrPresenceRecapTotalCurrency(String currency) {
    return 'Total · $currency';
  }

  @override
  String get hrPresenceRecapStatusPlanned => 'Prévu';

  @override
  String get hrPresenceRecapStatusFrozen => 'Figé';

  @override
  String get payrollRuleDeductionTypeInUse =>
      'Cette rubrique a déjà servi : archivez-la plutôt.';

  @override
  String get payrollRuleDeductionTypeLabelTaken =>
      'Une rubrique active de cette devise porte déjà ce libellé.';

  @override
  String get payrollRuleDeductionTypeLimit =>
      'Six rubriques actives au plus par devise : archivez-en une pour continuer.';

  @override
  String get payrollRuleDeductionTypeCodeTaken =>
      'Ce code est déjà pris par une autre rubrique, même archivée.';

  @override
  String get payrollRuleDeductionTypeFieldLocked =>
      'Cette rubrique a servi : son code et sa devise ne changent plus.';

  @override
  String get payrollRuleDeductionTypeCurrencyUnknown =>
      'Cette devise n\'est pas réglée pour l\'école.';

  @override
  String get payrollRuleDeductionTypeArchived =>
      'Cette rubrique est archivée : seule la mise à 0 est possible.';

  @override
  String get payrollRuleDeductionCurrency =>
      'Cette retenue est saisie dans une autre devise que la paie du mois.';

  @override
  String get payrollRuleDeductionTypeGone =>
      'Cette rubrique a été supprimée ou refusée.';

  @override
  String get payrollDeductionsTitle => 'Retenues de l\'école';

  @override
  String get payrollDeductionsSubtitle =>
      'Vos rubriques, à côté des cinq retenues du modèle. Le montant par défaut vaut pour tous les agents de la devise ; le crayon du livre le remplace pour un agent.';

  @override
  String get payrollDeductionsEmpty => 'Aucune rubrique pour l\'instant.';

  @override
  String get payrollDeductionsAdd => 'Ajouter une rubrique';

  @override
  String get payrollDeductionsArchivedTitle => 'Archivées';

  @override
  String get payrollDeductionsLabel => 'Libellé';

  @override
  String get payrollDeductionsNewTitle => 'Nouvelle rubrique';

  @override
  String get payrollDeductionsEditTitle => 'Modifier la rubrique';

  @override
  String get payrollDeductionsEdit => 'Modifier';

  @override
  String get payrollDeductionsCode => 'Code';

  @override
  String get payrollDeductionsCodeInvalid =>
      '2 à 12 caractères : lettres, chiffres, - ou _.';

  @override
  String get payrollDeductionsDescription => 'Description';

  @override
  String get payrollDeductionsDescriptionTooLong => '200 caractères au plus.';

  @override
  String get payrollDeductionsCurrency => 'Devise';

  @override
  String get payrollDeductionsDefaultAmount => 'Montant par défaut';

  @override
  String get payrollDeductionsDefaultHint =>
      'Retenu chaque mois à tous les agents payés dans cette devise, sauf montant saisi pour un agent. À 0, rien n\'est retenu.';

  @override
  String get payrollDeductionsLockedHint =>
      'Cette rubrique a servi : son code et sa devise ne changent plus.';

  @override
  String get payrollDeductionsColDefault => 'Par défaut';

  @override
  String get payrollRuleAdvanceKindDisabled =>
      'L\'école n\'accorde plus ce type d\'avance : voyez la configuration de la paie.';

  @override
  String get payrollSettingsModelTitle => 'Retenues du modèle';

  @override
  String get payrollSettingsModelSubtitle =>
      'Coupez ce que votre école n\'applique pas : ces retenues disparaissent de la saisie et du bulletin.';

  @override
  String get payrollSettingsLegalToggle => 'Retenir l\'IPR et la CNSS';

  @override
  String get payrollSettingsAdvancesToggle =>
      'Accorder des avances sur salaire';

  @override
  String get payrollSettingsLoansToggle => 'Accorder des prêts au personnel';

  @override
  String get payrollVarsSectionEarnings => 'Gains';

  @override
  String get payrollVarsSectionDeductions => 'Retenues du modèle';

  @override
  String payrollVarsCustomDefault(String amount) {
    return 'Par défaut : $amount';
  }

  @override
  String get payrollVarsCustomFromDefault => 'Montant par défaut';

  @override
  String payrollVarsCustomOtherCurrency(String label, String currency) {
    return '$label ($currency)';
  }

  @override
  String get payrollRuleDeductionTypeRefused =>
      'Une rubrique modifiée a été refusée : corrigez-la dans la configuration, puis synchronisez.';

  @override
  String get payrollDeductionsArchive => 'Archiver';

  @override
  String get payrollDeductionsRestore => 'Restaurer';

  @override
  String get payrollDeductionsDelete => 'Supprimer';

  @override
  String get payrollDeductionsDeleteOffline => 'Supprimer (en ligne seulement)';

  @override
  String get payrollDeductionsMoveUp => 'Monter';

  @override
  String get payrollDeductionsMoveDown => 'Descendre';

  @override
  String get payrollDeductionsActions => 'Actions de la rubrique';

  @override
  String get payrollDeductionsLabelRequired => 'Le libellé est obligatoire.';

  @override
  String get payrollDeductionsLabelTooLong => '40 caractères au plus.';

  @override
  String get payrollDeductionsPending => 'En attente d\'envoi';

  @override
  String get payrollDeductionsDeleteBody =>
      'Cette rubrique disparaîtra définitivement.';

  @override
  String get payrollToastDeductionTypeSaved => 'Rubrique enregistrée.';

  @override
  String get payrollToastDeductionTypeRemoved => 'Rubrique supprimée.';

  @override
  String get payrollVarsCustomTitle => 'Retenues de l\'école';

  @override
  String payrollDeductionsDeleteTitle(String label) {
    return 'Supprimer « $label » ?';
  }

  @override
  String payrollVarsCustomArchived(String label) {
    return '$label (archivée)';
  }

  @override
  String payrollVarsCustomTrimmed(String requested, String taken) {
    return 'Saisi $requested, retenu $taken';
  }

  @override
  String get payrollVarsCustomClear => 'Mettre à 0';

  @override
  String get payrollRuleDeductionTypeUnknown =>
      'Une retenue vise une rubrique que cette tablette ne connaît pas encore : synchronisez.';

  @override
  String get payrollDeductionRefusedDismiss => 'J\'ai lu';

  @override
  String get payrollDeductionTrimmedShort => 'Retenue rognée';

  @override
  String get payrollAgentTotalsCustom => 'Retenues de l\'école';

  @override
  String get payrollKpiSchoolDeductionsDetailCustom =>
      'Absences · IPR/CNSS · PC/E · rubriques';

  @override
  String get payrollConfirmFixedDeductionsCustom =>
      'Retenues (absences, IPR/CNSS, PC/E, rubriques)';

  @override
  String payrollDeductionForeignNotice(String list) {
    return 'Retenues saisies dans une autre devise que la paie : $list. Ressaisissez le montant ou mettez-le à 0.';
  }

  @override
  String payrollDeductionForeignNoticeSubmitted(String list) {
    return 'Retenues saisies dans une autre devise que la paie : $list. La direction renvoie d\'abord la paie, puis l\'économe corrige.';
  }

  @override
  String payrollDeductionRefusedNotice(String list) {
    return 'Retenues retirées du calcul : $list.';
  }

  @override
  String payrollConfirmTrimmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retenues seront rognées',
      one: 'Une retenue sera rognée',
    );
    return '$_temp0 : le brut n\'a pas suffi.';
  }

  @override
  String get payrollDashCustom => 'Retenues de l\'école';

  @override
  String payrollVarsCustomRefused(String amount, String reason) {
    return 'Montant refusé : $amount. $reason';
  }

  @override
  String payrollVarsCustomForeign(String amount) {
    return '$amount saisis dans une autre devise que la paie du mois.';
  }

  @override
  String payrollDeductionNamed(String name, String label) {
    return '$name ($label)';
  }

  @override
  String payrollDeductionRefusedItem(String name, String reason) {
    return '$name : $reason';
  }

  @override
  String get subMenuResultatsSaisie => 'Saisie des notes';

  @override
  String get coteSaisieEyebrow => 'Résultats · Saisie des notes';

  @override
  String get coteSelectionChange => 'Changer';

  @override
  String get coteSelectionChangeHint => 'Changer de classe ou de portée';

  @override
  String get coteSelectionCollapse => 'Replier';

  @override
  String get coteSaisieTitle => 'Saisir les notes d\'une classe';

  @override
  String get coteSaisieOpen => 'Ouvrir la saisie';

  @override
  String get coteDecoupageTrimestres => 'Trimestres';

  @override
  String get coteDecoupageSemestres => 'Semestres';

  @override
  String get cotePorteeUnSemestre => 'Un semestre';

  @override
  String get cotePorteeUnTrimestre => 'Un trimestre';

  @override
  String get coteDecoupageEtapes => 'Étapes';

  @override
  String get cotePorteeUneEtape => 'Une étape';

  @override
  String get cotePorteeLesEtapes => 'Toutes les étapes';

  @override
  String coteEtapeLong(int numero) {
    return 'Étape $numero';
  }

  @override
  String get cotePorteeLesSemestres => 'Les semestres';

  @override
  String get cotePorteeLesTrimestres => 'Les trimestres';

  @override
  String coteColumnPeriod(int numero) {
    return 'P$numero';
  }

  @override
  String coteColumnPeriodLong(int numero) {
    String _temp0 = intl.Intl.pluralLogic(
      numero,
      locale: localeName,
      other: '${numero}e période',
      one: '1re période',
    );
    return '$_temp0';
  }

  @override
  String coteColumnEtape(String name) {
    return '$name :2';
  }

  @override
  String coteColumnEtapeLong(String name) {
    return '$name : moyenne des deux notes';
  }

  @override
  String coteColumnStepShort(int numero) {
    return 'É$numero';
  }

  @override
  String coteColumnTe(int numero) {
    return 'TE$numero';
  }

  @override
  String coteColumnTeLong(String name) {
    return 'Total épreuves · $name';
  }

  @override
  String coteColumnEvalEtape(int numero) {
    return 'EÉ$numero';
  }

  @override
  String coteColumnEvalEtapeLong(int numero) {
    return 'Éval. étape $numero';
  }

  @override
  String get coteCellEtapePartielle =>
      'Étape partielle : la note manquante compte 0';

  @override
  String get coteLegendEtape => 'Moyenne d\'étape (:2)';

  @override
  String get coteLegendPartielle => 'Étape partielle';

  @override
  String get palmaresTitle => 'Palmarès';

  @override
  String get palmaresMenu => 'Palmarès';

  @override
  String get palmaresColStudent => 'Élève';

  @override
  String get palmaresColTotal => 'Total';

  @override
  String get palmaresColPercent => '%';

  @override
  String palmaresPlaceTied(int place) {
    return '$place ex æquo';
  }

  @override
  String get palmaresNotRanked => 'Non classé';

  @override
  String palmaresPercentValue(String value) {
    return '$value %';
  }

  @override
  String get coteViewLabel => 'Mode de saisie';

  @override
  String get coteCourseColStudent => 'Élève';

  @override
  String get coteCourseColTe => 'Total épreuves';

  @override
  String get coteCourseColEval => 'Évaluation d\'étape';

  @override
  String get coteCourseColResult => 'Moyenne de l\'étape';

  @override
  String get coteCourseColStatus => 'État';

  @override
  String get coteRowPartial => 'Partielle';

  @override
  String get coteRowEmpty => 'À saisir';

  @override
  String get coteCourseNoUnit => 'Aucune étape à saisir dans cette grille.';

  @override
  String coteCourseUnitExam(String exam, String group) {
    return '$exam $group';
  }

  @override
  String palmaresOrdinal(int place) {
    String _temp0 = intl.Intl.pluralLogic(
      place,
      locale: localeName,
      other: '${place}e',
      one: '1er',
    );
    return '$_temp0';
  }

  @override
  String get palmaresGridModeNotes => 'Notes';

  @override
  String get palmaresGridModePercents => 'Pourcentages';

  @override
  String get palmaresGridModeBoth => 'Les deux';

  @override
  String palmaresGridSortAction(String branche) {
    return 'Classer par $branche';
  }

  @override
  String get palmaresGridPlace => 'Place';

  @override
  String palmaresGridMax(String max) {
    return '/$max';
  }

  @override
  String get palmaresGridNotRankedShort => 'NC';

  @override
  String get coteFicheShort => 'Fiche';

  @override
  String get resultsScopeChange => 'Changer';

  @override
  String get coteRejectedStatutWithValue =>
      'Refusée : un élève absent ou dispensé n\'a pas de note.';

  @override
  String coteStepGroupTrimester(int numero) {
    return 'T$numero';
  }

  @override
  String coteStepGroupSemester(int numero) {
    return 'S$numero';
  }

  @override
  String coteCourseCheckCount(int count) {
    return '$count à vérifier';
  }

  @override
  String get coteCourseCompleteShort => 'Complet';

  @override
  String coteCourseCompleteOf(int total) {
    return '/ $total complets';
  }

  @override
  String coteBarEntered(int total, int max) {
    return '/ $total saisies · sur $max';
  }

  @override
  String coteBarEnteredExam(int total, int max) {
    return '/ $total saisies · sur $max (examen)';
  }

  @override
  String get coteKeyNextStudent => 'élève suivant';

  @override
  String get coteKeyMove => 'naviguer';

  @override
  String get coteKeyAbsent => 'absent';

  @override
  String get coteKeyExempt => 'dispensé';

  @override
  String get coteKeyEscape => 'Échap';

  @override
  String get coteKeyCancel => 'annuler';

  @override
  String get coteKeyDecimal => 'décimale';

  @override
  String coteCourseColReminder(String step) {
    return 'Rappel $step';
  }

  @override
  String get coteCourseColStatuts => 'Absent · Disp.';

  @override
  String coteReminder(String step, String note) {
    return '$step : $note';
  }

  @override
  String coteReminderAverageOf(String first, String last) {
    return 'Moy. $first-$last';
  }

  @override
  String get coteButtonAbsent => 'Abs';

  @override
  String get coteButtonExempt => 'Disp';

  @override
  String get coteRowAbsent => 'Absent';

  @override
  String get coteRowExempt => 'Dispensé';

  @override
  String get coteRowLocked => 'Verrouillée';

  @override
  String get coteRowCheck => 'À vérifier';

  @override
  String get coteRowRejected => 'Refusée';

  @override
  String coteRowRange(int max) {
    return 'De 0 à $max';
  }

  @override
  String get coteAlertZero => 'Zéro : absent plutôt ?';

  @override
  String coteAlertGap(String step, String note) {
    return 'Écart avec $step ($note)';
  }

  @override
  String get coteAlertConfirm => 'C\'est juste';

  @override
  String coteReplacedTitle(String name) {
    return 'Note de $name modifiée';
  }

  @override
  String coteReplacedDetail(String branche, String before, String after) {
    return '$branche · $before → $after';
  }

  @override
  String get coteReplacedUndo => 'Annuler';

  @override
  String get coteOneMode => 'Un élève à la fois';

  @override
  String get coteOneList => 'Toute la liste';

  @override
  String coteOnePosition(int index, int total) {
    return 'élève $index / $total';
  }

  @override
  String coteOneNext(String name) {
    return 'Suivant · $name';
  }

  @override
  String get coteOneLast => 'Dernier élève';

  @override
  String get coteOnePrevious => 'Élève précédent';

  @override
  String coteOneHint(int total) {
    return '/ $total saisies · glissez pour changer d\'élève';
  }

  @override
  String get coteFicheAction => 'Fiche centralisatrice';

  @override
  String get coteFicheBlankShort => 'Vierge';

  @override
  String get coteFicheFilledShort => 'Remplie';

  @override
  String get coteFichesClassBlank => 'Toutes les fiches vierges de la classe';

  @override
  String get coteFichesClassFilled => 'Toutes les fiches remplies de la classe';

  @override
  String get resultatsDocumentBusy =>
      'Une autre impression est en cours sur le serveur. Réessayez dans un instant.';

  @override
  String get resultatsDocumentForbidden =>
      'Votre compte n\'a pas le droit d\'obtenir ce document.';

  @override
  String get coteFichesUnsent =>
      'Des notes ne sont pas encore envoyées : une fiche remplie ne les contiendra pas.';

  @override
  String get coteFicheNoCourse =>
      'Aucune fiche à imprimer : aucun cours n\'est noté sur cette grille.';

  @override
  String coteFicheStage(String etape) {
    return 'Toute la classe · $etape';
  }

  @override
  String coteFicheNoExam(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Aucune fiche à imprimer : aucun cours de la classe n\'a d\'examen sur cette étape.',
      'other':
          'Aucune fiche à imprimer : aucun cours de la classe n\'a d\'examen sur cette période.',
    });
    return '$_temp0';
  }

  @override
  String get coteFicheNoStudent =>
      'Aucune fiche à imprimer : cette classe n\'a aucun élève actif.';

  @override
  String get coteFicheNoGrid =>
      'Aucune fiche à imprimer : cette classe n\'a pas encore de barème.';

  @override
  String get coteFicheFailed =>
      'La fiche centralisatrice n\'a pas pu être obtenue. Réessayez.';

  @override
  String get coteColumnExam => 'Exam.';

  @override
  String coteColumnExamOf(String group) {
    return 'Examen $group';
  }

  @override
  String coteColumnExamLong(String group) {
    return 'Examen · $group';
  }

  @override
  String coteColumnNamedOf(String label, String group) {
    return '$label $group';
  }

  @override
  String coteColumnNamedLong(String label, String group) {
    return '$label · $group';
  }

  @override
  String coteColumnTotalOf(String group) {
    return 'Tot. $group';
  }

  @override
  String coteColumnTotalLong(String group) {
    return 'Total · $group';
  }

  @override
  String coteGroupShortSemester(int ordre) {
    return 'S$ordre';
  }

  @override
  String coteGroupShortTrimester(int ordre) {
    return 'T$ordre';
  }

  @override
  String get coteColumnCours => 'Cours';

  @override
  String coteColumnTotalScope(String group) {
    return 'Total $group · %';
  }

  @override
  String get coteColumnAnnual => 'Annuel · %';

  @override
  String get coteSaving => 'Enregistrement…';

  @override
  String coteSavedAt(String time) {
    return 'Enregistré à $time';
  }

  @override
  String coteSaveOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes en attente',
      one: '1 note en attente',
    );
    return 'Hors ligne · $_temp0';
  }

  @override
  String get coteSaveFailed => 'Échec d\'enregistrement';

  @override
  String get coteSaveRetry => 'Réessayer';

  @override
  String get coteSaveSessionExpired =>
      'Session expirée · reconnectez-vous pour envoyer les notes';

  @override
  String get coteFromCacheBanner =>
      'Copie de l\'appareil : le serveur n\'a pas répondu. La saisie reste enregistrée ici.';

  @override
  String get coteStorageFailed =>
      'Cette note n\'a pas pu être enregistrée sur l\'appareil.';

  @override
  String coteChangedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes mises à jour',
      one: '1 note mise à jour',
    );
    return '$_temp0';
  }

  @override
  String get coteListSearchHint => 'Rechercher un élève';

  @override
  String get coteListFilterAll => 'Tous';

  @override
  String get coteListFilterTodo => 'À compléter';

  @override
  String get coteListFilterDone => 'Complets';

  @override
  String get coteListFilterSemantics => 'Filtrer les élèves';

  @override
  String get coteListComplete => 'Saisie complète';

  @override
  String coteListMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes manquantes',
      one: '1 note manquante',
    );
    return '$_temp0';
  }

  @override
  String coteListToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes à corriger',
      one: '1 note à corriger',
    );
    return '$_temp0';
  }

  @override
  String coteListEmptySearch(String query) {
    return 'Aucun élève ne correspond à « $query ».';
  }

  @override
  String get coteListEmptyDone => 'Aucun élève complet pour l\'instant.';

  @override
  String get coteListEmptyTodo => 'Tous les élèves sont complets.';

  @override
  String get coteListShowAll => 'Voir tous les élèves';

  @override
  String coteRank(int rank) {
    String _temp0 = intl.Intl.pluralLogic(
      rank,
      locale: localeName,
      other: '${rank}e',
      one: '1er',
    );
    return '$_temp0';
  }

  @override
  String get coteRankNone => 'NC';

  @override
  String get coteRankNoneLong => 'Non classé';

  @override
  String get cotePickerSemantics => 'Choisir un élève';

  @override
  String cotePickerItem(String number, String name, int filled, int cells) {
    return '$number · $name — $filled/$cells';
  }

  @override
  String coteHeaderSubtitle(String classe, String scope, int index, int total) {
    return 'Classe $classe · $scope · élève $index/$total';
  }

  @override
  String get coteKpiPercent => 'Pourcentage';

  @override
  String get coteKpiProvisional => 'Provisoire';

  @override
  String coteKpiRankOf(int count) {
    return 'sur $count';
  }

  @override
  String get coteKpiFilled => 'Notes saisies';

  @override
  String get coteStudentPrevious => 'Élève précédent';

  @override
  String get coteStudentNext => 'Élève suivant';

  @override
  String get coteLegendEmpty => 'À saisir';

  @override
  String coteLegendPeriod(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Note d’étape',
      'other': 'Note de période',
    });
    return '$_temp0';
  }

  @override
  String get coteLegendExam => 'Examen';

  @override
  String get coteLegendCalculated => 'Moyenne calculée';

  @override
  String get coteLegendTotal => 'Total calculé';

  @override
  String get coteLegendChanged => 'Modifiée ailleurs';

  @override
  String get coteRubriqueExpand => 'Déplier';

  @override
  String get coteRubriqueCollapse => 'Replier';

  @override
  String get coteRubriqueAlert => 'Des cotes à corriger sont repliées ici';

  @override
  String get coteLegendEnterKey => 'Entrée';

  @override
  String get coteLegendEnterDown => 'cours suivant';

  @override
  String get coteLegendEnterRight => 'colonne suivante';

  @override
  String get coteLegendRubriqueKeys =>
      'Alt+↑ replie la rubrique · Alt+↓ déplie tout';

  @override
  String get coteLegendEnterToggle => 'Changer l\'effet de la touche Entrée';

  @override
  String get coteMaxima => 'Maxima';

  @override
  String get coteTotalObtained => 'Total obtenu';

  @override
  String get cotePercentRow => 'Pourcentage';

  @override
  String coteCourseScale(String max) {
    return 'sur $max';
  }

  @override
  String coteCourseScaleExam(String max, String exam) {
    return 'sur $max · ex. $exam';
  }

  @override
  String coteLegendExamDouble(String label) {
    return '$label (max × 2)';
  }

  @override
  String get coteFooterTotalTrimester => 'Total trimestre';

  @override
  String get coteFooterTotalSemester => 'Total semestre';

  @override
  String get coteFooterTotalStage => 'Total étape';

  @override
  String coteFooterGroupRule(int count, String unit) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étapes',
      one: '1 étape',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count périodes',
      one: '1 période',
    );
    String _temp2 = intl.Intl.selectLogic(unit, {
      'etape': '= $_temp0 + examen.',
      'other': '= $_temp1 + examen.',
    });
    return '$_temp2';
  }

  @override
  String coteFooterRule(String group, String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Total $group = étapes + examen. Pourcentage = total obtenu ÷ maxima × 100.',
      'other':
          'Total $group = périodes + examen. Pourcentage = total obtenu ÷ maxima × 100.',
    });
    return '$_temp0';
  }

  @override
  String coteFooterProvisional(int filled, int cells) {
    return 'Provisoire : calculé sur $filled notes saisies sur $cells.';
  }

  @override
  String coteFooterInvalid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notes hors barème, non comptées tant qu\'elles ne sont pas corrigées.',
      one: '1 note hors barème, non comptée tant qu\'elle n\'est pas corrigée.',
    );
    return '$_temp0';
  }

  @override
  String coteCellInvalid(String max) {
    return 'Note invalide : de 0 à $max';
  }

  @override
  String get coteCellCalculated => 'Moyenne des évaluations';

  @override
  String coteCellReplaces(String value) {
    return 'Moyenne des évaluations : $value';
  }

  @override
  String get coteCellLocked => 'Colonne clôturée';

  @override
  String get coteStatutAbsent => 'Abs.';

  @override
  String get coteStatutDispense => 'Disp.';

  @override
  String get coteCellAbsent => 'Absent (justifié) : hors calcul';

  @override
  String get coteCellAbsentCalculated =>
      'Absent (justifié) à toutes les évaluations : hors calcul';

  @override
  String get coteCellDispense => 'Dispensé : hors calcul';

  @override
  String get coteCellNoExam => 'Pas d\'examen pour ce cours';

  @override
  String get coteRejectedClosed =>
      'Refusée : colonne clôturée entre-temps. Le serveur ne l\'a pas gardée.';

  @override
  String get coteRejectedRange => 'Refusée : valeur hors barème.';

  @override
  String get coteRejectedNoExam => 'Refusée : ce cours n\'a pas d\'examen.';

  @override
  String get coteRejectedStudent =>
      'Refusée : cet élève n\'est plus dans la classe.';

  @override
  String get coteRejectedColumn =>
      'Refusée : cette colonne n\'existe plus pour la classe.';

  @override
  String get coteRejectedOther => 'Refusée par le serveur.';

  @override
  String get coteRejectedDiscard => 'Abandonner';

  @override
  String coteRejectedOfficial(String value) {
    return 'Valeur au bulletin : $value';
  }

  @override
  String coteCellSemantics(String course, String column, String max) {
    return '$course · $column, sur $max';
  }

  @override
  String coteHintBandSubject(String course, String column) {
    return '$course · $column : ';
  }

  @override
  String coteTotalSemantics(String column, String course) {
    return 'Total $column, $course';
  }

  @override
  String coteStudentAnnounce(String name, int index, int total, int percent) {
    return '$name, élève $index sur $total, $percent pour cent';
  }

  @override
  String coteStudentAnnounceProvisional(
    String name,
    int index,
    int total,
    int percent,
  ) {
    return '$name, élève $index sur $total, $percent pour cent provisoire';
  }

  @override
  String coteStudentAnnounceNoGrade(String name, int index, int total) {
    return '$name, élève $index sur $total, aucune note';
  }

  @override
  String get coteIdleTitle => 'Choisissez une classe';

  @override
  String get coteIdleDescription =>
      'Ses notes et ses examens s\'ouvrent par cours ou élève par élève.';

  @override
  String get coteEmptyStudentsTitle => 'Aucun élève inscrit dans cette classe';

  @override
  String get coteEmptyStudentsDescription =>
      'Vérifiez la classe choisie ou la composition des classes.';

  @override
  String get coteEmptyCoursesTitle => 'Aucun cours configuré pour ce niveau';

  @override
  String get coteEmptyCoursesDescription =>
      'Le barème de cette classe n\'est pas encore attribué.';

  @override
  String get coteEmptyChangeClass => 'Changer de classe';

  @override
  String cotePercent(int percent) {
    return '$percent %';
  }

  @override
  String get coteColumnTotal => 'Total';

  @override
  String get syncAggregateCotesBatch => 'Saisie des notes';

  @override
  String get levelCorrectionRefusedEnrollmentNotConfirmed =>
      'Correction refusée : l\'inscription n\'est pas confirmée (préinscription ou inscription annulée).';

  @override
  String get levelCorrectionRefusedStaleLevel =>
      'Correction refusée : le niveau de l\'élève a déjà été modifié depuis une autre tablette. Rouvrez la fiche et recommencez.';

  @override
  String get levelCorrectionRefusedInvalidTargetLevel =>
      'Correction refusée : le niveau choisi ne vaut pas pour cette école ou cette année.';

  @override
  String get levelCorrectionRefusedNoTariff =>
      'Correction refusée : le niveau choisi n\'a aucun frais dans la grille tarifaire.';

  @override
  String get levelCorrectionRefusedHasPayments =>
      'Correction refusée : l\'élève a déjà un versement cette année. Adressez-vous à l\'administration.';

  @override
  String get levelCorrectionRefusedOverpaid =>
      'Correction refusée : pour un des frais, l\'élève a déjà payé plus que ce que le nouveau niveau demande. Adressez-vous à l\'administration.';

  @override
  String get levelCorrectionRefusedFeeCodeAbsent =>
      'Correction refusée : un frais déjà payé n\'existe pas au nouveau niveau. Adressez-vous à l\'administration.';

  @override
  String get levelCorrectionRefusedCurrencyChanged =>
      'Correction refusée : un frais déjà payé change de devise au nouveau niveau. Adressez-vous à l\'administration.';

  @override
  String get levelCorrectionRefusedHasGrades =>
      'Correction refusée : l\'élève a déjà des notes cette année.';

  @override
  String get levelCorrectionRefusedTargetClassroomRequired =>
      'Correction refusée : choisissez une classe du nouveau niveau.';

  @override
  String get levelCorrectionRefusedLevelMismatch =>
      'Correction refusée : la classe choisie n\'est pas du nouveau niveau.';

  @override
  String get levelCorrectionRefusedGeneric =>
      'Correction de niveau refusée par le serveur.';

  @override
  String get syncAggregateEnrollmentLevelCorrection => 'Correction de niveau';

  @override
  String get levelCorrectionCollectionHeld =>
      'Encaissement suspendu : la correction de niveau de cet élève attend sa synchronisation. Il reprendra dès que le nouveau dû sera reçu.';

  @override
  String get counterRefusalTenderSumMismatch =>
      'Ce versement ne tombe pas juste : le montant perçu, converti au taux du jour, moins la monnaie rendue, ne règle pas exactement les frais cochés. Rien n\'a été encaissé.';

  @override
  String get counterRefusalRoundingOutOfRange =>
      'L\'arrondi de ce versement dépasse 250 FC, ou porte sur un règlement sans conversion en francs. Rien n\'a été encaissé.';

  @override
  String get counterRefusalChangeGivenNotAllowed =>
      'La monnaie se rend seulement en francs, pour des frais en francs réglés en dollars. Rien n\'a été encaissé.';

  @override
  String get counterRefusalMobileMoneyConversion =>
      'Un versement mobile money se fait dans la devise des frais, sans conversion, arrondi ni monnaie rendue. Rien n\'a été encaissé.';

  @override
  String get counterRefusalMobileMoneyReference =>
      'Saisissez la référence de la transaction mobile money avant d\'encaisser.';

  @override
  String get counterRefusalUnknownTenderPivot =>
      'Une somme perçue ne correspond à aucun des frais cochés. Rien n\'a été encaissé.';

  @override
  String get counterRefusalInvalidRate =>
      'Le taux du jour de ce versement n\'est pas valable. Rien n\'a été encaissé.';

  @override
  String cashRegisterClosedHeld(String currency) {
    return 'La caisse $currency est clôturée pour aujourd\'hui : plus aucun encaissement en espèces dans cette devise avant demain, sauf réouverture par le promoteur.';
  }

  @override
  String get levelCorrectionAction => 'Corriger le niveau';

  @override
  String get levelCorrectionDialogEyebrow => 'Inscription';

  @override
  String get levelCorrectionDialogTitle => 'Corriger le niveau de l\'élève';

  @override
  String levelCorrectionCurrentLevel(String level) {
    return 'Niveau actuel : $level';
  }

  @override
  String get levelCorrectionNoticeBody =>
      'Les frais de l\'élève sont remplacés par ceux de la grille du nouveau niveau, et il change de classe. Les pièces déjà émises restent valables telles quelles. Son encaissement est suspendu jusqu\'à la synchronisation.';

  @override
  String get levelCorrectionTargetLevelLabel => 'Nouveau niveau';

  @override
  String get levelCorrectionTargetLevelPlaceholder => 'Choisir un niveau';

  @override
  String levelCorrectionLevelOption(String group, String level) {
    return '$group · $level';
  }

  @override
  String get levelCorrectionTargetClassroomLabel => 'Nouvelle classe';

  @override
  String get levelCorrectionTargetClassroomPlaceholder => 'Choisir une classe';

  @override
  String get levelCorrectionNoClassroomNotice =>
      'Le nouveau niveau n\'a aucune classe : l\'élève restera sans classe.';

  @override
  String get levelCorrectionReasonLabel => 'Motif';

  @override
  String get levelCorrectionReasonHint =>
      'Ex. : erreur de niveau à l\'inscription';

  @override
  String get levelCorrectionCancel => 'Annuler';

  @override
  String get levelCorrectionConfirm => 'Corriger le niveau';

  @override
  String get levelCorrectionBusy => 'Enregistrement…';

  @override
  String get levelCorrectionAlreadyPending =>
      'Une correction de niveau de cet élève attend déjà sa synchronisation.';

  @override
  String get levelCorrectionWriteFailed =>
      'La correction n\'a pas pu être enregistrée sur la tablette. Réessayez.';

  @override
  String get levelCorrectionDone =>
      'Correction de niveau enregistrée · elle part à la prochaine synchronisation';

  @override
  String levelCorrectionBannerPendingLead(String from, String to) {
    return 'Correction de niveau en attente : $from → $to';
  }

  @override
  String get levelCorrectionBannerPendingBody =>
      'L\'encaissement de cet élève est suspendu jusqu\'à la réception du nouveau dû.';

  @override
  String levelCorrectionBannerRefused(String from, String to, String message) {
    return 'Correction de niveau refusée ($from → $to). $message';
  }

  @override
  String levelCorrectionBannerAppliedLead(String from, String to) {
    return 'Correction de niveau acceptée : $from → $to';
  }

  @override
  String get levelCorrectionBannerAppliedBody =>
      'Le dossier se met à jour. L\'encaissement reprendra dès que le nouveau dû sera arrivé sur cette tablette.';

  @override
  String levelCorrectionBannerStalled(String from, String to) {
    return 'La correction de niveau ($from → $to) n\'a pas pu être envoyée. Relancez-la depuis l\'état de la synchronisation, ou posez une nouvelle correction.';
  }

  @override
  String get facturationCollectHeldTitle => 'Encaissement suspendu';

  @override
  String get documentsReissueAction => 'Réémettre corrigée';

  @override
  String documentsReissueTitle(String document) {
    return 'Réémettre corrigée : $document ?';
  }

  @override
  String get documentsReissueHelper =>
      'La pièce en vigueur sera annulée et remplacée sous le même numéro, en édition suivante, avec l\'état du jour (niveau, classe, frais). Le motif est conservé avec l\'annulation.';

  @override
  String get documentsReissueReasonLabel => 'Motif de la réémission';

  @override
  String get documentsReissueReasonHint => 'Ex. : niveau corrigé (M2 → P2)';

  @override
  String get documentsReissueReasonRequired =>
      'Indiquez le motif : il est conservé avec l\'annulation.';

  @override
  String get documentsReissueConfirm => 'Réémettre';

  @override
  String documentsCurrentEdition(int edition) {
    return 'édition $edition';
  }

  @override
  String get documentsReissuePriorTitle => 'Pièce déjà réémise';

  @override
  String documentsReissuePriorMessage(String date) {
    return 'Cette pièce avait déjà été réémise le $date, peut-être avant la correction : le serveur l\'a rendue telle quelle, sans la recomposer. La réémettre à nouveau avec l\'état du jour ?';
  }

  @override
  String get documentsReissuePriorConfirm => 'Réémettre à nouveau';

  @override
  String get documentsReissuePriorShow => 'Voir la pièce rendue';

  @override
  String get documentsReissuePriorTodayMessage =>
      'Cette pièce avait déjà été réémise aujourd\'hui, depuis ce poste ou un autre : le serveur l\'a rendue telle quelle, sans la recomposer. La réémettre à nouveau avec l\'état du jour ?';

  @override
  String get menuTreasury => 'Trésorerie';

  @override
  String get subMenuTreasuryConfig => 'Configuration';

  @override
  String get accueilModuleTreasuryDescription =>
      'Les caisses en espèces de l\'école, une par devise : ce qu\'elles détiennent et leur clôture du soir.';

  @override
  String finDashOvertitle(String year) {
    return 'Finances · année scolaire $year';
  }

  @override
  String get finDashTitle => 'Argent encaissé';

  @override
  String get finDashRatePrefix => 'Taux du jour';

  @override
  String finDashRateValue(String rate) {
    return '1 \$ = $rate FC';
  }

  @override
  String get finDashRateMissing => 'Taux du jour non saisi';

  @override
  String get finDashPeriodToday => 'Aujourd\'hui';

  @override
  String get finDashPeriodWeek => 'Cette semaine';

  @override
  String get finDashPeriodMonth => 'Ce mois';

  @override
  String get finDashPeriodSchoolYear => 'Année scolaire';

  @override
  String get finDashPeriodCustom => 'Période';

  @override
  String get finDashPeriodA11y => 'Période comptée';

  @override
  String finDashWindowWeek(String from, String to) {
    return 'du $from au $to';
  }

  @override
  String finDashWindowSchoolYear(String day) {
    return 'depuis l\'ouverture de la caisse, le $day';
  }

  @override
  String finDashWindowCustom(String from, String to) {
    return 'du $from au $to';
  }

  @override
  String finDashComparedTo(String what) {
    return 'comparé à $what';
  }

  @override
  String get finDashNothingToCompare => 'rien à comparer';

  @override
  String finDashLastWeekday(String day) {
    return '$day dernier';
  }

  @override
  String get finDashPreviousWeek => 'la semaine dernière';

  @override
  String finDashPreviousMonthSpan(String month, int day) {
    return '$month, 1er → $day';
  }

  @override
  String finDashSameDateYear(String year) {
    return '$year à la même date';
  }

  @override
  String finDashSpan(String from, String to) {
    return 'du $from au $to';
  }

  @override
  String finDashWeekday(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'lundi',
      '2': 'mardi',
      '3': 'mercredi',
      '4': 'jeudi',
      '5': 'vendredi',
      '6': 'samedi',
      'other': 'dimanche',
    });
    return '$_temp0';
  }

  @override
  String finDashWeekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'lun',
      '2': 'mar',
      '3': 'mer',
      '4': 'jeu',
      '5': 'ven',
      '6': 'sam',
      'other': 'dim',
    });
    return '$_temp0';
  }

  @override
  String finDashMonthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'janvier',
      '2': 'février',
      '3': 'mars',
      '4': 'avril',
      '5': 'mai',
      '6': 'juin',
      '7': 'juillet',
      '8': 'août',
      '9': 'septembre',
      '10': 'octobre',
      '11': 'novembre',
      'other': 'décembre',
    });
    return '$_temp0';
  }

  @override
  String finDashTrendPercent(String value) {
    return '$value %';
  }

  @override
  String finDashPercent(String value) {
    return '$value %';
  }

  @override
  String get finDashTillUsd => 'Caisse dollars';

  @override
  String get finDashTillCdf => 'Caisse francs';

  @override
  String finDashTillOther(String currency) {
    return 'Caisse $currency';
  }

  @override
  String get finDashCurrencyUsd => 'dollars';

  @override
  String get finDashCurrencyCdf => 'francs';

  @override
  String finDashAmountsAnd(String first, String last) {
    return '$first et $last';
  }

  @override
  String finDashCashReceipts(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n reçus en espèces',
      one: '1 reçu en espèces',
      zero: 'aucun reçu en espèces',
    );
    return '$_temp0';
  }

  @override
  String get finDashMobileMoney => 'Mobile money';

  @override
  String get finDashSeparateAccount => 'compte séparé';

  @override
  String finDashConfirmedPayments(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n paiements confirmés',
      one: '1 paiement confirmé',
      zero: 'aucun paiement confirmé',
    );
    return '$_temp0';
  }

  @override
  String get finDashEquivalent => 'Équivalent total';

  @override
  String get finDashIndicative => 'indicatif';

  @override
  String get finDashEquivalentDetail =>
      'caisses + mobile money, au taux du jour';

  @override
  String get finDashEquivalentNoRate => 'sans taux du jour, rien à convertir';

  @override
  String finDashTileA11y(String label, String value, String detail) {
    return '$label : $value. $detail';
  }

  @override
  String get finDashViewOverview => 'Vue d\'ensemble';

  @override
  String get finDashViewOverviewShort => 'Ensemble';

  @override
  String get finDashViewJournal => 'Journal de caisse';

  @override
  String get finDashViewJournalShort => 'Journal';

  @override
  String get finDashViewsA11y => 'Vues du tableau de bord des finances';

  @override
  String get finDashToProcessTitle => 'À traiter';

  @override
  String get finDashToProcessSubtitle =>
      'Annulations à vérifier et remboursements à faire.';

  @override
  String finDashNoReasonTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n reçus annulés sans motif',
      one: '1 reçu annulé sans motif',
    );
    return '$_temp0';
  }

  @override
  String finDashNoReasonBody(String names) {
    return 'Une annulation doit être justifiée : demandez le motif à $names.';
  }

  @override
  String get finDashNoReasonBodyAnon =>
      'Une annulation doit être justifiée : demandez le motif à la caisse.';

  @override
  String finDashCancelledTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n reçus annulés sur la période',
      one: '1 reçu annulé sur la période',
    );
    return '$_temp0';
  }

  @override
  String finDashCancelledBody(String amounts) {
    return 'Retiré de la caisse : $amounts. Ces montants ne sont plus comptés.';
  }

  @override
  String finDashLateTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n annulations tardives',
      one: '1 annulation tardive',
    );
    return '$_temp0';
  }

  @override
  String get finDashLateBody =>
      'Faite plus d\'un jour après la perception de l\'argent : à vérifier.';

  @override
  String finDashRefundsTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n remboursements à faire',
      one: '1 remboursement à faire',
    );
    return '$_temp0';
  }

  @override
  String finDashRefundsBody(String amounts) {
    return 'À rendre aux parents : $amounts.';
  }

  @override
  String get finDashSee => 'Voir';

  @override
  String get finDashSeeDetail => 'Voir le détail';

  @override
  String get finDashNothingToProcess =>
      'Aucun reçu annulé ni remboursement à faire sur la période.';

  @override
  String get finDashRhythmTitle => 'Rythme des encaissements';

  @override
  String finDashRhythmSubtitleDay(String window) {
    return '$window · une barre par jour · en rouge sous l\'axe : les annulations';
  }

  @override
  String finDashRhythmSubtitleWeek(String window) {
    return '$window · une barre par semaine · en rouge sous l\'axe : les annulations';
  }

  @override
  String get finDashRhythmHint => 'Cliquer pour voir les reçus';

  @override
  String finDashVersus(String against, String amount) {
    return 'vs $against : $amount';
  }

  @override
  String finDashRhythmBarA11y(String day, String amount, String cancelled) {
    return '$day : $amount encaissés, $cancelled annulés';
  }

  @override
  String get finDashRhythmEmpty =>
      'Aucun encaissement dans cette caisse sur la période.';

  @override
  String finDashByFeeItemTitle(String currency) {
    return 'Par rubrique · caisse $currency';
  }

  @override
  String finDashByFeeItemSubtitle(String currency) {
    return 'Ce qui est entré en $currency, réparti entre les frais réglés';
  }

  @override
  String finDashFeeItemCaption(
    String percent,
    String receipts,
    String students,
  ) {
    return '$percent % · $receipts reçus · $students élèves';
  }

  @override
  String get finDashFeeItemUnnamed => 'Rubrique sans nom';

  @override
  String get finDashFeeItemUnallocated => 'Non ventilé';

  @override
  String get finDashNoValue => '—';

  @override
  String get finDashFeeItemEmpty =>
      'Rien n\'est entré dans cette caisse sur la période.';

  @override
  String get finDashSettledTitle => 'Frais réglés';

  @override
  String get finDashSettledSubtitle =>
      'Un parent peut régler en francs un frais fixé en dollars, et l\'inverse. Voici ce que chaque caisse a réellement soldé.';

  @override
  String finDashSettledFixedIn(String currency) {
    return 'Frais fixés en $currency';
  }

  @override
  String finDashSettledCollected(String currency) {
    return 'Encaissé en $currency';
  }

  @override
  String finDashSettledLeft(String currency) {
    return 'parti régler des frais en $currency';
  }

  @override
  String finDashSettledWith(String currency) {
    return 'réglés avec des $currency';
  }

  @override
  String finDashSettledTotal(String currency) {
    return 'Frais en $currency réglés';
  }

  @override
  String get finDashHighlightsTitle => 'Repères';

  @override
  String get finDashHighlightsSubtitle =>
      'Pour situer la période en un coup d\'œil';

  @override
  String finDashBestDay(String currency) {
    return 'Meilleur jour en $currency';
  }

  @override
  String get finDashAverageReceipt => 'Reçu moyen';

  @override
  String get finDashUsdShare => 'Part des dollars';

  @override
  String get finDashCdfShare => 'Part des francs';

  @override
  String get finDashShareNote => 'en équivalent dollars, au taux du jour';

  @override
  String get finDashCash => 'Espèces';

  @override
  String finDashMobileMoneyCount(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mobile money · $n paiements',
      one: 'Mobile money · 1 paiement',
    );
    return '$_temp0';
  }

  @override
  String get finDashLatestTitle => 'Derniers encaissements';

  @override
  String get finDashLatestSubtitle =>
      'Les 5 plus récents ; tout le détail est dans le journal de caisse.';

  @override
  String get finDashOpenJournal => 'Ouvrir le journal';

  @override
  String finDashDayAt(String day, String time) {
    return '$day à $time';
  }

  @override
  String finDashFeePaid(String name) {
    return '$name · soldé';
  }

  @override
  String finDashFeePartial(String name) {
    return '$name · acompte';
  }

  @override
  String get finDashNoReceiptNumber => 'sans numéro';

  @override
  String finDashOpenReceipt(String number) {
    return 'Voir le reçu $number';
  }

  @override
  String finDashEmptyTitle(String period) {
    return 'Aucun encaissement · $period';
  }

  @override
  String get finDashEmptyBody =>
      'Aucun reçu n\'a été émis sur cette période, ni en dollars ni en francs.';

  @override
  String get finDashSeeSchoolYear => 'Voir l\'année scolaire';

  @override
  String get finDashErrorNetworkTitle => 'Pas de connexion';

  @override
  String get finDashErrorNetworkMessage =>
      'Les finances se lisent sur le serveur. Vérifiez la connexion puis réessayez.';

  @override
  String get finDashErrorSessionTitle => 'Session expirée';

  @override
  String get finDashErrorSessionMessage =>
      'Votre session a expiré. Reconnectez-vous pour voir les finances.';

  @override
  String get finDashErrorForbiddenTitle => 'Accès refusé';

  @override
  String get finDashErrorForbiddenMessage =>
      'Votre compte n\'a pas les droits pour consulter les finances. Demandez l\'accès à l\'administrateur de votre école.';

  @override
  String get finDashErrorServerTitle => 'Erreur du serveur';

  @override
  String get finDashErrorServerMessage =>
      'Le serveur n\'a pas pu répondre. Réessayez dans un instant.';

  @override
  String get finDashErrorRetry => 'Réessayer';

  @override
  String get finDashErrorReconnect => 'Se reconnecter';

  @override
  String get finDashErrorContactAdmin => 'Contacter l\'administrateur';

  @override
  String finDashErrorIncident(String code) {
    return 'Code incident : $code';
  }

  @override
  String finDashOfflineNote(String at) {
    return 'Hors ligne · chiffres lus le $at';
  }

  @override
  String get finDashRefreshFailed =>
      'Actualisation impossible : les chiffres affichés restent ceux d\'avant.';

  @override
  String get finDashStatusAll => 'Tous';

  @override
  String get finDashStatusValid => 'Valides';

  @override
  String get finDashStatusCancelled => 'Annulés';

  @override
  String get finDashStatusNoReason => 'Sans motif';

  @override
  String get finDashStatusA11y => 'Statut des reçus';

  @override
  String get finDashJournalNote =>
      'Chaque reçu compte au jour où l\'argent est perçu, même si le reçu est émis plus tard.';

  @override
  String get finDashJournalCancelledNote =>
      'Annulations faites pendant la période, quel que soit le jour où l\'argent avait été perçu.';

  @override
  String get finDashMethodFilterMm => 'Mobile money seulement';

  @override
  String get finDashSearchLabel => 'Rechercher';

  @override
  String get finDashSearchHint => 'Élève ou n° de reçu';

  @override
  String get finDashFilterCurrency => 'Devise';

  @override
  String get finDashFilterClassroom => 'Classe';

  @override
  String get finDashFilterFeeItem => 'Rubrique';

  @override
  String get finDashFilterAll => 'Toutes';

  @override
  String get finDashUnassigned => 'Non affectés';

  @override
  String get finDashUnknownValue => 'Valeur de l\'adresse';

  @override
  String get finDashClearFilters => 'Effacer les filtres';

  @override
  String finDashDayFilter(String day) {
    return 'Jour : $day';
  }

  @override
  String get finDashColStudent => 'Élève';

  @override
  String get finDashColPaidAt => 'Perçu le';

  @override
  String get finDashColReceipt => 'Reçu';

  @override
  String get finDashColSettled => 'Réglé';

  @override
  String get finDashColAmount => 'Perçu';

  @override
  String finDashCollectedBy(String name) {
    return 'encaissé par $name';
  }

  @override
  String finDashCollectedByShort(String name) {
    return 'par $name';
  }

  @override
  String finDashCardPaidAt(String day, String time) {
    return 'perçu $day $time';
  }

  @override
  String get finDashExportPdfBusy => 'PDF…';

  @override
  String get finDashExportPdfDone => 'PDF prêt';

  @override
  String get finDashExportExcelBusy => 'Excel…';

  @override
  String get finDashExportExcelDone => 'Excel prêt';

  @override
  String get finDashJournalEmpty =>
      'Aucun reçu ne correspond à ces filtres sur la période.';

  @override
  String get finDashJournalEmptyCancelled =>
      'Aucune annulation sur la période : tous les reçus sont valides.';

  @override
  String get finDashJournalEmptyAll => 'Aucun reçu sur la période.';

  @override
  String get finDashJournalLoading => 'Chargement du journal de caisse';

  @override
  String finDashJournalOffline(String at) {
    return 'Hors ligne · page lue le $at';
  }

  @override
  String get finDashCancelledTag => 'Annulé';

  @override
  String get finDashExportPdf => 'PDF';

  @override
  String get finDashExportExcel => 'Excel';

  @override
  String get finDashExportTitle => 'Journal de caisse';

  @override
  String get finDashExportReference => 'Rapport des encaissements';

  @override
  String finDashExportReferenceNumber(String number) {
    return 'Rapport des encaissements n° $number';
  }

  @override
  String get finDashExportFailed => 'Export impossible';

  @override
  String finDashExportTooLarge(int lines, int cap) {
    return '$lines lignes : le PDF s\'arrête à $cap. Resserrez la période ou les filtres, ou prenez l\'Excel, qui n\'a pas de plafond.';
  }

  @override
  String finDashExportBusy(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other:
          'Un rapport est déjà en préparation. Réessayez dans $seconds secondes.',
      one: 'Un rapport est déjà en préparation. Réessayez dans 1 seconde.',
      zero: 'Un rapport est déjà en préparation. Réessayez dans un instant.',
    );
    return '$_temp0';
  }

  @override
  String finDashReceiptTitle(String currency) {
    return 'Détail du paiement · caisse $currency';
  }

  @override
  String get finDashReceiptTitleMm =>
      'Détail du paiement · compte mobile money';

  @override
  String get finDashReceiptValid => 'Valide';

  @override
  String get finDashReceiptCancelled => 'Annulé';

  @override
  String finDashReceiptNumber(String number) {
    return 'Reçu $number';
  }

  @override
  String finDashPaidBy(String name) {
    return 'Payé par $name';
  }

  @override
  String get finDashNoPayer => 'Sans payeur nommé';

  @override
  String get finDashStudentAccount => 'Compte de l\'élève';

  @override
  String get finDashAmountPaid => 'Montant versé';

  @override
  String get finDashPaidAt => 'Perçu le';

  @override
  String get finDashMethod => 'Moyen de paiement';

  @override
  String get finDashMethodCash => 'Espèces';

  @override
  String get finDashMethodMm => 'Mobile money';

  @override
  String get finDashMethodOther => 'Autre moyen';

  @override
  String get finDashCollectedByLabel => 'Encaissé par';

  @override
  String get finDashOperator => 'Canal · opérateur';

  @override
  String finDashOperatorName(String operator) {
    String _temp0 = intl.Intl.selectLogic(operator, {
      'MPESA': 'M-Pesa',
      'ORANGE_MONEY': 'Orange Money',
      'AIRTEL_MONEY': 'Airtel Money',
      'other': 'Mobile money',
    });
    return '$_temp0';
  }

  @override
  String get finDashReference => 'Référence';

  @override
  String get finDashPayerPhone => 'Numéro du payeur';

  @override
  String get finDashConversion => 'Conversion';

  @override
  String finDashConversionValue(String currency, String rate) {
    return 'frais en $currency, au taux 1 \$ = $rate FC';
  }

  @override
  String get finDashAllocations => 'Répartition par frais';

  @override
  String finDashAllocationsIn(String currency) {
    return 'Répartition par frais · $currency';
  }

  @override
  String get finDashChangeGiven => 'Rendu de monnaie';

  @override
  String finDashPartialOn(String total) {
    return 'acompte · sur $total';
  }

  @override
  String get finDashSettled => 'soldé';

  @override
  String get finDashPartial => 'acompte';

  @override
  String get finDashErrorQuestion => 'Une erreur sur ce versement ?';

  @override
  String get finDashErrorExplain =>
      'Un versement n\'est jamais modifié ni supprimé : il est annulé, et un nouveau prend sa place. Fonctionne hors ligne.';

  @override
  String get finDashCancelPayment => 'Annuler le versement';

  @override
  String get finDashCorrect => 'Corriger';

  @override
  String get finDashSyncToCorrect =>
      'Synchronisez la tablette pour corriger ce reçu.';

  @override
  String get finDashPrintA4 => 'Reçu A4';

  @override
  String get finDashPrintTicket => 'Imprimer le ticket';

  @override
  String get finDashTicketCancelled => 'Ticket (annulé)';

  @override
  String get finDashWhyCancel => 'Pourquoi annuler ce versement ?';

  @override
  String get finDashWhatIsWrong => 'Qu\'est-ce qui est faux ?';

  @override
  String get finDashReasonDetail => 'Précisez le motif';

  @override
  String get finDashReasonDetailHint =>
      'Ex. le parent a payé pour un autre enfant';

  @override
  String get finDashReasonDetailRequired => 'Précisez le motif pour continuer.';

  @override
  String get finDashCancelEffect =>
      'Le compte de l\'élève est recrédité. L\'annulation apparaît dans le tableau de bord (Reçus annulés).';

  @override
  String get finDashRefundQuestion => 'L\'argent est-il rendu au parent ?';

  @override
  String get finDashRefundYes => 'Oui, l\'argent est rendu';

  @override
  String get finDashRefundNo => 'Non, rien n\'est rendu';

  @override
  String get finDashRefundYesEffect =>
      'Le montant sort de la caisse aujourd\'hui.';

  @override
  String get finDashRefundNoEffect =>
      'Aucun argent ne sort du tiroir. L\'encaissement est retiré de la caisse, sauf si sa journée est déjà close.';

  @override
  String get finDashCancelEffectMm =>
      'Le compte de l\'élève est recrédité ; la caisse n\'est pas touchée, l\'argent est sur le compte mobile money.';

  @override
  String get finDashCorrectEffect =>
      'L\'écran d\'encaissement s\'ouvre sur ce versement. Il est annulé et remplacé quand vous confirmez le bon.';

  @override
  String get finDashBack => 'Retour';

  @override
  String get finDashCancelAndRetype => 'Annuler et ressaisir';

  @override
  String get finDashSaving => 'Enregistrement…';

  @override
  String get finDashCancelledDone => 'Versement annulé';

  @override
  String finDashCancelledOn(String date, String time) {
    return 'Versement annulé le $date à $time';
  }

  @override
  String finDashCancelledBy(String name) {
    return 'Par $name';
  }

  @override
  String finDashCancelledReason(String reason) {
    return 'motif : « $reason »';
  }

  @override
  String get finDashCancelledWithoutReason => 'sans motif';

  @override
  String get finDashNoLongerCounted =>
      'Il n\'est plus compté dans la caisse ni dans le compte de l\'élève.';

  @override
  String get finDashDelaySameDay => 'le jour même';

  @override
  String finDashDelayDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours après',
      one: '1 jour après',
    );
    return '$_temp0';
  }

  @override
  String finReceiptConversionValue(String currency, String rate) {
    return 'frais en $currency · 1 \$ = $rate FC';
  }

  @override
  String get finReceiptPreviewTitle => 'Reçu de paiement';

  @override
  String get finReceiptOriginal => 'Original';

  @override
  String get finReceiptDuplicate => 'Duplicata';

  @override
  String finReceiptNumberOf(String number, String name) {
    return 'N° $number · $name';
  }

  @override
  String get finReceiptFormat => 'Format';

  @override
  String get finReceiptTicket => 'Ticket 80 mm';

  @override
  String get finReceiptTicketHint => 'imprimante de caisse';

  @override
  String get finReceiptSheet => 'Page A4';

  @override
  String get finReceiptSheetHint => 'imprimante de bureau';

  @override
  String get finReceiptCopiesParent => 'parent';

  @override
  String get finReceiptCopiesSame => 'identiques';

  @override
  String get finReceiptContent => 'Contenu';

  @override
  String get finReceiptBalance => 'Reste à payer';

  @override
  String get finReceiptBalanceHint => 'par frais, après ce versement';

  @override
  String get finReceiptHistory => 'Derniers paiements';

  @override
  String get finReceiptHistoryHint => 'ceux de l\'élève cette année';

  @override
  String get finReceiptNoteOriginal =>
      'Jamais imprimé : cette impression sera l\'**original**. Les suivantes porteront DUPLICATA.';

  @override
  String get finReceiptNoteDuplicate =>
      'Déjà imprimé : cette impression portera **DUPLICATA**.';

  @override
  String get finReceiptZoomIn => 'Agrandir';

  @override
  String get finReceiptZoomOut => 'Réduire';

  @override
  String finReceiptZoomValue(int percent) {
    return '$percent %';
  }

  @override
  String get finReceiptZoomFit => 'Ajuster';

  @override
  String get finReceiptDownload => 'Télécharger le PDF';

  @override
  String finReceiptDownloaded(String file) {
    return 'PDF enregistré : $file';
  }

  @override
  String get finReceiptPrinting => 'Impression…';

  @override
  String get finReceiptOptions => 'Options';

  @override
  String get finReceiptCancelledPreviewTitle => 'Ticket d\'annulation';

  @override
  String get finReaderDocument => 'Document PDF';

  @override
  String finReceiptPaperA11y(String number) {
    return 'Aperçu du ticket $number';
  }

  @override
  String get finDashCancelQueued =>
      'Annulation enregistrée sur la tablette : elle partira à la prochaine synchronisation.';

  @override
  String finDashCancelFailed(String message) {
    return 'L\'annulation n\'a pas pu être enregistrée : $message';
  }

  @override
  String get finDashClose => 'Fermer';

  @override
  String get finDashReasonWrongAmount => 'Erreur de montant';

  @override
  String get finDashReasonWrongStudent => 'Mauvais élève sélectionné';

  @override
  String get finDashReasonWrongAllocation => 'Mauvaise rubrique';

  @override
  String get finDashReasonWrongCurrency => 'Erreur de devise';

  @override
  String get finDashReasonDuplicate => 'Saisi deux fois';

  @override
  String get finDashReasonOther => 'Autre';

  @override
  String get finDashReasonsA11y => 'Motifs';

  @override
  String finDashJournalSubtitle(int count, String n, String amounts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n reçus · $amounts',
      one: '1 reçu · $amounts',
    );
    return '$_temp0';
  }

  @override
  String finDashJournalTotals(String status, String amounts) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'valid': 'valides : $amounts',
      'cancelled': 'annulés : $amounts',
      'other': 'total, annulés compris : $amounts',
    });
    return '$_temp0';
  }

  @override
  String finDashJournalRange(String from, String to, String total) {
    return '$from–$to sur $total reçus';
  }

  @override
  String finDashConverted(String rate) {
    return 'converti · taux $rate';
  }

  @override
  String get treasuryConfigTitle => 'Configuration des caisses';

  @override
  String get treasuryConfigSubtitle =>
      'Les caisses de l\'école et le montant que chacune détient. Une caisse = une seule devise.';

  @override
  String get treasuryNewRegister => 'Nouvelle caisse';

  @override
  String get treasuryNewRegisterHint => 'en dollars ou en francs congolais';

  @override
  String get treasuryCurrencyUsd => 'Dollars';

  @override
  String get treasuryCurrencyCdf => 'Francs congolais';

  @override
  String get treasuryBadgeNew => 'Nouvelle';

  @override
  String get treasuryHeldToday => 'détenu aujourd\'hui · journée ouverte';

  @override
  String treasuryDeclaredAt(String time) {
    return 'déclaré à la clôture de $time';
  }

  @override
  String treasuryDeclaredAtWithGap(String time, String gap) {
    return 'déclaré à la clôture de $time · écart $gap';
  }

  @override
  String get treasuryInService => 'Mise en service';

  @override
  String get treasuryOpeningAmount => 'Montant d\'ouverture';

  @override
  String get treasuryAdjustments => 'Ajustements';

  @override
  String treasuryAdjustmentsSee(int count) {
    return '$count · voir';
  }

  @override
  String get treasuryAdjustmentsHide => 'Masquer';

  @override
  String get treasuryAdjustmentsEmpty => 'Aucun ajustement.';

  @override
  String get treasuryAdjustmentsLoading => 'Chargement des ajustements';

  @override
  String treasuryAdjustmentsLoadFailed(String reason) {
    return 'Historique indisponible : $reason';
  }

  @override
  String treasuryAdjustmentLine(DateTime date, String time, String author) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString · $time · $author';
  }

  @override
  String get treasuryAdjustButton => 'Ajuster le montant détenu';

  @override
  String get treasuryClosedShort =>
      'Clôturée aujourd\'hui : ajustement possible demain';

  @override
  String get treasuryGoodToKnow =>
      'Bon à savoir. Les montants en dollars et en francs ne sont jamais additionnés ni convertis. Changer le montant d\'une caisse existante crée un ajustement daté et motivé : le passé n\'est jamais réécrit. Les comptes bancaires et mobile money ne sont pas gérés dans cette version.';

  @override
  String get treasuryEmptyTitle => 'Aucune caisse';

  @override
  String get treasuryEmptyConfig =>
      'Créez la caisse en dollars et la caisse en francs congolais, avec le montant qu\'elles contiennent aujourd\'hui.';

  @override
  String get treasuryCreateRegister => 'Créer une caisse';

  @override
  String get treasuryRegistersLoading => 'Chargement des caisses';

  @override
  String get treasuryReadOnlyPromoter =>
      'Consultation seule : seul le promoteur crée une caisse ou ajuste son montant.';

  @override
  String get treasuryFormEyebrow => 'Trésorerie · Configuration';

  @override
  String get treasuryFormCurrency => 'Devise';

  @override
  String get treasuryFormName => 'Nom de la caisse';

  @override
  String treasuryCurrencyTaken(String currency) {
    return 'L\'école a déjà sa caisse en $currency.';
  }

  @override
  String get treasuryHoldsToday => 'Combien la caisse détient aujourd\'hui';

  @override
  String treasuryOneCurrencyHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Une caisse ne contient qu\'une seule devise. Ce montant devient son solde d\'ouverture à partir d\'aujourd\'hui ($dateString).';
  }

  @override
  String get treasuryCreate => 'Créer la caisse';

  @override
  String get treasuryCancel => 'Annuler';

  @override
  String get treasuryAmountInvalid =>
      'Saisissez un montant (0 si la caisse est vide).';

  @override
  String get treasuryAmountWholeFrancs =>
      'Les francs congolais s\'écrivent sans centimes.';

  @override
  String get treasuryDuplicateName => 'Une caisse porte déjà ce nom.';

  @override
  String treasuryAdjustTitle(String name) {
    return 'Ajuster le montant de $name';
  }

  @override
  String get treasuryAdjustCurrent => 'Montant actuel (attendu)';

  @override
  String get treasuryAdjustAfter => 'Après ajustement';

  @override
  String get treasuryAdjustActual => 'Montant réellement détenu';

  @override
  String treasuryAdjustDelta(String delta) {
    return 'Ajustement de $delta';
  }

  @override
  String get treasuryAdjustReason => 'Motif (obligatoire)';

  @override
  String get treasuryAdjustReasonHint =>
      'ex. Recomptage après inventaire de début d\'année';

  @override
  String get treasuryAdjustReasonShort =>
      'Le motif doit faire au moins 5 caractères.';

  @override
  String get treasuryAdjustHint =>
      'L\'ajustement est enregistré comme un mouvement daté d\'aujourd\'hui, avec votre nom et le motif. Il apparaît dans le détail et le rapport du jour ; les journées passées ne sont pas modifiées.';

  @override
  String get treasuryAdjustClosedWarning =>
      'Cette caisse est déjà clôturée aujourd\'hui : l\'ajustement sera possible demain matin, à l\'ouverture.';

  @override
  String get treasuryAdjustSave => 'Enregistrer l\'ajustement';

  @override
  String get treasuryAdjustNoChange =>
      'Le nouveau montant est égal au montant actuel.';

  @override
  String treasuryAdjustExpectedChanged(String before, String after) {
    return 'Le montant actuel a changé pendant la saisie : il est passé de $before à $after. Vérifiez le nouveau montant avant d\'enregistrer.';
  }

  @override
  String get treasuryMotif1 => 'Recomptage de la caisse';

  @override
  String get treasuryMotif2 => 'Erreur de saisie corrigée';

  @override
  String get treasuryMotif3 => 'Apport du promoteur';

  @override
  String get treasuryMotif4 => 'Retrait du promoteur';

  @override
  String treasuryRegisterCreated(String name, String amount) {
    return '$name créée · $amount en caisse';
  }

  @override
  String treasuryRegisterAdjusted(String name, String delta, String reference) {
    return 'Montant de $name ajusté · $delta · $reference';
  }

  @override
  String treasurySaveFailed(String reason) {
    return 'Enregistrement impossible : $reason';
  }

  @override
  String get treasuryErrorNetworkTitle => 'Connexion impossible';

  @override
  String get treasuryErrorNetwork =>
      'La trésorerie se lit en ligne. Vérifiez la connexion de la tablette, puis réessayez.';

  @override
  String get treasuryErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get treasuryErrorUnauthorized => 'Reconnectez-vous pour continuer.';

  @override
  String get treasuryErrorForbiddenTitle => 'Accès refusé';

  @override
  String get treasuryErrorForbidden =>
      'Votre compte n\'a pas accès à la trésorerie. Si c\'est une erreur, contactez l\'administrateur.';

  @override
  String get treasuryErrorServerTitle => 'Le serveur n\'a pas répondu';

  @override
  String get treasuryErrorServer =>
      'Une erreur est survenue côté serveur. Réessayez dans un instant.';

  @override
  String get treasuryErrorContactAdmin => 'Contacter l\'administrateur';

  @override
  String get treasuryErrorReconnect => 'Se reconnecter';

  @override
  String get treasuryRetry => 'Réessayer';

  @override
  String get treasuryRefreshTooltip => 'Relire l\'écran (F5)';

  @override
  String treasuryErrorIncident(String code) {
    return 'Code incident : $code';
  }

  @override
  String get treasuryReasonNetwork =>
      'Vérifiez la connexion, puis recommencez.';

  @override
  String get treasuryReasonForbidden => 'Votre compte n\'a pas ce droit.';

  @override
  String get treasuryReasonServer =>
      'Le serveur n\'a pas pu traiter la demande. Réessayez dans un instant.';

  @override
  String get treasuryReasonClosed =>
      'La caisse est déjà clôturée aujourd\'hui.';

  @override
  String get treasuryReasonCurrencyTaken =>
      'L\'école a déjà une caisse dans cette devise.';

  @override
  String treasuryDateShort(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get subMenuTreasuryClosing => 'Clôture de caisse';

  @override
  String get treasuryClosingTitle => 'Clôture de caisse';

  @override
  String get treasuryClosingSubtitle =>
      'Ce qui est entré et sorti de chaque caisse, ce qu\'il reste, et la clôture du soir.';

  @override
  String get treasuryDayLoading => 'Chargement de la journée';

  @override
  String get treasuryPrevDay => 'Journée précédente';

  @override
  String get treasuryNextDay => 'Journée suivante';

  @override
  String get treasuryToday => 'Aujourd\'hui';

  @override
  String get treasuryTodayLower => 'aujourd\'hui';

  @override
  String treasuryDayLong(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get treasuryDayOpenTitle => 'Journée en cours';

  @override
  String get treasuryDayClosedTitle => 'Journée clôturée';

  @override
  String treasuryClosedCount(int closed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      closed,
      locale: localeName,
      other: '$closed caisses sur $total clôturées',
      one: '1 caisse sur $total clôturée',
      zero: 'Aucune caisse clôturée sur $total',
    );
    return '$_temp0';
  }

  @override
  String get treasuryDayReportPending =>
      'le rapport du jour sera disponible après la dernière clôture.';

  @override
  String get treasuryDayReportAvailable =>
      'les rapports de la journée sont disponibles.';

  @override
  String treasuryCloseShortcut(String register) {
    return 'Clôturer $register';
  }

  @override
  String get treasuryOpenToClose => 'Ouverte · à clôturer';

  @override
  String treasuryClosedAtShort(String time) {
    return 'Clôturée $time';
  }

  @override
  String treasuryClosedAtGapShort(String time) {
    return 'Clôturée $time · écart';
  }

  @override
  String get treasuryNotClosed => 'Non clôturée';

  @override
  String get treasuryOpening => 'Ouverture';

  @override
  String get treasuryInflows => 'Entrées';

  @override
  String get treasuryOutflows => 'Sorties';

  @override
  String get treasurySeeDetail => 'Voir le détail';

  @override
  String get treasuryHideDetail => 'Masquer le détail';

  @override
  String get treasuryRemainingExpected => 'Reste en caisse (attendu)';

  @override
  String get treasuryRemaining => 'Reste en caisse';

  @override
  String get treasuryRemainingDeclared => 'Reste déclaré à la clôture';

  @override
  String get treasuryRemainingHint => 'Ouverture + entrées − sorties';

  @override
  String treasuryExpectedShort(String amount) {
    return 'Attendu $amount';
  }

  @override
  String get treasuryCloseHint =>
      'En fin de journée, vérifiez que le reste correspond à l\'argent présent dans la caisse.';

  @override
  String get treasuryCloseButton => 'Clôturer la caisse';

  @override
  String get treasuryCloseOffline =>
      'Clôture impossible hors ligne. Reconnectez la tablette.';

  @override
  String treasuryClosePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count mouvements pas encore envoyés au serveur. La clôture sera possible une fois tout envoyé.',
      one:
          '1 mouvement pas encore envoyé au serveur. La clôture sera possible une fois tout envoyé.',
    );
    return '$_temp0';
  }

  @override
  String treasuryCloseAfterClosurePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements arrivés après la clôture d\'hier à confirmer.',
      one: '1 paiement arrivé après la clôture d\'hier à confirmer.',
    );
    return '$_temp0';
  }

  @override
  String get treasuryReadOnlyCashier =>
      'Consultation seule : la clôture est faite par la caissière ou le promoteur.';

  @override
  String treasuryClosedBy(String time, String name) {
    return 'Clôturée à $time par $name';
  }

  @override
  String treasuryClosedByPromoter(String time, String name) {
    return 'Clôturée à $time par $name (promoteur)';
  }

  @override
  String get treasuryClosedMatched => 'le reste correspondait à la caisse';

  @override
  String get treasuryClosedWithGap => 'avec un écart justifié';

  @override
  String treasuryGapTitle(String gap) {
    return 'Écart de clôture $gap';
  }

  @override
  String get treasuryGapMissing => 'manquant';

  @override
  String get treasuryGapSurplus => 'excédent';

  @override
  String treasuryExpectedDeclared(String expected, String declared) {
    return 'attendu $expected · déclaré $declared';
  }

  @override
  String treasuryGapAuthor(String name, String time) {
    return 'Justification de $name · $time · reprise dans le rapport du jour';
  }

  @override
  String get treasuryReopenButton => 'Rouvrir la journée';

  @override
  String treasuryReopenTitle(String register) {
    return 'Rouvrir la clôture de $register';
  }

  @override
  String get treasuryReopenReason => 'Motif de la réouverture (obligatoire)';

  @override
  String get treasuryReopenHint =>
      'La clôture reste lisible : elle est marquée rouverte, jamais effacée. Son écart est contre-passé, le rapport du jour redevient provisoire, et la caisse pourra être clôturée à nouveau.';

  @override
  String get treasuryReopenSave => 'Rouvrir';

  @override
  String treasuryReopened(String register, String time) {
    return '$register rouverte · la clôture de $time est annulée. Le rapport du jour redevient provisoire.';
  }

  @override
  String get treasuryMovesTime => 'Heure';

  @override
  String get treasuryMovesIn => 'Entrée';

  @override
  String get treasuryMovesOut => 'Sortie';

  @override
  String get treasuryMovesAmount => 'Montant';

  @override
  String treasuryMovesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mouvements',
      one: '1 mouvement',
    );
    return '$_temp0';
  }

  @override
  String get treasuryMovesEmptyIn => 'Aucune entrée ce jour-là.';

  @override
  String get treasuryMovesEmptyOut => 'Aucune sortie ce jour-là.';

  @override
  String get treasuryMovesLoading => 'Chargement des mouvements';

  @override
  String treasuryMovesLoadFailed(String reason) {
    return 'Mouvements indisponibles : $reason';
  }

  @override
  String get treasuryMovesSearchIn => 'Chercher un élève, un reçu…';

  @override
  String get treasuryMovesSearchOut => 'Chercher une sortie, un bon…';

  @override
  String treasuryMovesNoResult(String query) {
    return 'Aucun résultat pour « $query ».';
  }

  @override
  String treasuryMovesShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher les $count autres',
      one: 'Afficher l\'autre',
    );
    return '$_temp0';
  }

  @override
  String get treasuryMovesShowLess => 'Afficher moins';

  @override
  String get treasurySourceBankDeposit => 'Dépôt banque';

  @override
  String get treasurySourceGap => 'Écart de clôture';

  @override
  String get treasuryNatureCancellation => 'Annulation';

  @override
  String get treasuryNatureOffset => 'Compensation';

  @override
  String treasuryAfterClosureLabel(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'arrivé après la clôture du $dateString';
  }

  @override
  String get treasuryAfterClosureAlready => 'Déjà en caisse hier';

  @override
  String get treasuryAfterClosureToday => 'Arrivé aujourd\'hui';

  @override
  String get treasuryAfterClosureAnsweredAlready => 'déjà compté la veille';

  @override
  String get treasuryAfterClosureAnsweredToday => 'compté aujourd\'hui';

  @override
  String get treasuryAfterClosureToastAlready =>
      'Paiement confirmé · déjà en caisse hier : il n\'est pas compté une seconde fois.';

  @override
  String get treasuryAfterClosureToastToday =>
      'Paiement confirmé · arrivé aujourd\'hui : il compte dans la journée.';

  @override
  String get treasuryCloseAfterClosureWhere =>
      'Répondez-y dans le détail des entrées ou des sorties de la journée où ils sont inscrits.';

  @override
  String treasuryCloseEyebrow(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Clôture · $dateString';
  }

  @override
  String treasuryCloseTitle(String register) {
    return 'Clôturer $register';
  }

  @override
  String get treasuryDayPoint => 'Le point de la journée';

  @override
  String get treasuryLedgerOpening => 'Ouverture de la caisse';

  @override
  String get treasuryLedgerFormula => 'ouverture + entrées − sorties';

  @override
  String treasuryCloseQuestion(String amount) {
    return 'Avez-vous bien $amount dans la caisse ?';
  }

  @override
  String get treasuryCloseQuestionHint =>
      'Comptez l\'argent présent dans la caisse et comparez-le au reste ci-dessus.';

  @override
  String get treasuryAnswerYes => 'Oui, c\'est juste';

  @override
  String get treasuryAnswerYesHint => 'Le montant correspond à la caisse';

  @override
  String get treasuryAnswerNo => 'Non, il y a une différence';

  @override
  String get treasuryAnswerNoHint => 'Je saisis ce qu\'il y a vraiment';

  @override
  String get treasuryDeclaredQuestion =>
      'Combien y a-t-il réellement dans la caisse ?';

  @override
  String treasuryGapMissingBanner(String gap, String amount) {
    return 'Écart $gap · il manque $amount';
  }

  @override
  String treasuryGapSurplusBanner(String gap, String amount) {
    return 'Écart $gap · il y a $amount de plus que prévu';
  }

  @override
  String get treasuryNoGap =>
      'C\'est exactement le reste attendu : il n\'y a pas d\'écart.';

  @override
  String get treasuryPickYes => 'Choisir « Oui »';

  @override
  String get treasuryGapReason => 'Justification de l\'écart (obligatoire)';

  @override
  String get treasuryGapReasonHint => 'Expliquez d\'où vient la différence…';

  @override
  String get treasuryGapReasonVisible =>
      'La justification apparaîtra dans le rapport du jour et lors de la consultation de cette journée.';

  @override
  String get treasuryGapReasonShort =>
      'La justification doit faire au moins 5 caractères.';

  @override
  String get treasuryGapSuggest1 => 'Erreur de rendu de monnaie';

  @override
  String get treasuryGapSuggest2 => 'Billet refusé ou abîmé';

  @override
  String get treasuryCloseWithGap => 'Clôturer avec cet écart';

  @override
  String get treasuryLockWarning =>
      'Après la clôture, cette caisse n\'accepte plus d\'encaissement en espèces aujourd\'hui. Les sorties (dépenses, paie) restent possibles et comptent pour la journée suivante. Une correction passera par un ajustement daté du lendemain.';

  @override
  String treasuryClosedToastMatched(String register, String amount) {
    return '$register clôturée · reste confirmé : $amount';
  }

  @override
  String treasuryClosedToastGap(String register, String gap) {
    return '$register clôturée · écart de $gap justifié, repris dans le rapport du jour';
  }

  @override
  String treasuryAlreadyClosedToast(String time, String name) {
    return 'Caisse déjà clôturée à $time par $name : les chiffres ont été mis à jour.';
  }

  @override
  String treasuryExpectedChangedMessage(String before, String after) {
    return 'Un mouvement est arrivé entre-temps : le reste attendu est passé de $before à $after. Vérifiez la caisse et répondez à nouveau.';
  }

  @override
  String get treasuryReasonExpectedChanged =>
      'Le reste attendu a changé : vérifiez et répondez à nouveau.';

  @override
  String get treasuryReasonAfterClosurePending =>
      'Des paiements arrivés après la clôture d\'hier attendent votre réponse.';

  @override
  String get treasuryReasonAlreadyAnswered =>
      'Cette ligne a déjà reçu une réponse.';

  @override
  String get treasuryReasonNotAfterClosure =>
      'Cette ligne n\'est pas arrivée après une clôture.';

  @override
  String get treasuryReasonAfterClosureNotCovered =>
      'Aucune clôture ne couvre plus cette ligne (sa journée a été rouverte) : répondez « Arrivé aujourd\'hui ».';

  @override
  String get treasuryReasonGestureIdReused =>
      'Ce geste porte l\'identifiant d\'un autre. Rechargez la page et recommencez.';

  @override
  String get treasuryCloseSunday =>
      'Le dimanche ne se clôture pas : ses opérations comptent pour lundi, qui se clôture lundi.';

  @override
  String get treasurySignatoriesTitle => 'Signataires des rapports';

  @override
  String get treasurySignatoriesSubtitle =>
      'Imprimés au pied des rapports de caisse, de gauche à droite.';

  @override
  String get treasurySignatoriesLoading => 'Chargement des signataires';

  @override
  String get treasurySignatoriesDefaults =>
      'Blocs par défaut : aucun signataire n\'est désigné. Les noms viennent des titulaires des rôles de l\'école.';

  @override
  String treasurySignatoriesUpdatedBy(String when, String name) {
    return 'Modifiés le $when par $name.';
  }

  @override
  String treasurySignatoriesUpdatedAt(String when) {
    return 'Modifiés le $when.';
  }

  @override
  String treasuryDateAtTime(String date, String time) {
    return '$date à $time';
  }

  @override
  String get treasurySignatoryBlank => 'Nom à écrire à la main';

  @override
  String get treasurySignatoryCloserHint =>
      'Journalier : la personne qui a clôturé';

  @override
  String get treasurySignatoriesEdit => 'Modifier les signataires';

  @override
  String get treasurySignatoriesReadOnly =>
      'Consultation seule : seul le promoteur modifie les signataires.';

  @override
  String get treasurySignatoriesEditHint =>
      'Quatre blocs au plus, imprimés dans cet ordre. Un rapport déjà archivé garde ses signataires.';

  @override
  String treasurySignatoryBlock(int number) {
    return 'Bloc $number';
  }

  @override
  String treasurySignatoryUp(int number) {
    return 'Monter le bloc $number';
  }

  @override
  String treasurySignatoryDown(int number) {
    return 'Descendre le bloc $number';
  }

  @override
  String treasurySignatoryRemove(int number) {
    return 'Retirer le bloc $number';
  }

  @override
  String get treasurySignatoryCaption => 'Légende';

  @override
  String get treasurySignatoryCaptionHint => 'ÉTABLI PAR';

  @override
  String get treasurySignatoryName => 'Nom (facultatif)';

  @override
  String get treasurySignatoryNameHint => 'Vide : à signer à la main';

  @override
  String get treasurySignatoryFunction => 'Fonction';

  @override
  String get treasurySignatoryFunctionHint => 'Caissière';

  @override
  String get treasurySignatoryCloser =>
      'Sur le journalier, mettre le nom de la personne qui a clôturé';

  @override
  String get treasurySignatoryCaptionRequired =>
      'Légende obligatoire, 40 caractères au plus.';

  @override
  String get treasurySignatoryFunctionRequired =>
      'Fonction obligatoire, 60 caractères au plus.';

  @override
  String get treasurySignatoryNameTooLong => '100 caractères au plus.';

  @override
  String get treasurySignatoryAdd => 'Ajouter un signataire';

  @override
  String treasurySignatoriesMax(int count) {
    return '$count signataires au plus';
  }

  @override
  String get treasurySignatoriesUseDefaults => 'Revenir aux blocs par défaut';

  @override
  String get treasurySignatoriesSave => 'Enregistrer';

  @override
  String get treasurySignatoriesSaved => 'Signataires enregistrés.';

  @override
  String get treasurySignatoriesRestored => 'Blocs par défaut rétablis.';

  @override
  String get treasurySignatoriesChanged =>
      'La liste vient d\'être modifiée : la voici. Relisez-la avant d\'enregistrer.';

  @override
  String treasurySignatoriesChangedBy(String name) {
    return '$name vient de modifier la liste : la voici. Relisez-la avant d\'enregistrer.';
  }

  @override
  String get treasuryReasonSignatoriesChanged =>
      'La liste des signataires a changé entre-temps.';

  @override
  String get treasuryReasonSignatoriesInvalid =>
      'Un signataire est incomplet ou trop long.';

  @override
  String get treasuryReportArchived => 'Archivé';

  @override
  String get treasuryReportArchivedHint =>
      'Contenu figé ; le PDF porte un QR de vérification.';

  @override
  String get treasurySignatoriesFreezeWarning =>
      'Ce sont les blocs par défaut. Enregistrer désigne cette liste : ses noms ne suivront plus les titulaires des rôles.';

  @override
  String get treasurySignatoriesDefaultsConfirm =>
      'La liste désignée sera effacée ; les rapports non archivés reprendront les blocs par défaut.';

  @override
  String get treasuryReportColReport => 'Rapport';

  @override
  String get treasuryReportColPeriod => 'Période couverte';

  @override
  String get treasuryReportColStatus => 'Statut';

  @override
  String get treasuryReportColConsult => 'Consulter';

  @override
  String get treasuryReportUntilToday => 'jusqu\'à aujourd\'hui';

  @override
  String get treasuryChartOpenHint =>
      'Touchez un point pour voir son solde et ouvrir son rapport';

  @override
  String get treasuryChartOpenHintMouse =>
      'Cliquez sur un point pour ouvrir son rapport';

  @override
  String get treasuryChartOpenReport => 'Ouvrir le rapport';

  @override
  String treasuryReportDay(DateTime day) {
    final intl.DateFormat dayDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dayString = dayDateFormat.format(day);

    return '$dayString';
  }

  @override
  String treasuryNumericDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get treasuryDayColumn => 'Journée';

  @override
  String treasuryDayRegisterColumn(String name) {
    return '$name · E / S / reste';
  }

  @override
  String get treasuryClosureColumn => 'Clôture';

  @override
  String get treasuryReportFormat => 'Format du rapport';

  @override
  String get treasuryViewerProvisional =>
      'Rapport provisoire : la caisse n\'est pas encore clôturée, les chiffres peuvent encore changer. Le document porte la mention « PROVISOIRE ».';

  @override
  String get treasuryViewerLoading => 'Chargement du rapport';

  @override
  String get treasuryViewerSaveSheet => 'Enregistrer la feuille';

  @override
  String get treasuryXlsxSheets => 'Feuilles du classeur';

  @override
  String get treasuryXlsxEmptySheet => 'Cette feuille est vide.';

  @override
  String get treasuryXlsxUnreadable =>
      'L\'aperçu de cette feuille n\'est pas disponible. Vous pouvez l\'enregistrer et l\'ouvrir dans Excel.';

  @override
  String get treasuryMovesReceipt => 'N° reçu';

  @override
  String get treasuryMovesPiece => 'N° pièce';

  @override
  String get treasuryMovesStudent => 'Élève';

  @override
  String get treasuryMovesLabel => 'Libellé';

  @override
  String get treasuryMovesFee => 'Frais';

  @override
  String get treasuryMovesDetail => 'Détail';

  @override
  String get treasurySignatureAndDate => 'Signature et date';

  @override
  String get treasuryReasonNotToday =>
      'Ce geste ne se fait que pour aujourd\'hui.';

  @override
  String get treasuryReasonInvalidDeclaration =>
      'Saisissez un montant différent du reste attendu.';

  @override
  String get treasuryReasonAlreadyReopened =>
      'Cette clôture a déjà été rouverte.';

  @override
  String get treasuryReasonInvalidDate =>
      'Cette journée n\'est pas une journée de caisse.';

  @override
  String get treasuryReasonInvalidRange =>
      'Cette période n\'est pas encore ouverte.';

  @override
  String get treasuryReasonInvalidReportId => 'Ce rapport n\'existe pas.';

  @override
  String get treasuryScopeLabel => 'Afficher';

  @override
  String get treasuryScopeDay => 'Journalier';

  @override
  String get treasuryScopeWeek => 'Hebdomadaire';

  @override
  String get treasuryScopeMonth => 'Mensuel';

  @override
  String get treasuryScopeDayShort => 'Jour';

  @override
  String get treasuryScopeWeekShort => 'Semaine';

  @override
  String get treasuryScopeMonthShort => 'Mois';

  @override
  String treasuryWeekOf(DateTime from, DateTime to) {
    final intl.DateFormat fromDateFormat = intl.DateFormat.MMMd(localeName);
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat.yMMMd(localeName);
    final String toString = toDateFormat.format(to);

    return 'Semaine du $fromString au $toString';
  }

  @override
  String treasuryMonthOf(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.yMMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$monthString';
  }

  @override
  String get treasuryInProgress => 'en cours';

  @override
  String get treasuryCurrentWeek => 'Cette semaine';

  @override
  String get treasuryCurrentMonth => 'Ce mois';

  @override
  String get treasuryPrevPeriod => 'Période précédente';

  @override
  String get treasuryNextPeriod => 'Période suivante';

  @override
  String get treasuryPeriodLoading => 'Chargement de la période';

  @override
  String get treasuryPeriodEmpty =>
      'Aucune journée de caisse écoulée sur cette période.';

  @override
  String get treasuryDayByDay => 'Jour par jour';

  @override
  String get treasuryDayByDayHint =>
      'Touchez une journée pour voir son détail et ses écarts.';

  @override
  String treasuryDayShort(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get treasuryStatusClosed => 'Clôturée';

  @override
  String get treasuryStatusOpen => 'Ouverte';

  @override
  String get treasuryGapTag => 'Écart';

  @override
  String treasuryCellGap(String gap) {
    return 'écart $gap';
  }

  @override
  String treasuryCellJustification(String justification) {
    return '« $justification »';
  }

  @override
  String get treasuryPeriodClosing => 'Reste en fin de période';

  @override
  String get treasurySeeDay => 'Voir la journée de cette caisse';

  @override
  String get treasuryReportsTitle => 'Rapports de caisse';

  @override
  String get treasuryReportsSubtitle =>
      'Consultez un rapport avant de le télécharger, de l\'imprimer ou de le partager.';

  @override
  String get treasuryReportKindDaily => 'Journaliers';

  @override
  String get treasuryReportKindWeekly => 'Hebdomadaires';

  @override
  String get treasuryReportKindMonthly => 'Mensuels';

  @override
  String get treasuryReportKindYearly => 'Annuels';

  @override
  String get treasuryReportKindPeriod => 'Période';

  @override
  String get treasuryReportFinal => 'Définitif';

  @override
  String get treasuryReportProvisionalDay => 'Provisoire · non clôturé';

  @override
  String get treasuryReportProvisionalPeriod => 'Provisoire · en cours';

  @override
  String get treasuryReportProvisionalHint =>
      'La caisse n\'est pas encore clôturée : les chiffres peuvent encore bouger.';

  @override
  String get treasuryReportGenerate => 'Générer le rapport';

  @override
  String get treasuryReportEmptyTitle => 'Aucun rapport sur période';

  @override
  String get treasuryReportEmptyBody =>
      'Choisissez les dates puis « Générer le rapport ».';

  @override
  String get treasuryReportsEmpty => 'Aucun rapport pour l\'instant.';

  @override
  String get treasuryReportsLoading => 'Chargement des rapports';

  @override
  String get treasuryReportPdf => 'PDF';

  @override
  String get treasuryReportExcel => 'Excel';

  @override
  String get treasuryReportOpenPdf => 'Consulter le PDF';

  @override
  String get treasuryReportOpenExcel => 'Consulter la feuille Excel';

  @override
  String treasuryReportSaved(String name) {
    return 'Feuille enregistrée : $name';
  }

  @override
  String get treasuryReportBusy =>
      'Un autre rapport se prépare : réessayez dans un instant.';

  @override
  String treasuryReportProvisionalRef(String id) {
    return '$id · provisoire';
  }

  @override
  String get treasuryReportOneDaily => 'Rapport journalier';

  @override
  String get treasuryReportOneWeekly => 'Rapport hebdomadaire';

  @override
  String get treasuryReportOneMonthly => 'Rapport mensuel';

  @override
  String get treasuryReportLockedLast =>
      'Disponible après la clôture de la dernière caisse.';

  @override
  String get treasuryReportLockedAll =>
      'Disponible après la clôture de toutes les caisses.';

  @override
  String get treasuryReportAfterClose => 'PDF · Excel après clôture';

  @override
  String get treasuryReportNeverClosed =>
      'Journée non clôturée : son rapport reste provisoire, consultable dans le tableau de bord.';

  @override
  String get treasuryPagePrev => 'Page précédente';

  @override
  String get treasuryPageNext => 'Page suivante';

  @override
  String get subMenuTreasuryDashboard => 'Tableau de bord';

  @override
  String get treasuryDashboardTitle => 'Combien avons-nous en caisse ?';

  @override
  String treasuryDashboardSubtitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Situation au $dateString · chaque caisse dans sa devise, jamais additionnées.';
  }

  @override
  String treasuryEyebrowYear(String year) {
    return 'Trésorerie · $year';
  }

  @override
  String get treasuryKpiToClose => 'À clôturer';

  @override
  String treasuryKpiClosedAt(String time) {
    return 'Clôturée $time';
  }

  @override
  String get treasuryKpiToday => 'aujourd\'hui';

  @override
  String get treasuryKpiLast8Days => '8 derniers jours';

  @override
  String get treasuryKpiSeeClosing => 'Voir la clôture de la caisse';

  @override
  String get treasuryDashboardLoading => 'Chargement du tableau de bord';

  @override
  String get treasuryEmptyDashboard =>
      'Créez au moins une caisse, avec son solde d\'ouverture, pour suivre la trésorerie.';

  @override
  String get treasuryEvolutionTitle => 'Évolution des caisses';

  @override
  String get treasuryEvolutionSubtitle =>
      'Une courbe par caisse, chaque devise sur son propre axe';

  @override
  String get treasuryPeriodToday => 'Aujourd\'hui';

  @override
  String get treasuryPeriodWeek => 'Cette semaine';

  @override
  String get treasuryPeriodMonth => 'Ce mois';

  @override
  String get treasuryPeriodYear => 'Cette année';

  @override
  String get treasuryPeriodYearShort => 'Année';

  @override
  String get treasuryPeriodCustom => 'Période';

  @override
  String get treasuryRangeFrom => 'Du';

  @override
  String get treasuryRangeTo => 'Au';

  @override
  String treasuryRangeTooLong(int days) {
    return 'Une période tient au plus $days jours.';
  }

  @override
  String get treasuryRangeInvalid => 'La fin est avant le début.';

  @override
  String get treasuryRangeChooseValid => 'Choisissez une période valide.';

  @override
  String treasuryRangeLabel(DateTime from, DateTime to) {
    final intl.DateFormat fromDateFormat = intl.DateFormat.MMMd(localeName);
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat.yMMMd(localeName);
    final String toString = toDateFormat.format(to);

    return '$fromString → $toString';
  }

  @override
  String treasuryCashDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de caisse',
      one: '1 jour de caisse',
    );
    return '$_temp0';
  }

  @override
  String get treasuryGranHour => 'heure par heure';

  @override
  String get treasuryGranDay => 'jour par jour';

  @override
  String get treasuryGranWeek => 'semaine par semaine';

  @override
  String get treasuryGranMonth => 'mois par mois';

  @override
  String treasuryDisplayAs(String granularity) {
    return 'affichage $granularity';
  }

  @override
  String get treasuryAutoChosen => '(choisi automatiquement selon la durée)';

  @override
  String treasuryChartBalance(String granularity) {
    return 'Solde $granularity';
  }

  @override
  String get treasuryChartBalanceLabel => 'Solde';

  @override
  String get treasuryChartGaps => 'Écarts';

  @override
  String get treasuryChartUpcoming => 'À venir';

  @override
  String get treasuryErrorRefusedTitle => 'Rien à afficher';

  @override
  String get treasuryErrorNoYear =>
      'L\'école n\'a pas d\'année scolaire en cours : la trésorerie n\'a encore rien à montrer.';

  @override
  String get treasuryChartNoPoint => 'Aucun point sur cette période.';

  @override
  String get treasuryEvolutionLoading => 'Chargement de l\'évolution';

  @override
  String treasuryWeekBucket(int index) {
    return 'S$index';
  }

  @override
  String treasuryHourBucket(int hour) {
    return '$hour h';
  }

  @override
  String treasuryDayBucket(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.E(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String treasuryMonthBucket(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String treasuryShortDateBucket(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String treasuryChartSemantics(
    String register,
    String opening,
    String balance,
  ) {
    return 'Évolution de $register : ouverture $opening, solde $balance';
  }

  @override
  String get treasuryEmptyClosing =>
      'Créez une caisse dans Trésorerie ▸ Configuration pour commencer.';

  @override
  String get treasuryConfigureRegisters => 'Configurer les caisses';

  @override
  String calendarWeekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'lun.',
      '2': 'mar.',
      '3': 'mer.',
      '4': 'jeu.',
      '5': 'ven.',
      '6': 'sam.',
      'other': 'dim.',
    });
    return '$_temp0';
  }

  @override
  String calendarMonthMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count autres',
      one: '+1 autre',
    );
    return '$_temp0';
  }

  @override
  String get syncAggregateCalendarEvents => 'Événements du calendrier scolaire';

  @override
  String get menuAgenda => 'Agenda & Horaires';

  @override
  String get subMenuSchoolCalendar => 'Calendrier scolaire';

  @override
  String get schoolCalendarEyebrow => 'Agenda & Horaires · Calendrier scolaire';

  @override
  String get schoolCalendarTitle => 'Calendriers scolaires';

  @override
  String schoolCalendarTitleYear(String year) {
    return 'Calendrier $year';
  }

  @override
  String get schoolCalendarSubtitle =>
      'Cadre national + événements de l\'école, une année scolaire par calendrier.';

  @override
  String get schoolCalendarNew => 'Nouveau calendrier';

  @override
  String get schoolCalendarAll => 'Tous les calendriers';

  @override
  String schoolCalendarPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'DRAFT': 'Brouillon',
      'UPCOMING': 'À venir',
      'IN_FORCE': 'En vigueur',
      'ENDED': 'Terminé',
      'ARCHIVED': 'Archivé',
      'other': 'Brouillon',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarFrameworkIntegrated => 'Cadre national intégré';

  @override
  String get schoolCalendarFrameworkAwaited => 'Cadre national attendu';

  @override
  String schoolCalendarToVerifyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à vérifier',
      one: '1 à vérifier',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarCounts(int national, int school) {
    return '$national nationaux · $school internes';
  }

  @override
  String get schoolCalendarCurrentYear => 'Année en cours';

  @override
  String schoolCalendarWeek(int week, int count) {
    return 'Semaine $week / $count';
  }

  @override
  String get schoolCalendarPeriod => 'Période';

  @override
  String get schoolCalendarNow => 'En ce moment';

  @override
  String get schoolCalendarNextDeadline => 'Prochaine échéance';

  @override
  String get schoolCalendarOutOfPeriod => 'Hors période';

  @override
  String get schoolCalendarNormalClasses => 'Cours normaux';

  @override
  String schoolCalendarInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'demain',
      zero: 'aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarPeriodLabel(int rank, String order, String rhythm) {
    String _temp0 = intl.Intl.selectLogic(order, {
      '1': '1er',
      'other': '${order}e',
    });
    String _temp1 = intl.Intl.selectLogic(rhythm, {
      'SEMESTER': 'semestre',
      'other': 'trimestre',
    });
    return 'P$rank · $_temp0 $_temp1';
  }

  @override
  String get schoolCalendarOpen => 'Ouvrir le calendrier';

  @override
  String get schoolCalendarUpcomingSection => 'Prochains rendez-vous';

  @override
  String get schoolCalendarDraftNotPublished =>
      'Pas encore publié : les enseignants, les élèves et les parents ne le voient pas.';

  @override
  String schoolCalendarModifiedLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'modifié il y a $count jours',
      one: 'modifié hier',
      zero: 'modifié aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarFutureSection => 'À venir';

  @override
  String get schoolCalendarArchiveSection => 'Archives';

  @override
  String schoolCalendarPublishedOn(String date) {
    return 'Publié le $date';
  }

  @override
  String schoolCalendarDuplicateFor(String year) {
    return 'Dupliquer pour $year';
  }

  @override
  String get schoolCalendarViewYear => 'Année';

  @override
  String get schoolCalendarViewMonth => 'Mois';

  @override
  String get schoolCalendarViewList => 'Liste';

  @override
  String get schoolCalendarCurrentMonth => 'Mois en cours';

  @override
  String get schoolCalendarPreviousMonth => 'Mois précédent';

  @override
  String get schoolCalendarNextMonth => 'Mois suivant';

  @override
  String get schoolCalendarSourceAll => 'Tout';

  @override
  String get schoolCalendarSourceNational => 'National';

  @override
  String get schoolCalendarSourceSchool => 'Interne';

  @override
  String get schoolCalendarRhythmSemesters => 'Semestres';

  @override
  String get schoolCalendarRhythmTrimesters => 'Trimestres';

  @override
  String schoolCalendarNature(String nature) {
    String _temp0 = intl.Intl.selectLogic(nature, {
      'PERIOD': 'Période scolaire',
      'ASSESSMENT': 'Interrogations',
      'EXAM': 'Examens',
      'BREAK': 'Congés & vacances',
      'PUBLIC_HOLIDAY': 'Jour férié',
      'other': 'Vie de l\'école',
    });
    return '$_temp0';
  }

  @override
  String schoolCalendarNatureShort(String nature) {
    String _temp0 = intl.Intl.selectLogic(nature, {
      'PERIOD': 'Périodes',
      'ASSESSMENT': 'Interrogations',
      'EXAM': 'Examens',
      'BREAK': 'Congés',
      'PUBLIC_HOLIDAY': 'Fériés',
      'other': 'Vie de l\'école',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarHelpDesktop =>
      'Cliquez un jour libre pour y ajouter un événement, ou un élément pour son détail.';

  @override
  String get schoolCalendarHelpTouch =>
      'Touchez un jour pour voir ce qu\'il contient et y ajouter un événement.';

  @override
  String get schoolCalendarHelpRead =>
      'Cliquez un élément pour voir son détail.';

  @override
  String get schoolCalendarHelpArchived =>
      'Calendrier archivé : consultation seule.';

  @override
  String get schoolCalendarHelpTouchWide =>
      'Touchez un jour libre pour y ajouter un événement, ou un élément pour son détail.';

  @override
  String get schoolCalendarHelpReadTouch =>
      'Touchez un élément pour voir son détail.';

  @override
  String get schoolCalendarMoreActions => 'Plus d\'actions';

  @override
  String schoolCalendarVerifyNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count éléments repris de l\'année précédente à vérifier : leurs dates ont été décalées de 52 semaines.',
      one:
          '1 élément repris de l\'année précédente à vérifier : sa date a été décalée de 52 semaines.',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarReview => 'Les passer en revue';

  @override
  String get schoolCalendarShowAll => 'Tout afficher';

  @override
  String get schoolCalendarWholeMonth => 'Tout le mois';

  @override
  String get schoolCalendarNothingThisMonth => 'Rien ce mois-ci.';

  @override
  String get schoolCalendarNothingThisDay => 'Rien ce jour-là : cours normaux.';

  @override
  String get schoolCalendarAddEvent => 'Ajouter un événement';

  @override
  String schoolCalendarAddOn(String date) {
    return 'Ajouter le $date';
  }

  @override
  String get schoolCalendarAdd => 'Ajouter';

  @override
  String get schoolCalendarPublish => 'Publier';

  @override
  String get schoolCalendarPrint => 'Imprimer';

  @override
  String get schoolCalendarDuplicate => 'Dupliquer';

  @override
  String get schoolCalendarEmptyFiltered => 'Aucun élément ne correspond';

  @override
  String get schoolCalendarEmptyFilteredHint =>
      'Réactivez des natures dans la légende.';

  @override
  String get schoolCalendarDates => 'Dates';

  @override
  String get schoolCalendarConcerns => 'Concerne';

  @override
  String get schoolCalendarSource => 'Source';

  @override
  String get schoolCalendarAddedBy => 'Ajouté par';

  @override
  String get schoolCalendarNationalFramework => 'Cadre national';

  @override
  String get schoolCalendarInternal => 'Interne';

  @override
  String schoolCalendarWhen(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'now': 'En cours',
      'past': 'Terminé',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String schoolCalendarDetailInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Demain',
      zero: 'Aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarFormEyebrow(String year) {
    return 'Calendrier $year';
  }

  @override
  String get schoolCalendarFormNoteLabel => 'Note';

  @override
  String get schoolCalendarFormOptional => '(facultatif)';

  @override
  String schoolCalendarFormTitleHint(String nature) {
    String _temp0 = intl.Intl.selectLogic(nature, {
      'ASSESSMENT': 'Interrogations de la P2',
      'EXAM': 'Examens blancs',
      'other': 'Réunion des parents',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarNewEyebrow => 'Calendrier scolaire';

  @override
  String schoolCalendarPrintEyebrow(String year) {
    return 'Calendrier $year · version publiée';
  }

  @override
  String get schoolCalendarPrintIntro =>
      'Une page A4 paysage : les onze mois de l\'année, la légende des natures et les dates clés.';

  @override
  String schoolCalendarPublishFramework(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'yes': 'cadre national intégré',
      'other': 'sans cadre national',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarPublishAudience =>
      'Les enseignants, les élèves et les parents verront ce calendrier.';

  @override
  String schoolCalendarPublishRelay(
    String current,
    String end,
    String year,
    String start,
  ) {
    return '$current reste en vigueur jusqu\'au $end ; $year prend le relais le $start.';
  }

  @override
  String get schoolCalendarPublishReference =>
      'Les périodes, interrogations et examens deviennent la référence des évaluations, des bulletins et de l\'emploi du temps.';

  @override
  String get schoolCalendarDuplicateShift =>
      'Les dates sont décalées de 52 semaines : un événement du vendredi reste un vendredi. Chaque élément repris est marqué à vérifier.';

  @override
  String schoolCalendarDuplicateFramework(String state, String year) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'integrated':
          'Le cadre national $year n\'est pas recopié : la version officielle publiée par ETEELO est intégrée.',
      'awaited':
          'Le cadre national $year n\'est pas encore publié. Il sera ajouté automatiquement dès sa publication.',
      'other':
          'Le cadre national $year n\'est pas recopié : la version officielle est intégrée dès sa publication.',
    });
    return '$_temp0';
  }

  @override
  String schoolCalendarDuplicateDraft(String state, String year) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'inForce': 'Le résultat est un brouillon : $year reste en vigueur.',
      'other': 'Le résultat est un brouillon : $year n\'est pas modifié.',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarToVerify => 'À vérifier';

  @override
  String get schoolCalendarNationalLocked =>
      'Élément du cadre national : il s\'impose à toutes les écoles et ne peut pas être modifié ici.';

  @override
  String get schoolCalendarCarriedOver =>
      'Repris de l\'année précédente et décalé de 52 semaines. Vérifiez la date avant de publier.';

  @override
  String get schoolCalendarDelete => 'Supprimer';

  @override
  String get schoolCalendarEdit => 'Modifier';

  @override
  String get schoolCalendarDateVerified => 'Date vérifiée';

  @override
  String get schoolCalendarClose => 'Fermer';

  @override
  String schoolCalendarDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarScopeSchool => 'Toute l\'école';

  @override
  String schoolCalendarScopeCycle(String name) {
    return 'Cycle · $name';
  }

  @override
  String schoolCalendarScopeLevel(String name) {
    return 'Niveau · $name';
  }

  @override
  String schoolCalendarScopeRhythm(String rhythm) {
    String _temp0 = intl.Intl.selectLogic(rhythm, {
      'SEMESTER': 'Écoles en semestres',
      'other': 'Écoles en trimestres',
    });
    return '$_temp0';
  }

  @override
  String schoolCalendarScopeCatalog(String codes) {
    return 'Niveaux $codes';
  }

  @override
  String schoolCalendarRejected(String reason) {
    return 'Refusé : $reason';
  }

  @override
  String schoolCalendarSupersededNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count événements ont été modifiés sur un autre appareil : leur version la plus récente est gardée.',
      one:
          'Un événement a été modifié sur un autre appareil : sa version la plus récente est gardée.',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarFormAddTitle => 'Ajouter un événement';

  @override
  String get schoolCalendarFormEditTitle => 'Modifier l\'événement';

  @override
  String get schoolCalendarFormNature => 'Nature';

  @override
  String get schoolCalendarFormTitle => 'Intitulé';

  @override
  String get schoolCalendarFormFrom => 'Du';

  @override
  String get schoolCalendarFormTo => 'Au (inclus)';

  @override
  String get schoolCalendarFormNote => 'Note (facultatif)';

  @override
  String get schoolCalendarFormCancel => 'Annuler';

  @override
  String get schoolCalendarFormSave => 'Enregistrer';

  @override
  String get schoolCalendarErrorEndBeforeStart =>
      'La date de fin est avant la date de début.';

  @override
  String schoolCalendarErrorOutOfYear(String start, String end) {
    return 'Hors de l\'année scolaire ($start → $end).';
  }

  @override
  String get schoolCalendarErrorTitleTooLong =>
      'L\'intitulé dépasse 80 caractères.';

  @override
  String schoolCalendarWarnOverlap(String title, String dates) {
    return 'Chevauche « $title » ($dates).';
  }

  @override
  String schoolCalendarWarnExam(String title) {
    return 'Pendant « $title » : vérifiez que les élèves visés sont disponibles.';
  }

  @override
  String get schoolCalendarAbandonTitle => 'Abandonner la saisie ?';

  @override
  String get schoolCalendarAbandonBody => 'Ce que vous avez saisi sera perdu.';

  @override
  String get schoolCalendarAbandonKeep => 'Continuer la saisie';

  @override
  String get schoolCalendarAbandonConfirm => 'Abandonner';

  @override
  String get schoolCalendarDeleteTitle => 'Supprimer cet événement ?';

  @override
  String schoolCalendarDeleteBody(String title, String dates, String year) {
    return '« $title » ($dates) disparaît du calendrier $year. Les enseignants, les élèves et les parents ne le verront plus.';
  }

  @override
  String schoolCalendarSnackAdded(String dates) {
    return 'Événement ajouté · $dates';
  }

  @override
  String get schoolCalendarSnackEdited => 'Événement modifié';

  @override
  String get schoolCalendarFormReplaceTitle => 'Remplacer un élément national';

  @override
  String get schoolCalendarReplace => 'Remplacer';

  @override
  String get schoolCalendarReplaceNotice =>
      'Ce remplacement vaut pour votre école seulement. Il garde la nature et ce que concerne l\'élément national ; changez l\'intitulé, les dates ou la note.';

  @override
  String get schoolCalendarReplacesLabel => 'Remplace l\'élément national';

  @override
  String get schoolCalendarNationalReplaceable =>
      'Élément du cadre national : il ne se modifie pas, mais votre école peut le remplacer dans son calendrier (par exemple pour le décaler).';

  @override
  String get schoolCalendarReplaceAction => 'Remplacer…';

  @override
  String get schoolCalendarRestoreNational => 'Rétablir la date nationale';

  @override
  String schoolCalendarSnackReplaced(String dates) {
    return 'Remplacement enregistré : $dates';
  }

  @override
  String get schoolCalendarRestoreTitle => 'Rétablir l\'élément national ?';

  @override
  String schoolCalendarRestoreBody(String title, String dates) {
    return 'Le remplacement est retiré : « $title » reprend ses dates du cadre national ($dates).';
  }

  @override
  String schoolCalendarRestoreLinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres remplacements',
      one: '1 autre remplacement',
    );
    return 'Les $_temp0 de cette période sont rétablis avec lui, dans le même envoi.';
  }

  @override
  String get schoolCalendarSnackRestored => 'Élément national rétabli';

  @override
  String get schoolCalendarOfficialDocument => 'Document du ministère';

  @override
  String get schoolCalendarOfficialDocumentFailed =>
      'Le document du ministère n\'a pas pu être ouvert.';

  @override
  String schoolCalendarOfficialDocumentTitle(String year) {
    return 'Calendrier officiel $year';
  }

  @override
  String get schoolCalendarSnackDeleted => 'Événement supprimé';

  @override
  String get schoolCalendarSnackVerified => 'Date vérifiée';

  @override
  String schoolCalendarSnackCreated(String year) {
    return 'Brouillon $year créé';
  }

  @override
  String schoolCalendarSnackPublished(String year) {
    return 'Calendrier $year publié';
  }

  @override
  String get schoolCalendarOffline =>
      'Hors ligne. Vous voyez la version enregistrée sur cet appareil ; vos ajouts et modifications y restent et partiront au retour du réseau. La publication attend le réseau.';

  @override
  String get schoolCalendarEmptyTitle => 'Aucun calendrier scolaire';

  @override
  String get schoolCalendarEmptyBody =>
      'Créez le calendrier de l\'année : le cadre national publié par ETEELO y est intégré automatiquement, vous y ajoutez ensuite les événements de l\'école.';

  @override
  String schoolCalendarEmptyCreate(String year) {
    return 'Créer le calendrier $year';
  }

  @override
  String schoolCalendarPublishedLine(String date) {
    return 'publié le $date';
  }

  @override
  String schoolCalendarPublishedBy(String date, String name) {
    return 'publié le $date par $name';
  }

  @override
  String schoolCalendarActorRole(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'DIRECTOR': 'Directeur',
      'ACADEMIC_ADMIN': 'Conseiller pédagogique',
      'SUPER_ADMIN': 'Administrateur',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarProgressMarkers =>
      'repères : début de chaque période';

  @override
  String schoolCalendarUntil(String date) {
    return 'jusqu\'au $date';
  }

  @override
  String schoolCalendarMoreOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count autres',
      one: '+ 1 autre',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarItemDays(String nature, int count) {
    return '$nature · $count j';
  }

  @override
  String schoolCalendarDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Demain',
      zero: 'Aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarShow => 'Afficher';

  @override
  String get schoolCalendarHide => 'Masquer';

  @override
  String schoolCalendarModifiedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modifié il y a $count jours',
      one: 'Modifié hier',
      zero: 'Modifié aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarSchoolItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments internes',
      one: '1 élément interne',
      zero: 'aucun élément interne',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarTip(String year) {
    return 'Astuce : dupliquez $year pour préparer l\'année suivante.';
  }

  @override
  String schoolCalendarPercent(int percent) {
    return '$percent %';
  }

  @override
  String get schoolCalendarLoading => 'Chargement du calendrier scolaire';

  @override
  String get schoolCalendarError401 =>
      'Votre session a expiré pour votre sécurité. Reconnectez-vous pour consulter le calendrier scolaire.';

  @override
  String get schoolCalendarError403 =>
      'Votre compte n\'a pas le droit de consulter le calendrier scolaire. Demandez l\'accès à l\'administrateur de votre école.';

  @override
  String schoolCalendarRefusal(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'CALENDAR_NATURE_FORBIDDEN':
          'Votre compte ne peut pas ajouter cette nature d\'événement.',
      'CALENDAR_DATES_INVALID': 'La date de fin est avant la date de début.',
      'CALENDAR_OUT_OF_YEAR': 'La date sort de l\'année scolaire.',
      'CALENDAR_ARCHIVED': 'Ce calendrier est archivé : il ne se modifie plus.',
      'CALENDAR_ELEMENT_LOCKED':
          'Un élément du cadre national ne se modifie pas.',
      'CALENDAR_NOT_FOUND': 'Ce calendrier n\'existe plus.',
      'CALENDAR_SCOPE_INVALID':
          'Ce que l\'événement concerne n\'est pas reconnu.',
      'CALENDAR_EVENT_INVALID': 'L\'intitulé ou la note ne sont pas valides.',
      'CALENDAR_FRAMEWORK_MISSING':
          'Le cadre national de cette année n\'est pas encore publié.',
      'CALENDAR_CHANGED':
          'Le calendrier a changé depuis votre lecture : il a été rechargé.',
      'CALENDAR_YEAR_TAKEN': 'Cette année a déjà un calendrier.',
      'CALENDAR_YEAR_NOT_CREATABLE':
          'Cette année ne peut pas encore être préparée.',
      'CALENDAR_REPLACEMENT_INVALID':
          'Ce remplacement ne correspond pas à l\'élément national : même nature et même portée, sur un élément du cadre de l\'année.',
      'CALENDAR_ALREADY_REPLACED':
          'L\'école remplace déjà cet élément national.',
      'CALENDAR_PERIODS_INVALID':
          'Les périodes de l\'année ne seraient plus complètes : une sous-période doit rester dans sa période, sans chevauchement.',
      'other': 'Le serveur a refusé ce geste.',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarErrorNetworkTitle => 'Connexion impossible';

  @override
  String get schoolCalendarErrorNetwork =>
      'Le calendrier n\'a pas pu être relu. Vérifiez la connexion, puis réessayez.';

  @override
  String get schoolCalendarErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get schoolCalendarErrorForbiddenTitle => 'Accès refusé';

  @override
  String get schoolCalendarErrorServerTitle =>
      'Le calendrier n\'a pas pu s\'ouvrir';

  @override
  String get schoolCalendarErrorServer =>
      'Une erreur est survenue. Réessayez dans un instant.';

  @override
  String schoolCalendarDuplicateEyebrow(String year) {
    return 'Depuis $year';
  }

  @override
  String get schoolCalendarDuplicateEvents => 'Événements de l\'école';

  @override
  String schoolCalendarDuplicateEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments (réunions, fêtes, examens internes…)',
      one: '1 élément (réunions, fêtes, examens internes…)',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarDuplicateWindows => 'Fenêtres d\'interrogations';

  @override
  String schoolCalendarDuplicateWindowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fenêtres définies par le conseiller pédagogique',
      one: '1 fenêtre définie par le conseiller pédagogique',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarNewYear => 'Année scolaire';

  @override
  String schoolCalendarNewFrameworkReady(String year) {
    return 'Le cadre national $year est publié : périodes, examens nationaux, congés et jours fériés seront intégrés.';
  }

  @override
  String schoolCalendarNewFrameworkAwaited(String year) {
    return 'Le cadre national $year n\'est pas encore publié. Le calendrier démarre vide et le recevra dès sa publication.';
  }

  @override
  String get schoolCalendarNewTip =>
      'Pour reprendre les événements de l\'école, utilisez plutôt « Dupliquer » sur le calendrier de l\'année précédente.';

  @override
  String get schoolCalendarNewCreate => 'Créer le brouillon';

  @override
  String get schoolCalendarNewNoYear =>
      'Aucune année ne peut être préparée pour l\'instant.';

  @override
  String schoolCalendarPublishTitle(String year) {
    return 'Publier le calendrier $year ?';
  }

  @override
  String schoolCalendarPublishSummary(int total, int school) {
    return '$total éléments · $school internes';
  }

  @override
  String schoolCalendarPublishNoFramework(String year) {
    return 'Le cadre national $year n\'est pas encore publié : la publication attend sa sortie.';
  }

  @override
  String get schoolCalendarPublishOffline =>
      'Hors ligne : la publication attend le retour du réseau.';

  @override
  String get schoolCalendarPublishPending =>
      'Des modifications attendent d\'être envoyées : la publication attend qu\'elles soient parties.';

  @override
  String schoolCalendarPublishToVerify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count éléments encore à vérifier. Ils seront publiés tels quels.',
      one: '1 élément encore à vérifier. Il sera publié tel quel.',
    );
    return '$_temp0';
  }

  @override
  String get accueilModuleAgendaDescription =>
      'Le calendrier de l\'année : périodes, examens, congés et événements de l\'école.';

  @override
  String get schoolCalendarPrintTitle => 'Imprimer le calendrier';

  @override
  String schoolCalendarPdfTitle(String year) {
    return 'Calendrier scolaire — Année scolaire $year';
  }

  @override
  String schoolCalendarPdfPublished(String date) {
    return 'Version publiée le $date';
  }

  @override
  String get schoolCalendarPdfKeyDates => 'Dates clés';

  @override
  String get schoolCalendarPdfNationalNote =>
      'Les jours fériés et congés du cadre national s\'imposent à toutes les écoles.';

  @override
  String schoolCalendarPdfPrinted(String date) {
    return 'Imprimé le $date';
  }

  @override
  String get schoolCalendarPrintFailed =>
      'L\'impression n\'a pas pu être préparée.';

  @override
  String schoolCalendarWeeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '1 semaine',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarNationalCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nationaux',
      one: 'national',
      zero: 'nationaux',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarInternalCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'internes',
      one: 'interne',
      zero: 'internes',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarKeyNational => 'national';

  @override
  String get schoolCalendarKeyInternal => 'interne';

  @override
  String get schoolCalendarKeyNationalSolid => 'national (plein)';

  @override
  String get schoolCalendarKeyInternalDashed => 'interne (tirets)';

  @override
  String get schoolCalendarToday => 'Aujourd\'hui';

  @override
  String get schoolCalendarDuplicateNextYear =>
      'Dupliquer pour l\'année suivante';

  @override
  String calendarWeekdayName(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'lundi',
      '2': 'mardi',
      '3': 'mercredi',
      '4': 'jeudi',
      '5': 'vendredi',
      '6': 'samedi',
      'other': 'dimanche',
    });
    return '$_temp0';
  }

  @override
  String calendarWeekdayTwo(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Lu',
      '2': 'Ma',
      '3': 'Me',
      '4': 'Je',
      '5': 'Ve',
      '6': 'Sa',
      'other': 'Di',
    });
    return '$_temp0';
  }

  @override
  String get subMenuClassTimetable => 'Emploi du temps';

  @override
  String get classTimetableEyebrow => 'Agenda & Horaires · Emploi du temps';

  @override
  String get classTimetableTitle => 'Emplois du temps par classe';

  @override
  String get classTimetableCycle => 'Cycle';

  @override
  String get classTimetableLevel => 'Niveau';

  @override
  String get classTimetableClass => 'Classe';

  @override
  String get classTimetablePickHint =>
      'Choisissez une classe pour voir son emploi du temps.';

  @override
  String get classTimetablePublished => 'Publié';

  @override
  String get classTimetableDraft => 'Brouillon';

  @override
  String classTimetablePublishedOn(String date, String name) {
    return 'Publié le $date par $name';
  }

  @override
  String get classTimetableNeverPublished => 'Jamais publié';

  @override
  String get classTimetableDraftOpen =>
      'La version publiée reste en vigueur jusqu\'à la publication du brouillon.';

  @override
  String get classTimetableKpiHours => 'Heures placées';

  @override
  String get classTimetableKpiSessions => 'Séances / semaine';

  @override
  String get classTimetableKpiTeachers => 'Enseignants';

  @override
  String classTimetableKpiRemaining(int count) {
    return 'reste $count h à placer';
  }

  @override
  String get classTimetableKpiComplete => 'volume complet';

  @override
  String classTimetableTextCounts(int sessions, int teachers) {
    return '$sessions séances / semaine · $teachers enseignants';
  }

  @override
  String get classTimetableWeek => 'Semaine';

  @override
  String get classTimetableDay => 'Jour';

  @override
  String get classTimetableDistribution => 'Répartition hebdomadaire';

  @override
  String classTimetableHoursOf(int placed, int planned) {
    return '$placed/$planned h';
  }

  @override
  String classTimetableHoursPlaced(int placed) {
    return '$placed h';
  }

  @override
  String classTimetableEmptyTitle(String name) {
    return 'Pas encore d\'emploi du temps pour $name';
  }

  @override
  String get classTimetableEmptyBody => 'Il n\'a pas encore été publié.';

  @override
  String get classTimetableNoProgrammeTitle => 'Aucun cours au programme';

  @override
  String classTimetableNoProgrammeBody(String name) {
    return 'Ajoutez des cours à $name avant de construire son emploi du temps.';
  }

  @override
  String get classTimetableNoClassTitle => 'Aucune classe ouverte';

  @override
  String get classTimetableNoClassBody =>
      'Aucune classe n\'est ouverte pour l\'année en cours.';

  @override
  String get classTimetableLoading => 'Chargement des emplois du temps';

  @override
  String get classTimetableEdit => 'Modifier';

  @override
  String get classTimetableCreate => 'Créer l\'emploi du temps';

  @override
  String get classTimetableAbandon => 'Abandonner';

  @override
  String get classTimetablePublish => 'Publier';

  @override
  String get classTimetableHelpDraft =>
      'Touchez un créneau de la grille pour y placer un cours.';

  @override
  String get classTimetableReserveTitle => 'Cours à placer';

  @override
  String classTimetableReserveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours à placer',
      one: '1 cours à placer',
      zero: 'Tous les cours sont placés',
    );
    return '$_temp0';
  }

  @override
  String classTimetableRemaining(int count) {
    return 'reste $count h';
  }

  @override
  String get classTimetableComplete => 'complet';

  @override
  String classTimetableOver(int count) {
    return '+$count h';
  }

  @override
  String classTimetableSlotTitle(String start, String end) {
    return 'Créneau $start – $end';
  }

  @override
  String get classTimetableSlotHelp =>
      'Choisissez le cours à placer ; les cours en conflit professeur sont bloqués.';

  @override
  String get classTimetableSlotFree => 'Libérer le créneau';

  @override
  String get classTimetableConflict => 'Conflit';

  @override
  String classTimetableBusyIn(String name, String classroom) {
    return '$name a déjà cours en $classroom';
  }

  @override
  String classTimetableConflictWith(String classroom) {
    return 'Conflit avec $classroom';
  }

  @override
  String get classTimetableConflictsKpi => 'Conflits';

  @override
  String get classTimetablePartial =>
      'Contrôle des conflits indisponible : la modification reprendra quand les autres classes seront chargées.';

  @override
  String get classTimetableOfflineDraft =>
      'Hors ligne. Vos modifications restent sur cet appareil et partiront au retour du réseau. Les conflits sont contrôlés avec les emplois du temps connus de l\'appareil ; la publication attend le réseau.';

  @override
  String get classTimetablePublishTitle => 'Publier l\'emploi du temps';

  @override
  String classTimetablePublishSessions(int count) {
    return '$count séances par semaine';
  }

  @override
  String classTimetablePublishTeachers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count professeurs verront ce nouvel emploi du temps dans Cours ▸ Emploi du temps et Mon journal',
      one:
          '1 professeur verra ce nouvel emploi du temps dans Cours ▸ Emploi du temps et Mon journal',
    );
    return '$_temp0';
  }

  @override
  String get classTimetableNoConflict => 'Aucun conflit professeur';

  @override
  String classTimetableConflictsBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conflits professeur à résoudre avant de publier',
      one: '1 conflit professeur à résoudre avant de publier',
    );
    return '$_temp0';
  }

  @override
  String get classTimetablePublishPending =>
      'Des modifications attendent d\'être envoyées : la publication attend qu\'elles soient parties.';

  @override
  String get classTimetablePublishOffline =>
      'Hors ligne : la publication attend le retour du réseau.';

  @override
  String get classTimetablePublishConsequence =>
      'Les professeurs concernés voient immédiatement leur emploi du temps et leur journal mis à jour. La version précédente est remplacée.';

  @override
  String get classTimetableAbandonTitle => 'Abandonner le brouillon ?';

  @override
  String classTimetableAbandonBody(String name) {
    return 'Les modifications de $name seront perdues. La version publiée reste en vigueur.';
  }

  @override
  String classTimetableAbandonBodyNew(String name) {
    return 'L\'emploi du temps de $name sera supprimé.';
  }

  @override
  String get classTimetableCancel => 'Annuler';

  @override
  String get classTimetableSnackPublished =>
      'Emploi du temps publié · visible des professeurs';

  @override
  String get classTimetableSnackAbandoned => 'Brouillon abandonné';

  @override
  String get classTimetableSaveFailed =>
      'Enregistrement impossible — Réessayer';

  @override
  String classTimetableRefusal(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'TIMETABLE_DRAFT_UNKNOWN':
          'Ce brouillon n\'est pas encore connu du serveur : ses modifications partiront avec lui.',
      'TIMETABLE_GESTURE_INVALID':
          'Une modification était incomplète : elle n\'a pas été enregistrée.',
      'TIMETABLE_CONFLICT':
          'Un autre emploi du temps occupe désormais un de vos professeurs : résolvez les conflits signalés avant de publier.',
      'TIMETABLE_EMPTY': 'Placez au moins une séance avant de publier.',
      'TIMETABLE_OUT_OF_PROGRAMME':
          'Une séance porte un cours retiré du programme : libérez-la avant de publier.',
      'TIMETABLE_DRAFT_CHANGED':
          'Le brouillon a été modifié depuis un autre poste : il a été rechargé.',
      'TIMETABLE_DRAFT_ENDED':
          'Ce brouillon a été publié ou abandonné entre-temps.',
      'TIMETABLE_VERSION_CHANGED':
          'L\'emploi du temps a été republié entre-temps : réessayez, la nouvelle version sera imprimée.',
      'TIMETABLE_NOT_PUBLISHED':
          'Cette classe n\'a pas encore d\'emploi du temps publié à imprimer.',
      'other': 'Le serveur a refusé ce geste.',
    });
    return '$_temp0';
  }

  @override
  String get syncAggregateTimetableDraft => 'Brouillons d\'emploi du temps';

  @override
  String get classTimetableCopy => 'Copier…';

  @override
  String get classTimetableCopyFrom => 'Copier d\'une autre classe';

  @override
  String classTimetableCopyEyebrow(String name) {
    return 'Vers $name';
  }

  @override
  String get classTimetableCopyTitle => 'Copier un emploi du temps';

  @override
  String classTimetableCopySource(int sessions, String status) {
    return '$sessions séances · $status';
  }

  @override
  String classTimetableCopyTaken(int count) {
    return '$count séances reprises';
  }

  @override
  String classTimetableCopyConflicts(int count) {
    return '$count conflits professeur';
  }

  @override
  String classTimetableCopyNoEquivalent(int count) {
    return '$count sans cours équivalent';
  }

  @override
  String get classTimetableCopyNotice =>
      'Le résultat est un brouillon : rien n\'est publié tant que vous ne publiez pas.';

  @override
  String get classTimetableCopySubmit => 'Copier en brouillon';

  @override
  String get classTimetableCopyNone =>
      'Aucune autre classe n\'a d\'emploi du temps à copier.';

  @override
  String get classTimetableCopyReplaceTitle => 'Remplacer le brouillon ?';

  @override
  String classTimetableCopyReplaceBody(String name, int count) {
    return 'Le brouillon de $name ($count séances) sera remplacé par la copie.';
  }

  @override
  String get classTimetableCopyReplace => 'Remplacer';

  @override
  String classTimetableSnackCopied(int count) {
    return 'Copié en brouillon · $count séances';
  }

  @override
  String classTimetableEndedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count modifications faites hors ligne n\'ont pas été reprises : le brouillon a été publié ou abandonné entre-temps.',
      one:
          '1 modification faite hors ligne n\'a pas été reprise : le brouillon a été publié ou abandonné entre-temps.',
    );
    return '$_temp0';
  }

  @override
  String get classTimetableEndedResume => 'Reprendre dans un nouveau brouillon';

  @override
  String get classTimetableEndedDiscard => 'Ignorer';

  @override
  String classTimetableSuperseded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cases ont été modifiées depuis un autre appareil : la version la plus récente est gardée.',
      one:
          'Une case a été modifiée depuis un autre appareil : la version la plus récente est gardée.',
    );
    return '$_temp0';
  }

  @override
  String classTimetableWeekOf(String start, String end) {
    return 'Semaine du $start au $end';
  }

  @override
  String get classTimetableThisWeek => 'Cette semaine';

  @override
  String get classTimetableBackToThisWeek => 'Revenir à cette semaine';

  @override
  String get classTimetablePreviousWeek => 'Semaine précédente';

  @override
  String get classTimetableNextWeek => 'Semaine suivante';

  @override
  String classTimetablePeriodKind(String nature) {
    String _temp0 = intl.Intl.selectLogic(nature, {
      'PUBLIC_HOLIDAY': 'Jour férié',
      'BREAK': 'Vacances',
      'other': 'Examens',
    });
    return '$_temp0';
  }

  @override
  String classTimetablePeriodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours cette semaine',
      one: '1 jour cette semaine',
    );
    return '$_temp0';
  }

  @override
  String get classTimetableWholeWeek => 'Toute la semaine';

  @override
  String get classTimetableNoClasses => 'pas de cours';

  @override
  String get classTimetableOutOfYear => 'Hors année scolaire';

  @override
  String classTimetableNextStart(String date) {
    return 'rentrée le $date';
  }

  @override
  String get classTimetableNoClassToday => 'Pas de cours aujourd\'hui';

  @override
  String classTimetablePublishRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count cases ont été refusées par le serveur : reposez-les ou libérez-les.',
      one: '1 case a été refusée par le serveur : reposez-la ou libérez-la.',
    );
    return '$_temp0';
  }

  @override
  String calendarMonthMoreCompact(int count) {
    return '+$count';
  }

  @override
  String get classTimetableErrorNetworkTitle => 'Connexion impossible';

  @override
  String get classTimetableErrorNetwork =>
      'L\'emploi du temps n\'a pas pu être relu. Vérifiez la connexion, puis réessayez.';

  @override
  String get classTimetableErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get classTimetableError401 =>
      'Votre session a expiré pour votre sécurité. Reconnectez-vous pour consulter l\'emploi du temps.';

  @override
  String get classTimetableErrorForbiddenTitle => 'Accès refusé';

  @override
  String get classTimetableError403 =>
      'Votre compte n\'a pas le droit de consulter l\'emploi du temps. Demandez l\'accès à l\'administrateur de votre école.';

  @override
  String get classTimetableErrorServerTitle =>
      'L\'emploi du temps n\'a pas pu s\'ouvrir';

  @override
  String get classTimetableErrorServer =>
      'Une erreur est survenue. Réessayez dans un instant.';

  @override
  String get classTimetableNow => 'En cours';

  @override
  String classTimetableNowAt(String time) {
    return 'En cours · $time';
  }

  @override
  String classTimetableNext(String course, String time) {
    return 'Ensuite : $course à $time';
  }

  @override
  String get classTimetableNoClassNow => 'Pas de cours en ce moment';

  @override
  String get classTimetableNoMoreToday => 'Plus de cours aujourd\'hui';

  @override
  String get classTimetableDrop => 'Déposer';

  @override
  String get classTimetableOutOfProgramme => 'Hors programme';

  @override
  String get classTimetableRejectedCell => 'Refusée par le serveur';

  @override
  String classTimetablePublishOutOfProgramme(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séances hors programme à libérer avant de publier.',
      one: '1 séance hors programme à libérer avant de publier.',
    );
    return '$_temp0';
  }

  @override
  String get classTimetableKpiConflictsOpen => 'à résoudre avant de publier';

  @override
  String get classTimetableKpiConflictsNone => 'aucun professeur en double';

  @override
  String get classTimetableHelpDrag =>
      'Glissez un cours depuis la réserve, ou touchez un créneau pour le choisir.';

  @override
  String get classTimetableReserveDragHint =>
      'Glissez vers la grille · déposez ici pour retirer';

  @override
  String get classTimetableReserveDropToRemove =>
      'Déposer pour retirer de la grille';

  @override
  String get classTimetableReserveShow => 'Voir';

  @override
  String get classTimetableReserveHide => 'Masquer';

  @override
  String classTimetableDropConflict(String name, String classroom) {
    return '$name a déjà cours en $classroom à ce créneau';
  }

  @override
  String get classTimetableHoverHint =>
      'Survolez un cours pour le repérer dans la grille';

  @override
  String get classTimetableTapHint =>
      'Touchez un cours pour le repérer dans la grille';

  @override
  String get classTimetableAllDomains => 'Tous les domaines';

  @override
  String get classTimetableNoDomain => 'Sans domaine';

  @override
  String get classTimetableSessionTeacher => 'Enseignant';

  @override
  String get classTimetableSessionRoom => 'Salle';

  @override
  String get classTimetableSessionVolume => 'Volume hebdo';

  @override
  String get classTimetableSessionClass => 'Classe';

  @override
  String get classTimetableSessionWeek => 'Toutes les séances de la semaine';

  @override
  String get classTimetableSessionClose => 'Fermer';

  @override
  String classTimetableSessionLength(int minutes) {
    return '$minutes min';
  }

  @override
  String classTimetableDayHours(int hours) {
    return '$hours h';
  }

  @override
  String journalClosedDay(String kind, String period) {
    return 'Pas de cours · $kind · $period. Une séance de rattrapage peut quand même être notée.';
  }

  @override
  String get classTimetablePrint => 'Imprimer';

  @override
  String get classTimetablePrintOffline =>
      'L\'impression demande une connexion : la pièce est composée par le serveur.';

  @override
  String classTimetablePrintTitle(String name) {
    return 'Emploi du temps · $name';
  }

  @override
  String get classTimetablePrintFailed =>
      'La pièce n\'a pas pu être obtenue. Réessayez dans un instant.';

  @override
  String recouvrementControlEyebrow(String year) {
    return 'Recouvrement · $year';
  }

  @override
  String get recouvrementControlTitle => 'Qui a payé, qui ne l’a pas fait ?';

  @override
  String get recouvrementControlSubtitle =>
      'Frais par frais, classe par classe : soldé, partiel ou rien payé — avec liste d’appel, relance et fiche élève.';

  @override
  String get recouvrementClassLabel => 'Classe';

  @override
  String get recouvrementClassPlaceholder => 'Choisir une classe';

  @override
  String get recouvrementUnassigned => 'Non affectés';

  @override
  String get recouvrementFeesQuestion => 'Quels frais analyser ?';

  @override
  String get recouvrementFeesForWhich => 'Pour quels frais ?';

  @override
  String get recouvrementFeesOneOrMore => '· un ou plusieurs';

  @override
  String get recouvrementFeesEdit => 'Modifier';

  @override
  String recouvrementFeesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count autres',
      one: '+$count autre',
      zero: 'Aucun autre',
    );
    return '$_temp0';
  }

  @override
  String get recouvrementFeesMixedNotice =>
      'Francs et dollars cochés ensemble : chaque devise se lit à part, jamais additionnée ni convertie. La comparaison à un montant n’est alors pas proposée.';

  @override
  String recouvrementFeesCheckedFooter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frais cochés',
      one: '$count frais coché',
      zero: 'Aucun frais coché',
    );
    return '$_temp0 · au moins un reste coché.';
  }

  @override
  String get recouvrementFeesAllOfThese => 'Tous ceux-ci';

  @override
  String get recouvrementFeesGroupUsd => 'Frais en dollars';

  @override
  String get recouvrementFeesGroupCdf => 'Frais en francs';

  @override
  String recouvrementFeesGroupOther(String currency) {
    return 'Frais en $currency';
  }

  @override
  String get recouvrementAtLeastMixed =>
      'Indisponible : francs et dollars cochés ensemble';

  @override
  String get recouvrementClose => 'Fermer';

  @override
  String get recoveryDashboardTitle => 'Combien reste-t-il à percevoir ?';

  @override
  String recoveryDashboardSubtitle(String date) {
    return 'Situation au $date · chaque frais dans sa devise, francs et dollars jamais additionnés.';
  }

  @override
  String get recoveryDashboardSubtitleNoDate =>
      'Chaque frais dans sa devise, francs et dollars jamais additionnés.';

  @override
  String recoveryOfflineBanner(String date, String time) {
    return 'Hors ligne · chiffres du $date à $time. Les exports attendent le réseau.';
  }

  @override
  String get recoveryExportsAwaitNetwork => 'Les exports attendent le réseau.';

  @override
  String get recoveryEmptyTitle => 'Aucun frais configuré pour cette année';

  @override
  String get recoveryEmptyDescription =>
      'Le tableau de bord du recouvrement se calcule à partir des tarifs de l\'année et des élèves inscrits. Configurez les frais, puis inscrivez au moins un élève.';

  @override
  String get recoveryEmptyAction => 'Ouvrir la configuration';

  @override
  String recoveryScopeCycle(String cycle) {
    return 'Cycle $cycle';
  }

  @override
  String recoveryPerimeterFooter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '$count élève',
      zero: 'Aucun élève',
    );
    return '$_temp0 · tous les chiffres de la page portent sur ces frais';
  }

  @override
  String get recoveryExportReference => 'Recouvrement';

  @override
  String recoveryExportReferenceNumber(String number) {
    return 'Recouvrement · $number';
  }

  @override
  String recoveryStudentSheetUnavailable(String name) {
    return 'La fiche de $name n\'est pas encore sur cet appareil : synchronisez, puis réessayez.';
  }

  @override
  String get recoveryErrorNetworkTitle => 'Connexion impossible';

  @override
  String get recoveryErrorNetwork =>
      'Le tableau de bord du recouvrement se calcule sur le serveur. Vérifiez la connexion, puis réessayez.';

  @override
  String get recoveryErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get recoveryErrorUnauthorized =>
      'Votre session a expiré. Reconnectez-vous pour consulter le recouvrement.';

  @override
  String get recoveryErrorForbiddenTitle => 'Accès refusé';

  @override
  String get recoveryErrorForbidden =>
      'Votre compte n\'a pas le droit de consulter le recouvrement. Demandez l\'accès à l\'administrateur de votre école.';

  @override
  String get recoveryErrorForbiddenList =>
      'Votre compte peut lire les chiffres, mais pas la liste nominative des élèves. Demandez l\'accès à l\'administrateur de votre école.';

  @override
  String get recoveryErrorServerTitle => 'Erreur du serveur';

  @override
  String get recoveryErrorServer =>
      'Les chiffres du recouvrement n\'ont pas pu être calculés. Réessayez dans un instant ; si le problème persiste, contactez le support.';

  @override
  String recoveryErrorIncident(String code) {
    return 'Code incident : $code';
  }

  @override
  String get recoveryClassesTitle => 'Classes en tête et classes à relancer';

  @override
  String get recoveryClassesSubtitle =>
      'Sur un frais à la fois · touchez une classe pour voir ses élèves';

  @override
  String get recoveryClassesFeeField => 'Frais classé';

  @override
  String recoveryClassesFeeOption(String label, String symbol) {
    return '$label ($symbol)';
  }

  @override
  String get recoveryClassesTop => 'En tête';

  @override
  String get recoveryClassesBottom => 'À relancer en priorité';

  @override
  String recoveryClassesCounts(int settled, int billed, int noPayment) {
    return '$settled/$billed soldés · $noPayment sans paiement';
  }

  @override
  String recoveryClassesRate(int percent) {
    return '$percent %';
  }

  @override
  String get recoveryClassesRateNone => '—';

  @override
  String recoveryClassesOutstanding(String amount) {
    return 'reste $amount';
  }

  @override
  String get recoveryClassesSingle => 'Une seule classe dans le périmètre.';

  @override
  String get recoveryClassesNone => 'Aucune classe dans le périmètre.';

  @override
  String get recoveryClassesUnassignedHeading =>
      'Non affectés · hors classement';

  @override
  String recoveryClassesView(String name) {
    return 'Voir la classe $name';
  }

  @override
  String recoveryClassSheetEyebrow(String cycle, String fee) {
    return '$cycle · $fee';
  }

  @override
  String recoveryClassSheetSubtitle(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '$count élève',
      zero: 'Aucun élève',
    );
    return '$_temp0 · situation au $date';
  }

  @override
  String get recoveryClassSheetRate => 'Taux de recouvrement';

  @override
  String recoveryClassSheetDueOf(String amount) {
    return 'sur $amount attendus';
  }

  @override
  String get recoveryClassSheetOutstanding => 'Reste dû';

  @override
  String get recoveryClassSheetAll => 'Tous';

  @override
  String get recoveryClassSheetNoPayment => 'Rien payé';

  @override
  String get recoveryClassSheetPartial => 'Partiel';

  @override
  String get recoveryClassSheetSettled => 'Soldé';

  @override
  String get recoveryClassSheetFilterLabel => 'Filtrer les élèves';

  @override
  String recoveryClassSheetFilterA11y(String label, int count) {
    return '$label, $count élèves';
  }

  @override
  String get recoveryClassSheetEmpty => 'Aucun élève dans ce filtre.';

  @override
  String get recoveryClassSheetLoading => 'Chargement des élèves de la classe';

  @override
  String get recoveryClassSheetOpenControl => 'Ouvrir dans le contrôle';

  @override
  String recoveryClassSheetPaidOf(String paid, String due) {
    return 'payé $paid / $due';
  }

  @override
  String recoveryClassSheetViewStudent(String name) {
    return 'Voir la fiche de $name';
  }

  @override
  String get recoveryStudentsTitle => 'Où en est chaque élève ?';

  @override
  String get recoveryStudentsSubtitle =>
      'Choisissez la règle, puis l\'onglet : la liste et les exports suivent.';

  @override
  String recoveryStudentsFeesPill(String fees) {
    return 'Sur $fees';
  }

  @override
  String get recoveryStudentsRuleHeading => 'Est en ordre l\'élève qui…';

  @override
  String get recoveryStudentsRuleHint =>
      'un seul choix · s\'applique aussi aux exports et à la simulation';

  @override
  String get recoveryStudentsRuleSomePayment => 'a payé quelque chose';

  @override
  String get recoveryStudentsRuleFullySettled => 'a tout soldé';

  @override
  String get recoveryStudentsRuleAtLeast => 'a payé au moins';

  @override
  String get recoveryStudentsRuleExigibleSettled => 'a payé tout l\'échu';

  @override
  String get recoveryStudentsRuleAmountLabel => 'Montant minimum';

  @override
  String recoveryStudentsRuleInOrderCount(int count) {
    return '$count en ordre';
  }

  @override
  String get recoveryStudentsRuleEnterAmount => 'saisissez un montant';

  @override
  String get recoveryStudentsRuleContrarySomePayment =>
      'Donc pas en ordre : n\'a rien versé du tout.';

  @override
  String get recoveryStudentsRuleContraryFullySettled =>
      'Donc pas en ordre : n\'a rien payé ou a payé en partie.';

  @override
  String get recoveryStudentsRuleContraryExigibleSettled =>
      'Donc pas en ordre : une tranche échue reste impayée.';

  @override
  String recoveryStudentsRuleContraryAtLeast(String amount) {
    return 'Donc pas en ordre : a versé moins que le montant saisi ($amount).';
  }

  @override
  String get recoveryStudentsRuleContraryAtLeastEmpty =>
      'Donc pas en ordre : a versé moins que le montant saisi.';

  @override
  String get recoveryStudentsTabToChase => 'À relancer';

  @override
  String recoveryStudentsTabToChaseSub(String amount) {
    return 'reste dû $amount';
  }

  @override
  String get recoveryStudentsTabInOrder => 'En ordre';

  @override
  String recoveryStudentsTabInOrderSub(int percent) {
    return '$percent % de l\'effectif';
  }

  @override
  String get recoveryStudentsTabAll => 'Tous';

  @override
  String get recoveryStudentsTabAllSub => 'vert + rouge';

  @override
  String get recoveryStudentsVerbOkSomePayment => 'ont payé quelque chose';

  @override
  String get recoveryStudentsVerbKoSomePayment => 'n\'ont rien payé';

  @override
  String get recoveryStudentsVerbOkFullySettled => 'ont tout soldé';

  @override
  String get recoveryStudentsVerbKoFullySettled => 'n\'ont pas tout soldé';

  @override
  String get recoveryStudentsVerbOkExigibleSettled => 'ont payé tout l\'échu';

  @override
  String get recoveryStudentsVerbKoExigibleSettled => 'ont de l\'échu impayé';

  @override
  String recoveryStudentsVerbOkAtLeast(String amount) {
    return 'ont payé au moins $amount';
  }

  @override
  String recoveryStudentsVerbKoAtLeast(String amount) {
    return 'ont payé moins de $amount';
  }

  @override
  String recoveryStudentsHelpToChase(String verb) {
    return 'Ces élèves $verb : à relancer.';
  }

  @override
  String get recoveryStudentsTabPromised => 'Promis';

  @override
  String get recoveryStudentsTabPromisedSub => 'promesse en vigueur';

  @override
  String recoveryStudentsHelpPromised(String verb) {
    return 'Ces élèves $verb, mais ont promis de payer : le renvoi attend la date promise.';
  }

  @override
  String get recoveryStudentsEmptyPromised =>
      'Aucune promesse de paiement en vigueur.';

  @override
  String get recoveryStudentsMarkedFilter => 'Marqués à renvoyer seulement';

  @override
  String get recoveryStudentsMarked => 'À renvoyer';

  @override
  String get recoveryStudentsRemind => 'Relancer ces familles';

  @override
  String recoveryStudentsReminded(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count relances',
      one: '1 relance',
    );
    return 'Relancé le $date · $_temp0';
  }

  @override
  String recoveryStudentsMarkedOn(String date) {
    return 'À renvoyer · marqué le $date';
  }

  @override
  String recoveryStudentsMarkedOnBy(String date, String name) {
    return 'À renvoyer · marqué le $date par $name';
  }

  @override
  String get recoveryStudentsPromiseKept => 'Promesse tenue';

  @override
  String get recoveryEvolutionTitle => 'Évolution du taux de recouvrement';

  @override
  String get recoveryEvolutionByWeek =>
      'semaine par semaine, depuis le début de l\'année';

  @override
  String get recoveryEvolutionByMonth =>
      'mois par mois, depuis le début de l\'année';

  @override
  String get recoveryEvolutionEmpty =>
      'Rien d\'émis sur ces frais depuis le début de l\'année.';

  @override
  String recoveryEvolutionCurrent(
    String currency,
    int rate,
    String paid,
    String due,
  ) {
    return '$currency · $rate % recouvrés · $paid sur $due';
  }

  @override
  String recoveryEvolutionTooltip(
    String date,
    int rate,
    String paid,
    String due,
  ) {
    return 'Au $date : $rate %\n$paid sur $due';
  }

  @override
  String recoveryEvolutionNothingDue(String date) {
    return 'Au $date : rien d\'émis';
  }

  @override
  String recoveryEvolutionA11y(String currency) {
    return 'Courbe du taux de recouvrement en $currency';
  }

  @override
  String get recoveryPriorArrearsTitle => 'Arriérés des années précédentes';

  @override
  String get recoveryPriorArrearsSubtitle =>
      'à part : hors taux, règle et compteurs de l\'année';

  @override
  String recoveryPriorArrearsStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$_temp0';
  }

  @override
  String get recoveryClassOrderLabel => 'Ordre des classes';

  @override
  String get recoveryClassOrderRate => 'Par taux';

  @override
  String get recoveryClassOrderOutstanding => 'Par reste dû';

  @override
  String get recoveryYearLabel => 'Année';

  @override
  String recoveryYearCurrent(String name) {
    return '$name (en cours)';
  }

  @override
  String recoveryPastYearNote(String name) {
    return 'Année $name, close : tout y est échu. Établissement entier seulement, sans fiches d\'élèves ni relances.';
  }

  @override
  String recoveryStudentsHelpInOrder(String verb) {
    return 'Ces élèves $verb : rien à réclamer.';
  }

  @override
  String get recoveryStudentsHelpAllGreen => 'Vert';

  @override
  String get recoveryStudentsHelpAllRed => 'Rouge';

  @override
  String recoveryStudentsHelpAll(String okVerb, String koVerb) {
    return 'Vert : $okVerb · Rouge : $koVerb.';
  }

  @override
  String recoveryStudentsListCount(int count) {
    return '· $count';
  }

  @override
  String get recoveryStudentsSearch => 'Nom, matricule ou parent';

  @override
  String get recoveryStudentsColStudent => 'Élève';

  @override
  String get recoveryStudentsColClass => 'Classe';

  @override
  String get recoveryStudentsColPaid => 'Payé';

  @override
  String get recoveryStudentsColOutstanding => 'Reste';

  @override
  String get recoveryStudentsColSituation => 'Situation';

  @override
  String get recoveryStudentsColStudentClass => 'Élève · classe';

  @override
  String get recoveryStudentsColOutstandingPaid => 'Reste · payé';

  @override
  String get recoveryStudentsSituationNone => 'Rien payé';

  @override
  String get recoveryStudentsSituationPartial => 'Partiel';

  @override
  String get recoveryStudentsSituationSettled => 'Soldé';

  @override
  String get recoveryStudentsInOrder => 'En ordre';

  @override
  String get recoveryStudentsToChase => 'À relancer';

  @override
  String recoveryStudentsViewSheet(String name) {
    return 'Voir la fiche de $name';
  }

  @override
  String recoveryStudentsPaidUnder(String amount) {
    return 'payé $amount';
  }

  @override
  String recoveryStudentsExigibleUnder(String amount) {
    return 'dont $amount échu';
  }

  @override
  String get recoveryStudentsCardPaid => 'Payé';

  @override
  String get recoveryStudentsCardOutstanding => 'Reste';

  @override
  String get recoveryStudentsCardExigible => 'Échu';

  @override
  String recoveryStudentsRange(int from, int to, int total) {
    return '$from–$to sur $total élèves';
  }

  @override
  String get recoveryStudentsEmptyToChase =>
      'Tous les élèves sont en ordre selon cette règle.';

  @override
  String get recoveryStudentsEmptyInOrder =>
      'Aucun élève en ordre selon cette règle.';

  @override
  String get recoveryStudentsEmptyAll => 'Aucun élève.';

  @override
  String recoveryStudentsEmptySearch(String search) {
    return 'Aucun élève ne correspond à « $search ».';
  }

  @override
  String get recoveryStudentsLoading => 'Chargement des élèves…';

  @override
  String recoveryStudentsExportLead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exporter ces $count élèves',
      one: 'Exporter cet élève',
      zero: 'Aucun élève à exporter',
    );
    return '$_temp0';
  }

  @override
  String get recoveryStudentsExportRest =>
      ' — une section par classe, vert en ordre, rouge à relancer';

  @override
  String get recoveryStudentsExportEmpty =>
      'Aucun élève à exporter dans cet onglet.';

  @override
  String get recoveryStudentsExportAwaitList =>
      'Les exports attendent que la liste soit chargée.';

  @override
  String get recoveryFiguresA11yLabel => 'Chiffres de tête du recouvrement';

  @override
  String get recoveryFiguresExpected => 'Attendu';

  @override
  String recoveryFiguresExpectedSubline(String currency) {
    String _temp0 = intl.Intl.selectLogic(currency, {
      'USD': 'dollars',
      'CDF': 'francs',
      'other': '$currency',
    });
    return 'Frais dus en $_temp0';
  }

  @override
  String get recoveryFiguresExpectedMixedSubline =>
      'Francs et dollars, jamais additionnés';

  @override
  String get recoveryFiguresCollected => 'Perçu à ce jour';

  @override
  String recoveryFiguresSettledSubline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves ont tout soldé',
      one: '$count élève a tout soldé',
      zero: 'Aucun élève n\'a tout soldé',
    );
    return '$_temp0';
  }

  @override
  String get recoveryFiguresRemaining => 'Reste à percevoir';

  @override
  String recoveryFiguresRemainingSubline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auprès de $count élèves pas soldés',
      one: 'Auprès d\'$count élève pas soldé',
      zero: 'Tous les élèves ont soldé',
    );
    return '$_temp0';
  }

  @override
  String recoveryFiguresExigibleNote(String date, String amounts) {
    return 'Dont échu au $date : $amounts';
  }

  @override
  String recoveryFiguresRateRing(int rate) {
    return '$rate %';
  }

  @override
  String recoveryFiguresRateRingA11y(int rate) {
    return '$rate % de l\'attendu perçu';
  }

  @override
  String recoveryFiguresSituationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Situation des $count élèves',
      one: 'Situation de l\'élève',
      zero: 'Aucun élève',
    );
    return '$_temp0';
  }

  @override
  String get recoveryFiguresSituationNoPayment => 'N\'a rien payé';

  @override
  String get recoveryFiguresSituationPartial => 'Partiellement payé';

  @override
  String get recoveryFiguresSituationSettled => 'Tout soldé';

  @override
  String get recoveryFiguresSituationRowHint =>
      'Voir ces élèves dans le contrôle des frais';

  @override
  String recoveryFiguresSituationRowA11y(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '$count élève',
      zero: 'aucun élève',
    );
    return '$label : $_temp0';
  }

  @override
  String recoveryFiguresSituationBarA11y(int none, int partial, int settled) {
    return 'N\'a rien payé : $none · partiellement payé : $partial · tout soldé : $settled';
  }

  @override
  String get recoveryRatesTitle => 'Taux de recouvrement par frais';

  @override
  String get recoveryRatesSubtitleOne =>
      'Un seul frais retenu · chaque devise se lit séparément';

  @override
  String recoveryRatesSubtitleMany(int count) {
    return '$count frais retenus · chaque devise se lit séparément';
  }

  @override
  String recoveryRatesSubtitleAll(int count) {
    return 'Les $count frais · chaque devise se lit séparément';
  }

  @override
  String recoveryRatesCurrencyChip(String currency) {
    String _temp0 = intl.Intl.selectLogic(currency, {
      'USD': 'dollars',
      'CDF': 'francs',
      'other': '$currency',
    });
    return 'Frais en $_temp0';
  }

  @override
  String recoveryRatesGroupSummary(
    String collected,
    String expected,
    int rate,
  ) {
    return '$collected sur $expected · $rate % recouvrés';
  }

  @override
  String recoveryRatesGroupSummaryNoDue(String collected, String expected) {
    return '$collected sur $expected · —';
  }

  @override
  String recoveryRatesRowRateOf(int rate, String expected) {
    return '$rate % de $expected';
  }

  @override
  String recoveryRatesRowRemaining(String amount) {
    return 'reste $amount';
  }

  @override
  String recoveryRatesRowA11y(
    String label,
    String collected,
    String expected,
    int rate,
    String remaining,
  ) {
    return '$label : $collected perçus sur $expected, $rate %, reste $remaining';
  }

  @override
  String recoveryRatesRowNotBilledA11y(String label) {
    return '$label : facturé à aucun élève';
  }

  @override
  String get recoverySimulationTitle =>
      'Simulation : si on renvoyait les élèves pas en ordre';

  @override
  String get recoverySimulationSubtitle =>
      'Effectif actuel → effectif restant, classe par classe. Rien n\'est appliqué : c\'est un calcul d\'arbitrage.';

  @override
  String get recoverySimulationCriterionHeading =>
      'Critère (le même que ci-dessus)';

  @override
  String get recoverySimulationChange => 'Changer';

  @override
  String get recoverySimulationChangeA11y =>
      'Changer la règle « en ordre », plus haut dans la page';

  @override
  String get recoverySimulationCriterionNoPayment => 'N\'ont rien payé';

  @override
  String get recoverySimulationCriterionNotSettled => 'N\'ont pas tout soldé';

  @override
  String get recoverySimulationCriterionExigibleUnpaid =>
      'Ont de l\'échu impayé';

  @override
  String recoverySimulationCriterionBelow(String amount) {
    return 'Ont payé moins que $amount';
  }

  @override
  String get recoverySimulationTargetedNoPayment =>
      'Aucun versement sur les frais retenus';

  @override
  String get recoverySimulationTargetedNotSettled =>
      'Rien payé ou paiement partiel';

  @override
  String get recoverySimulationTargetedExigibleUnpaid =>
      'Une tranche échue reste impayée';

  @override
  String get recoverySimulationTargetedBelow => 'Sous un montant plancher';

  @override
  String recoverySimulationUnmanageableSlider(String percent) {
    return 'Effectif critique sous $percent de l\'effectif';
  }

  @override
  String recoverySimulationPercent(int percent) {
    return '$percent %';
  }

  @override
  String get recoverySimulationHeadcount => 'Effectif aujourd\'hui';

  @override
  String get recoverySimulationHeadcountSub => 'élèves inscrits';

  @override
  String get recoverySimulationTargeted => 'Élèves visés';

  @override
  String get recoverySimulationRemaining => 'Effectif restant';

  @override
  String recoverySimulationRemainingSub(int percent) {
    return '$percent % de l\'effectif conservé';
  }

  @override
  String get recoverySimulationUnmanageable => 'Classes à effectif critique';

  @override
  String get recoverySimulationUnmanageableNone => 'aucune sous le seuil';

  @override
  String recoverySimulationUnmanageableTwo(String first, String second) {
    return '$first, $second';
  }

  @override
  String recoverySimulationUnmanageableMore(String names) {
    return '$names…';
  }

  @override
  String get recoverySimulationColClass => 'Classe';

  @override
  String get recoverySimulationColHeadcount => 'Effectif';

  @override
  String get recoverySimulationColLeaving => 'À renvoyer';

  @override
  String get recoverySimulationColRemaining => 'Restants';

  @override
  String get recoverySimulationColKept => 'Effectif conservé';

  @override
  String get recoverySimulationColVerdict => 'Verdict';

  @override
  String recoverySimulationLeaving(int count) {
    return '−$count';
  }

  @override
  String get recoverySimulationCardHeadcount => 'Effectif';

  @override
  String get recoverySimulationCardLeaving => 'À renvoyer';

  @override
  String get recoverySimulationCardRemaining => 'Restants';

  @override
  String get recoveryVerdictUnmanageable => 'Critique';

  @override
  String get recoveryVerdictFragile => 'Fragile';

  @override
  String get recoveryVerdictTenable => 'Tenable';

  @override
  String recoverySimulationShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $count autres classes',
      one: 'Voir l\'autre classe',
      zero: 'Aucune autre classe',
    );
    return '$_temp0';
  }

  @override
  String recoverySimulationShowLess(int count) {
    return 'Ne garder que les $count classes les plus touchées';
  }

  @override
  String recoverySimulationOpenList(String classroom) {
    return 'Voir la liste nominative de $classroom';
  }

  @override
  String recoverySimulationRowA11y(
    String classroom,
    int headcount,
    int remaining,
    int percent,
  ) {
    return '$classroom : $headcount → $remaining élèves, $percent % de l\'effectif conservé';
  }

  @override
  String get recoverySimulationNoteLead =>
      'Touchez une classe pour ouvrir la liste nominative à signer.';

  @override
  String recoverySimulationNoteNothingLost(String amount) {
    return 'Ces élèves n\'ont rien versé : le renvoi ne ferait perdre aucune recette encaissée, mais il abandonne les $amount attendus d\'eux.';
  }

  @override
  String recoverySimulationNoteWithLoss(String lost, String missing) {
    return 'Le renvoi ferait aussi perdre $lost déjà encaissés auprès de ces familles, sans récupérer les $missing manquants.';
  }

  @override
  String recoveryAmountsAnd(String first, String second) {
    return '$first et $second';
  }

  @override
  String get recoverySimulationCallListPrint => 'Imprimer';

  @override
  String get recoverySimulationCallListSignature => 'Signature du parent';

  @override
  String get recoverySimulationCallListCollectorVisa => 'Visa du percepteur';

  @override
  String get recoverySimulationCallListDirectionVisa => 'Visa de la direction';

  @override
  String get recoveryInsightWorstFeeTitle => 'Le frais le plus en retard';

  @override
  String recoveryInsightWorstFeeBody(String fee, int percent, String amount) {
    return '$fee plafonne à $percent % de recouvrement : $amount manquent encore.';
  }

  @override
  String get recoveryInsightControl => 'Contrôler les élèves';

  @override
  String get recoveryInsightSpreadTitle => 'Écart entre classes';

  @override
  String recoveryInsightSpreadBody(
    String fee,
    int bestPercent,
    String bestClass,
    int worstPercent,
    String worstClass,
  ) {
    return 'Sur $fee, de $bestPercent % ($bestClass) à $worstPercent % ($worstClass) : l\'écart tient plus à la relance qu\'aux familles.';
  }

  @override
  String get recoveryInsightSimulationTitle => 'Ce que dit la simulation';

  @override
  String recoveryInsightSimulationUnmanageable(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '$count classe',
      zero: 'aucune classe',
    );
    return 'Le renvoi ferait passer $_temp0 sous $percent % de l\'effectif. Une relance échelonnée y coûte moins cher qu\'une classe vidée.';
  }

  @override
  String recoveryInsightSimulationTenable(
    int percent,
    int remaining,
    int headcount,
  ) {
    return 'Aucune classe ne descendrait sous $percent % : la mesure resterait tenable, avec $remaining élèves sur $headcount conservés.';
  }

  @override
  String feeControlExportTitle(String question) {
    return 'Contrôle des frais · $question';
  }

  @override
  String get feeControlExportReference => 'Contrôle des frais';

  @override
  String get feeControlNotifyAction => 'Notifier les parents';

  @override
  String get feeControlNotifyOfflineTooltip => 'La relance attend le réseau.';

  @override
  String get feeControlNotifyEyebrow => 'Relance';

  @override
  String feeControlNotifyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifier $count parents',
      one: 'Notifier $count parent',
      zero: 'Aucun parent à notifier',
    );
    return '$_temp0';
  }

  @override
  String get feeControlNotifyMessageLabel => 'Message';

  @override
  String feeControlNotifyCharacterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count caractères',
      one: '$count caractère',
      zero: '$count caractère',
    );
    return '$_temp0';
  }

  @override
  String feeControlNotifyMessage(String context, String date, String school) {
    return 'Cher parent, les frais $context ne sont pas soldés pour votre enfant. Merci de passer à la caisse de l\'école avant le $date. La direction de $school.';
  }

  @override
  String feeControlNotifyMessageNoSchool(String context, String date) {
    return 'Cher parent, les frais $context ne sont pas soldés pour votre enfant. Merci de passer à la caisse de l\'école avant le $date. La direction de l\'école.';
  }

  @override
  String get feeControlNotifyRecipients => 'Destinataires';

  @override
  String feeControlNotifyRecipientFor(String student) {
    return 'pour $student';
  }

  @override
  String get feeControlNotifyUnknownParent => 'Parent non renseigné';

  @override
  String feeControlNotifyWithoutPhone(int count) {
    return 'Sans téléphone connu ($count)';
  }

  @override
  String get feeControlNotifyWithoutPhoneNote =>
      'Aucun numéro n\'est connu sur cet appareil pour ces parents : la relance les nomme, il faudra les joindre autrement.';

  @override
  String get feeControlNotifyShareNote =>
      '« Envoyer » remet la relance au partage de l\'appareil : choisissez-y l\'application qui l\'envoie.';

  @override
  String get feeControlNotifySend => 'Envoyer';

  @override
  String get feeControlNotifySending => 'Envoi…';

  @override
  String get feeControlNotifyFailed =>
      'Le partage n\'a pas abouti. Votre message est conservé : réessayez.';

  @override
  String feeControlNotifySent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Relance envoyée à $count parents.',
      one: 'Relance envoyée à $count parent.',
      zero: 'Aucune relance envoyée.',
    );
    return '$_temp0';
  }

  @override
  String get feeControlNotifyPdfTitle => 'Relance des parents';

  @override
  String get feeControlNotifyPdfParent => 'Parent';

  @override
  String get feeControlNotifyPdfPhone => 'Téléphone';

  @override
  String get recouvrementAmountHintFrancs => '50 000';

  @override
  String get recouvrementAmountHintDollars => '120';

  @override
  String get recoveryExportEmpty => 'Aucun élève à exporter dans cette liste.';

  @override
  String classTimetablePickerSummary(String name, String cycle, String level) {
    return '$name · $cycle › $level';
  }

  @override
  String get classTimetableChange => 'Changer';

  @override
  String get classTimetableAbandonDraft => 'Abandonner le brouillon';

  @override
  String get classTimetablePrintIcon => 'Imprimer l\'emploi du temps';

  @override
  String classTimetableDraftTraceKept(String when) {
    return 'La version publiée reste en vigueur jusqu\'à la publication · modifié $when';
  }

  @override
  String classTimetableDraftTraceNew(String when) {
    return 'Jamais publié · modifié $when';
  }

  @override
  String get classTimetableWhenJustNow => 'à l\'instant';

  @override
  String classTimetableWhenToday(String time) {
    return 'aujourd\'hui · $time';
  }

  @override
  String classTimetableWhenYesterday(String time) {
    return 'hier · $time';
  }

  @override
  String classTimetableWhenOn(String date, String time) {
    return 'le $date · $time';
  }

  @override
  String get classTimetableGridMore => 'Suite';

  @override
  String get classTimetableGridMoreHint => 'Voir la suite de la semaine';

  @override
  String get classTimetableDayNoClass => 'Pas de cours';

  @override
  String get classTimetableViewSession => 'Voir la séance';

  @override
  String get classTimetableDistributionSubtitle => 'Heures placées / prévues';

  @override
  String get desktopUpdateEyebrow => 'Mise à jour';

  @override
  String desktopUpdateAvailableTitle(String version) {
    return 'La version $version est disponible';
  }

  @override
  String get desktopUpdateMandatoryTitle => 'Mise à jour obligatoire';

  @override
  String desktopUpdateMandatoryBody(String version) {
    return 'Cette version n\'est plus acceptée par le serveur. Installez la version $version pour continuer.';
  }

  @override
  String desktopUpdateAvailableBody(String size) {
    return 'Téléchargement de $size Mo. L\'application se fermera puis se relancera ; vos données restent sur ce poste.';
  }

  @override
  String get desktopUpdateNotesTitle => 'Nouveautés';

  @override
  String desktopUpdateNotesVersion(String version) {
    return 'Version $version';
  }

  @override
  String get desktopUpdateNoNotes => 'Aucune note pour cette version.';

  @override
  String get desktopUpdateLater => 'Plus tard';

  @override
  String get desktopUpdateNow => 'Mettre à jour';

  @override
  String get desktopUpdateQuit => 'Quitter';

  @override
  String get desktopUpdatePreparing => 'Envoi des opérations en attente…';

  @override
  String desktopUpdatePendingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count opérations ne sont pas encore envoyées. Elles seront conservées et envoyées après la mise à jour.',
      one:
          '1 opération n\'est pas encore envoyée. Elle sera conservée et envoyée après la mise à jour.',
    );
    return '$_temp0';
  }

  @override
  String get desktopUpdateContinue => 'Continuer';

  @override
  String get desktopUpdateCancel => 'Annuler';

  @override
  String desktopUpdateDownloading(int percent) {
    return 'Téléchargement… $percent %';
  }

  @override
  String get desktopUpdateInstalling =>
      'Installation en cours. L\'application va se fermer puis se relancer.';

  @override
  String get desktopUpdateErrorNetwork =>
      'Le téléchargement n\'a pas abouti. Vérifiez la connexion et réessayez.';

  @override
  String get desktopUpdateErrorIntegrity =>
      'Le fichier téléchargé n\'a pas passé le contrôle. Il a été effacé ; la version actuelle reste installée.';

  @override
  String get desktopUpdateErrorInstall =>
      'L\'installation n\'a pas pu se lancer. La version actuelle reste installée.';

  @override
  String get desktopUpdateErrorStorage =>
      'Le fichier n\'a pas pu être enregistré sur ce poste.';

  @override
  String get desktopUpdateErrorUnknown =>
      'La mise à jour a échoué. La version actuelle reste installée.';

  @override
  String get desktopUpdateRetry => 'Réessayer';

  @override
  String get desktopUpdateClose => 'Fermer';

  @override
  String desktopUpdateMenuEntry(String version) {
    return 'Mise à jour disponible ($version)';
  }

  @override
  String desktopUpdateJustUpdated(String version) {
    return 'Application mise à jour en version $version.';
  }

  @override
  String get desktopUpdatePendingUnknown =>
      'Les opérations en attente n\'ont pas pu être vérifiées. S\'il y en a, elles seront conservées et envoyées après la mise à jour.';

  @override
  String get desktopUpdateWaitingInstaller =>
      'L\'installateur est lancé. Il fermera l\'application puis la relancera ; Windows peut d\'abord demander l\'autorisation d\'un administrateur.';

  @override
  String get phoneCountryCD => 'RD Congo';

  @override
  String get phoneCountryCG => 'Congo-Brazzaville';

  @override
  String get phoneCountryAO => 'Angola';

  @override
  String get phoneCountryRW => 'Rwanda';

  @override
  String get phoneCountryUG => 'Ouganda';

  @override
  String get phoneCountryZM => 'Zambie';

  @override
  String get phoneCountryBE => 'Belgique';

  @override
  String get phoneCountryFR => 'France';

  @override
  String get phoneCountryOther => 'Autre pays';

  @override
  String get phoneCountryPickerTooltip => 'Choisir le pays';

  @override
  String phoneNumberIncomplete(int count) {
    return 'Numéro incomplet : $count chiffres attendus';
  }

  @override
  String get phoneNumberForeignInvalid =>
      'Numéro incomplet : de 8 à 15 chiffres, indicatif compris';

  @override
  String get longDateMonth1 => 'janvier';

  @override
  String get longDateMonth2 => 'février';

  @override
  String get longDateMonth3 => 'mars';

  @override
  String get longDateMonth4 => 'avril';

  @override
  String get longDateMonth5 => 'mai';

  @override
  String get longDateMonth6 => 'juin';

  @override
  String get longDateMonth7 => 'juillet';

  @override
  String get longDateMonth8 => 'août';

  @override
  String get longDateMonth9 => 'septembre';

  @override
  String get longDateMonth10 => 'octobre';

  @override
  String get longDateMonth11 => 'novembre';

  @override
  String get longDateMonth12 => 'décembre';

  @override
  String longDatePattern(String day, String month, String year) {
    return '$day $month $year';
  }

  @override
  String get longDateFirstDay => '1er';

  @override
  String get studentFirstNameOptional => 'Prénom (facultatif)';

  @override
  String get optionalStepLead => 'Étape facultative.';

  @override
  String get optionalStepTail =>
      'Vous pouvez continuer sans la remplir : le dossier sera enregistré au statut « Inscrit — à compléter » et l\'élève facturé normalement.';

  @override
  String get optionalStepAddress => 'L\'adresse peut être complétée plus tard.';

  @override
  String get optionalStepPreviousYear =>
      'Les informations de l\'année précédente peuvent être complétées plus tard.';

  @override
  String get optionalStepGuardians =>
      'Sans tuteur, aucun numéro n\'est enregistré : pas de relance ni d\'accès au portail parent tant que le dossier n\'est pas complété.';

  @override
  String get optionalStepAttachments =>
      'Ajoutez l\'acte de naissance et les bulletins si la famille les a apportés.';

  @override
  String get enrollmentFinalConfirm => 'Confirmer l\'inscription';

  @override
  String get enrollmentFinalSaveChanges => 'Enregistrer les modifications';

  @override
  String get enrollmentFinalConfirmReenrollment => 'Confirmer la réinscription';

  @override
  String get dossierIncompleteStatus => 'Inscrit — à compléter';

  @override
  String get dossierIncompleteShort => 'À compléter';

  @override
  String dossierMissingSentence(String gaps) {
    return 'Il manque : $gaps. L\'élève est facturé normalement.';
  }

  @override
  String dossierMissingList(String gaps) {
    return 'Il manque : $gaps';
  }

  @override
  String get dossierNoGuardianWarning =>
      'Sans tuteur, aucun numéro : ni relance des paiements, ni portail parent.';

  @override
  String get dossierPrintedSheetInvites =>
      'La fiche imprimée invitera le parent à compléter le dossier.';

  @override
  String get dossierGapFirstName => 'Prénom de l\'élève';

  @override
  String get dossierGapBirthDate => 'Date de naissance de l\'élève';

  @override
  String get dossierGapBirthPlace => 'Lieu de naissance de l\'élève';

  @override
  String get dossierGapNationality => 'Nationalité de l\'élève';

  @override
  String get dossierGapAddress => 'Adresse';

  @override
  String get dossierGapPreviousYear => 'Année précédente';

  @override
  String get dossierGapGuardian => 'Tuteur';

  @override
  String get summaryToCompleteNotProvided => 'À compléter — non renseignée';

  @override
  String get summaryToCompleteNoGuardian =>
      'À compléter — aucun tuteur renseigné';

  @override
  String get listColumnClassroom => 'Classe';

  @override
  String get listColumnEnrolledOn => 'Inscrit le';

  @override
  String get listStatusEnrolled => 'Inscrit';

  @override
  String get arrearsUpToDate => 'À jour';

  @override
  String arrearsAmount(String amount) {
    return 'Arriéré $amount';
  }

  @override
  String arrearsFilterLabel(String year) {
    return 'Arriérés $year';
  }

  @override
  String get arrearsFilterLabelNoYear => 'Arriérés de l\'année précédente';

  @override
  String get arrearsFilterAll => 'Tous';

  @override
  String get arrearsFilterWith => 'Avec arriérés';

  @override
  String get arrearsFilterUpToDate => 'À jour';

  @override
  String get arrearsFilterHint =>
      '« Avec arriérés » seul affiche toute la liste des élèves à relancer.';

  @override
  String get adjournedPending => 'Ajourné · en attente';

  @override
  String get previousArrearsTitle => 'Reste dû — année précédente';

  @override
  String get previousArrearsTotal => 'Total des arriérés';

  @override
  String get previousArrearsGrandTotal =>
      'Total à régler (arriérés + nouvelle année)';

  @override
  String get previousArrearsNotBlocking =>
      'Les arriérés ne bloquent pas la réinscription : ils restent dus et apparaissent dans les relances.';

  @override
  String classReenrollAdmitted(String level, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count admis à réinscrire',
      one: '1 admis à réinscrire',
    );
    return '$level : $_temp0 en $target';
  }

  @override
  String classReenrollAdmittedNoLevel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves admis à réinscrire',
      one: '1 élève admis à réinscrire',
    );
    return '$_temp0';
  }

  @override
  String classReenrollAdjournedExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ajournés exclus (seconde session)',
      one: '1 ajourné exclu (seconde session)',
    );
    return '$_temp0';
  }

  @override
  String classReenrollAlreadyDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déjà réinscrits',
      one: '1 déjà réinscrit',
    );
    return '$_temp0';
  }

  @override
  String classReenrollAction(int count) {
    return 'Réinscrire la classe ($count)';
  }

  @override
  String get classReenrollDone => 'Classe réinscrite';

  @override
  String get classReenrollDialogEyebrow => 'Réinscription par classe';

  @override
  String classReenrollDialogTitle(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Réinscrire $count élèves',
      one: 'Réinscrire 1 élève',
    );
    return '$_temp0$target';
  }

  @override
  String classReenrollDialogTargetSuffix(String target) {
    return ' en $target';
  }

  @override
  String classReenrollDialogExcluded(String names) {
    return 'Exclus : $names — ajourné(s), à réinscrire un par un après la seconde session.';
  }

  @override
  String get classReenrollDialogRules =>
      'Dossiers repris tels quels (identité, adresse, tuteurs, matricule). Frais facturés selon le barème du niveau visé ; réductions à ressélectionner. Les arriérés restent dus, sans bloquer.';

  @override
  String classReenrollConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Réinscrire $count élèves',
      one: 'Réinscrire 1 élève',
    );
    return '$_temp0';
  }

  @override
  String classReenrollQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves réinscrits',
      one: '1 élève réinscrit',
    );
    return '$_temp0';
  }

  @override
  String get classReenrollFailed =>
      'La réinscription de la classe n\'a pas pu être enregistrée. Réessayez.';

  @override
  String get cancel_reenroll => 'Annuler';

  @override
  String get reenrollBatchPending => 'Réinscription en attente d\'envoi';

  @override
  String reenrollBatchDone(String year) {
    return 'Réinscrit $year';
  }

  @override
  String get reenrollBatchRejected => 'Réinscription refusée';

  @override
  String get adjournedManageAction => 'Gérer les ajournés';

  @override
  String get adjournedManageTitle => 'Élèves ajournés';

  @override
  String get adjournedManageMessage =>
      'Un élève ajourné attend sa seconde session : il n\'entre pas dans la réinscription de la classe et se réinscrit seul, après le résultat.';

  @override
  String get adjournedManageSave => 'Enregistrer';

  @override
  String get adjournedManageNoLink =>
      'Lien vers l\'inscription de l\'an dernier indisponible : synchronisez l\'appareil.';

  @override
  String get adjournedManageSaved => 'Ajournés enregistrés.';

  @override
  String get dirTypeNew => 'Nouvel élève';

  @override
  String get dirTypeFormer => 'Ancien élève';

  @override
  String get dirPrevious => 'Page précédente';

  @override
  String get dirNext => 'Page suivante';

  @override
  String get dirExportPdf => 'PDF';

  @override
  String get dirExportExcel => 'Excel';

  @override
  String get guardianPhonesTitle => 'Téléphones';

  @override
  String guardianPhonesCount(int count) {
    return '$count sur 3';
  }

  @override
  String get guardianPhonePrimaryHint =>
      'Principal · relances et portail parent';

  @override
  String get guardianPhonePrimaryBadge => 'Principal';

  @override
  String get guardianPhoneAdd => 'Ajouter un numéro';

  @override
  String get guardianPhoneMakePrimary => 'Rendre principal';

  @override
  String get guardianPhoneRemove => 'Retirer';

  @override
  String get guardianPhoneOneParentRule =>
      'Un numéro n\'appartient qu\'à un seul parent : celui d\'un parent existant ne peut pas être ajouté à un autre.';

  @override
  String guardianPhoneOwnedInline(String parent) {
    return 'Déjà attribué à $parent : ne peut pas être ajouté ici.';
  }

  @override
  String get guardianPhoneOwnedTitle =>
      'Numéro déjà attribué à un autre parent';

  @override
  String guardianPhoneOwnedBody(String phone, String parent) {
    return 'Le numéro $phone appartient déjà à $parent : il ne peut pas être ajouté à ce tuteur. Retirez-le ou saisissez un autre numéro.';
  }

  @override
  String get guardianPhoneRemoveThis => 'Retirer ce numéro';

  @override
  String get guardianLinkSameParent =>
      'C\'est le même parent : rattacher sa fiche';

  @override
  String get guardianPhoneSharedInDossier =>
      'Déjà saisi sur un autre tuteur de cet élève.';

  @override
  String get guardianHomonymTitle => 'Un parent du même nom existe déjà';

  @override
  String guardianHomonymBody(String parent, String phones) {
    return '$parent · $phones. S\'il s\'agit de la même personne, rattachez sa fiche pour éviter un doublon.';
  }

  @override
  String get guardianHomonymLink => 'Rattacher sa fiche';

  @override
  String get guardianHomonymDismiss => 'Ce n\'est pas la même personne';

  @override
  String get guardianAlreadyInDossier =>
      'Ce parent est déjà tuteur de cet élève.';

  @override
  String get guardianFooterLinkExisting => 'Rattacher un parent existant';

  @override
  String get guardianNewAction => 'Saisir un nouveau tuteur';

  @override
  String get guardianLinkFooterHint =>
      'Un parent déjà connu de l\'école se rattache : ses coordonnées restent uniques et partagées entre ses enfants.';

  @override
  String get dossierReviewBadge => 'À vérifier';

  @override
  String dossierReviewPhoneOwned(String phone, String parent) {
    return 'Le numéro $phone n\'a pas été enregistré : il appartient déjà à $parent.';
  }

  @override
  String get dossierReviewUnknownOwner => 'un autre parent';

  @override
  String returnDeactivatedLine(String date, String classroom) {
    return 'Déjà élève de l\'école, désactivé le $date$classroom. Pour ne pas créer un deuxième élève, ouvrez son dossier et réactivez-le : matricule, historique, notes et paiements sont conservés.';
  }

  @override
  String returnDeactivatedClassroom(String classroom) {
    return ' · $classroom';
  }

  @override
  String get returnOpenRecord => 'Ouvrir son dossier';

  @override
  String get returnFormerStudentLine =>
      'Élève de l\'an dernier, pas encore réinscrit : il revient par la réinscription, qui garde son matricule et son historique.';

  @override
  String get returnOpenReenrollment => 'Le réinscrire';

  @override
  String get remapTitle => 'Cet élève existe déjà au serveur';

  @override
  String remapBody(String matricule) {
    return 'Le dossier a été refusé : le serveur reconnaît un élève existant$matricule. Rattachez ce dossier à cet élève : frais et paiements enregistrés sur la tablette le suivent, puis le dossier repart.';
  }

  @override
  String remapMatricule(String number) {
    return ' (matricule $number)';
  }

  @override
  String get remapAction => 'Rattacher à cet élève';

  @override
  String get remapDone => 'Dossier rattaché : il repart vers le serveur.';

  @override
  String get remapAlreadyEnrolled =>
      'Cet élève a déjà son dossier de l\'année sur la tablette : ouvrez-le et réactivez-le s\'il est désactivé.';

  @override
  String get remapFailed =>
      'Le rattachement n\'a pas pu être enregistré. Réessayez.';

  @override
  String get attachmentsStepTitle => 'Pièces';

  @override
  String get attachmentsStepCardTitle => 'Pièces jointes';

  @override
  String get attachmentsStepSubtitle =>
      'Acte de naissance, bulletins et autres pièces du dossier';

  @override
  String get attachmentsKindBirth => 'Acte de naissance';

  @override
  String get attachmentsKindReports => 'Bulletins';

  @override
  String get attachmentsKindOther => 'Autre pièce';

  @override
  String get attachmentsNoFile => 'Aucun fichier';

  @override
  String attachmentsFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String get attachmentsTakePhoto => 'Photographier';

  @override
  String get attachmentsPickFile => 'Choisir un fichier (PDF ou image)';

  @override
  String attachmentsAddedOn(String size, String date) {
    return '$size · ajouté le $date';
  }

  @override
  String get attachmentsRemove => 'Retirer';

  @override
  String get attachmentsPending => 'En attente d\'envoi';

  @override
  String get attachmentsRefused => 'Refusée';

  @override
  String get attachmentsRefusedFormat =>
      'Format refusé : seuls les PDF, JPEG et PNG sont acceptés.';

  @override
  String get attachmentsRefusedQuota =>
      'Plafond atteint : 10 Mo de pièces par élève et par année. Retirez une pièce.';

  @override
  String get attachmentsRefusedOther =>
      'Le serveur a refusé cette pièce. Retirez-la et ajoutez-la de nouveau.';

  @override
  String get attachmentsAddFailed => 'Ce fichier n\'a pas pu être ajouté.';

  @override
  String attachmentsCaptureTitle(String kind) {
    return '$kind — ajouter une pièce';
  }

  @override
  String get attachmentsTabletHint =>
      'Sur tablette, « Photographier » ouvre l\'appareil photo ; « Choisir un fichier » ouvre les fichiers déjà enregistrés.';

  @override
  String get attachmentsNotProvided => 'Non fournie';

  @override
  String get attachmentsPdf => 'PDF';

  @override
  String optionalFieldLabel(String label) {
    return '$label (facultatif)';
  }

  @override
  String get addressUnknownFeminine => 'Inconnue';

  @override
  String get addressUnknownMasculine => 'Inconnu';

  @override
  String get wizardExitEyebrow => 'Dossier en cours';

  @override
  String get wizardExitKeptMessage =>
      'Les étapes déjà enregistrées restent en brouillon ; seules les modifications non enregistrées de l\'étape actuelle seront perdues.';

  @override
  String wizardExitFindHint(String status) {
    return 'Pour reprendre ce dossier : Inscriptions › Première inscription, filtrez sur le statut « $status ».';
  }

  @override
  String get attachmentsReportCardsTitle => 'Bulletins des classes précédentes';

  @override
  String attachmentsReportCardsHint(int max) {
    return 'Jusqu\'à $max fichiers par classe.';
  }

  @override
  String attachmentsReportCardOf(String level) {
    return 'Bulletin · $level';
  }

  @override
  String get attachmentsReportCardsNone =>
      'Aucune classe précédente dans ce cycle : pas de bulletin à demander.';

  @override
  String get attachmentsReportCardsOther => 'Autres bulletins';

  @override
  String get attachmentsAlreadyOnFile => 'Déjà au dossier';

  @override
  String attachmentsFileCountOf(int count, int max) {
    return '$count sur $max';
  }

  @override
  String get attachmentsRefusedLevelQuota =>
      'Plafond atteint : 10 Mo de bulletins pour cette classe. Retirez un bulletin.';

  @override
  String get attachmentsRefusedPerLevel =>
      'Cette classe a déjà 5 bulletins. Retirez-en un.';

  @override
  String get attachmentsRefusedLevel =>
      'La classe de ce bulletin n\'est pas reconnue. Retirez-le et ajoutez-le de nouveau.';

  @override
  String paginationGoToPage(int page) {
    return 'Aller à la page $page';
  }

  @override
  String paginationCurrentPage(int page) {
    return 'Page $page, page actuelle';
  }

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportExcel => 'Excel';

  @override
  String get exportOpenPdf => 'Télécharger le PDF';

  @override
  String get exportOpenExcel => 'Télécharger le fichier Excel';

  @override
  String studentFileEyebrow(String year) {
    return 'Dossier de l\'élève · $year';
  }

  @override
  String get studentFileCurrentYear => 'Année en cours';

  @override
  String get studentFileClassToDefine => 'Classe à définir';

  @override
  String get studentFilePhotoLabel => 'Photo d\'identité';

  @override
  String get studentFilePhotoAdd => 'Ajouter une photo';

  @override
  String get studentFilePhotoChange => 'Modifier la photo';

  @override
  String get studentFileBandStatus => 'Statut';

  @override
  String get studentFileStatusConfirmed => 'Inscription confirmée';

  @override
  String get studentFileStatusToComplete => 'Inscrit — à compléter';

  @override
  String studentFileStatusSuspended(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Désactivé le $dateString';
  }

  @override
  String get studentFileBandStudent => 'Élève';

  @override
  String get studentFileBandAge => 'Âge';

  @override
  String studentFileAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String get studentFileBandGuardian => 'Tuteur principal';

  @override
  String get studentFileBandGuardianNone => 'Aucun';

  @override
  String studentFileBandArrears(String year) {
    return 'Reste dû $year';
  }

  @override
  String get studentFileBandArrearsNoYear => 'Reste dû';

  @override
  String get studentFileGapsTitle => 'Dossier à compléter';

  @override
  String studentFileGapsSentence(String gaps) {
    return ' — il manque : $gaps. L\'élève est facturé normalement.';
  }

  @override
  String get studentFileGapsNoGuardian =>
      'Sans tuteur, ni relance ni portail parent.';

  @override
  String studentFileCompleteGap(String gap) {
    return 'Compléter : $gap';
  }

  @override
  String get studentFileToComplete => 'À compléter';

  @override
  String get studentFileSectionIdentity => 'Identité de l\'élève';

  @override
  String get studentFileSectionAddress => 'Adresse';

  @override
  String get studentFileSectionSchooling => 'Scolarité';

  @override
  String get studentFileSectionGuardians => 'Parents / tuteurs';

  @override
  String studentFileSectionGuardiansCount(int count) {
    return 'Parents / tuteurs ($count)';
  }

  @override
  String get studentFileSectionAttachments => 'Pièces jointes';

  @override
  String get studentFileSectionFees => 'Frais scolaires';

  @override
  String get studentFileSectionHasGap => 'Section à compléter';

  @override
  String get studentFileEdit => 'Modifier';

  @override
  String studentFileEditSection(String section) {
    return 'Modifier : $section';
  }

  @override
  String get studentFileEditPreviousYear => 'Modifier l\'année précédente';

  @override
  String get studentFileAdd => 'Ajouter';

  @override
  String get studentFileEditAll => 'Modifier le dossier';

  @override
  String get studentFileClose => 'Fermer';

  @override
  String get studentFileBackToFile => 'Retour au dossier';

  @override
  String get studentFileAddressComplement => 'Complément';

  @override
  String studentFilePreviousYear(String year) {
    return 'Année précédente · $year';
  }

  @override
  String get studentFilePreviousYearNoYear => 'Année précédente';

  @override
  String studentFileTargetClass(String year) {
    return 'Classe demandée · $year';
  }

  @override
  String get studentFileAverage => 'Moyenne obtenue';

  @override
  String get studentFileRank => 'Classement';

  @override
  String get studentFileNoGuardian =>
      'Aucun tuteur renseigné — sans numéro, ni relance des paiements ni portail parent.';

  @override
  String get studentFileAddGuardian => 'Ajouter un tuteur';

  @override
  String get studentFileGuardianPrincipal => 'Principal';

  @override
  String get studentFileColRelation => 'Lien';

  @override
  String get studentFileColName => 'Nom complet';

  @override
  String get studentFileColPhone => 'Téléphone';

  @override
  String get studentFileColEmail => 'E-mail';

  @override
  String studentFileCallNumber(String phone) {
    return 'Appeler le $phone';
  }

  @override
  String get studentFileNotProvided => 'non fournie';

  @override
  String get studentFileFeesColLabel => 'Désignation';

  @override
  String get studentFileFeesColAmount => 'Montant';

  @override
  String get studentFileFeesTotal => 'Total annuel';

  @override
  String get studentFileFeesUnavailable => 'Barème non disponible';

  @override
  String studentFileFeesArrears(String year, String amount) {
    return 'Reste dû sur l\'année $year : $amount — n\'empêche pas la réinscription.';
  }

  @override
  String studentFileFeesArrearsNoYear(String amount) {
    return 'Reste dû de l\'année précédente : $amount — n\'empêche pas la réinscription.';
  }

  @override
  String get studentFileFeesNote =>
      'Les frais suivent le barème du niveau ; paiements et reçus sont dans le compte de l\'élève.';

  @override
  String studentFileLongDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String studentFileAttachmentOpen(String name) {
    return 'Ouvrir $name';
  }

  @override
  String get studentFileAttachmentUnavailable =>
      'La pièce n\'est pas sur cet appareil ; elle s\'ouvrira une fois téléchargée.';

  @override
  String get studentFileAttachmentNotViewable =>
      'Ce type de pièce ne peut pas être affiché.';

  @override
  String get chargeTimelinessLate => 'En retard';

  @override
  String get chargeTimelinessUpcoming => 'À venir';

  @override
  String get chargeTimelinessPaid => 'Payé';

  @override
  String chargeDueOn(String date) {
    return 'Échéance : $date';
  }

  @override
  String get facturationDetailHeaderKpiExigible => 'Exigible aujourd\'hui';

  @override
  String get facturationDetailExigibleNone => 'Rien d\'exigible';

  @override
  String get facturationDetailExigibleSettledMeanwhile =>
      'Plus rien d\'exigible : les échéances ont été réglées entre-temps.';

  @override
  String get facturationDetailSettleExigibleAction => 'Régler l\'exigible';

  @override
  String paymentCorrectionCashEffectCancel(String amount) {
    return 'Sortie de caisse aujourd\'hui : $amount, dans la caisse de chaque devise.';
  }

  @override
  String get paymentCorrectionCashEffectNotCash =>
      'Versement hors espèces : rien ne bouge dans la caisse.';

  @override
  String paymentCorrectionCashEffectEntryUndone(String amount, String day) {
    return 'L\'entrée de $amount du $day est retirée de la caisse aujourd\'hui.';
  }

  @override
  String paymentCorrectionCashEffectDayClosed(String amount, String day) {
    return 'Rien ne bouge pour $amount : la journée du $day est déjà close.';
  }

  @override
  String paymentCorrectionCashEffectNoCashDay(String amount) {
    return 'Rien ne bouge pour $amount : il n\'est entré dans aucune journée de caisse.';
  }

  @override
  String get facturationPaymentPossibleDuplicate =>
      'Doublon possible : même montant encaissé à moins de 30 min sur une autre tablette. Annulez l\'un des deux avec le motif « Double saisie ».';

  @override
  String get paymentCorrectionCashEffectReplace =>
      'La caisse d\'aujourd\'hui enregistre la sortie de l\'ancien versement et l\'entrée du nouveau.';

  @override
  String get ticketOriginalMention => 'Original';

  @override
  String get ticketDuplicateMention => 'Duplicata';

  @override
  String get ticketExigibleLabel => 'Exigible restant';

  @override
  String get ticketExigibleNoneLabel => 'Échéances à jour';

  @override
  String get ticketChangeGivenLabel => 'Rendu de monnaie';

  @override
  String get ticketMethodLabel => 'Moyen :';

  @override
  String get ticketMobileMoneyMethod => 'Mobile money';

  @override
  String get ticketOperatorLabel => 'Opérateur :';

  @override
  String get ticketOperatorReferenceLabel => 'Réf. opération :';

  @override
  String ticketAllocationsInLabel(String currency) {
    return 'Répartition · $currency';
  }

  @override
  String get tabletEnrollmentTitle => 'Carnet de reçus';

  @override
  String get tabletEnrollmentNotYet =>
      'Cette tablette n\'est pas encore enregistrée pour le carnet de reçus : ses tickets gardent un numéro provisoire.';

  @override
  String tabletEnrollmentRevoked(String code, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Le serveur ne reconnaît plus cette tablette (caisse $code, constaté le $dateString) : ses tickets n\'ont plus de numéro du carnet ni de QR signé. La direction peut la réenregistrer ; elle recevra un nouveau code de caisse.';
  }

  @override
  String tabletEnrollmentDone(String code, String label) {
    return 'Tablette enregistrée : caisse $code « $label ».';
  }

  @override
  String get tabletEnrollmentLabel => 'Nom de la caisse';

  @override
  String get tabletEnrollmentLabelHint => 'Caisse du hall';

  @override
  String get tabletEnrollmentAction => 'Enregistrer cette tablette';

  @override
  String get tabletEnrollmentReenrollAction => 'Réenregistrer cette tablette';

  @override
  String get tabletEnrollmentRefusedIdConflict =>
      'Cette tablette est déjà enregistrée avec une autre clé. Réenregistrez-la : elle recevra un nouveau code de caisse.';

  @override
  String get tabletEnrollmentRefusedKeyTaken =>
      'Cette clé appartient déjà à une autre tablette.';

  @override
  String get tabletEnrollmentRefusedInvalidKey =>
      'Le serveur a refusé la clé de la tablette.';

  @override
  String get tabletEnrollmentOffline =>
      'Connexion requise pour enregistrer la tablette.';

  @override
  String get tabletEnrollmentFailed =>
      'Enregistrement impossible pour le moment. Réessayez.';

  @override
  String get schoolTabletsTitle => 'Tablettes de l\'école';

  @override
  String get schoolTabletsHint =>
      'Chaque tablette a son code de caisse, imprimé dans les numéros de ses reçus. Révoquez une tablette perdue, volée ou remplacée : elle ne reçoit plus de numéros, et ses QR signés ensuite ne sont plus reconnus.';

  @override
  String get schoolTabletsLoading => 'Chargement des tablettes de l\'école';

  @override
  String get schoolTabletsEmpty => 'Aucune tablette enregistrée';

  @override
  String get schoolTabletsEmptyHint =>
      'Enregistrez cette tablette ci-dessus : elle apparaîtra ici avec son code de caisse.';

  @override
  String get schoolTabletsErrorNetwork =>
      'La liste des tablettes se lit en ligne. Vérifiez la connexion, puis réessayez.';

  @override
  String get schoolTabletsErrorForbidden =>
      'Seule la direction gère les tablettes de l\'école. Si c\'est une erreur, contactez l\'administrateur.';

  @override
  String schoolTabletName(String code, String label) {
    return '$code · $label';
  }

  @override
  String get schoolTabletThisOne => 'Cette tablette';

  @override
  String get schoolTabletActive => 'En service';

  @override
  String get schoolTabletRevokedBadge => 'Révoquée';

  @override
  String schoolTabletEnrolledOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Enregistrée le $dateString';
  }

  @override
  String schoolTabletRevokedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Révoquée le $dateString';
  }

  @override
  String get schoolTabletRevokeAction => 'Révoquer';

  @override
  String schoolTabletRevokeTitle(String code, String label) {
    return 'Révoquer la caisse $code « $label » ?';
  }

  @override
  String get schoolTabletRevokeEffect =>
      'La tablette ne recevra plus de numéros du carnet ; ses numéros restants sont déclarés non utilisés. Un QR qu\'elle signerait après la révocation sera jugé non authentique. Son code de caisse n\'est jamais réattribué. C\'est définitif : pour la remettre en service, il faudra la réenregistrer, sous un nouveau code.';

  @override
  String get schoolTabletRevokeOwnWarning =>
      'C\'est la tablette que vous tenez : ses prochains tickets n\'auront plus de numéro du carnet ni de QR signé.';

  @override
  String get schoolTabletRevokeReason => 'Motif';

  @override
  String get schoolTabletRevokeReasonHint => 'Tablette perdue';

  @override
  String get schoolTabletRevokeCancel => 'Annuler';

  @override
  String get schoolTabletRevokeFailed =>
      'Révocation impossible pour le moment. Vérifiez la connexion, puis réessayez.';

  @override
  String schoolTabletRevoked(String code, String label) {
    return 'Caisse $code « $label » révoquée.';
  }

  @override
  String get paymentAnomalyBookNumberTitle => 'Numéro du carnet refusé';

  @override
  String paymentAnomalyBookNumberDetail(String sent, String sealed) {
    return 'Le ticket porte $sent, le reçu est scellé sous $sealed';
  }

  @override
  String paymentAnomalyBookNumberPending(String sent) {
    return 'Le ticket porte $sent, le reçu prendra un numéro du serveur';
  }

  @override
  String get paymentAnomalyBookReasonOutOfRange =>
      'numéro hors des plages de la tablette';

  @override
  String get paymentAnomalyBookReasonAlreadyUsed => 'numéro déjà servi';

  @override
  String get paymentAnomalyBookReasonVoided =>
      'numéro déclaré non utilisé (tablette révoquée ?)';

  @override
  String get paymentAnomalyBookReasonOtherDevice =>
      'numéro d\'une autre tablette';

  @override
  String get paymentAnomalyBookReasonOther => 'numéro refusé';

  @override
  String get feesEyebrow => 'FINANCES';

  @override
  String get feesTitle => 'Tableau de bord';

  @override
  String feesSubtitle(String year) {
    return 'Année scolaire $year · frais scolaires perçus, en dollars et en francs';
  }

  @override
  String get feesSubtitleNoYear =>
      'Frais scolaires perçus, en dollars et en francs';

  @override
  String get feesLoading => 'Chargement des frais perçus…';

  @override
  String get feesCurrencyUsd => 'dollars';

  @override
  String get feesCurrencyCdf => 'francs';

  @override
  String get feesPeriodA11y => 'Période affichée';

  @override
  String get feesPeriodDay => 'Aujourd\'hui';

  @override
  String get feesPeriodWeek => 'Cette semaine';

  @override
  String get feesPeriodMonth => 'Ce mois';

  @override
  String get feesPeriodYear => 'Année scolaire';

  @override
  String get feesPeriodCustom => 'Période';

  @override
  String get feesPeriodFrom => 'Du';

  @override
  String get feesPeriodTo => 'Au';

  @override
  String feesPeriodRange(String from, String to) {
    return 'du $from au $to';
  }

  @override
  String feesComparedTo(String period) {
    return 'comparé à $period';
  }

  @override
  String feesWeekOf(String day) {
    return 'semaine du $day';
  }

  @override
  String get feesKpiBandA11y => 'Frais perçus par devise, et reçus émis';

  @override
  String feesKpiCollected(String currency) {
    return '$currency · frais perçus';
  }

  @override
  String feesKpiReceiptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reçus',
      one: '1 reçu',
      zero: 'Aucun reçu',
    );
    return '$_temp0';
  }

  @override
  String feesKpiPrevious(String period, String amount) {
    return '$period : $amount';
  }

  @override
  String get feesKpiReceipts => 'Reçus émis';

  @override
  String get feesKpiReceiptsSubline => 'toutes devises';

  @override
  String get feesKpiReceiptsMixed =>
      'toutes devises · un paiement en \$ et en FC compte une fois';

  @override
  String get feesTrendNotStarted => 'La période n\'a pas encore commencé';

  @override
  String get feesTrendBeforeSchoolYear => 'pas de comparaison avant la rentrée';

  @override
  String feesDailyTitle(String currency) {
    return 'Frais perçus jour par jour · $currency';
  }

  @override
  String get feesDailyLastSevenDays =>
      '7 derniers jours — aujourd\'hui en relief';

  @override
  String feesDailyA11y(String currency) {
    return 'Courbe des frais perçus en $currency, jour par jour';
  }

  @override
  String feesDailyEmpty(String currency) {
    return 'Aucun frais perçu en $currency sur la période';
  }

  @override
  String get feesDailyEmptyHint => 'Élargissez la période pour voir plus loin.';

  @override
  String feesByFeeCodeTitle(String currency) {
    return 'Par rubrique · $currency';
  }

  @override
  String feesByFeeCodeSubtitle(String currency) {
    return 'Ce qui est entré en $currency, réparti entre les frais réglés';
  }

  @override
  String feesByFeeCodeEmpty(String currency) {
    return 'Rien n\'est entré en $currency';
  }

  @override
  String feesByFeeCodeA11y(String currency) {
    return 'Frais perçus en $currency, par rubrique';
  }

  @override
  String feesByFeeCodeRowA11y(String label, String amount, int percent) {
    return '$label : $amount, $percent % du total';
  }

  @override
  String feesShareOfTotal(int percent) {
    return '$percent % du total';
  }

  @override
  String get feesUnallocated => 'Non ventilé';

  @override
  String get feesEmptyTitle => 'Aucun frais perçu sur la période';

  @override
  String get feesEmptyMessage =>
      'Aucun paiement de frais scolaires n\'a été enregistré. Les tuiles restent à zéro pour garder les deux devises en vue.';

  @override
  String get feesEmptyWidenWeek => 'Voir la semaine';

  @override
  String get feesEmptyWidenMonth => 'Voir le mois';

  @override
  String get feesEmptyWidenYear => 'Voir l\'année scolaire';

  @override
  String get feesInsightBestTitle => 'Jour le plus fort';

  @override
  String feesInsightBestLine(
    String when,
    String amount,
    int percent,
    String currency,
  ) {
    return 'En $currency : $when, $amount, soit $percent % de ce qui est affiché.';
  }

  @override
  String get feesInsightTrendTitle => 'Tendance';

  @override
  String feesInsightTrendUp(
    String currency,
    String percent,
    String period,
    String amount,
  ) {
    return 'En $currency : en hausse de $percent % par rapport à $period ($amount), à nombre de jours égal.';
  }

  @override
  String feesInsightTrendDown(
    String currency,
    String percent,
    String period,
    String amount,
  ) {
    return 'En $currency : en baisse de $percent % par rapport à $period ($amount), à nombre de jours égal.';
  }

  @override
  String feesInsightTrendFlat(String currency, String period, String amount) {
    return 'En $currency : stable par rapport à $period ($amount), à nombre de jours égal.';
  }

  @override
  String feesInsightTrendNothingBefore(String currency, String period) {
    return 'En $currency : rien n\'avait été perçu sur la période comparée ($period).';
  }

  @override
  String get feesPaymentsTitle => 'Paiements';

  @override
  String feesPaymentsLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '1 ligne',
      zero: 'Aucune ligne',
    );
    return '$_temp0';
  }

  @override
  String feesPaymentsUnsealed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sans reçu scellé',
      one: '$count sans reçu scellé',
    );
    return '$_temp0';
  }

  @override
  String get feesPaymentsEmpty => 'Aucun paiement sur la période';

  @override
  String get feesPaymentsEmptyFiltered =>
      'Aucun paiement ne correspond à ces filtres';

  @override
  String get feesPaymentsForbiddenTitle => 'Liste nominative non autorisée';

  @override
  String get feesPaymentsForbidden =>
      'Vous voyez les chiffres, mais pas les noms : la liste des paiements demande un droit de plus. Contactez l\'administrateur.';

  @override
  String get feesPaymentsMixedNote =>
      'Un paiement réglé en dollars et en francs apparaît sur deux lignes sous le même numéro de reçu : ce n\'est pas un doublon.';

  @override
  String get feesColumnDate => 'Date';

  @override
  String get feesColumnReceipt => 'Reçu';

  @override
  String get feesColumnStudent => 'Élève';

  @override
  String get feesColumnSettled => 'Réglé';

  @override
  String get feesColumnAmount => 'Perçu';

  @override
  String get feesPaymentNoStudent => 'Élève inconnu';

  @override
  String get feesPaymentNoNumber => '—';

  @override
  String get feesPaymentNoClassroom => 'Non affecté';

  @override
  String feesPaymentCollectedBy(String name) {
    return 'encaissé par $name';
  }

  @override
  String feesPillPaid(String label) {
    return '$label · soldé';
  }

  @override
  String feesPillPartial(String label) {
    return '$label · acompte';
  }

  @override
  String get feesPillReconstructedHint =>
      'État de la rubrique juste après ce paiement, relu avec l\'attendu d\'aujourd\'hui. Le reçu imprimé garde l\'état du jour.';

  @override
  String get feesFilterSearch => 'Rechercher';

  @override
  String get feesFilterSearchHint => 'Élève ou n° de reçu';

  @override
  String get feesFilterCurrency => 'Devise';

  @override
  String get feesFilterAllCurrencies => 'Toutes';

  @override
  String get feesFilterClassroom => 'Classe';

  @override
  String get feesFilterAllClassrooms => 'Toutes';

  @override
  String get feesFilterUnassigned => 'Non affectés';

  @override
  String get feesFilterUnknown => 'Classe d\'une autre année';

  @override
  String get feesFilterFeeCode => 'Rubrique';

  @override
  String get feesFilterAllFeeCodes => 'Toutes';

  @override
  String get feesExportTitle => 'Frais perçus — liste des paiements';

  @override
  String get feesExportReference => 'Rapport des frais perçus';

  @override
  String feesExportReferenceNumber(String number) {
    return 'Rapport des frais perçus n° $number';
  }

  @override
  String get feesExportNothing => 'Aucun paiement à exporter';

  @override
  String get feesExportFailed => 'Export impossible';

  @override
  String feesExportTooLarge(int lines, int cap) {
    return '$lines lignes : le PDF s\'arrête à $cap. Resserrez la période ou les filtres, ou prenez l\'Excel, qui n\'a pas de plafond.';
  }

  @override
  String feesExportBusy(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other:
          'Un rapport est déjà en préparation. Réessayez dans $seconds secondes.',
      one:
          'Un rapport est déjà en préparation. Réessayez dans $seconds seconde.',
      zero: 'Un rapport est déjà en préparation. Réessayez dans un instant.',
    );
    return '$_temp0';
  }

  @override
  String feesPercentSigned(String sign, String value) {
    return '$sign$value %';
  }

  @override
  String feesPaymentsRange(int from, int to, int total) {
    return '$from–$to sur $total lignes';
  }

  @override
  String get feesFiltersReset => 'Effacer les filtres';

  @override
  String get feesDailyBandCaption => 'au total sur la courbe';

  @override
  String dashboardSituationAt(String time) {
    return 'Situation à $time';
  }

  @override
  String dashboardSituationAtDate(String date, String time) {
    return 'Situation au $date à $time';
  }

  @override
  String get dashboardRefresh => 'Actualiser';

  @override
  String get expenseKpiDisbursed => 'Décaissé';

  @override
  String get expenseKpiCommitted => 'Engagé, non payé';

  @override
  String get expenseKpiTotal => 'Total';

  @override
  String get expenseKpiBacklog => 'Reste à payer';

  @override
  String expenseKpiBacklogOldest(String date) {
    return 'toutes dates · la plus ancienne du $date';
  }

  @override
  String get expenseKpiBacklogNone => 'aucune dépense accordée en attente';

  @override
  String expenseTrendCurrency(String currency, String variation) {
    return '$currency $variation %';
  }

  @override
  String expenseTrendVersus(String trends, String from, String to) {
    return '$trends vs $from – $to';
  }

  @override
  String get expenseTrendNotStarted => 'période pas encore commencée';

  @override
  String get expenseTrendBeforeSchoolYear => 'rien à comparer avant la rentrée';

  @override
  String get expenseTrendPreviousEmpty => 'rien sur la période précédente';

  @override
  String get expensePaidOnNote =>
      'Le décaissé est compté au jour du paiement, pas à la journée de caisse : un paiement du dimanche ou après la clôture peut différer d\'un jour des rapports de caisse.';

  @override
  String get expenseCurrencyUsd => 'En dollars';

  @override
  String get expenseCurrencyCdf => 'En francs';

  @override
  String expenseCurrencyOther(String currency) {
    return 'En $currency';
  }

  @override
  String get expenseLegendDisbursed => 'Décaissé';

  @override
  String get expenseLegendCommitted => 'Engagé';

  @override
  String get expenseBreakdownTotalSubtitle =>
      'Part de chaque poste dans le total, décaissé et engagé. Touchez un poste pour l\'ouvrir dans le registre.';

  @override
  String get expenseBreakdownEmpty =>
      'Aucune dépense dans cette devise sur la période.';

  @override
  String expenseMiscAlert(int percent) {
    return '« Divers » pèse $percent % du total : reclassez ces dépenses dans un poste précis.';
  }

  @override
  String expenseInsightWhereCurrency(
    String currency,
    String types,
    int percent,
  ) {
    return '$currency : $types pèsent $percent % du total.';
  }

  @override
  String expenseInsightBacklogBody(
    int count,
    String amounts,
    String number,
    String date,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dépenses accordées attendent leur paiement',
      one: '1 dépense accordée attend son paiement',
    );
    return '$_temp0, toutes dates confondues, pour $amounts. La plus ancienne date du $date : $number.';
  }

  @override
  String get expenseInsightBacklogNone =>
      'Aucune dépense accordée n\'attend de paiement. Aucun arriéré fournisseur.';

  @override
  String get expenseInsightAsideTitle => 'À côté du total';

  @override
  String expenseAsidePending(String amounts) {
    return 'En attente de décision, hors total : $amounts';
  }

  @override
  String expenseAsideTransfers(String amounts) {
    return 'Dépôts en banque, hors total : $amounts';
  }

  @override
  String expenseAsideAdvances(String amounts) {
    return 'Dont avances au personnel, comprises : $amounts';
  }

  @override
  String expenseAsideVisa(int toVisa, int flagged) {
    return 'Déclarations : $toVisa à viser, $flagged signalée(s)';
  }

  @override
  String get expenseAsideNothing =>
      'Aucune demande en attente, aucun dépôt en banque, aucune avance au personnel.';

  @override
  String expenseEvolutionCurrencyA11y(String currency, String detail) {
    return 'Évolution des dépenses $currency, $detail';
  }

  @override
  String expenseInsightWhereAll(String currency, String types) {
    return '$currency : tout le total va à $types.';
  }

  @override
  String expenseBreakdownMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres postes',
      one: '1 autre poste',
    );
    return '+ $_temp0 dans l\'anneau';
  }

  @override
  String expenseTrendCurrencyGap(String currency, String reason) {
    return '$currency : $reason';
  }

  @override
  String get bulletinsMenu => 'Bulletins';

  @override
  String bulletinsStageLabel(int n) {
    return 'Étape $n';
  }

  @override
  String bulletinsDone(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulletins émis',
      one: '1 bulletin émis',
      zero: 'aucun nouveau bulletin',
    );
    return '$label scellée : $_temp0.';
  }

  @override
  String bulletinsDoneRange(String first, String last) {
    return 'N° $first à $last.';
  }

  @override
  String bulletinsDoneSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves avaient déjà leur bulletin.',
      one: '1 élève avait déjà son bulletin.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsClosePreviousOpen(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'period': 'La période précédente',
      'other': 'L\'étape précédente',
    });
    return '$_temp0 n\'est pas encore scellée : clôturez-la d\'abord.';
  }

  @override
  String get bulletinsCloseUncertain =>
      'La réponse du serveur n\'est pas arrivée. L\'état vient d\'être relu : une génération lancée s\'affiche ; si l\'étape est incomplète, reprenez-la.';

  @override
  String get bulletinsCloseForbidden =>
      'Votre compte n\'a pas le droit de clôturer.';

  @override
  String get bulletinsCloseRefused => 'La clôture a été refusée.';

  @override
  String bulletinsListTitle(String label) {
    return 'Bulletins de la classe · $label';
  }

  @override
  String get bulletinsPrintClass => 'Imprimer toute la classe';

  @override
  String get bulletinsOpenBulletin => 'Ouvrir';

  @override
  String get bulletinsColPlace => 'Place';

  @override
  String get bulletinsColStudent => 'Élève';

  @override
  String get bulletinsColNumber => 'N° de bulletin';

  @override
  String get bulletinsNotRanked => 'Non classé';

  @override
  String get bulletinsNoUnitsTitle => 'Aucune étape ni période';

  @override
  String get bulletinsNoUnitsDescription =>
      'Cette classe n\'a pas encore de découpage de l\'année : aucun bulletin ne peut être scellé.';

  @override
  String get bulletinsPrintFailed =>
      'Le PDF n\'a pas pu être obtenu. Réessayez.';

  @override
  String get bulletinsNothingSealed => 'Aucun bulletin scellé à imprimer.';

  @override
  String get bulletinsViewerTitle => 'Bulletin';

  @override
  String get bulletinsRunningStarting => 'Lancement de la clôture…';

  @override
  String bulletinsRunningLine(int done, int total) {
    return 'Génération en cours : $done / $total. Elle continue sur le serveur, même si vous quittez l\'écran.';
  }

  @override
  String get bulletinsRunningLost =>
      'Le suivi n\'a plus de réseau ; la génération continue sur le serveur. Nouvel essai en cours.';

  @override
  String get bulletinsCloseInterrupted =>
      'La génération a été interrompue par un redémarrage du serveur. Les bulletins déjà scellés sont gardés : reprenez la clôture pour les élèves qui manquent.';

  @override
  String get bulletinsCloseStalled =>
      'La génération s\'est arrêtée sans avancer. Les bulletins déjà scellés sont gardés : relancez la clôture pour les élèves qui manquent.';

  @override
  String get bulletinsCloseBusy =>
      'Le serveur génère déjà beaucoup de bulletins. Rien n\'a commencé : réessayez dans quelques minutes.';

  @override
  String bulletinsOfflineCopy(String date) {
    return 'Hors ligne : liste du $date. Les bulletins déjà téléchargés s\'ouvrent sans réseau.';
  }

  @override
  String get rtbStable => 'stable';

  @override
  String rtbDeltaPts(String delta) {
    return '$delta pts';
  }

  @override
  String get rtbStatutClosed => 'Clôturée';

  @override
  String get rtbStatutClosedGroup => 'Clôturé';

  @override
  String get rtbStatutCurrent => 'En cours';

  @override
  String get rtbStatutProvisional => 'Provisoire';

  @override
  String get rtbStatutUpcoming => 'À venir';

  @override
  String rtbVersus(String delta, String versus) {
    return '$delta vs $versus';
  }

  @override
  String get rtbPickerCycle => 'Cycle';

  @override
  String get rtbPickerLevel => 'Niveau';

  @override
  String get rtbPickerClassroom => 'Classe';

  @override
  String get rtbAllCycles => 'Tous les cycles';

  @override
  String get rtbAllLevels => 'Tous les niveaux';

  @override
  String get rtbAllClassrooms => 'Toutes les classes';

  @override
  String get rtbPalmares => 'Palmarès';

  @override
  String rtbCloseCode(String code) {
    return 'Clôturer $code';
  }

  @override
  String get rtbProvisionalTitle => 'Provisoire.';

  @override
  String rtbProvisionalSomeOpen(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Des étapes ne sont pas encore clôturées',
      'other': 'Des périodes ne sont pas encore clôturées',
    });
    return '$_temp0';
  }

  @override
  String rtbProvisionalCurrent(String label) {
    return 'La saisie de « $label » est en cours';
  }

  @override
  String rtbProvisionalCurrentPercent(String label, String percent) {
    return 'La saisie de « $label » est en cours ($percent % des notes saisies)';
  }

  @override
  String rtbProvisionalBody(String lead) {
    return '$lead. Moyennes et rangs bougeront jusqu\'à la clôture.';
  }

  @override
  String get rtbFigureEntry => 'Notes saisies';

  @override
  String rtbPodiumPlace(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      '1': '1er',
      'other': '${place}e',
    });
    return '$_temp0';
  }

  @override
  String get rtbCloseDialogAfter => 'Après la clôture :';

  @override
  String rtbCloseDialogReady(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Toutes les classes ont leurs notes : l’étape est prête.',
      'other': 'Toutes les classes ont leurs notes : la période est prête.',
    });
    return '$_temp0';
  }

  @override
  String get rtbCancel => 'Annuler';

  @override
  String rtbPrepReady(int ready, int total) {
    return '$ready / $total classes prêtes';
  }

  @override
  String get rtbPrepAllClasses => 'Toutes les classes';

  @override
  String get rtbPrepAllReady => 'Toutes les classes sont prêtes';

  @override
  String get rtbErrorNetworkTitle => 'Pas de connexion';

  @override
  String get rtbErrorNetworkMessage =>
      'Les résultats se calculent sur le serveur. Vérifiez la connexion puis réessayez.';

  @override
  String get rtbErrorUnauthorizedTitle => 'Session expirée';

  @override
  String get rtbErrorUnauthorizedMessage =>
      'Reconnectez-vous pour voir les résultats.';

  @override
  String get rtbErrorForbiddenTitle => 'Accès réservé';

  @override
  String get rtbErrorForbiddenMessage =>
      'Le tableau de bord des résultats est réservé à la direction. Adressez-vous à elle si vous en avez besoin.';

  @override
  String get rtbErrorServerTitle => 'Le serveur n\'a pas pu répondre';

  @override
  String get rtbErrorServerMessage =>
      'Le calcul des résultats a échoué. Réessayez dans un instant.';

  @override
  String rtbErrorIncident(String code) {
    return 'Code d\'incident : $code';
  }

  @override
  String get rtbRetry => 'Réessayer';

  @override
  String get rtbClosureNothing => 'Rien à clôturer.';

  @override
  String get rtbClosureRefused =>
      'La clôture n\'est pas possible pour l\'instant.';

  @override
  String get rtbClosureAllReady => 'Toutes les classes sont prêtes.';

  @override
  String rtbReopenImpossible(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Cette étape ne peut pas être rouverte.',
      'other': 'Cette période ne peut pas être rouverte.',
    });
    return '$_temp0';
  }

  @override
  String rtbReopenCode(String code) {
    return 'Rouvrir $code';
  }

  @override
  String rtbClosingStarting(String code) {
    return 'Clôture de $code : lancement…';
  }

  @override
  String rtbClosingRunning(String code, int done, int total) {
    return 'Clôture de $code : $done / $total classes';
  }

  @override
  String rtbClosingPartial(String code, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes refusées',
      one: '1 classe refusée',
    );
    return '$code clôturée, sauf $_temp0.';
  }

  @override
  String rtbClosingDone(String code) {
    return '$code clôturée : notes verrouillées, rangs figés. Bulletins et palmarès sont disponibles.';
  }

  @override
  String get rtbClosingLost =>
      'Pas de nouvelles du serveur : nouvel essai bientôt. La clôture continue sur le serveur.';

  @override
  String rtbClosingRefusedClass(String classe, String reason) {
    return '$classe : $reason';
  }

  @override
  String rtbClosingStale(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Le nombre d\'élèves sans note a changé : $count élèves. Vérifiez puis relancez.',
      one:
          'Le nombre d\'élèves sans note a changé : 1 élève. Vérifiez puis relancez.',
      zero:
          'Le nombre d\'élèves sans note a changé : il n\'y en a plus. Relancez la clôture.',
    );
    return '$_temp0';
  }

  @override
  String rtbClosingPreviousOpen(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'L’étape précédente n\'est pas clôturée : clôturez-la d\'abord.',
      'other':
          'La période précédente n\'est pas clôturée : clôturez-la d\'abord.',
    });
    return '$_temp0';
  }

  @override
  String rtbClosingNotStarted(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Cette étape n\'a pas encore commencé.',
      'other': 'Cette période n\'a pas encore commencé.',
    });
    return '$_temp0';
  }

  @override
  String rtbClosingAlreadyClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Cette étape est déjà clôturée.',
      'other': 'Cette période est déjà clôturée.',
    });
    return '$_temp0';
  }

  @override
  String rtbClosingForbidden(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Vous n\'avez pas le droit de clôturer une étape.',
      'other': 'Vous n\'avez pas le droit de clôturer une période.',
    });
    return '$_temp0';
  }

  @override
  String get rtbClosingUncertain =>
      'Pas de réponse du serveur : la clôture a peut-être démarré. Relancez : rien ne sera fait deux fois.';

  @override
  String get rtbClosingTaskFailed =>
      'La clôture s\'est interrompue sur le serveur. Relancez-la : les classes déjà closes le restent.';

  @override
  String get rtbClosingRefused => 'La clôture a été refusée.';

  @override
  String rtbHistoryCodeCycles(String code, String cycles) {
    return '$code ($cycles)';
  }

  @override
  String rtbHistoryClosed(String what, String day, String who) {
    return '$what clôturée le $day par $who';
  }

  @override
  String rtbHistoryReopened(String what, String day, String who) {
    return '$what rouverte le $day par $who';
  }

  @override
  String rtbHistoryMotif(String base, String motif) {
    return '$base, motif : « $motif »';
  }

  @override
  String rtbReopenTitle(String code) {
    return 'Rouvrir $code';
  }

  @override
  String rtbReopenDelivered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count bulletins ont déjà été remis aux familles : ceux qui changent devront être remplacés par leur rectificatif.',
      one:
          '1 bulletin a déjà été remis à sa famille : s\'il change, le rectificatif devra lui être remis.',
    );
    return '$_temp0';
  }

  @override
  String get rtbReopenMotif => 'Motif';

  @override
  String rtbReopenMotifShort(int min) {
    return 'Le motif doit compter au moins $min caractères.';
  }

  @override
  String rtbReopenDone(String code) {
    return '$code rouverte : la saisie reprend.';
  }

  @override
  String rtbReopenNotLast(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Seule la dernière étape clôturée peut être rouverte.',
      'other': 'Seule la dernière période clôturée peut être rouverte.',
    });
    return '$_temp0';
  }

  @override
  String rtbReopenPublished(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Un bulletin de cette étape a été publié aux parents : elle ne peut plus être rouverte.',
      'other':
          'Un bulletin de cette période a été publié aux parents : elle ne peut plus être rouverte.',
    });
    return '$_temp0';
  }

  @override
  String rtbReopenForbidden(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Vous n\'avez pas le droit de rouvrir une étape.',
      'other': 'Vous n\'avez pas le droit de rouvrir une période.',
    });
    return '$_temp0';
  }

  @override
  String get rtbReopenNetwork =>
      'Pas de réponse du serveur. Réessayez : rien ne sera fait deux fois.';

  @override
  String rtbClosureAllClosedTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Toutes les étapes sont clôturées',
      'other': 'Toutes les périodes sont clôturées',
    });
    return '$_temp0';
  }

  @override
  String get rtbClosureAllClosedText =>
      'Les résultats de l\'année sont définitifs.';

  @override
  String rtbClosureTitle(String libelle) {
    return 'Clôturer : $libelle';
  }

  @override
  String rtbClosureTitleMany(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Clôture des étapes',
      'other': 'Clôture des périodes',
    });
    return '$_temp0';
  }

  @override
  String get rtbStudentsEmptyTitle => 'Aucun élève';

  @override
  String rtbStudentsEmptyMessage(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Personne dans cette liste pour l’étape choisie.',
      'other': 'Personne dans cette liste pour la période choisie.',
    });
    return '$_temp0';
  }

  @override
  String get rtbStudentsMore => 'Afficher la suite';

  @override
  String get rtbStudentsLoading => 'Chargement…';

  @override
  String rtbPalmaresNotClosedTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Étape pas encore clôturée',
      'other': 'Période pas encore clôturée',
    });
    return '$_temp0';
  }

  @override
  String get rtbEmptyTitle => 'Aucun résultat pour l\'instant';

  @override
  String get rtbEmptyMessage =>
      'Aucune note n\'a encore été saisie cette année. Les résultats apparaîtront ici dès la saisie des premières notes.';

  @override
  String get rtbEmptyAction => 'Ouvrir la saisie des notes';

  @override
  String rtbUpdatingCopy(String date) {
    return 'Chiffres du $date, mise à jour en cours…';
  }

  @override
  String rtbOfflineCopy(String date) {
    return 'Hors ligne : chiffres du $date. Ils seront remis à jour au retour du réseau.';
  }

  @override
  String coteBandTitle(String classe, String etape) {
    return 'Classe $classe · $etape';
  }

  @override
  String get coteBandTitleNoClass => 'Aucune classe ouverte';

  @override
  String coteBandStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$_temp0';
  }

  @override
  String get coteBandStepShare => 'de l\'étape saisie';

  @override
  String coteBandPercent(String value) {
    return '$value %';
  }

  @override
  String get coteBandSaveIdle => 'Enregistrement automatique';

  @override
  String get coteModeCourseTitle => 'Par cours';

  @override
  String get coteModeStudentTitle => 'Par élève';

  @override
  String coteStepPeriodLong(int numero) {
    String _temp0 = intl.Intl.pluralLogic(
      numero,
      locale: localeName,
      other: '$numeroème période',
      one: '1ère période',
    );
    return '$_temp0';
  }

  @override
  String get coteStepExam => 'Examen';

  @override
  String coteStepExamOf(String group) {
    return 'Examen · $group';
  }

  @override
  String coteStepSaisi(String value) {
    return '$value % saisi';
  }

  @override
  String coteStepSaisiExam(String value) {
    return '$value % saisi · sur 2 × le maximum';
  }

  @override
  String get coteStepStatusClosed => 'Clôturée';

  @override
  String get coteStepStatusOpen => 'Ouverte';

  @override
  String get coteStepStatusUpcoming => 'À venir';

  @override
  String coteClosedBannerLead(String etape) {
    return '$etape clôturée.';
  }

  @override
  String get coteClosedBannerText =>
      'Les notes sont verrouillées. Pour corriger, la direction rouvre l’étape depuis le tableau de bord.';

  @override
  String get coteClosedBannerAction => 'Tableau de bord';

  @override
  String get coteCourseListTitle => 'Cours';

  @override
  String coteCourseListDone(int done, int total) {
    return '$done / $total';
  }

  @override
  String coteCourseOutOf(int max) {
    return 'sur $max';
  }

  @override
  String coteCourseInvalidCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hors barème',
      one: '1 hors barème',
    );
    return '$_temp0';
  }

  @override
  String get coteCourseDomainOther => 'Autres cours';

  @override
  String get coteCourseHelpKey => 'Entrée';

  @override
  String coteCourseNextEmptyShort(String name) {
    return 'Case vide suivante · $name';
  }

  @override
  String coteCourseColNote(String etape, int max) {
    return '$etape · sur $max';
  }

  @override
  String get coteCourseStateEntered => 'Saisie';

  @override
  String coteCourseCompleteGo(String next) {
    return 'Passer à $next';
  }

  @override
  String get coteRibbonAverage => 'Moyenne';

  @override
  String get coteRibbonHigh => 'Haute';

  @override
  String get coteRibbonLow => 'Basse';

  @override
  String get coteRibbonBelow => 'Sous la moitié';

  @override
  String coteCourseCompleteLead(String branche) {
    return '$branche complet';
  }

  @override
  String coteCourseCompleteNext(String etape, String next) {
    return 'pour $etape. Cours suivant : $next';
  }

  @override
  String coteCourseCompleteAll(String etape) {
    return 'pour $etape. Tous les cours de l\'étape sont saisis.';
  }

  @override
  String get rclTitle => 'Résultats par classe';

  @override
  String get rclPickCycle => 'Cycle';

  @override
  String get rclPickLevel => 'Niveau';

  @override
  String get rclChooseClassTitle => 'Choisissez une classe';

  @override
  String get rclChooseClassMessage =>
      'Les résultats s\'affichent classe par classe : choisissez le cycle, le niveau puis la classe.';

  @override
  String rclHeaderTitle(String classe, String cible) {
    return 'Classe $classe · $cible';
  }

  @override
  String rclMotifStepsAhead(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre étapes à venir ne sont pas comptées.',
      one: '1 étape à venir n\'est pas comptée.',
    );
    return '$_temp0';
  }

  @override
  String rclMotifUnreturned(String libelle, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours non rendus, comptés 0',
      one: '1 cours non rendu, compté 0',
    );
    return '$libelle : $_temp0';
  }

  @override
  String get rclFigureAverage => 'Moyenne de la classe';

  @override
  String get rclFigurePassRate => 'Taux de réussite';

  @override
  String get rclFigureRanked => 'Élèves classés';

  @override
  String get rclFigureLevelPlace => 'Place dans le niveau';

  @override
  String get rclExAequo => 'ex æquo';

  @override
  String get rclTabRanking => 'Classement';

  @override
  String get rclTabCourses => 'Par cours';

  @override
  String get rclGirl => 'Fille';

  @override
  String get rclBoy => 'Garçon';

  @override
  String get rclSearchInClass => 'Chercher dans la classe';

  @override
  String get rclColStudent => 'Élève';

  @override
  String get rclColAverage => 'Moyenne';

  @override
  String get rclUnranked => 'Non classé';

  @override
  String get rclMentionPassable => 'Passable';

  @override
  String get rclMentionSatisfaction => 'Satisfaction';

  @override
  String get rclMentionDistinction => 'Distinction';

  @override
  String get rclMentionGrande => 'Grande distinction';

  @override
  String get rclMentionPlusGrande => 'La plus grande distinction';

  @override
  String get rclEmptyClassTitle => 'Aucun élève dans cette classe';

  @override
  String get rclEmptyClassMessage =>
      'Vérifiez la classe choisie ou la composition des classes.';

  @override
  String get rclNoCourseTitle => 'Aucun cours au barème';

  @override
  String get rclNoCourseMessage =>
      'Le barème de cette classe ne compte aucun cours.';

  @override
  String get rclClassNotFound =>
      'Cette classe n\'existe plus ou n\'est pas de cette année.';

  @override
  String get rclFinderLabel => 'Retrouver un élève de l\'école';

  @override
  String get rclFinderTooShort => 'Tapez au moins 2 lettres';

  @override
  String rclFinderNone(String texte) {
    return 'Aucun élève ne correspond à « $texte ».';
  }

  @override
  String get rclFinderUnavailable =>
      'La recherche dans l\'école demande le droit de voir les classes.';

  @override
  String rclFinderClassLevel(String classe, String niveau) {
    return '$classe · $niveau';
  }

  @override
  String get rclPrintRanking => 'Imprimer';

  @override
  String rclRankingDocTitle(String classe, String cible) {
    return 'Classement · $classe · $cible';
  }

  @override
  String get rclRankingReference => 'Classement de la classe';

  @override
  String rclRankingReferenceNumber(String number) {
    return 'Classement n° $number';
  }

  @override
  String rclSheetBack(String classe) {
    return 'Classe $classe';
  }

  @override
  String rclSheetPosition(int index, int count) {
    return '$index / $count';
  }

  @override
  String get rclSheetPrevious => 'Élève précédent';

  @override
  String get rclSheetNext => 'Élève suivant';

  @override
  String get rclSheetBulletin => 'Bulletin';

  @override
  String get rclSheetEvolution => 'Feuille d\'évolution';

  @override
  String get rclSheetGap => 'Écart à la classe';

  @override
  String get rclSheetNotInClass => 'Cet élève n\'est plus dans cette classe.';

  @override
  String get rclBulletinSealed => 'Bulletin scellé';

  @override
  String get rclBulletinProvisional => 'Bulletin provisoire';

  @override
  String get rclBulletinProvisionalNote =>
      'Provisoire : ni numéro ni QR, les notes peuvent encore changer.';

  @override
  String get rclDocumentPreparing => 'Préparation du document…';

  @override
  String get rclDocumentForbidden =>
      'Vous n\'avez pas le droit d\'éditer ce document.';

  @override
  String get rclDocumentBusy =>
      'Le serveur prépare déjà beaucoup de documents. Réessayez dans un instant.';

  @override
  String get rclDocumentFailed => 'Le document n\'a pas pu être préparé.';

  @override
  String get rclDocumentOffline => 'Les documents se préparent en ligne.';

  @override
  String rclPercent(String value) {
    return '$value %';
  }

  @override
  String get rclColExam => 'Examen';

  @override
  String get rclColExamShort => 'Ex.';

  @override
  String get rclColEvolution => 'Évolution';

  @override
  String get rclOpenEntryFull => 'Ouvrir la saisie des notes';

  @override
  String get rclBelowThreshold => 'Sous le seuil';

  @override
  String rclDocumentOf(String document, String student) {
    return '$document — $student';
  }

  @override
  String rclHeatCellLabel(String student, String course, String value) {
    return '$student, $course, $value';
  }

  @override
  String rplHeaderTitle(String scope, String cible) {
    return 'Palmarès · $scope · $cible';
  }

  @override
  String get rplStatusFinal => 'Palmarès définitif';

  @override
  String get rplStatusProvisional => 'Palmarès provisoire';

  @override
  String rplClassTitle(String classe) {
    return 'Classe $classe';
  }

  @override
  String rplBlockTitle(String classe, String niveau) {
    return 'Classe $classe · $niveau';
  }

  @override
  String get rplBlockPrint => 'Imprimer';

  @override
  String rplPlaceTied(String ordinal) {
    return '$ordinal ex æquo';
  }

  @override
  String rplPlaceTiedShort(String ordinal) {
    return '$ordinal ex';
  }

  @override
  String get rplDecisionPass => 'Passe';

  @override
  String get rplDecisionRepeat => 'Double';

  @override
  String get rplUnrankedTitle => 'Non classés';

  @override
  String get rplOpenEntry => 'Ouvrir la saisie des notes';

  @override
  String get rplDocumentReference => 'Palmarès';

  @override
  String rplDocumentReferenceNumber(String number) {
    return 'Palmarès n° $number';
  }

  @override
  String rplGridSortedChip(String branche) {
    return 'Classé par $branche';
  }

  @override
  String rplGridDocumentTitle(String classe) {
    return 'Grille des notes · Classe $classe';
  }

  @override
  String get rplGridMention => 'Mention';

  @override
  String get rplGridClassAverage => 'Moyenne de la classe';

  @override
  String get rplGridBestNote => 'meilleure note de la branche';

  @override
  String rplGridBelow(int count) {
    return '$count sous 50';
  }

  @override
  String get rplGridNoneBelow => 'aucun';

  @override
  String get rplGridPanelNote =>
      'notes sur le maximum de la sélection, élèves dans l’ordre du classement';

  @override
  String get rplGridHint =>
      'Touchez une branche pour classer les élèves dans cette branche.';

  @override
  String get rplGridBelowLegend => 'en rouge : sous la moitié';

  @override
  String rplGridUnranked(String selection) {
    return 'Non classé : aucune note saisie pour $selection.';
  }

  @override
  String get rplGridAverageSub => 'et élèves sous la moitié';

  @override
  String get rplGridTotalSub => 'points';

  @override
  String rplCeremonyHeader(String classe) {
    return 'Palmarès · Classe $classe';
  }

  @override
  String get rplCeremonyQuit => 'Quitter';

  @override
  String get rplCeremonyProclamation => 'Proclamation';

  @override
  String get rplCeremonyFirstToLast => 'Du premier au dernier';

  @override
  String get rplCeremonyLastToFirst => 'Du dernier au premier';

  @override
  String get rplCeremonyPerStudent => 'Élève par élève';

  @override
  String get rplCeremonyPerMention => 'Mention par mention';

  @override
  String get rplCeremonyIncludeBelow => 'Citer aussi les élèves sous le seuil';

  @override
  String get rplCeremonyStart => 'Commencer';

  @override
  String get rplCeremonyKeys =>
      'Espace ou → pour avancer · ← pour revenir · Échap pour quitter';

  @override
  String get rplCeremonyBack => 'Revenir';

  @override
  String get rplCeremonyNext => 'Avancer';

  @override
  String rplCeremonyStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$_temp0';
  }

  @override
  String get rplCeremonyCongratulations => 'Félicitations aux lauréats';

  @override
  String get rplCeremonyEnd => 'Fin de la proclamation';

  @override
  String get recoverySettingsTitle => 'Recouvrement';

  @override
  String get recoverySettingsSubtitle =>
      'La règle « en ordre » que le tableau de bord du recouvrement propose à l\'ouverture.';

  @override
  String recoverySettingsCurrent(String rule) {
    return 'Règle présélectionnée : $rule.';
  }

  @override
  String get recoverySettingsCurrentNone =>
      'Aucune règle reçue du serveur : le tableau de bord ouvre sur « a payé quelque chose ».';

  @override
  String get recoverySettingsRuleLabel => 'Est en ordre l\'élève qui…';

  @override
  String get recoverySettingsRuleFullySettled => 'a tout soldé';

  @override
  String get recoverySettingsRuleExigibleSettled => 'a payé tout l\'échu';

  @override
  String get recoverySettingsHintFullySettled =>
      'Le moindre reste, échu ou non, fait relancer.';

  @override
  String get recoverySettingsHintExigibleSettled =>
      'Seules les tranches arrivées à échéance comptent ; un élève sans tranche échue est en ordre.';

  @override
  String get recoverySettingsSave => 'Enregistrer';

  @override
  String get recoverySettingsSaved => 'Règle du recouvrement enregistrée.';

  @override
  String get recoverySettingsErrorNetwork =>
      'Pas de connexion : la règle n\'a pas été enregistrée.';

  @override
  String get recoverySettingsErrorForbidden =>
      'Vous n\'avez pas le droit de modifier ce réglage.';

  @override
  String get recoverySettingsErrorServer =>
      'Le serveur n\'a pas enregistré la règle. Réessayez plus tard.';

  @override
  String configurationTariffRescheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count créances reportées à la nouvelle échéance.',
      one: '1 créance reportée à la nouvelle échéance.',
    );
    return '$_temp0';
  }

  @override
  String recoveryLiftTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lever $count marques',
      one: 'Lever la marque',
    );
    return '$_temp0';
  }

  @override
  String get recoveryLiftHint => 'La levée reste au dossier, avec son motif.';

  @override
  String get recoveryLiftField => 'Motif de la levée';

  @override
  String get recoveryLiftRequired => 'Indiquez le motif de la levée.';

  @override
  String get recoveryLiftConfirm => 'Lever';

  @override
  String get recoveryMarkSuspended => 'Renvoi suspendu : promesse en cours';

  @override
  String get recoveryPromiseSection => 'Promesse de paiement';

  @override
  String get recoveryPromiseNone => 'Aucune promesse en cours.';

  @override
  String recoveryPromiseFor(String date) {
    return 'Promis pour le $date';
  }

  @override
  String recoveryPromiseAmount(String amount) {
    return 'Montant promis : $amount';
  }

  @override
  String get recoveryPromiseStateInForce => 'En vigueur';

  @override
  String get recoveryPromiseStateBroken => 'Promesse non tenue';

  @override
  String get recoveryPromiseStateKept => 'Tenue';

  @override
  String get recoveryPromiseAdd => 'Enregistrer une promesse';

  @override
  String get recoveryPromiseEdit => 'Modifier la promesse';

  @override
  String get recoveryPromiseCancel => 'Annuler la promesse';

  @override
  String get recoveryPromiseDialogTitle => 'Promesse de paiement';

  @override
  String get recoveryPromiseDialogHint =>
      'Tant que la date n\'est pas passée, l\'élève sort des élèves à relancer et sa marque « à renvoyer » est suspendue.';

  @override
  String get recoveryPromiseDateLabel => 'Date promise';

  @override
  String get recoveryPromiseDateRequired => 'Choisissez la date promise.';

  @override
  String recoveryPromiseAmountLabel(String currency) {
    return 'Montant promis en $currency (facultatif)';
  }

  @override
  String get recoveryPromiseAmountInvalid => 'Montant illisible.';

  @override
  String get recoveryPromiseNoteLabel => 'Note (facultative)';

  @override
  String get recoveryPromiseSave => 'Enregistrer';

  @override
  String get recoveryPromiseSaved => 'Promesse enregistrée.';

  @override
  String get recoveryPromiseCancelled => 'Promesse annulée.';

  @override
  String get recoveryPromiseCancelField =>
      'Motif de l\'annulation (facultatif)';

  @override
  String get recoveryFollowUpErrorPast => 'La date promise est déjà passée.';

  @override
  String get recoveryFollowUpErrorReason =>
      'Indiquez un motif de 200 caractères au plus.';

  @override
  String get recoveryFollowUpErrorStorage =>
      'Le geste n\'a pas pu être enregistré sur cet appareil.';

  @override
  String bulletinsBandTitle(String classe, String etape) {
    return 'Bulletins · Classe $classe · $etape';
  }

  @override
  String bulletinsBandTitleClass(String classe) {
    return 'Bulletins · Classe $classe';
  }

  @override
  String bulletinsBandStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
      zero: 'aucun élève',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPrintShort => 'Imprimer la classe';

  @override
  String bulletinsPeriodOrdinal(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nème période',
      one: '1ère période',
    );
    return '$_temp0';
  }

  @override
  String bulletinsPeriodShort(int n) {
    return 'P$n';
  }

  @override
  String bulletinsTrimesterOrdinal(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nème trimestre',
      one: '1er trimestre',
    );
    return '$_temp0';
  }

  @override
  String bulletinsTrimesterShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nème trim.',
      one: '1er trim.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsSemesterOrdinal(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nème semestre',
      one: '1er semestre',
    );
    return '$_temp0';
  }

  @override
  String bulletinsSemesterShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nème sem.',
      one: '1er sem.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsStageShort(int n) {
    return 'É$n';
  }

  @override
  String bulletinsWithExamName(String etape) {
    return '$etape (avec l\'examen)';
  }

  @override
  String get bulletinsStepsTitle => 'Les étapes de l\'année';

  @override
  String get bulletinsStepsRule =>
      'à sceller dans l\'ordre ; chaque scellement numérote les bulletins et fige leurs notes';

  @override
  String get bulletinsStepWithExam => 'avec l\'examen';

  @override
  String get bulletinsStepSealed => 'Scellés';

  @override
  String bulletinsStepSealedOn(String date) {
    return 'Scellés $date';
  }

  @override
  String get bulletinsStepReady => 'Prêts';

  @override
  String bulletinsStepIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incomplets',
      one: '1 incomplet',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsStepUpcoming => 'À venir';

  @override
  String bulletinsStepRunning(int done, int total) {
    return 'Scellement $done/$total';
  }

  @override
  String get bulletinsStepNextTag => 'À sceller';

  @override
  String bulletinsNextLead(String etape) {
    return 'Prochaine étape à sceller : $etape.';
  }

  @override
  String bulletinsNextIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulletins incomplets.',
      one: '1 bulletin incomplet.',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsNextReady => 'Tous ses bulletins sont complets.';

  @override
  String get bulletinsNextPrepare => 'Préparer le scellement';

  @override
  String bulletinsPrepTitle(String etape) {
    return 'Avant de sceller · $etape';
  }

  @override
  String get bulletinsPrepSubtitle =>
      'Ce qui manque encore pour des bulletins complets.';

  @override
  String get bulletinsPrepSubtitleReady => 'Toutes les notes sont saisies.';

  @override
  String bulletinsPrepCompleteOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bulletins complets sur $count',
      one: 'bulletin complet sur 1',
    );
    return '$_temp0';
  }

  @override
  String bulletinsPrepSeal(String etape) {
    return 'Sceller les bulletins · $etape';
  }

  @override
  String get bulletinsPrepSealFirstLead => 'Scellez d\'abord : ';

  @override
  String get bulletinsPrepGoThere => 'Y aller';

  @override
  String get bulletinsPrepOpenEntry => 'Ouvrir la saisie des notes';

  @override
  String get bulletinsPrepByCourse => 'Par cours';

  @override
  String get bulletinsPrepByStudent => 'Par élève';

  @override
  String bulletinsPrepCourse(String cours, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$cours · $_temp0';
  }

  @override
  String bulletinsPrepCourseExam(String cours, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$cours · examen · $_temp0';
  }

  @override
  String bulletinsPrepCourseStageEval(String cours, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$cours · évaluation d\'étape · $_temp0';
  }

  @override
  String bulletinsPrepNoGrade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves sans aucune note',
      one: '1 élève sans aucune note',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPrepExamNote =>
      'L\'examen n\'est pas encore saisi dans ces cours, pour toute la classe.';

  @override
  String bulletinsPrepMoreStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'et $count autres élèves',
      one: 'et 1 autre élève',
    );
    return '$_temp0';
  }

  @override
  String bulletinsPrepAllReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Aucune note manquante : les $count bulletins sont prêts à être scellés.',
      one: 'Aucune note manquante : le bulletin est prêt à être scellé.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsSealedTitle(String etape) {
    return 'Bulletins scellés · $etape';
  }

  @override
  String bulletinsSealedSubtitle(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulletins numérotés',
      one: '1 bulletin numéroté',
    );
    return 'Scellés le $date · $_temp0 · notes figées';
  }

  @override
  String bulletinsSealedRange(String first, String last) {
    return 'N° $first à $last';
  }

  @override
  String bulletinsSealedNumber(String number) {
    return 'N° $number';
  }

  @override
  String get bulletinsRemiseDelivered => 'Remis';

  @override
  String bulletinsRemiseDeliveredOn(String date) {
    return 'Remis le $date';
  }

  @override
  String get bulletinsRemisePending => 'Non remis';

  @override
  String bulletinsListOrder(int classes, int unranked) {
    String _temp0 = intl.Intl.pluralLogic(
      classes,
      locale: localeName,
      other: '$classes classés',
      one: '1 classé',
      zero: 'aucun classé',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unranked,
      locale: localeName,
      other: '$unranked non classés',
      one: '1 non classé',
      zero: 'aucun non classé',
    );
    return 'Dans l\'ordre du palmarès · $_temp0, $_temp1';
  }

  @override
  String get bulletinsListProvisional =>
      'provisoires, filigrane « PROVISOIRE »';

  @override
  String bulletinsFilterAll(int count) {
    return 'Tous $count';
  }

  @override
  String bulletinsFilterIncomplete(int count) {
    return 'Incomplets $count';
  }

  @override
  String bulletinsFilterPending(int count) {
    return 'Non remis $count';
  }

  @override
  String bulletinsFilterDelivered(int count) {
    return 'Remis $count';
  }

  @override
  String get bulletinsFilterEmpty =>
      'Aucun bulletin ne correspond à ce filtre.';

  @override
  String get bulletinsColState => 'Remise';

  @override
  String get bulletinsSelectAll => 'Tout sélectionner';

  @override
  String bulletinsSelectStudent(String name) {
    return 'Sélectionner le bulletin de $name';
  }

  @override
  String bulletinsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPrintSelection => 'Imprimer la sélection';

  @override
  String get bulletinsMarkDelivered => 'Marquer comme remis';

  @override
  String get bulletinsCancelDelivery => 'Annuler la remise';

  @override
  String get bulletinsClearSelection => 'Annuler';

  @override
  String get bulletinsRowComplete => 'Complet';

  @override
  String bulletinsRowMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes manquantes',
      one: '1 note manquante',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsRowNoGrade => 'Aucune note';

  @override
  String bulletinsSealEyebrow(String classe) {
    return 'Scellement · Classe $classe';
  }

  @override
  String bulletinsSealTitle(String etape) {
    return 'Sceller les bulletins · $etape';
  }

  @override
  String get bulletinsSealAfter => 'Après le scellement :';

  @override
  String bulletinsSealNumbered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '**$count bulletins** reçoivent',
      one: '**1 bulletin** reçoit',
    );
    return '$_temp0 un **numéro**, une date et un code QR de vérification ;';
  }

  @override
  String bulletinsSealFrozen(String classe, String etape) {
    return 'les notes de la classe $classe ($etape) sont **verrouillées**, et les rangs figés ;';
  }

  @override
  String get bulletinsSealReopen =>
      'pour corriger ensuite, la direction rouvre l\'étape au tableau de bord : un **bulletin rectificatif** remplacera l\'ancien.';

  @override
  String bulletinsSealIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulletins incomplets',
      one: '1 bulletin incomplet',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsSealAck =>
      'Je scelle quand même : une note manquante compte 0 dans la moyenne et le classement.';

  @override
  String bulletinsSealConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sceller les $count bulletins',
      one: 'Sceller le bulletin',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPrevious => 'Bulletin précédent';

  @override
  String get bulletinsNext => 'Bulletin suivant';

  @override
  String bulletinsPosition(int index, int total) {
    return '$index / $total';
  }

  @override
  String get bulletinsOfficial => 'Bulletin officiel';

  @override
  String get bulletinsProvisional => 'Bulletin provisoire';

  @override
  String bulletinsClassLabel(String classe) {
    return 'classe $classe';
  }

  @override
  String get bulletinsPrintOne => 'Imprimer le bulletin';

  @override
  String get bulletinsDocumentFailed => 'Le bulletin n\'a pas pu être ouvert.';

  @override
  String get bulletinsEditionsTitle => 'Les pièces de ce bulletin';

  @override
  String bulletinsEditionSealedOn(String date) {
    return 'scellé le $date';
  }

  @override
  String get bulletinsEditionCurrent => 'en vigueur';

  @override
  String get bulletinsEditionSuspended => 'suspendu (étape rouverte)';

  @override
  String get bulletinsEditionReplaced => 'remplacé';

  @override
  String bulletinsEditionViewerTitle(String number) {
    return 'Bulletin $number';
  }

  @override
  String bulletinsDoneRectified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulletins rectificatifs.',
      one: '1 bulletin rectificatif.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsDoneKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulletins inchangés, gardés avec leur numéro.',
      one: '1 bulletin inchangé, gardé avec son numéro.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsRemiseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulletins marqués comme remis.',
      one: '1 bulletin marqué comme remis.',
      zero: 'Aucun bulletin marqué comme remis.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsRemiseCancelled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count remises annulées.',
      one: '1 remise annulée.',
      zero: 'Aucune remise annulée.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsRemiseNotToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count remises datent d\'un autre jour : elles ne s\'annulent plus.',
      one: '1 remise date d\'un autre jour : elle ne s\'annule plus.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsRemiseRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulletins ne sont plus scellés (étape rouverte).',
      one: '1 bulletin n\'est plus scellé (étape rouverte).',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsRemiseFailed =>
      'La remise n\'a pas pu être enregistrée. Réessayez.';

  @override
  String get bulletinsRemiseForbidden =>
      'Votre compte n\'a pas le droit de marquer un bulletin comme remis.';

  @override
  String get bulletinsSelectionNotSealed =>
      'Un bulletin coché n\'est plus scellé (étape rouverte) : la liste vient d\'être relue.';

  @override
  String get bulletinsNoStudentToPrint =>
      'Aucun élève à imprimer dans cette classe.';

  @override
  String get bulletinsSealedHelpLead =>
      'Un bulletin scellé ne se modifie pas. Pour corriger une note, la direction rouvre l\'étape au ';

  @override
  String get bulletinsSealedHelpLink => 'tableau de bord';

  @override
  String get bulletinsSealedHelpTail =>
      ' ; le nouveau scellement produit un **bulletin rectificatif** (N° suivi de « -R1 »).';

  @override
  String bulletinsFilledTo(String kind, String etape) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'periode': 'rempli jusqu\'à la $etape',
      'masculin': 'rempli jusqu\'au $etape',
      'other': 'rempli jusqu\'à : $etape',
    });
    return '$_temp0';
  }

  @override
  String bulletinsFilledToExam(String kind, String etape) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'masculin': 'rempli jusqu\'à l\'examen du $etape',
      'other': 'rempli jusqu\'à l\'examen : $etape',
    });
    return '$_temp0';
  }

  @override
  String bulletinsPrintTooMany(int max) {
    return 'Imprimez au plus $max bulletins à la fois, ou toute la classe.';
  }

  @override
  String get bulletinsNoCourseTitle => 'Aucun cours au barème';

  @override
  String get bulletinsNoCourseMessage =>
      'Le barème de cette classe ne compte aucun cours : ses bulletins ne peuvent pas être composés.';

  @override
  String insTdbOvertitle(String year) {
    return 'Inscriptions · année scolaire $year';
  }

  @override
  String insTdbHeadcountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'élèves inscrits',
      one: 'élève inscrit',
      zero: 'élèves inscrits',
    );
    return '$_temp0';
  }

  @override
  String insTdbAddedToday(String count) {
    return '+$count aujourd’hui';
  }

  @override
  String insTdbAddedWeek(String count) {
    return '+$count cette semaine';
  }

  @override
  String insTdbAsOf(String date) {
    return 'au $date';
  }

  @override
  String get insTdbGaugeGirls => 'Filles';

  @override
  String insTdbGaugeGirlsDetail(
    int girlsCount,
    int boysCount,
    String girls,
    String boys,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      girlsCount,
      locale: localeName,
      other: '$girls filles',
      one: '1 fille',
      zero: '0 fille',
    );
    String _temp1 = intl.Intl.pluralLogic(
      boysCount,
      locale: localeName,
      other: '$boys garçons',
      one: '1 garçon',
      zero: '0 garçon',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get insTdbGaugeNew => 'Nouveaux élèves';

  @override
  String insTdbGaugeNewDetail(String newCount, String former) {
    return '$newCount nouveaux · $former anciens';
  }

  @override
  String get insTdbGaugeComplete => 'Dossiers complets';

  @override
  String insTdbGaugeCompleteDetail(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown dossiers à compléter',
      one: '1 dossier à compléter',
      zero: 'aucun dossier à compléter',
    );
    return '$_temp0';
  }

  @override
  String insTdbPercent(String value) {
    return '$value %';
  }

  @override
  String insTdbBannerA11y(
    String count,
    String year,
    String date,
    int girls,
    int newPercent,
    int complete,
  ) {
    return '$count élèves inscrits pour l’année $year, au $date. $girls % de filles, $newPercent % de nouveaux élèves, $complete % de dossiers complets.';
  }

  @override
  String insTdbOffline(String date, String time) {
    return 'Hors ligne · chiffres du $date à $time. Les exports attendent le réseau.';
  }

  @override
  String get insTdbTabOverview => 'Vue d’ensemble';

  @override
  String get insTdbTabOverviewShort => 'Ensemble';

  @override
  String get insTdbTabStudents => 'Élèves';

  @override
  String get insTdbTabReenrollment => 'Réinscription';

  @override
  String get insTdbTabsLabel => 'Sections du tableau de bord';

  @override
  String get insTdbRefreshFailed =>
      'Le tableau de bord n’a pas pu être relu ; les chiffres affichés sont ceux d’avant.';

  @override
  String get insTdbToProcessTitle => 'À traiter';

  @override
  String insTdbToProcessSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count points, du plus urgent au moins urgent. Touchez un point pour voir les élèves concernés.',
      one: '1 point. Touchez-le pour voir les élèves concernés.',
    );
    return '$_temp0';
  }

  @override
  String get insTdbNothingToProcess =>
      'Rien à traiter : tous les dossiers sont complets.';

  @override
  String insTdbPointNoGuardian(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown élèves sans tuteur',
      one: '1 élève sans tuteur',
    );
    return '$_temp0';
  }

  @override
  String get insTdbPointNoGuardianDetail =>
      'Aucun numéro : ni relance des paiements, ni portail parent.';

  @override
  String insTdbPointReenrollment(int count, String shown, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown élèves de $year pas encore réinscrits',
      one: '1 élève de $year pas encore réinscrit',
    );
    return '$_temp0';
  }

  @override
  String insTdbPointReenrollmentDetail(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dans $days jours',
      one: 'demain',
      zero: 'aujourd’hui',
    );
    return 'Passage automatique en « Non réinscrit » le $date, $_temp0.';
  }

  @override
  String get insTdbPointReenrollmentNoDate =>
      'Élèves de l’an dernier pas encore revenus.';

  @override
  String insTdbPointIncomplete(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown dossiers à compléter',
      one: '1 dossier à compléter',
    );
    return '$_temp0';
  }

  @override
  String insTdbPointIncompleteDetail(String list) {
    return 'Il manque : $list. Ces élèves sont facturés normalement.';
  }

  @override
  String insTdbGapInline(String label, String count) {
    return '$label ($count)';
  }

  @override
  String get insTdbGapGuardianInline => 'tuteur';

  @override
  String get insTdbGapAddressInline => 'adresse';

  @override
  String get insTdbGapPreviousYearInline => 'année précédente';

  @override
  String get insTdbGapFirstNameInline => 'prénom';

  @override
  String get insTdbGapBirthDateInline => 'date de naissance';

  @override
  String get insTdbGapBirthPlaceInline => 'lieu de naissance';

  @override
  String get insTdbGapNationalityInline => 'nationalité';

  @override
  String get insTdbGapGuardian => 'Tuteur';

  @override
  String get insTdbGapGuardianHint => 'aucun tuteur avec un numéro valide';

  @override
  String get insTdbGapAddress => 'Adresse';

  @override
  String get insTdbGapAddressHint => 'commune ou quartier manquant';

  @override
  String get insTdbGapPreviousYear => 'Année précédente';

  @override
  String get insTdbGapPreviousYearHint => 'école et classe de l’an dernier';

  @override
  String get insTdbGapFirstName => 'Prénom';

  @override
  String get insTdbGapFirstNameHint => 'prénom de l’élève';

  @override
  String get insTdbGapBirthDate => 'Date de naissance';

  @override
  String get insTdbGapBirthDateHint => 'date de naissance de l’élève';

  @override
  String get insTdbGapBirthPlace => 'Lieu de naissance';

  @override
  String get insTdbGapNationality => 'Nationalité';

  @override
  String get insTdbGapBirthPlaceHint => 'lieu de naissance de l’élève';

  @override
  String get insTdbGapNationalityHint => 'nationalité de l’élève';

  @override
  String insTdbPointDrafts(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$shown inscriptions commencées sur cet appareil, pas encore confirmées',
      one: '1 inscription commencée sur cet appareil, pas encore confirmée',
    );
    return '$_temp0';
  }

  @override
  String get insTdbPointDraftsDetail =>
      'Brouillons à terminer dans Première inscription. Ces élèves ne comptent pas encore dans l’effectif.';

  @override
  String insTdbPointArrears(int count, String shown, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown élèves avec des arriérés de $year',
      one: '1 élève avec des arriérés de $year',
    );
    return '$_temp0';
  }

  @override
  String insTdbPointArrearsDetail(String amounts) {
    return '$amounts au total. Les arriérés ne bloquent pas la réinscription.';
  }

  @override
  String get insTdbLastYear => 'l’an dernier';

  @override
  String insTdbPointDeactivated(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown élèves désactivés',
      one: '1 élève désactivé',
    );
    return '$_temp0';
  }

  @override
  String get insTdbPointDeactivatedDetail =>
      'Toujours inscrits, mais hors appels, notes et facturation à venir.';

  @override
  String get insTdbSeeStudents => 'Voir les élèves';

  @override
  String get insTdbSeeFiles => 'Voir les dossiers';

  @override
  String get insTdbSeeDrafts => 'Voir les brouillons';

  @override
  String get insTdbSeeReenrollment => 'Voir la réinscription';

  @override
  String get insTdbMissingShow => 'Ce qui manque, en détail';

  @override
  String get insTdbMissingHide => 'Masquer le détail';

  @override
  String get insTdbMissingNote =>
      'Un même dossier peut manquer de plusieurs informations : les nombres ne s’additionnent pas.';

  @override
  String get insTdbClassesTitle => 'Effectif par classe';

  @override
  String insTdbClassesSubtitle(String count) {
    return 'Les $count élèves inscrits, par cycle. Dépliez un cycle pour voir ses classes ; touchez une classe pour voir ses élèves.';
  }

  @override
  String get insTdbExpandAll => 'Tout déplier';

  @override
  String get insTdbCollapseAll => 'Tout replier';

  @override
  String get insTdbColCycleClass => 'Cycle et classe';

  @override
  String get insTdbColCycleClassShort => 'Cycle · classe';

  @override
  String get insTdbColGirls => 'Filles';

  @override
  String get insTdbColBoys => 'Garçons';

  @override
  String get insTdbColTotal => 'Effectif';

  @override
  String get insTdbColNew => 'Nouveaux';

  @override
  String get insTdbColFormer => 'Anciens';

  @override
  String get insTdbColIncomplete => 'À compléter';

  @override
  String get insTdbColNoGuardian => 'Sans tuteur';

  @override
  String get insTdbColArrears => 'Arriérés';

  @override
  String insTdbCycleClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 classe',
    );
    return '$_temp0';
  }

  @override
  String insTdbCycleMeta(String classes, int percent) {
    return '$classes · $percent %';
  }

  @override
  String get insTdbUnassigned => 'Non affectés';

  @override
  String get insTdbUnassignedHint => 'élèves sans classe';

  @override
  String get insTdbSchoolTotal => 'Total école';

  @override
  String get insTdbSchoolTotalShort => 'École';

  @override
  String insTdbSchoolGirls(String count, int percent) {
    return '$count filles · $percent %';
  }

  @override
  String insTdbSchoolBoys(String count, int percent) {
    return '$count garçons · $percent %';
  }

  @override
  String get insTdbClassesNarrowNote =>
      'Nouveaux, anciens et dossiers par classe : sur un écran plus large, ou dans l’export.';

  @override
  String insTdbMirrorA11y(String girls, String boys) {
    return '$girls filles, $boys garçons';
  }

  @override
  String get insTdbNone => '—';

  @override
  String insTdbCycleA11y(String label, String classes, String total) {
    return '$label, $classes, effectif $total';
  }

  @override
  String insTdbClassA11y(String name, String total) {
    return '$name, effectif $total. Voir ses élèves.';
  }

  @override
  String get insTdbClassesExportRef => 'Effectif par classe et par sexe';

  @override
  String insTdbExportRefNumber(String number) {
    return 'Pièce $number';
  }

  @override
  String get insTdbExportsOffline => 'Les exports attendent le réseau.';

  @override
  String get insTdbRhythmTitle => 'Rythme des inscriptions';

  @override
  String insTdbRhythmHourly(String date) {
    return 'Heure par heure, $date';
  }

  @override
  String insTdbRhythmDaily(String from, String to) {
    return 'Jour par jour, du $from au $to';
  }

  @override
  String insTdbRhythmWeekly(String date) {
    return 'Semaine par semaine depuis le $date';
  }

  @override
  String insTdbRhythmTodayRelief(String text) {
    return '$text · aujourd’hui en relief';
  }

  @override
  String insTdbRhythmWeekRelief(String text) {
    return '$text · semaine en cours en relief';
  }

  @override
  String get insTdbPeriodToday => 'Aujourd’hui';

  @override
  String get insTdbPeriodWeek => 'Cette semaine';

  @override
  String get insTdbPeriodMonth => 'Ce mois';

  @override
  String get insTdbPeriodOpening => 'Depuis l’ouverture';

  @override
  String get insTdbPeriodCustom => 'Période précise';

  @override
  String get insTdbPeriodLabel => 'Période';

  @override
  String get insTdbLegendNew => 'Nouveaux élèves';

  @override
  String get insTdbLegendFormer => 'Anciens élèves';

  @override
  String get insTdbLegendHeadcount => 'Effectif de l’école (échelle de droite)';

  @override
  String get insTdbFigureEnrolled => 'Inscrits';

  @override
  String get insTdbFigureNew => 'Nouveaux';

  @override
  String get insTdbFigureFormer => 'Anciens';

  @override
  String get insTdbLatestTitle => 'Dernières inscriptions';

  @override
  String get insTdbLatestNew => 'Nouvel élève';

  @override
  String get insTdbLatestFormer => 'Ancien élève';

  @override
  String get insTdbLatestNone => 'Aucune sur la période.';

  @override
  String insTdbSeePeriod(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $shown inscriptions de la période',
      one: 'Voir l’inscription de la période',
    );
    return '$_temp0';
  }

  @override
  String get insTdbRhythmEmpty => 'Aucune inscription sur cette période.';

  @override
  String insTdbUnknownHour(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown inscriptions sans heure connue',
      one: '1 inscription sans heure connue',
    );
    return '$_temp0';
  }

  @override
  String insTdbHourLabel(int hour) {
    return '${hour}h';
  }

  @override
  String insTdbTimeLabel(String hour, String minute) {
    return '${hour}h$minute';
  }

  @override
  String insTdbChartA11y(String count, String headcount) {
    return 'Rythme des inscriptions : $count inscriptions sur la période, effectif de l’école $headcount.';
  }

  @override
  String insTdbTipNew(String count) {
    return 'Nouveaux : $count';
  }

  @override
  String insTdbTipFormer(String count) {
    return 'Anciens : $count';
  }

  @override
  String insTdbTipHeadcount(String count) {
    return 'Effectif en fin de tranche : $count';
  }

  @override
  String insTdbWeekLabel(int n) {
    return 'Sem. $n';
  }

  @override
  String insTdbWeekTip(int n, String date) {
    return 'Sem. $n · semaine du $date';
  }

  @override
  String get insTdbRhythmFailed => 'Le rythme n’a pas pu être lu.';

  @override
  String get insTdbRetry => 'Réessayer';

  @override
  String get insTdbDayMon => 'lun';

  @override
  String get insTdbDayLongMon => 'lundi';

  @override
  String get insTdbDayTue => 'mar';

  @override
  String get insTdbDayLongTue => 'mardi';

  @override
  String get insTdbDayWed => 'mer';

  @override
  String get insTdbDayLongWed => 'mercredi';

  @override
  String get insTdbDayThu => 'jeu';

  @override
  String get insTdbDayLongThu => 'jeudi';

  @override
  String get insTdbDayFri => 'ven';

  @override
  String get insTdbDayLongFri => 'vendredi';

  @override
  String get insTdbDaySat => 'sam';

  @override
  String get insTdbDayLongSat => 'samedi';

  @override
  String get insTdbDaySun => 'dim';

  @override
  String get insTdbDayLongSun => 'dimanche';

  @override
  String insTdbDayLabel(String weekday, int day) {
    return '$weekday $day';
  }

  @override
  String insTdbLongDayWithWeekday(String weekday, String date) {
    return '$weekday $date';
  }

  @override
  String get insTdbStudentsTitle => 'Liste nominative';

  @override
  String get insTdbStudentsHint =>
      'Les plus récemment inscrits d’abord · touchez un élève pour ouvrir son dossier';

  @override
  String insTdbStudentsSubtitle(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$shown élèves · les plus récemment inscrits d’abord · touchez un élève pour ouvrir son dossier',
      one:
          '1 élève · les plus récemment inscrits d’abord · touchez un élève pour ouvrir son dossier',
    );
    return '$_temp0';
  }

  @override
  String insTdbStudentsSubtitleOf(int count, String shown, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$shown élèves sur $total · les plus récemment inscrits d’abord · touchez un élève pour ouvrir son dossier',
      one:
          '1 élève sur $total · les plus récemment inscrits d’abord · touchez un élève pour ouvrir son dossier',
    );
    return '$_temp0';
  }

  @override
  String get insTdbStudentsExportRef => 'Liste nominative des inscrits';

  @override
  String get insTdbSearchLabel => 'Rechercher';

  @override
  String get insTdbSearchHint => 'Élève ou tuteur';

  @override
  String get insTdbFilterClass => 'Classe';

  @override
  String get insTdbFilterType => 'Type';

  @override
  String get insTdbFilterGender => 'Genre';

  @override
  String get insTdbFilterDossier => 'Dossier';

  @override
  String get insTdbFilterMissing => 'Il manque';

  @override
  String get insTdbFilterGuardian => 'Tuteur';

  @override
  String get insTdbFilterArrears => 'Arriérés';

  @override
  String get insTdbAll => 'Tous';

  @override
  String get insTdbAllFeminine => 'Toutes';

  @override
  String get insTdbGenderGirl => 'Fille';

  @override
  String get insTdbGenderBoy => 'Garçon';

  @override
  String get insTdbDossierComplete => 'Complet';

  @override
  String get insTdbDossierIncomplete => 'À compléter';

  @override
  String get insTdbDossierDeactivated => 'Désactivé';

  @override
  String get insTdbGuardianWith => 'Avec tuteur';

  @override
  String get insTdbGuardianWithout => 'Sans tuteur';

  @override
  String get insTdbArrearsWith => 'Avec arriérés';

  @override
  String get insTdbArrearsUpToDate => 'À jour';

  @override
  String insTdbChipSearch(String text) {
    return '« $text »';
  }

  @override
  String get insTdbChipGirls => 'Filles';

  @override
  String get insTdbChipBoys => 'Garçons';

  @override
  String get insTdbChipComplete => 'Dossiers complets';

  @override
  String get insTdbChipIncomplete => 'Dossiers à compléter';

  @override
  String get insTdbChipDeactivated => 'Élèves désactivés';

  @override
  String insTdbChipMissing(String gap) {
    return 'Il manque : $gap';
  }

  @override
  String get insTdbChipToday => 'Inscrits aujourd’hui';

  @override
  String get insTdbChipWeek => 'Inscrits cette semaine';

  @override
  String get insTdbChipMonth => 'Inscrits ce mois';

  @override
  String get insTdbChipOpening => 'Inscrits depuis l’ouverture';

  @override
  String get insTdbChipPeriod => 'Inscrits sur la période';

  @override
  String insTdbChipOn(String date) {
    return 'Inscrits le $date';
  }

  @override
  String insTdbChipRange(String from, String to) {
    return 'Inscrits du $from au $to';
  }

  @override
  String get insTdbRemoveFilter => 'Retirer ce filtre';

  @override
  String get insTdbClearAll => 'Tout effacer';

  @override
  String get insTdbStudentsEmpty =>
      'Aucun élève ne correspond à ces critères. Retirez un filtre.';

  @override
  String insTdbStudentsRange(int from, int to, int total) {
    return '$from–$to sur $total élèves';
  }

  @override
  String get insTdbColStudent => 'Élève';

  @override
  String get insTdbColClassroom => 'Classe';

  @override
  String get insTdbColType => 'Type';

  @override
  String get insTdbColGuardian => 'Tuteur';

  @override
  String get insTdbColDossier => 'Dossier';

  @override
  String insTdbOpenFile(String name) {
    return 'Ouvrir le dossier de $name';
  }

  @override
  String insTdbEnrolledGirl(String date) {
    return 'Fille · inscrite le $date';
  }

  @override
  String insTdbEnrolledBoy(String date) {
    return 'Garçon · inscrit le $date';
  }

  @override
  String insTdbEnrolledOn(String date) {
    return 'Inscrit le $date';
  }

  @override
  String insTdbMissingList(String list) {
    return 'Manque : $list';
  }

  @override
  String insTdbArrearsLine(String amount) {
    return 'Arriéré : $amount';
  }

  @override
  String get insTdbNoClass => 'Sans classe';

  @override
  String get insTdbReRateTitle => 'Taux de réinscription';

  @override
  String insTdbReRateSubtitle(String previous, String current) {
    return 'Anciens élèves de $previous revenus en $current';
  }

  @override
  String insTdbReCountdown(int days) {
    return 'J – $days';
  }

  @override
  String get insTdbReToday => 'Aujourd’hui';

  @override
  String get insTdbRePassed => 'Passage effectué';

  @override
  String insTdbReCountdownText(String date) {
    return 'Le $date, les élèves encore en attente passeront automatiquement en « Non réinscrit ». Les ajournés n’y passent pas.';
  }

  @override
  String insTdbRePassedText(String date) {
    return 'Le $date, les élèves encore en attente sont passés en « Non réinscrit ». Les ajournés n’y sont pas passés.';
  }

  @override
  String get insTdbReNoDeadline =>
      'Aucune date de passage en « Non réinscrit » n’est fixée.';

  @override
  String insTdbReRateA11y(int percent) {
    return '$percent % des anciens élèves réinscrits';
  }

  @override
  String get insTdbReSituationsTitle => 'Où en sont les anciens élèves';

  @override
  String get insTdbReSituationsSubtitle =>
      'Chaque élève attendu est dans une seule de ces trois situations.';

  @override
  String get insTdbReExpected => 'Attendus';

  @override
  String insTdbReExpectedHint(String previous) {
    return 'élèves de $previous, hors dernière classe';
  }

  @override
  String get insTdbReReenrolled => 'Réinscrits';

  @override
  String insTdbReReenrolledHint(int percent) {
    return '$percent % des attendus';
  }

  @override
  String get insTdbRePending => 'Pas encore réinscrits';

  @override
  String get insTdbReNotReenrolled => 'Non réinscrits';

  @override
  String get insTdbReToChaseHint => 'à relancer';

  @override
  String get insTdbReAdjourned => 'Ajournés';

  @override
  String get insTdbReAdjournedHint => 'seconde session · comptés à part';

  @override
  String get insTdbReClassesTitle => 'Réinscription par classe';

  @override
  String get insTdbReClassesSubtitle =>
      'Classe de l’an dernier, classe visée cette année. Vert dès 80 %, rouge sous 60 %. Touchez une classe pour voir ses élèves à relancer.';

  @override
  String insTdbReClassRatio(int reenrolled, int expected) {
    return '$reenrolled/$expected';
  }

  @override
  String insTdbReClassToChase(int count) {
    return '$count à relancer';
  }

  @override
  String insTdbReClassAdjourned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ajournés',
      one: '1 ajourné',
    );
    return '$_temp0';
  }

  @override
  String get insTdbReNoClass => 'Sans classe l’an dernier';

  @override
  String insTdbReClassA11y(String from, String to, int percent, String detail) {
    return '$from, vers $to : $percent % réinscrits, $detail';
  }

  @override
  String get insTdbRePendingTitle => 'À relancer';

  @override
  String insTdbRePendingSubtitle(int count, String shown, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown élèves',
      one: '1 élève',
      zero: 'Aucun élève',
    );
    return '$_temp0 · $status';
  }

  @override
  String get insTdbRePendingStatus => 'pas encore réinscrit';

  @override
  String get insTdbReNotReenrolledStatus => 'non réinscrit';

  @override
  String insTdbRePendingInClass(String text, String className) {
    return '$text · $className';
  }

  @override
  String get insTdbReOpenModule => 'Ouvrir la Réinscription';

  @override
  String get insTdbRePendingPill => 'Pas encore réinscrit';

  @override
  String get insTdbReNotReenrolledPill => 'Non réinscrit';

  @override
  String insTdbRePendingLine(String level, String year, String target) {
    return '$level en $year → $target';
  }

  @override
  String insTdbRePendingLineNoTarget(String level, String year) {
    return '$level en $year';
  }

  @override
  String get insTdbNoStudentsTitle => 'Aucun élève inscrit pour l’instant';

  @override
  String get insTdbNoStudentsOpen => 'Ouvrir Première inscription';

  @override
  String insTdbNoStudentsBody(String year) {
    return 'Les inscriptions de l’année $year apparaîtront ici dès la première.';
  }

  @override
  String get insTdbReNothingTitle => 'Aucune réinscription à suivre';

  @override
  String get insTdbReNothingBody =>
      'L’année précédente n’est pas encore dans Eteelo : la réinscription se suivra ici à partir de l’an prochain.';

  @override
  String get insTdbRePendingEmpty => 'Aucun élève à relancer.';

  @override
  String get insTdbRePendingEmptyClass =>
      'Aucun élève à relancer dans cette classe.';

  @override
  String get insTdbRePendingExportRef => 'Élèves à relancer';

  @override
  String get feTitle => 'Première inscription';

  @override
  String feSchoolYear(String year) {
    return 'Année scolaire $year';
  }

  @override
  String get feNewEnrollment => 'Nouvelle inscription';

  @override
  String get feSearchTitle => 'Rechercher un élève';

  @override
  String get feSearchSubtitle =>
      'Par cycle et niveau, puis nom, post-nom et prénom. Entrée pour lancer.';

  @override
  String get feCycle => 'Cycle';

  @override
  String get feAllCycles => 'Tous les cycles';

  @override
  String get feLevel => 'Niveau';

  @override
  String get feAllLevels => 'Tous les niveaux';

  @override
  String get feDossier => 'Dossier';

  @override
  String get feAllDossiers => 'Tous les dossiers';

  @override
  String get feDossierDraft => 'Brouillon';

  @override
  String get feDossierComplete => 'Complet';

  @override
  String get feDossierIncomplete => 'À compléter';

  @override
  String get feDossierWithoutGuardian => 'Sans tuteur';

  @override
  String get feDossierDeactivated => 'Désactivé';

  @override
  String get feLastName => 'Nom';

  @override
  String get feSurname => 'Post-nom';

  @override
  String get feFirstName => 'Prénom';

  @override
  String get feSearchAction => 'Rechercher';

  @override
  String get feMoreCriteria => 'Matricule, période d’inscription';

  @override
  String get feLessCriteria => 'Moins de critères';

  @override
  String get feMatricule => 'Matricule';

  @override
  String get feEnrolled => 'Inscrits';

  @override
  String get fePeriodYear => 'Toute l’année';

  @override
  String get fePeriodWeek => 'Cette semaine';

  @override
  String get fePeriodDay => 'Aujourd’hui';

  @override
  String get feCriteria => 'Critères :';

  @override
  String get feClearAll => 'Tout effacer';

  @override
  String feChip(String label, String value) {
    return '$label $value';
  }

  @override
  String feChipRemove(String label) {
    return 'Retirer le critère $label';
  }

  @override
  String get feLists => 'Listes';

  @override
  String get feList => 'Liste';

  @override
  String get feListAll => 'Tous les élèves';

  @override
  String get feListDrafts => 'Brouillons à terminer';

  @override
  String get feListComplete => 'Dossiers complets';

  @override
  String get feListIncomplete => 'Dossiers à compléter';

  @override
  String get feListWithoutGuardian => 'Sans tuteur';

  @override
  String get feListDeactivated => 'Désactivés';

  @override
  String get feGapGuardian => 'Tuteur';

  @override
  String get feGapAddress => 'Adresse';

  @override
  String get feGapPreviousYear => 'Année précédente';

  @override
  String get feGapFirstName => 'Prénom';

  @override
  String get feGapBirthDate => 'Date de naissance';

  @override
  String get feGapBirthPlace => 'Lieu de naissance';

  @override
  String get feGapNationality => 'Nationalité';

  @override
  String get feListsFooter =>
      'Les dossiers à compléter sont inscrits et facturés normalement.';

  @override
  String feListWithCount(String label, String count) {
    return '$label · $count';
  }

  @override
  String feStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
      zero: '0 élève',
    );
    return '$_temp0';
  }

  @override
  String feMatchCount(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves sur $total',
      one: '1 élève sur $total',
      zero: '0 élève sur $total',
    );
    return '$_temp0';
  }

  @override
  String get feSearching => 'Recherche…';

  @override
  String get feListDraftsHint =>
      'inscriptions commencées, pas encore confirmées';

  @override
  String get feListIncompleteHint => 'inscrits et facturés normalement';

  @override
  String get feNewestFirst => 'Les plus récents d’abord';

  @override
  String get feViewList => 'Liste';

  @override
  String get feViewByLevel => 'Par classe';

  @override
  String get feSortBy => 'Trier par';

  @override
  String get feSortNewest => 'Plus récents';

  @override
  String get feSortMatricule => 'Matricule';

  @override
  String get feSortName => 'Nom';

  @override
  String get feSortClassroom => 'Classe';

  @override
  String get feSearchExpand => 'Déplier la recherche';

  @override
  String get feSearchCollapse => 'Replier la recherche';

  @override
  String get feColMatricule => 'Matricule';

  @override
  String get feColStudentClass => 'Élève · classe';

  @override
  String get feColStudentFull => 'Élève · matricule · classe';

  @override
  String get feColStudent => 'Élève';

  @override
  String get feColClassroom => 'Classe';

  @override
  String get feColGuardian => 'Tuteur';

  @override
  String get feColDossier => 'Dossier';

  @override
  String get feColFees => 'Frais de l’année';

  @override
  String get feColActions => 'Actions';

  @override
  String get feGirl => 'Fille';

  @override
  String get feBoy => 'Garçon';

  @override
  String feAge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String get feFirstNameMissing => 'prénom à compléter';

  @override
  String get feNoClassroom => 'Niveau non choisi';

  @override
  String feDraftStep(int step, int total) {
    return 'Brouillon · étape $step/$total';
  }

  @override
  String get feStartedToday => 'commencé aujourd’hui';

  @override
  String get feStartedYesterday => 'commencé hier';

  @override
  String feStartedDaysAgo(int count) {
    return 'commencé il y a $count jours';
  }

  @override
  String get feResume => 'Reprendre';

  @override
  String get fePrintSheet => 'Imprimer la fiche d’inscription';

  @override
  String get feDeactivate => 'Désactiver l’élève';

  @override
  String get feSeeFile => 'Voir le dossier';

  @override
  String get feAlreadyDeactivated => 'Élève désactivé';

  @override
  String feSelectRow(String name) {
    return 'Sélectionner $name';
  }

  @override
  String get feSelectPage => 'Tout sélectionner sur la page';

  @override
  String fePageRange(String from, String to, String total) {
    return '$from–$to sur $total';
  }

  @override
  String get feEmptyTitle => 'Aucun élève inscrit pour l’instant';

  @override
  String get feEmptyBody =>
      'Commencez par une première inscription : l’assistant vous guide étape par étape.';

  @override
  String get feNoMatchTitle => 'Aucun élève ne correspond';

  @override
  String get feNoMatchBodyIdentity =>
      'Vérifiez le matricule ou l’orthographe. Si l’élève n’est pas encore enregistré, inscrivez-le.';

  @override
  String get feNoMatchBodyOther =>
      'Retirez un critère ou choisissez une autre liste.';

  @override
  String get feEnrollThis => 'Inscrire cet élève';

  @override
  String get feClearCriteria => 'Effacer les critères';

  @override
  String feGroupDrafts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count brouillons',
      one: '1 brouillon',
    );
    return '$_temp0';
  }

  @override
  String feGroupIncomplete(int count) {
    return '$count à compléter';
  }

  @override
  String feGroupWithoutGuardian(int count) {
    return '$count sans tuteur';
  }

  @override
  String feGroupToggle(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '$level : $_temp0';
  }

  @override
  String feSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves sélectionnés',
      one: '1 élève sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get feSelectionPrint => 'Imprimer les fiches';

  @override
  String feSelectionDeactivate(int count) {
    return 'Désactiver ($count)';
  }

  @override
  String get feSelectionCancel => 'Annuler';

  @override
  String get feSheetsTooMany => '100 fiches au plus par impression';

  @override
  String get feSelectionExportTooMany => '500 élèves au plus par export';

  @override
  String get feNeedsNetwork => 'Disponible en ligne seulement';

  @override
  String feSheetsWaitingSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fiches attendent l’envoi de l’inscription',
      one: '1 fiche attend l’envoi de l’inscription',
    );
    return '$_temp0';
  }

  @override
  String feSheetsNotCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dossiers encore en cours ne s’impriment pas',
      one: '1 dossier encore en cours ne s’imprime pas',
    );
    return '$_temp0';
  }

  @override
  String get feSheetsTitle => 'Fiches d’inscription';

  @override
  String feSheetsReference(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fiches',
      one: '1 fiche',
    );
    return '$_temp0';
  }

  @override
  String feExportTitle(String list) {
    return 'Première inscription — $list';
  }

  @override
  String get feExportSelectionTitle => 'Première inscription — sélection';

  @override
  String get feExportReference => 'Liste des élèves';

  @override
  String feExportReferenceNumber(String number) {
    return 'Pièce n° $number';
  }

  @override
  String feExportNotIncluded(int count) {
    return 'Les brouillons et les inscriptions pas encore envoyées ($count) n’y figurent pas';
  }

  @override
  String get feDocRefusedTitle => 'Aucune fiche n’a été imprimée';

  @override
  String feDocRefusedBody(String names) {
    return 'Ces dossiers ne s’impriment pas encore : $names. Retirez-les de la sélection, puis relancez l’impression.';
  }

  @override
  String get feDocBusyTitle => 'Un document est déjà en préparation';

  @override
  String get feDocBusy => 'Patientez quelques secondes, puis réessayez.';

  @override
  String get feDocNetworkTitle => 'Pas de connexion';

  @override
  String get feDocNetwork =>
      'Le document se prépare sur le serveur : reconnectez la tablette, puis réessayez.';

  @override
  String get feDocUnauthorizedTitle => 'Session expirée';

  @override
  String get feDocUnauthorized => 'Reconnectez-vous pour préparer ce document.';

  @override
  String get feDocForbiddenTitle => 'Accès refusé';

  @override
  String get feDocForbidden =>
      'Votre compte n’a pas le droit de produire ce document.';

  @override
  String get feDocServerTitle => 'Le document n’a pas pu être préparé';

  @override
  String get feDocServer =>
      'Le serveur n’a pas répondu comme prévu. Réessayez dans un instant.';

  @override
  String feDocIncident(String code) {
    return 'Référence : $code';
  }

  @override
  String get feDeactivateInProgress =>
      'Dossier encore en cours : il se désactive une fois terminé';

  @override
  String get feReadFailedTitle => 'La liste n’a pas pu être lue';

  @override
  String get feReadFailed =>
      'La tablette n’a pas pu lire ses inscriptions. Réessayez ; si cela persiste, redémarrez l’application.';

  @override
  String feSelectionUnsentNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inscriptions pas encore envoyées peuvent ne pas y figurer',
      one: '1 inscription pas encore envoyée peut ne pas y figurer',
    );
    return '$_temp0';
  }

  @override
  String get feHideDeactivated => 'Masquer les désactivés';

  @override
  String feHideDeactivatedCount(int count) {
    return '($count)';
  }

  @override
  String get fePageSizeShow => 'Afficher';

  @override
  String get fePageSizePerPage => 'par page';

  @override
  String get fePageSizeLabel => 'Élèves par page';

  @override
  String feBornFemale(String date) {
    return 'née le $date';
  }

  @override
  String feBornMale(String date) {
    return 'né le $date';
  }

  @override
  String get feDiscardDraftTooltip => 'Supprimer ce brouillon';

  @override
  String feDiscardDraftSemantic(String student) {
    return 'Supprimer le brouillon de $student';
  }

  @override
  String get feDiscardDraftTitle => 'Supprimer ce brouillon ?';

  @override
  String get feDiscardDraftLead =>
      'La saisie commencée est effacée : identité, adresse, tuteurs et pièces jointes. Ce geste ne peut pas être annulé.';

  @override
  String feDiscardDraftStopped(
    String level,
    int step,
    int total,
    String stepName,
  ) {
    return '$level · arrêté à l’étape $step sur $total · $stepName';
  }

  @override
  String get feDiscardDraftNoCharge =>
      'L’élève n’était pas encore dans l’effectif : rien n’est facturé, rien n’est à rembourser.';

  @override
  String get feDiscardDraftKeep => 'Garder le brouillon';

  @override
  String get feDiscardDraftAction => 'Supprimer le brouillon';

  @override
  String feDiscardDraftDone(String student) {
    return 'Brouillon de $student supprimé.';
  }

  @override
  String get feDiscardDraftFailed =>
      'Le brouillon n’a pas pu être supprimé. Réessayez.';

  @override
  String get feDiscardDraftGone =>
      'Ce brouillon n’est plus à supprimer : il a été confirmé ou supprimé entre-temps. La liste est à jour.';

  @override
  String feLevelShown(String level) {
    return 'Classe $level affichée, triée par nom.';
  }

  @override
  String get asstModeNew => 'Première inscription · nouvelle';

  @override
  String get asstModeDraft => 'Première inscription · brouillon';

  @override
  String get asstModeConfirmed => 'Première inscription · confirmée';

  @override
  String get asstNewStudent => 'Nouvel élève';

  @override
  String get asstStepIdentity => 'Identité';

  @override
  String get asstStepAddress => 'Adresse';

  @override
  String get asstStepPreviousYear => 'Année précédente';

  @override
  String get asstStepTarget => 'Classe demandée';

  @override
  String get asstStepGuardians => 'Tuteurs';

  @override
  String get asstStepAttachments => 'Pièces';

  @override
  String get asstStepFees => 'Frais';

  @override
  String get asstStepReview => 'Vérifier';

  @override
  String get asstOptional => 'facultatif';

  @override
  String asstStepEyebrow(int n, String step) {
    return 'Étape $n sur 6 · $step';
  }

  @override
  String asstStepSemantics(int n, String step, String status) {
    return 'Étape $n, $step, $status';
  }

  @override
  String get asstStepStatusDone => 'terminée';

  @override
  String get asstStepStatusCurrent => 'en cours';

  @override
  String get asstStepStatusLocked => 'pas encore atteinte';

  @override
  String get asstStepStatusOpen => 'atteinte';

  @override
  String get asstTitleIdentity => 'Qui inscrivez-vous ?';

  @override
  String get asstTitleAddress => 'Où habite l’élève ?';

  @override
  String get asstTitlePreviousYear => 'Où était l’élève l’an dernier ?';

  @override
  String get asstTitleTarget => 'Dans quelle classe l’inscrivez-vous ?';

  @override
  String get asstTitleGuardians => 'Qui s’occupe de l’élève ?';

  @override
  String get asstTitleAttachments =>
      'Quels documents la famille a-t-elle apportés ?';

  @override
  String get asstTitleFees => 'Ce que l’année va coûter';

  @override
  String get asstTitleReview => 'Tout est juste ?';

  @override
  String get asstHelpIdentity =>
      'Comme sur l’acte de naissance. Le prénom et la photo peuvent attendre.';

  @override
  String get asstHelpAddress =>
      'Facultatif : utile pour joindre la famille et pour les statistiques par commune.';

  @override
  String get asstHelpPreviousYear =>
      'Facultatif : sert à proposer la bonne classe et à suivre les nouveaux élèves.';

  @override
  String get asstHelpTarget =>
      'Obligatoire : la classe fixe l’effectif et le barème des frais.';

  @override
  String get asstHelpGuardians =>
      'Facultatif, mais sans numéro de tuteur : ni relance des paiements, ni portail parent. Cherchez d’abord un parent déjà connu de l’école.';

  @override
  String get asstHelpAttachments =>
      'Facultatif : acte de naissance, bulletins… en photo ou en PDF. Ils peuvent être ajoutés plus tard.';

  @override
  String get asstHelpFees =>
      'D’après la classe demandée. À annoncer au parent avant de confirmer.';

  @override
  String get asstHelpReview =>
      'Relisez avec le parent, puis confirmez. La fiche se signe après la confirmation.';

  @override
  String get asstCancel => 'Annuler';

  @override
  String get asstPrevious => 'Précédent';

  @override
  String get asstContinue => 'Continuer';

  @override
  String get asstSkipStep => 'Passer cette étape';

  @override
  String get asstSkip => 'Passer';

  @override
  String get asstConfirm => 'Confirmer l’inscription';

  @override
  String get asstConfirming => 'Confirmation…';

  @override
  String asstMissing(String list) {
    return 'Il manque : $list.';
  }

  @override
  String get asstMissingLastName => 'nom';

  @override
  String get asstMissingSurname => 'post-nom';

  @override
  String get asstMissingDateOfBirth => 'date de naissance';

  @override
  String get asstBirthDateUnknown => 'Date de naissance inconnue';

  @override
  String get asstBirthPlaceUnknown => 'Lieu de naissance inconnu';

  @override
  String get asstBirthDateToComplete => 'À compléter';

  @override
  String get asstMissingBirthPlace => 'lieu de naissance';

  @override
  String get asstMissingNationality => 'nationalité';

  @override
  String get asstMissingGender => 'genre';

  @override
  String get asstMissingFirstName => 'prénom';

  @override
  String get asstMissingPreviousYear => 'année précédente';

  @override
  String get asstMissingGuardianPhone => 'numéro de tuteur';

  @override
  String get asstErrorTarget => 'Choisissez le cycle puis la classe.';

  @override
  String get asstErrorRate => 'La moyenne va de 0 à 100.';

  @override
  String get asstErrorGuardians =>
      'Un numéro de téléphone est incomplet ou déjà utilisé par un autre parent.';

  @override
  String get asstErrorBlockedByConfirm =>
      'Complétez cette étape avant de confirmer.';

  @override
  String get asstErrorConfirm =>
      'La confirmation a échoué : vérifiez la connexion, puis réessayez. Le brouillon est conservé.';

  @override
  String get asstSaveIdle =>
      'Le brouillon s’enregistre dès que le nom et le post-nom sont saisis.';

  @override
  String get asstSaveIdleShort => 'Pas encore de brouillon';

  @override
  String get asstSaving => 'Enregistrement du brouillon…';

  @override
  String get asstSavingShort => 'Enregistrement…';

  @override
  String asstSavedAt(String time) {
    return 'Brouillon enregistré à $time';
  }

  @override
  String asstSavedAtShort(String time) {
    return 'Brouillon · $time';
  }

  @override
  String get asstSavedOnOpen => 'Brouillon enregistré à l’ouverture';

  @override
  String get asstSaveFailed =>
      'Brouillon non enregistré : nouvel essai automatique.';

  @override
  String get asstSaveFailedShort => 'Non enregistré';

  @override
  String get asstPreviewTitle => 'Aperçu du dossier';

  @override
  String get asstPreviewMatricule => 'Matricule';

  @override
  String get asstPreviewMatriculeLater => 'à la confirmation';

  @override
  String get asstPreviewYearFees => 'Frais de l’année';

  @override
  String get asstPreviewGuardian => 'Tuteur';

  @override
  String get asstPreviewGuardianNone => 'aucun';

  @override
  String get asstPreviewBorn => 'Né(e) le';

  @override
  String get asstPreviewComplete => 'complète';

  @override
  String get asstPreviewNoFirstName => 'sans prénom';

  @override
  String get asstPreviewLater => 'à compléter plus tard';

  @override
  String get asstPreviewFirstSchool => 'première scolarisation';

  @override
  String get asstPreviewToChoose => 'à choisir';

  @override
  String get asstPreviewClassToChoose => 'classe à choisir';

  @override
  String get asstPreviewWithNumber => 'avec numéro';

  @override
  String get asstPreviewNoNumber => 'ni relance, ni portail parent';

  @override
  String asstPreviewIssues(String list) {
    return 'il manque : $list';
  }

  @override
  String asstPreviewRemaining(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il reste $n informations obligatoires avant de confirmer.',
      one: 'Il reste 1 information obligatoire avant de confirmer.',
    );
    return '$_temp0';
  }

  @override
  String asstPreviewRemainingShort(int n) {
    return '$n requis';
  }

  @override
  String get asstPreviewConfirmable =>
      'Confirmable maintenant : le dossier sera « Inscrit — à compléter », et l’élève facturé normalement.';

  @override
  String get asstPreviewReady => 'Dossier complet : prêt à confirmer.';

  @override
  String get asstPreviewExpand => 'Afficher l’aperçu du dossier';

  @override
  String get asstPreviewCollapse => 'Masquer l’aperçu du dossier';

  @override
  String get asstLeaveTitle => 'Quitter l’inscription ?';

  @override
  String get asstLeaveKept =>
      'Rien n’est perdu : la saisie est gardée en brouillon.';

  @override
  String get asstLeaveWhere =>
      'Reprenez-le plus tard depuis Première inscription › Brouillons à terminer.';

  @override
  String get asstLeaveHeadcount =>
      'L’élève ne compte pas dans l’effectif tant que l’inscription n’est pas confirmée.';

  @override
  String get asstLeaveKeepAction => 'Quitter, reprendre plus tard';

  @override
  String get asstLeaveStay => 'Continuer la saisie';

  @override
  String get asstLeaveSaving => 'Enregistrement en cours…';

  @override
  String get asstLeaveSavingAction => 'Quitter quand même';

  @override
  String get asstLeaveLostNoDraftHint =>
      'Saisissez au moins le nom et le post-nom pour garder un brouillon.';

  @override
  String get asstLeaveLostFailedHint =>
      'Restez sur la page : le brouillon se réenregistre dès le retour de la connexion.';

  @override
  String get asstLeaveLostTitle => 'Quitter sans enregistrer ?';

  @override
  String get asstLeaveLostWill => 'Sera perdu :';

  @override
  String get asstLeaveLostAction => 'Quitter et tout perdre';

  @override
  String get asstLeaveLostNoDraft =>
      'Aucun brouillon n’existe encore : il se crée dès que le nom et le post-nom sont saisis.';

  @override
  String get asstLeaveLostFailed =>
      'Le brouillon n’a pas pu être enregistré : la connexion est coupée.';

  @override
  String get asstPreviousSchoolName => 'Nom de l’école';

  @override
  String get asstPreviousAcademicYear => 'Année scolaire';

  @override
  String get asstPreviousCycle => 'Cycle';

  @override
  String get asstPreviousLevel => 'Classe';

  @override
  String get asstPreviousRate => 'Moyenne obtenue (%)';

  @override
  String get asstPreviousRank => 'Place dans la classe';

  @override
  String get asstPreviousPassed => 'A-t-il réussi son année ?';

  @override
  String get asstPreviousPassedYes => 'Oui, réussie';

  @override
  String get asstPreviousPassedNo => 'Non, il redouble';

  @override
  String asstTargetProposal(String previous, String proposed) {
    return 'L’an dernier en $previous : nous proposons $proposed.';
  }

  @override
  String get asstTargetRestore => 'Reprendre la proposition';

  @override
  String get asstTargetYear => 'Année scolaire';

  @override
  String get asstTargetCycle => 'Cycle';

  @override
  String get asstTargetLevel => 'Classe';

  @override
  String get asstTargetChooseCycleFirst => 'Choisissez d’abord le cycle';

  @override
  String get asstTargetFrozen =>
      'Réactivation : l’élève reprend sa classe de cette année.';

  @override
  String get asstFeesDueAtEnrollment => 'À payer à l’inscription';

  @override
  String asstFeesYearTotal(String level) {
    return 'Total de l’année · $level';
  }

  @override
  String asstFeesSchedule(String cycle, String year) {
    return 'barème $cycle $year';
  }

  @override
  String get asstFeesNote =>
      'Montants fixés par l’école pour ce cycle : ils ne se modifient pas ici. Le paiement se fait à la caisse après la confirmation.';

  @override
  String get asstFeesEmpty => 'Aucun frais n’est fixé pour cette classe.';

  @override
  String get asstFeesNoTarget => 'Choisissez d’abord la classe demandée.';

  @override
  String get asstFeesReadFailed => 'Le barème n’a pas pu être lu.';

  @override
  String get asstFeesWithheld =>
      'Votre compte ne voit pas le barème des frais.';

  @override
  String get asstFeesDetail => 'Voir le détail';

  @override
  String get asstReviewEdit => 'Modifier';

  @override
  String get asstReviewComplete => 'Compléter';

  @override
  String asstReviewFees(String due, String total, String cycle) {
    return '$due à payer à l’inscription · $total pour l’année ($cycle)';
  }

  @override
  String get asstReviewNone => '—';

  @override
  String asstReviewDocuments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pièces',
      one: '1 pièce',
      zero: 'aucune pièce',
    );
    return '$_temp0';
  }

  @override
  String get asstDoneTitle => 'Inscription confirmée';

  @override
  String get asstDoneComplete =>
      'Dossier complet. L’élève est dans l’effectif de la classe et facturé selon le barème.';

  @override
  String asstDoneToComplete(String list) {
    return 'Dossier enregistré « à compléter » : il manque $list. L’élève est dans l’effectif et facturé normalement.';
  }

  @override
  String get asstDoneMatriculeWaiting => 'Matricule en cours d’attribution…';

  @override
  String get asstDoneMatriculeAtSync =>
      'Matricule attribué à la synchronisation';

  @override
  String get asstDoneCash => 'Encaisser les frais d’inscription';

  @override
  String asstDoneCashHint(String amount) {
    return '$amount · frais d’inscription';
  }

  @override
  String get asstDoneCashNoFees => 'aucun frais d’inscription';

  @override
  String get asstDonePrint => 'Imprimer la fiche d’inscription';

  @override
  String get asstDonePrintHint => 'à signer par le parent';

  @override
  String get asstDonePrintWaiting => 'disponible après la synchronisation';

  @override
  String get asstDoneOpen => 'Ouvrir le dossier de l’élève';

  @override
  String get asstDoneOpenHint => 'consulter ou modifier';

  @override
  String get asstDoneNew => 'Nouvelle inscription';

  @override
  String get asstDoneNewHint => 'élève suivant au guichet';

  @override
  String get asstDoneBack => 'Retour à la liste';

  @override
  String get asstLoadFailed => 'Le brouillon n’a pas pu être lu.';

  @override
  String get asstClose => 'Fermer';

  @override
  String get asstSex => 'Genre';

  @override
  String get asstDateOfBirth => 'Date de naissance';

  @override
  String get asstDateInvalid => 'Date au format jj/mm/aaaa, pas dans le futur.';

  @override
  String get asstOpenCalendar => 'Ouvrir le calendrier';

  @override
  String get asstRequiredLegend => '* Champs obligatoires';

  @override
  String asstStepEyebrowOptional(int n, String step) {
    return 'Étape $n sur 6 · $step · facultative';
  }

  @override
  String asstTargetRecap(String year, String cycle, String total) {
    return 'Année $year · barème $cycle : $total par an';
  }

  @override
  String asstTargetRecapNoFees(String year) {
    return 'Année $year · aucun frais fixé pour cette classe';
  }

  @override
  String get asstFeesDueHint => 'frais d’inscription';

  @override
  String asstReviewBorn(String date, String place, String nationality) {
    return 'Né(e) le $date à $place · $nationality';
  }

  @override
  String get asstReviewNoGuardian =>
      'Aucun tuteur : ni relance des paiements, ni portail parent.';

  @override
  String get asstReviewAttachmentsTitle => 'Pièces jointes';

  @override
  String get asstReviewToCompleteLabel => 'Dossier « à compléter » :';

  @override
  String asstReviewToCompleteRest(String list) {
    return 'il manque $list. Vous pouvez confirmer maintenant : l’élève entre dans l’effectif et est facturé normalement.';
  }

  @override
  String get asstLoadFailedHint => 'Revenez à la liste et rouvrez-le.';

  @override
  String asstLeaveSummary(String level, int n, int total, String step) {
    return '$level · arrêté à l’étape $n sur $total · $step';
  }

  @override
  String asstLeaveSavedPill(String time) {
    return 'Enregistré à $time';
  }

  @override
  String get asstLeaveSavingPill => 'Enregistrement…';

  @override
  String get asstLeaveNotSavedPill => 'Non enregistré';

  @override
  String get asstLeaveWhereLead => 'Reprenez-le plus tard depuis ';

  @override
  String get asstLeaveWherePath =>
      'Première inscription › Brouillons à terminer';

  @override
  String get asstDocsBirthHint => 'ou jugement supplétif';

  @override
  String get asstDocsReportsTitle => 'Bulletins des classes passées';

  @override
  String asstDocsReportsHint(String level) {
    return 'Un bulletin par classe, d’après la classe demandée ($level).';
  }

  @override
  String get asstDocsReportsNone =>
      'Aucune classe passée dans ce cycle : pas de bulletin à demander.';

  @override
  String get asstDocsOtherHint =>
      'certificat de fréquentation, attestation de départ…';

  @override
  String get asstDocsToBring => 'À apporter';

  @override
  String get asstDocsFile => 'Fichier';

  @override
  String get asstDocsNote =>
      'Sur tablette, « Photographier » ouvre l’appareil photo. Les pièces manquantes peuvent être ajoutées plus tard depuis le dossier.';

  @override
  String get asstDocsPickFile => 'Choisir un fichier';

  @override
  String asstReviewBornGender(
    String gender,
    String date,
    String place,
    String nationality,
  ) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'MALE': 'Né',
      'FEMALE': 'Née',
      'other': 'Né(e)',
    });
    return '$_temp0 le $date à $place · $nationality';
  }

  @override
  String asstReviewBirthLine(String state) {
    return 'Acte de naissance : $state';
  }

  @override
  String get asstReviewBirthProvided => 'fourni';

  @override
  String asstReviewReportsLine(int filled, int total) {
    return 'Bulletins : $filled sur $total';
  }

  @override
  String get asstReviewBirthReceived => 'reçu';

  @override
  String get asstDoneOpenHintToComplete => 'pour compléter plus tard';

  @override
  String asstReturningTitle(String name) {
    return '$name est déjà un élève de l’école, désactivé';
  }

  @override
  String asstReturningDeactivatedOn(String date) {
    return 'Désactivé le $date';
  }

  @override
  String get asstReturningReactivateHint =>
      'Pour ne pas créer un deuxième élève, rattachez cette inscription à son dossier : matricule, historique, notes et paiements sont conservés, et l’élève est réactivé à la confirmation.';

  @override
  String get asstReturningReenrollHint =>
      'Pour ne pas créer un deuxième élève, rattachez cette inscription à son dossier : matricule et historique sont conservés, et l’élève est réinscrit cette année à la confirmation.';

  @override
  String get asstReturningAttach => 'Rattacher à son dossier';

  @override
  String get asstReturningNotSame => 'Ce n’est pas le même élève';

  @override
  String get asstReturningNeedsDirection =>
      'Seule la direction peut réactiver un élève : appelez-la pour rattacher ce dossier.';

  @override
  String asstReturningAttachedReactivate(String name) {
    return 'Rattaché au dossier de $name : matricule et historique conservés, réactivation à la confirmation.';
  }

  @override
  String asstReturningAttachedReenroll(String name) {
    return 'Rattaché au dossier de $name : matricule et historique conservés, réinscription à la confirmation.';
  }

  @override
  String get asstReturningNotOnTablet =>
      'Son dossier de cette année n’est pas encore sur la tablette : synchronisez, puis réessayez.';

  @override
  String get asstReturningAttachFailed =>
      'Le rattachement a échoué. Réessayez.';

  @override
  String get asstReturningReactivationFailed =>
      'La réactivation n’a pas pu être enregistrée : réactivez l’élève depuis son dossier.';

  @override
  String get asstReviewAttachedReactivate =>
      'Dossier rattaché · réactivé à la confirmation';

  @override
  String get asstReviewAttachedReenroll =>
      'Dossier rattaché · réinscrit à la confirmation';

  @override
  String asstDoneAnnounce(String name, String matricule) {
    return 'Inscription confirmée · $name · $matricule';
  }

  @override
  String get pdModeLabel => 'Première inscription · dossier de l’élève';

  @override
  String get pdSheet => 'Fiche d’inscription';

  @override
  String get pdSheetShort => 'Fiche';

  @override
  String get pdStatusComplete => 'Inscrit · dossier complet';

  @override
  String get pdStatusIncomplete => 'Inscrit — à compléter';

  @override
  String get pdStatusDeactivated => 'Désactivé';

  @override
  String get pdNewStudent => 'Nouvel élève';

  @override
  String get pdFormerStudent => 'Ancien élève';

  @override
  String pdYear(String year) {
    return 'Année $year';
  }

  @override
  String get pdNoPhoto => 'sans photo';

  @override
  String pdPhotoOf(String name) {
    return 'Photo de $name';
  }

  @override
  String get pdLandmarkAge => 'Âge';

  @override
  String pdAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
      zero: 'moins d’un an',
    );
    return '$_temp0';
  }

  @override
  String pdBornOn(String gender, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    String _temp0 = intl.Intl.selectLogic(gender, {
      'female': 'née le $dateString',
      'other': 'né le $dateString',
    });
    return '$_temp0';
  }

  @override
  String get pdLandmarkGuardian => 'Tuteur principal';

  @override
  String get pdGuardianNone => 'Aucun';

  @override
  String get pdGuardianNoneHint => 'ni relance, ni portail parent';

  @override
  String get pdLandmarkFees => 'Frais de l’année';

  @override
  String pdFeesDue(String amount) {
    return '$amount dus';
  }

  @override
  String get pdFeesUpToDate => 'À jour';

  @override
  String pdFeesPaidOf(String paid, String total) {
    return '$paid payés sur $total';
  }

  @override
  String get pdLandmarkAttachments => 'Pièces jointes';

  @override
  String get pdAttachBirthReceived => 'Acte : reçu';

  @override
  String get pdAttachBirthMissing => 'Acte : à apporter';

  @override
  String pdAttachReportCardsOf(int count, int expected) {
    return 'Bulletins : $count sur $expected';
  }

  @override
  String pdAttachReportCardsCount(int count) {
    return 'Bulletins : $count';
  }

  @override
  String get pdCall => 'Appeler';

  @override
  String pdCallName(String name) {
    return 'Appeler $name';
  }

  @override
  String get pdTodoTitle => 'À compléter';

  @override
  String get pdTodoBody => 'L’élève est inscrit et facturé normalement.';

  @override
  String get pdTodoNoGuardian =>
      'Sans tuteur : ni relance des paiements, ni portail parent.';

  @override
  String get pdTodoAddGuardian => 'Ajouter un tuteur';

  @override
  String pdTodoComplete(String gap) {
    return 'Compléter : $gap';
  }

  @override
  String get pdGapFirstName => 'prénom';

  @override
  String get pdGapBirthDate => 'date de naissance';

  @override
  String get pdGapBirthPlace => 'lieu de naissance';

  @override
  String get pdGapNationality => 'nationalité';

  @override
  String get pdGapCivilStatus => 'état civil';

  @override
  String get pdGapAddress => 'adresse';

  @override
  String get pdGapPreviousYear => 'année précédente';

  @override
  String get pdGapGuardian => 'tuteur';

  @override
  String get pdTodoHintFirstName => 'Prénom de l’élève';

  @override
  String get pdTodoHintBirthDate => 'Date de naissance de l’élève';

  @override
  String get pdTodoHintBirthPlace => 'Lieu de naissance de l’élève';

  @override
  String get pdTodoHintNationality => 'Nationalité de l’élève';

  @override
  String get pdTodoHintAddress => 'Commune et quartier';

  @override
  String get pdTodoHintPreviousYear => 'École et classe de l’an dernier';

  @override
  String get pdTodoHintGuardian => 'Un tuteur avec un numéro valide';

  @override
  String get pdSectionIdentity => 'Identité de l’élève';

  @override
  String get pdSectionAddress => 'Adresse';

  @override
  String get pdSectionSchooling => 'Scolarité';

  @override
  String get pdSectionGuardians => 'Parents et tuteurs';

  @override
  String get pdSectionAttachments => 'Pièces jointes';

  @override
  String get pdSectionAttachmentsHint => 'Facultatives ; photo ou fichier PDF';

  @override
  String get pdSectionFees => 'Frais de l’année';

  @override
  String pdSectionFeesHint(String cycle) {
    return 'Barème $cycle · les paiements et reçus sont dans le compte de l’élève (Finances)';
  }

  @override
  String get pdSectionFeesHintNoCycle =>
      'Les paiements et reçus sont dans le compte de l’élève (Finances)';

  @override
  String get pdSectionIncomplete => 'Section incomplète';

  @override
  String get pdEdit => 'Modifier';

  @override
  String get pdAdd => 'Ajouter';

  @override
  String pdEditSection(String section) {
    return 'Modifier : $section';
  }

  @override
  String get pdFieldLastName => 'Nom';

  @override
  String get pdFieldSurname => 'Post-nom';

  @override
  String get pdFieldFirstName => 'Prénom';

  @override
  String get pdFieldBirthDate => 'Date de naissance';

  @override
  String get pdFieldBirthPlace => 'Lieu de naissance';

  @override
  String get pdFieldSex => 'Genre';

  @override
  String get pdFieldNationality => 'Nationalité';

  @override
  String get pdFieldMatricule => 'Matricule';

  @override
  String pdBirthDateAge(String date, String age) {
    return '$date · $age';
  }

  @override
  String pdLongDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get pdSexBoy => 'Garçon';

  @override
  String get pdSexGirl => 'Fille';

  @override
  String get pdEmpty => '—';

  @override
  String get pdToComplete => 'À compléter';

  @override
  String get pdFieldCity => 'Ville';

  @override
  String get pdFieldDistrict => 'District';

  @override
  String get pdFieldMunicipality => 'Commune';

  @override
  String get pdFieldNeighborhood => 'Quartier';

  @override
  String get pdFieldAddressLine => 'Complément';

  @override
  String get pdEmptyAddress => 'Ajouter la commune et le quartier';

  @override
  String pdEmptyAddressCity(String city) {
    return 'ville : $city';
  }

  @override
  String get pdFirstSchooling => 'Première scolarisation';

  @override
  String get pdEmptyPreviousYear => 'Ajouter l’année précédente';

  @override
  String get pdEmptyGuardianHint =>
      'sans numéro : ni relance des paiements, ni portail parent';

  @override
  String get pdNotProvided => 'non fournie';

  @override
  String pdPreviousYearEyebrow(String year) {
    return 'Année précédente · $year';
  }

  @override
  String get pdPreviousYearEyebrowNoYear => 'Année précédente';

  @override
  String get pdAverage => 'Moyenne';

  @override
  String get pdRank => 'Place';

  @override
  String pdRankValue(int rank) {
    return '${rank}e';
  }

  @override
  String get pdYearResult => 'Année';

  @override
  String get pdValidated => 'validée';

  @override
  String get pdNotValidated => 'non validée';

  @override
  String pdPercent(String value) {
    return '$value %';
  }

  @override
  String pdTargetEyebrow(String year) {
    return 'Classe demandée · $year';
  }

  @override
  String pdEnrolledOn(String gender, String date) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'female': 'Inscrite le $date',
      'other': 'Inscrit le $date',
    });
    return '$_temp0';
  }

  @override
  String pdEnrolledOnBy(String gender, String date, String agent) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'female': 'Inscrite le $date par $agent',
      'other': 'Inscrit le $date par $agent',
    });
    return '$_temp0';
  }

  @override
  String pdGuardianRolePrimary(String relation) {
    return '$relation · principal';
  }

  @override
  String get pdAttachBirth => 'Acte de naissance';

  @override
  String get pdAttachReportCards => 'Bulletins';

  @override
  String get pdAttachOther => 'Autre pièce';

  @override
  String pdAttachFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$_temp0';
  }

  @override
  String get pdAttachRefused => 'refusée par le serveur';

  @override
  String get pdFeesPaid => 'Payé';

  @override
  String get pdFeesRemaining => 'Reste dû';

  @override
  String pdFeesOn(String total) {
    return 'sur $total';
  }

  @override
  String pdFeeLinePaid(String amount) {
    return '$amount payés';
  }

  @override
  String get pdFeeStatePaid => 'Payé';

  @override
  String get pdFeeStatePartial => 'Partiel';

  @override
  String get pdFeeStateUnpaid => 'À payer';

  @override
  String get pdFeesUnavailable => 'Barème non disponible';

  @override
  String get pdFeesUnavailableHint => 'Le reste du dossier reste lisible.';

  @override
  String get pdRetry => 'Réessayer';

  @override
  String pdArrears(String label, String amount) {
    return 'Arriérés $label : $amount dus';
  }

  @override
  String pdArrearsNoLabel(String amount) {
    return 'Arriérés : $amount dus';
  }

  @override
  String get pdHistoryTitle => 'Historique';

  @override
  String get pdHistConfirmed => 'Inscription confirmée';

  @override
  String get pdHistRecordedIncomplete => 'Enregistré à compléter';

  @override
  String pdHistMissing(String gaps) {
    return 'manque : $gaps';
  }

  @override
  String pdHistEdited(String sections) {
    return 'Dossier modifié : $sections';
  }

  @override
  String get pdHistClassChanged => 'Classe changée';

  @override
  String get pdHistDeactivated => 'Élève désactivé';

  @override
  String get pdHistReactivated => 'Élève réactivé';

  @override
  String get pdHistPhoto => 'Photo d’identité ajoutée';

  @override
  String pdHistDocument(String kind) {
    return 'Pièce ajoutée : $kind';
  }

  @override
  String pdHistFee(String amount) {
    return 'Frais d’inscription : $amount reçus';
  }

  @override
  String get pdHistCashier => 'Caisse';

  @override
  String get pdHistPending => 'en attente de synchronisation';

  @override
  String pdHistTodayAt(String time) {
    return 'aujourd’hui à $time';
  }

  @override
  String get pdHistYou => 'Vous';

  @override
  String get pdSecWordIdentity => 'identité';

  @override
  String get pdSecWordAddress => 'adresse';

  @override
  String get pdSecWordSchooling => 'scolarité';

  @override
  String get pdSecWordGuardians => 'tuteurs';

  @override
  String get pdSecWordAttachments => 'pièces jointes';

  @override
  String get pdSecWordFees => 'frais';

  @override
  String pdDateTime(DateTime date, String time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString à $time';
  }

  @override
  String pdTime(String hours, String minutes) {
    return '${hours}h$minutes';
  }

  @override
  String get pdEditAll => 'Modifier le dossier';

  @override
  String get pdDeactivate => 'Désactiver l’élève';

  @override
  String get pdDeactivateShort => 'Désactiver';

  @override
  String get pdReactivate => 'Réactiver';

  @override
  String pdDeactivatedSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Désactivé depuis le $dateString';
  }

  @override
  String pdDeactivatedSinceReason(DateTime date, String reason) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Désactivé depuis le $dateString · $reason';
  }

  @override
  String get pdPendingSync => 'En attente de synchronisation';

  @override
  String get pdSyncError => 'Refusé par le serveur — à corriger';

  @override
  String get pdLoading => 'Ouverture du dossier…';

  @override
  String get pdLoadFailed => 'Le dossier ne s’ouvre pas';

  @override
  String get pdLoadFailedHint =>
      'Réessayez ; s’il ne s’ouvre toujours pas, contactez l’administrateur.';

  @override
  String get dossierRefusalFirstSchooling =>
      '« Première scolarisation » est cochée alors que l’année précédente est remplie : choisissez l’un ou l’autre, puis enregistrez.';

  @override
  String get dossierRefusalDuplicateGuardian =>
      'Deux tuteurs portent exactement le même nom : complétez le nom ou le prénom de l’un d’eux, puis enregistrez.';

  @override
  String get dossierRefusalSharedPhone =>
      'Le même numéro figure sur deux tuteurs : retirez-le de l’un d’eux, puis enregistrez.';

  @override
  String get pdFixGuardians => 'Corriger les tuteurs';

  @override
  String get pdTargetEyebrowNoYear => 'Classe demandée';

  @override
  String get pdEditing => 'En modification';

  @override
  String get pdEditOthersReadable =>
      'Les autres sections restent consultables.';

  @override
  String get pdEditAllTogether =>
      'Toutes les sections s’enregistrent ensemble, en bas de l’écran.';

  @override
  String get pdSave => 'Enregistrer';

  @override
  String get pdSaving => 'Enregistrement…';

  @override
  String pdEditBarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sections ouvertes',
      one: '1 section ouverte',
    );
    return 'Modification du dossier : $_temp0';
  }

  @override
  String get pdSaveAll => 'Enregistrer les modifications';

  @override
  String pdSectionSaved(String section) {
    return 'Section « $section » enregistrée.';
  }

  @override
  String get pdAllSaved => 'Modifications enregistrées.';

  @override
  String get pdLeaveEyebrow => 'Dossier de l’élève · modification';

  @override
  String get pdLeaveTitle => 'Quitter sans enregistrer ?';

  @override
  String get pdLeaveCancelOneTitle => 'Annuler cette modification ?';

  @override
  String get pdLeaveCancelAllTitle => 'Annuler les modifications ?';

  @override
  String pdLeaveLead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sections ont été modifiées sans être enregistrées.',
      one: 'Une section a été modifiée sans être enregistrée.',
    );
    return '$_temp0';
  }

  @override
  String get pdLeaveLost =>
      'Si vous quittez, ces changements sont perdus et le dossier reste tel qu’il était.';

  @override
  String get pdLeaveKeep =>
      'Pour les garder, revenez et cliquez sur « Enregistrer ».';

  @override
  String get pdLeaveStay => 'Continuer la modification';

  @override
  String get pdLeaveDiscard => 'Quitter sans enregistrer';

  @override
  String get pdSaveFailed =>
      'L’enregistrement n’a pas abouti ; votre saisie est gardée.';

  @override
  String get pdGuardiansError =>
      'Un numéro est incomplet ou déjà utilisé par un autre parent.';

  @override
  String get pdTargetLocked =>
      'La classe se change depuis « Changer de classe ».';

  @override
  String pdSheetEyebrow(String number) {
    return 'Fiche d’inscription · $number';
  }

  @override
  String get pdSheetNoPhotoLead => 'Aucune photo pour cet élève.';

  @override
  String get pdSheetNoPhotoBody =>
      'La fiche sera imprimée avec un cadre « Photo d’identité » vide — ajoutez-la maintenant pour l’inclure.';

  @override
  String get pdSheetAddPhoto => 'Ajouter une photo';

  @override
  String get pdSheetNetworkMessage =>
      'Vous semblez hors-ligne. Vérifiez votre connexion internet, puis réessayez.';

  @override
  String get pdSheetForbiddenMessage =>
      'Votre compte n’a pas les droits pour consulter les inscriptions. Demandez l’accès à l’administrateur de votre école.';

  @override
  String get pdContactAdmin => 'Contacter l’administrateur';

  @override
  String get pdChangeClass => 'Changer de classe';

  @override
  String get fieldTagRequired => 'obligatoire';

  @override
  String get fieldTagOptional => 'facultatif';

  @override
  String get pdIdentityOptionalNote =>
      'Les champs facultatifs peuvent attendre : sans eux, le dossier est marqué « à compléter ».';

  @override
  String get pdBirthDateToComplete => 'date de naissance à compléter';

  @override
  String pdFeesDueAtEnrollment(String amount) {
    return '$amount à payer à l’inscription';
  }

  @override
  String pdAttachOfTotal(int count, int total) {
    return '$count sur $total';
  }

  @override
  String pdAttachToBring(int count) {
    return '$count à apporter';
  }

  @override
  String get pdAttachAllProvided => 'toutes fournies';

  @override
  String get asstScreenIdentity => 'Identité & adresse';

  @override
  String get asstScreenSchooling => 'Scolarité';

  @override
  String get asstScreenFees => 'Frais & réductions';

  @override
  String get asstScreenTitleIdentity =>
      'Qui inscrivez-vous, et où habite-t-il ?';

  @override
  String get asstScreenTitleSchooling =>
      'D’où vient l’élève, et dans quelle classe ?';

  @override
  String get asstScreenHelpIdentity =>
      'Comme sur l’acte de naissance. Le prénom, la photo et l’adresse peuvent attendre.';

  @override
  String get asstScreenHelpSchooling =>
      'L’année précédente est facultative. La classe demandée est obligatoire : elle fixe l’effectif et le barème des frais.';

  @override
  String get asstScreenHelpFees =>
      'D’après la classe demandée, moins les réductions accordées. À annoncer au parent avant de confirmer.';

  @override
  String get asstOptionalFieldsNote =>
      'Les champs facultatifs peuvent attendre : sans eux, le dossier est marqué « à compléter ».';

  @override
  String get asstSchoolingOurs => 'Déjà chez nous';

  @override
  String get asstSchoolingOursHint => 'ancien élève de l’école';

  @override
  String get asstSchoolingElsewhere => 'Dans une autre école';

  @override
  String get asstSchoolingElsewhereHint => 'transfert, avec ou sans bulletin';

  @override
  String get asstSchoolingFirst => 'Première scolarisation';

  @override
  String get asstSchoolingFirstHint => 'aucune école avant';

  @override
  String get asstSchoolingFirstDone =>
      'Première scolarisation : aucune information à saisir.';

  @override
  String get asstSchoolingToggleNote =>
      'Un nouveau clic sur le choix retenu l’annule.';

  @override
  String get asstSchoolingClear => 'Effacer ce choix';

  @override
  String get pdSchoolingLocked =>
      'Réinscription : l’élève était déjà dans notre école. Seuls les renseignements de son année se corrigent ici.';

  @override
  String get asstOursManualTitle =>
      'Pas retrouvé ? Précisez son année chez nous';

  @override
  String get asstOursManualHint =>
      'Tout est facultatif : sans rien saisir, il est simplement noté ancien élève de l’école.';

  @override
  String get asstCohortTitle => 'Retrouvez son dossier de l’an dernier';

  @override
  String get asstCohortHelp =>
      'Rattaché, l’élève garde son matricule et son historique ; ses informations se remplissent d’elles-mêmes.';

  @override
  String get asstCohortAttach => 'Rattacher';

  @override
  String get asstCohortSearchHint => 'Nom, post-nom ou matricule';

  @override
  String get asstCohortTypeMore =>
      'Tapez au moins deux lettres du nom ou du matricule.';

  @override
  String get asstCohortNone => 'Aucun élève de l’an dernier ne correspond.';

  @override
  String asstCohortBorn(String date) {
    return 'né(e) le $date';
  }

  @override
  String get asstCohortAttached => 'Rattaché à son dossier de l’an dernier';

  @override
  String get asstCohortAttachedHint =>
      'Son matricule et son historique sont conservés. Pour défaire ce rattachement, supprimez la saisie et recommencez.';

  @override
  String get asstAttachFilesDropped =>
      'La photo et les pièces prises avant le rattachement sont retirées : son dossier garde les siennes.';

  @override
  String asstDupEyebrow(String name) {
    return 'Doublon possible · vous saisissez $name';
  }

  @override
  String get asstDupTitleOne => 'Cet élève est peut-être déjà enregistré';

  @override
  String asstDupTitleMany(int count) {
    return '$count élèves ressemblent à cette saisie';
  }

  @override
  String get asstDupBody =>
      'Vérifiez avant de continuer : inscrire deux fois le même élève crée deux matricules et deux factures. Ouvrez le détail pour comparer, et corrigez le dossier existant si besoin.';

  @override
  String get asstDupExisting => 'Dossier existant';

  @override
  String get asstDupYours => 'Votre saisie';

  @override
  String get asstDupFullName => 'Nom complet';

  @override
  String get asstDupBorn => 'Né(e) le';

  @override
  String get asstDupClass => 'Classe';

  @override
  String get asstDupGuardian => 'Tuteur';

  @override
  String get asstDupEnrolledOn => 'Inscrit le';

  @override
  String get asstDupBoy => 'Garçon';

  @override
  String get asstDupGirl => 'Fille';

  @override
  String get asstDupShow => 'Comparer';

  @override
  String get asstDupHide => 'Masquer';

  @override
  String get asstDupStatusEnrolled => 'Inscrit';

  @override
  String get asstDupStatusDraft => 'Brouillon';

  @override
  String get asstDupStatusSuspended => 'Désactivé';

  @override
  String get asstDupStatusLastYear => 'Élève de l’an dernier';

  @override
  String get asstDupMatchCertain =>
      'même nom, post-nom, prénom et date de naissance';

  @override
  String get asstDupMatchProbable => 'même nom, post-nom et date de naissance';

  @override
  String get asstDupMatchPossible => 'même nom, post-nom, prénom';

  @override
  String get asstDupCorrect => 'Corriger ce dossier';

  @override
  String asstDupCorrectTitle(String matricule) {
    return 'Corriger le dossier existant ($matricule)';
  }

  @override
  String get asstDupSaveCorrection => 'Enregistrer la correction';

  @override
  String get asstDupCorrected => 'Correction enregistrée dans son dossier.';

  @override
  String get asstDupCorrectFailed =>
      'La correction n’a pas été enregistrée. Réessayez.';

  @override
  String get asstDupOpen => 'C’est lui : ouvrir son dossier';

  @override
  String get asstDupResume => 'C’est lui : reprendre ce brouillon';

  @override
  String get asstDupAttach => 'C’est lui : rattacher à son dossier';

  @override
  String get asstDupBack => 'Revenir à la saisie';

  @override
  String get asstDupTypedDroppedEnrolled =>
      'Votre saisie est abandonnée : son dossier existant s’ouvre.';

  @override
  String get asstDupTypedDroppedDraft =>
      'Votre saisie est abandonnée : son brouillon existant reprend.';

  @override
  String get asstDupNotSameOne => 'Ce n’est pas le même élève : continuer';

  @override
  String get asstDupNotSameMany => 'Aucun de ces élèves : continuer';

  @override
  String get asstDupAttachFailed =>
      'Le rattachement a échoué : son dossier n’est pas sur cette tablette.';

  @override
  String get asstDiscard => 'Supprimer la saisie';

  @override
  String get asstDiscardLead => 'Vous ne poursuivrez pas cette inscription ?';

  @override
  String get asstDiscardTitle => 'Supprimer cette saisie ?';

  @override
  String get asstDiscardBody =>
      'Le brouillon est effacé de la liste : identité, adresse, tuteurs et pièces jointes. Ce geste ne peut pas être annulé.';

  @override
  String get asstDiscardNoBill =>
      'L’élève n’est pas encore dans l’effectif : rien n’est facturé.';

  @override
  String get asstDiscardConfirm => 'Supprimer définitivement';

  @override
  String get asstDiscardKeep => 'Garder la saisie';

  @override
  String get asstDiscardFailed =>
      'La saisie n’a pas pu être supprimée. Réessayez.';

  @override
  String get asstDoneSeeClass => 'Voir sa classe';

  @override
  String get asstDoneSeeClassHint => 'effectif, filles et garçons';

  @override
  String get asstDoneAfter => 'Et après ?';

  @override
  String get asstDoneSameClass => 'Inscrire un élève dans la même classe';

  @override
  String asstDoneSameClassChosen(String level) {
    return '$level déjà choisie';
  }

  @override
  String get asstDoneSameClassHint => 'le niveau est déjà choisi';

  @override
  String asstSameClassBanner(String name, String level) {
    return 'Même classe que $name : $level, déjà choisie. Saisissez le nouvel élève.';
  }

  @override
  String asstClassTitle(String level, String year) {
    return '$level · $year';
  }

  @override
  String asstClassHeadcount(int count, int girls, int boys) {
    return '$count élèves · $girls filles · $boys garçons';
  }

  @override
  String asstClassEyebrow(String where) {
    return 'Sa classe · $where';
  }

  @override
  String get asstClassEnrolled => 'Élèves inscrits';

  @override
  String get asstClassGirlsBoys => 'Filles · garçons';

  @override
  String get asstClassToComplete => 'à compléter';

  @override
  String get asstClassOpenList => 'Ouvrir la liste de la classe';

  @override
  String get asstClassNew => 'Nouveau';

  @override
  String get asstClassSearch => 'Chercher dans la classe';

  @override
  String get asstClassNone => 'Aucun élève ne correspond.';

  @override
  String get asstClassClose => 'Fermer';

  @override
  String get asstPlaceholderLastName => 'KABONGO';

  @override
  String get asstPlaceholderSurname => 'MWAMBA';

  @override
  String get asstPlaceholderFirstName => 'DANIEL';

  @override
  String get asstPlaceholderBirthPlace => 'Kinshasa';

  @override
  String get photoCaption => 'Photo';

  @override
  String get asstAddressCityFirst => 'Choisissez d’abord une ville';

  @override
  String get asstAddressChooseDistrict => 'Sélectionnez un district';

  @override
  String get asstAddressDistrictFirst => 'Choisissez d’abord un district';

  @override
  String get asstAddressChooseMunicipality => 'Sélectionnez une commune';

  @override
  String get asstAddressMunicipalityFirst => 'Choisissez d’abord une commune';

  @override
  String get asstAddressChooseNeighborhood => 'Sélectionnez un quartier';

  @override
  String get asstAddressLinePlaceholder => 'N° et avenue, repère…';

  @override
  String get asstReductionsHint =>
      'facultatives · cochez celles qui s’appliquent';

  @override
  String guardianNumbered(int number) {
    return 'Tuteur $number';
  }

  @override
  String get guardianEmailShort => 'E-mail';

  @override
  String get guardianEmailExample => 'joseph.k@email.cd';

  @override
  String get guardianKinship => 'Lien de parenté';

  @override
  String rdEyebrow(String year) {
    return 'Résultats · année scolaire $year';
  }

  @override
  String rdStatus(String date, String rhythm, int seuil) {
    return 'au $date · $rhythm · seuil de réussite $seuil %';
  }

  @override
  String rdStatusEntry(String base, String code) {
    return '$base · $code en cours de saisie';
  }

  @override
  String get rdTrimesters => 'trimestres';

  @override
  String get rdSemesters => 'semestres';

  @override
  String get rdSteps => 'étapes';

  @override
  String get rdMixedRhythms => 'rythmes par cycle';

  @override
  String get rdDocuments => 'Documents';

  @override
  String rdFriseLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Étapes de l’année',
      'other': 'Périodes de l’année',
    });
    return '$_temp0';
  }

  @override
  String get rdYear => 'Année';

  @override
  String rdFriseValue(String label, String value, String status) {
    return '$label, moyenne $value %, $status';
  }

  @override
  String rdTileAverage(String time) {
    return 'Moyenne · $time';
  }

  @override
  String get rdTilePassRate => 'Taux de réussite';

  @override
  String rdTileReady(String code) {
    return 'Classes prêtes · $code';
  }

  @override
  String rdTileEntry(String code) {
    return 'Notes saisies · $code';
  }

  @override
  String get rdFigReadyClasses => 'Classes prêtes';

  @override
  String get rdClosingReservedTitle => 'Clôture réservée à la direction';

  @override
  String rdClosingReservedText(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Seule la direction clôture et rouvre les étapes.',
      'other': 'Seule la direction clôture et rouvre les périodes.',
    });
    return '$_temp0';
  }

  @override
  String get rdRemindYourCourses => 'vos cours';

  @override
  String rdRateTitle(String scope) {
    return 'Taux de réussite · $scope';
  }

  @override
  String rdRateSubtitle(String time, int seuil) {
    return '$time · part des élèves classés à $seuil % ou plus.';
  }

  @override
  String get rdRateCaption => 'de réussite';

  @override
  String rdStableSince(String code) {
    return 'stable depuis $code';
  }

  @override
  String rdDeltaSince(String delta, String code) {
    return '$delta depuis $code';
  }

  @override
  String get rdAverage => 'Moyenne';

  @override
  String get rdRanked => 'Élèves classés';

  @override
  String get rdRowPassing => 'élèves réussissent';

  @override
  String get rdRowNear => 'élèves proches (40-49 %)';

  @override
  String get rdRowStruggling => 'élèves en difficulté';

  @override
  String get rdByCycle => 'Par cycle';

  @override
  String get rdByClass => 'Par classe';

  @override
  String rdRateByPeriod(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Taux de réussite par étape',
      'other': 'Taux de réussite par période',
    });
    return '$_temp0';
  }

  @override
  String rdCurveSoon(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'La courbe apparaîtra avec la deuxième étape.',
      'other': 'La courbe apparaîtra avec la deuxième période.',
    });
    return '$_temp0';
  }

  @override
  String get rdClassesTitle => 'Les classes qui réussissent le mieux';

  @override
  String get rdClassesSubtitle =>
      'Classées par taux de réussite. Touchez une classe pour voir ses élèves.';

  @override
  String get rdBest => 'Les meilleures';

  @override
  String get rdWorst => 'Les moins bonnes';

  @override
  String rdSeeClasses(int count) {
    return 'Voir les $count classes';
  }

  @override
  String get rdSeeLess => 'Voir moins';

  @override
  String rdClassesNote(String code, int seuil) {
    return 'écart de taux en points depuis $code. Le trait marque le seuil de $seuil %.';
  }

  @override
  String rdClassesNoteBare(int seuil) {
    return 'Le trait marque le seuil de $seuil %.';
  }

  @override
  String rdAverageShort(String value) {
    return 'moy. $value %';
  }

  @override
  String rdTopTitle(String scope) {
    return 'Les meilleurs · $scope';
  }

  @override
  String rdRanksFinal(String time) {
    return 'Rangs définitifs · $time.';
  }

  @override
  String rdRanksProvisional(String time) {
    return 'Rangs provisoires · $time.';
  }

  @override
  String get rdFullRanking => 'Palmarès complet';

  @override
  String get rdAlertsTitle => 'Alertes à prendre en compte';

  @override
  String rdAlertsSubtitle(String scope) {
    return 'Ce qui demande une action, pour $scope.';
  }

  @override
  String rdAlertBelow(int seuil) {
    return 'Élèves sous $seuil %';
  }

  @override
  String rdAlertBelowText(int part) {
    return '$part % des élèves classés.';
  }

  @override
  String get rdAlertDrop => 'En baisse de 10 points ou plus';

  @override
  String rdAlertNobody(String code) {
    return 'Personne depuis $code.';
  }

  @override
  String rdAlertDropText(String code) {
    return 'Depuis $code.';
  }

  @override
  String rdAlertNoCompare(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Pas encore d’étape à comparer.',
      'other': 'Pas encore de période à comparer.',
    });
    return '$_temp0';
  }

  @override
  String get rdAlertClasses => 'Classes sous la moyenne';

  @override
  String rdAlertClassesText(String average, String name, String value) {
    return 'Sous $average %. La plus basse : $name ($value %).';
  }

  @override
  String rdAlertClassesNone(String average) {
    return 'Aucune sous $average %.';
  }

  @override
  String get rdAlertCourses => 'Cours les plus faibles';

  @override
  String get rdSeeList => 'Voir la liste';

  @override
  String get rdSeeCourses => 'Voir tous les cours';

  @override
  String rdListPassing(int seuil, String scope) {
    return 'Élèves à $seuil % ou plus · $scope';
  }

  @override
  String rdListNear(String scope) {
    return 'Élèves entre 40 et 49 % · $scope';
  }

  @override
  String rdListStruggling(String scope) {
    return 'Élèves sous 40 % · $scope';
  }

  @override
  String rdListBelow(int seuil, String scope) {
    return 'Élèves sous $seuil % · $scope';
  }

  @override
  String rdListDrop(String code, String scope) {
    return 'En baisse depuis $code · $scope';
  }

  @override
  String rdListClass(String name) {
    return 'Classe $name · classement';
  }

  @override
  String rdListClasses(String average, String scope) {
    return 'Classes sous $average % · $scope';
  }

  @override
  String get rdListClassesHint =>
      'Touchez une classe pour voir le classement de ses élèves.';

  @override
  String rdListCourses(String scope) {
    return 'Moyenne par cours · $scope';
  }

  @override
  String rdListCoursesHint(int seuil) {
    return 'Du plus faible au plus fort. Moyenne des élèves classés et part qui atteint $seuil %.';
  }

  @override
  String rdStudentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
      zero: 'Aucun élève',
    );
    return '$_temp0';
  }

  @override
  String rdPassRate(String value) {
    return '$value % de réussite';
  }

  @override
  String rdPassShort(String value) {
    return '$value % réussite';
  }

  @override
  String get rdNoCourses => 'Aucun cours noté pour le moment.';

  @override
  String get rdNoRanked => 'Aucun élève classé pour le moment.';

  @override
  String rdCloseThe(String period) {
    return 'Clôturer la $period';
  }

  @override
  String rdCloseTheStage(String stage) {
    return 'Clôturer l’$stage';
  }

  @override
  String rdCloseSubtitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Réservé à la direction. Une fois clôturée, l’étape ne bouge plus : notes verrouillées, rangs figés, bulletins et palmarès disponibles.',
      'other':
          'Réservé à la direction. Une fois clôturée, la période ne bouge plus : notes verrouillées, rangs figés, bulletins et palmarès disponibles.',
    });
    return '$_temp0';
  }

  @override
  String get rdLateToggle => 'À compléter';

  @override
  String get rdAllToggle => 'Toutes';

  @override
  String get rdToCompleteTitle => 'Classes à compléter';

  @override
  String rdCoursesToComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours à compléter',
      zero: 'aucun cours à compléter',
    );
    return '$_temp0';
  }

  @override
  String rdIncompleteStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves incomplets',
      one: '1 élève incomplet',
      zero: 'aucun élève incomplet',
    );
    return '$_temp0';
  }

  @override
  String rdCloseNowZero(String code) {
    return 'Vous pouvez clôturer maintenant : les notes manquantes compteront 0 pour $code.';
  }

  @override
  String rdCloseNowUnranked(int count, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous pouvez clôturer maintenant : $count élèves sans aucune note seront non classés pour $code.',
      one:
          'Vous pouvez clôturer maintenant : 1 élève sans aucune note sera non classé pour $code.',
    );
    return '$_temp0';
  }

  @override
  String rdCloseNowExcept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous pouvez clôturer maintenant, sauf les $count classes ci-dessus.',
      one: 'Vous pouvez clôturer maintenant, sauf la classe ci-dessus.',
    );
    return '$_temp0';
  }

  @override
  String rdCloseNowBlocked(String code) {
    return 'Aucune classe ne peut être clôturée pour $code : saisissez les examens, ou déclarez ces cours sans examen.';
  }

  @override
  String rdOthersZero(String code) {
    return 'Ailleurs, les notes manquantes compteront 0 pour $code.';
  }

  @override
  String rdOthersUnranked(int count, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ailleurs, $count élèves sans aucune note seront non classés pour $code.',
      one: 'Ailleurs, 1 élève sans aucune note sera non classé pour $code.',
    );
    return '$_temp0';
  }

  @override
  String get rdClosing => 'Clôture…';

  @override
  String rdClosedLead(String code) {
    return '$code est clôturée.';
  }

  @override
  String rdClosedText(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Les bulletins et le palmarès de cette étape sont prêts à être générés.',
      'other':
          'Les bulletins et le palmarès de cette période sont prêts à être générés.',
    });
    return '$_temp0';
  }

  @override
  String rdMakeReports(String code) {
    return 'Générer les bulletins de $code';
  }

  @override
  String rdOlderTraces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gestes plus anciens',
      one: '1 geste plus ancien',
    );
    return '$_temp0';
  }

  @override
  String rdCloseEyebrow(String period) {
    return 'Clôture · $period';
  }

  @override
  String rdReopenEyebrow(String code) {
    return 'Réouverture · $code';
  }

  @override
  String rdCloseLocked(String code) {
    return 'les notes de $code sont verrouillées : plus de saisie ni de correction ;';
  }

  @override
  String rdCloseFrozen(String code) {
    return 'les rangs sont figés ; les bulletins et le palmarès de $code deviennent disponibles ;';
  }

  @override
  String rdCloseUnlock(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'seule la direction peut rouvrir l’étape, avec un motif.',
      'other': 'seule la direction peut rouvrir la période, avec un motif.',
    });
    return '$_temp0';
  }

  @override
  String rdCloseIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saisie incomplète dans $count classes',
      one: 'Saisie incomplète dans 1 classe',
    );
    return '$_temp0';
  }

  @override
  String rdCloseClass(String name, String percent, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours à compléter',
      zero: 'aucun cours à compléter',
    );
    return '$name ($percent %, $_temp0)';
  }

  @override
  String rdCloseAck(int count, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Je clôture quand même : $count élèves incomplets auront 0 aux notes manquantes de $code.',
      one:
          'Je clôture quand même : 1 élève incomplet aura 0 aux notes manquantes de $code.',
      zero: 'Je clôture quand même.',
    );
    return '$_temp0';
  }

  @override
  String rdCloseAckUnranked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves sans aucune note seront non classés.',
      one: '1 élève sans aucune note sera non classé.',
    );
    return '$_temp0';
  }

  @override
  String rdReopenText(String code) {
    return 'La saisie de $code redevient possible ; les rangs, les bulletins et le palmarès de $code redeviennent provisoires jusqu’à la nouvelle clôture. La réouverture est tracée.';
  }

  @override
  String get rdReopenHint => 'Ex. : erreur de saisie en Mathématiques, 6e B';

  @override
  String rdPalmaresTitle(String period) {
    return 'Palmarès · $period';
  }

  @override
  String rdPalmaresSubtitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Les 10 premiers de l’école sur la dernière étape clôturée. Rangs définitifs.',
      'other':
          'Les 10 premiers de l’école sur la dernière période clôturée. Rangs définitifs.',
    });
    return '$_temp0';
  }

  @override
  String rdNoClosedYet(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Aucune étape clôturée pour l’instant.',
      'other': 'Aucune période clôturée pour l’instant.',
    });
    return '$_temp0';
  }

  @override
  String rdExamsMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count classes ne pourront pas être clôturées : examen sans aucune note',
      one: '1 classe ne pourra pas être clôturée : examen sans aucune note',
    );
    return '$_temp0';
  }

  @override
  String rdExamsMissingClass(String name, String courses) {
    return '$name : $courses';
  }

  @override
  String get rdNoExamAction => 'Sans examen';

  @override
  String rdNoExamTitle(String course) {
    return '$course sans examen';
  }

  @override
  String rdNoExamText(String course, String name) {
    return 'L’examen de $course sort du calcul pour toute la classe $name, points et maximum. Plus aucune note d’examen ne pourra y être saisie.';
  }

  @override
  String get rdNoExamReason => 'Motif (facultatif)';

  @override
  String rdNoExamHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Ex. : cours sans épreuve cette étape',
      'other': 'Ex. : cours sans épreuve ce trimestre',
    });
    return '$_temp0';
  }

  @override
  String get rdNoExamConfirm => 'Déclarer sans examen';

  @override
  String rdNoExamDone(String course) {
    return '$course est déclaré sans examen.';
  }

  @override
  String get rdNoExamHasNotes =>
      'Des notes d’examen existent déjà pour ce cours.';

  @override
  String rdNoExamClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'L’étape est déjà clôturée pour cette classe.',
      'other': 'La période est déjà clôturée pour cette classe.',
    });
    return '$_temp0';
  }

  @override
  String get rdNoExamNone => 'Ce cours n’a pas d’examen dans le barème.';

  @override
  String get rdNoExamRunning =>
      'Une clôture est en cours pour cette classe. Réessayez dans un instant.';

  @override
  String get rdNoExamNetwork =>
      'Pas de réponse du serveur. Vous pouvez recommencer sans risque.';

  @override
  String get rdNoExamForbidden =>
      'Vous n’avez pas le droit de faire cette déclaration.';

  @override
  String get coteLegendBelowHalf => 'En rouge : sous la moitié';

  @override
  String get coteLegendHalfOrMore => 'En vert : la moitié ou plus';

  @override
  String get rdExamsWaived => 'Cours déclarés sans examen';

  @override
  String get rdExamRestore => 'Remettre l’examen';

  @override
  String rdExamRestoreTitle(String course) {
    return 'Remettre l’examen de $course';
  }

  @override
  String rdExamRestoreText(String course, String name) {
    return 'L’examen de $course compte de nouveau pour toute la classe $name, points et maximum. Ses notes sont à saisir avant la clôture.';
  }

  @override
  String get rdExamRestoreConfirm => 'Remettre l’examen';

  @override
  String rdExamRestored(String course) {
    return 'L’examen de $course compte de nouveau.';
  }

  @override
  String get rdNoExamFailed => 'La déclaration n’a pas été enregistrée.';

  @override
  String rdTileClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Étapes clôturées',
      'other': 'Périodes clôturées',
    });
    return '$_temp0';
  }

  @override
  String get rdTileYearOver => 'année terminée';

  @override
  String get rdTileYearClosed => 'année clôturée';

  @override
  String get rdWholeSchool => 'toute l’école';

  @override
  String rdFinal(String scope) {
    return '$scope · définitif';
  }

  @override
  String rdProvisional(String scope) {
    return '$scope · provisoire';
  }

  @override
  String rdPassing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves à 50 % ou plus',
      one: '1 élève à 50 % ou plus',
      zero: 'aucun élève à 50 % ou plus',
    );
    return '$_temp0';
  }

  @override
  String rdToComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes à compléter',
      one: '1 classe à compléter',
      zero: 'toutes prêtes à clôturer',
    );
    return '$_temp0';
  }

  @override
  String rdMissing(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString notes manquantes',
      one: '1 note manquante',
      zero: 'aucune note manquante',
    );
    return '$_temp0';
  }

  @override
  String get rdTabs => 'Parties du tableau de bord';

  @override
  String get rdTabFilling => 'Remplissage des notes';

  @override
  String get rdTabFillingShort => 'Remplissage';

  @override
  String get rdTabStats => 'Statistiques';

  @override
  String get rdTabStatsShort => 'Stats';

  @override
  String get rdTabClosing => 'Clôture & palmarès';

  @override
  String get rdTabClosingShort => 'Clôture';

  @override
  String rdTabBadge(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes à compléter',
      one: '1 classe à compléter',
    );
    return '$label, $_temp0';
  }

  @override
  String get rdFilter => 'Filtrer';

  @override
  String rdClassLabel(String name) {
    return 'Classe $name';
  }

  @override
  String get rdOpenEntry => 'Saisie des notes';

  @override
  String get rdEnterMarks => 'Saisir les notes';

  @override
  String rdFillTitle(String period) {
    return 'Remplissage des notes · $period';
  }

  @override
  String rdFillSubtitle(String scope) {
    return '$scope · une classe est prête quand chaque élève a une note dans chaque cours.';
  }

  @override
  String get rdScopeSchool => 'Toute l’école';

  @override
  String get rdEntered => 'saisies';

  @override
  String rdReadyOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes prêtes sur $total',
      one: '1 classe prête sur $total',
      zero: 'Aucune classe prête sur $total',
    );
    return '$_temp0';
  }

  @override
  String rdEnteredOf(String total) {
    return ' notes saisies sur $total';
  }

  @override
  String get rdFigMissing => 'notes manquantes';

  @override
  String get rdFigEmptyCourses => 'cours sans aucune note';

  @override
  String get rdFigEmptyCoursesShort => 'cours sans note';

  @override
  String get rdFigPartialCourses => 'cours incomplets';

  @override
  String get rdFigStudents => 'élèves incomplets';

  @override
  String get rdByLevel => 'Par niveau';

  @override
  String get rdStateReady => 'Prête';

  @override
  String get rdStateAlmost => 'Presque prête';

  @override
  String get rdStateAlmostShort => 'Presque';

  @override
  String get rdStateLate => 'En retard';

  @override
  String get rdStateNoGrid => 'Sans barème';

  @override
  String get rdStateNoStudent => 'Sans élève';

  @override
  String get rdStateUpcoming => 'À venir';

  @override
  String get rdStateUnknown => 'État inconnu';

  @override
  String rdStateCount(String state, int count) {
    return '$state $count';
  }

  @override
  String get rdExpandAll => 'Tout déplier';

  @override
  String get rdCollapseAll => 'Tout replier';

  @override
  String rdLevelReady(int ready, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'classes prêtes',
      one: 'classe prête',
    );
    return '$ready / $total $_temp0';
  }

  @override
  String rdLevelLine(String ready, String missing) {
    return '$ready · $missing';
  }

  @override
  String rdClassSize(int students, int courses) {
    String _temp0 = intl.Intl.pluralLogic(
      students,
      locale: localeName,
      other: '$students élèves',
      one: '1 élève',
      zero: 'aucun élève',
    );
    String _temp1 = intl.Intl.pluralLogic(
      courses,
      locale: localeName,
      other: '$courses cours',
      zero: 'aucun cours',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get rdAllEntered => 'Toutes les notes sont saisies';

  @override
  String get rdNoMark => '(aucune note)';

  @override
  String get rdNoMarkTitle => 'Aucune note';

  @override
  String rdStudentsParen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves',
      one: '1 élève',
    );
    return '($_temp0)';
  }

  @override
  String rdMore(int count) {
    return '+$count';
  }

  @override
  String rdNothingExpected(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Rien à saisir pour cette étape',
      'other': 'Rien à saisir pour cette période',
    });
    return '$_temp0';
  }

  @override
  String rdReminded(String date) {
    return 'Relancée le $date';
  }

  @override
  String rdRowSemantics(String name, String percent, String state) {
    return 'Classe $name, $percent, $state. Voir le détail';
  }

  @override
  String rdPercentEntered(int percent) {
    return '$percent % des notes saisies';
  }

  @override
  String get rdNoPercent => 'aucune note attendue';

  @override
  String rdBackToLevel(String level) {
    return 'Toutes les classes de la $level';
  }

  @override
  String rdClassLine(String level, String size, String period) {
    return '$level · $size · $period';
  }

  @override
  String get rdSameLevel => 'Même niveau :';

  @override
  String get rdByCourse => 'Par cours';

  @override
  String get rdByStudent => 'Par élève';

  @override
  String rdByCourseTodo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours à compléter, du plus en retard au moins en retard.',
      one: '1 cours à compléter.',
      zero: 'Tous les cours sont complets.',
    );
    return '$_temp0';
  }

  @override
  String rdByStudentTodo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves à qui il manque des notes.',
      one: '1 élève à qui il manque des notes.',
      zero: 'Chaque élève a toutes ses notes.',
    );
    return '$_temp0';
  }

  @override
  String get rdEveryoneHasMarks => 'Chaque élève a une note dans chaque cours.';

  @override
  String rdCompleteCourses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours complets',
      one: '1 cours complet',
    );
    return '$_temp0';
  }

  @override
  String rdCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours',
      one: '1 cours',
    );
    return '$_temp0';
  }

  @override
  String get rdNoTeacher => 'Aucun enseignant';

  @override
  String rdDialogEyebrow(String code, String level) {
    return 'Remplissage · $code · $level';
  }

  @override
  String rdDialogState(String state, String missing) {
    return '$state · $missing';
  }

  @override
  String get rdClose => 'Fermer';

  @override
  String get rdRemind => 'Relancer';

  @override
  String get rdRemindBack => 'Retour';

  @override
  String get rdRemindMessage => 'Message';

  @override
  String rdRemindText(String code, String classe, String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Bonjour, il manque des notes de $code en $classe pour : vos cours. Merci de les saisir avant la clôture de l’étape. — La direction',
      'other':
          'Bonjour, il manque des notes de $code en $classe pour : vos cours. Merci de les saisir avant la clôture de la période. — La direction',
    });
    return '$_temp0';
  }

  @override
  String rdRemindSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoyer à $count enseignants',
      one: 'Envoyer à 1 enseignant',
    );
    return '$_temp0';
  }

  @override
  String get rdRemindSending => 'Envoi…';

  @override
  String get rdRemindSent => 'Relance envoyée';

  @override
  String rdRemindSentTo(int count, String classe) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enseignants de la $classe prévenus par message.',
      one: '1 enseignant de la $classe prévenu par message.',
    );
    return '$_temp0';
  }

  @override
  String get rdRemindNone => 'Aucun message envoyé';

  @override
  String rdRemindAlready(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enseignants déjà relancés.',
      one: '1 enseignant déjà relancé.',
    );
    return '$_temp0';
  }

  @override
  String rdRemindNoNumber(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enseignants sans numéro de téléphone.',
      one: '1 enseignant sans numéro de téléphone.',
    );
    return '$_temp0';
  }

  @override
  String rdRemindUncovered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours n’ont pas d’enseignant : personne à prévenir.',
      one: '1 cours n’a pas d’enseignant : personne à prévenir.',
    );
    return '$_temp0';
  }

  @override
  String get rdRemindOffline =>
      'Pas de connexion : la relance n’est pas partie. Réessayez.';

  @override
  String get rdRemindFailed =>
      'La relance n’est pas partie. Réessayez dans un instant.';

  @override
  String get rdRemindNothing =>
      'Il ne manque plus aucune note dans cette classe.';

  @override
  String rdRemindClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'L’étape est clôturée : il n’y a plus rien à relancer.',
      'other': 'La période est clôturée : il n’y a plus rien à relancer.',
    });
    return '$_temp0';
  }

  @override
  String get rdRemindUnavailable => 'La relance n’est pas encore disponible.';

  @override
  String rdAllClosedTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Toutes les étapes sont clôturées',
      'other': 'Toutes les périodes sont clôturées',
    });
    return '$_temp0';
  }

  @override
  String get rdAllClosedText => 'Plus aucune note à saisir pour cette année.';

  @override
  String get rdNoClassTitle => 'Aucune classe';

  @override
  String rdNoClassText(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Aucune classe dans ce périmètre pour cette étape.',
      'other': 'Aucune classe dans ce périmètre pour cette période.',
    });
    return '$_temp0';
  }

  @override
  String rcvEyebrow(String niveau) {
    return 'Résultats par classe · $niveau';
  }

  @override
  String rcvStatus(
    int effectif,
    int classes,
    String date,
    int seuil,
    String etat,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      effectif,
      locale: localeName,
      other: '$effectif élèves',
      one: '1 élève',
      zero: '0 élève',
    );
    String _temp1 = intl.Intl.pluralLogic(
      classes,
      locale: localeName,
      other: '$classes classés',
      one: '1 classé',
      zero: '0 classé',
    );
    return '$_temp0 · $_temp1 · au $date · seuil de réussite $seuil % · $etat';
  }

  @override
  String get rcvProvisional => 'résultats provisoires';

  @override
  String get rcvFinal => 'résultats définitifs';

  @override
  String get rcvExport => 'Exporter';

  @override
  String rcvPlaceUnit(int place, int classes) {
    String _temp0 = intl.Intl.pluralLogic(
      place,
      locale: localeName,
      other: 'e',
      one: 'er',
    );
    return '$_temp0 / $classes';
  }

  @override
  String rcvLevelAverage(String value) {
    return 'niveau : $value %';
  }

  @override
  String rcvLevelGap(String value, String delta) {
    return 'niveau : $value % · classe $delta pts';
  }

  @override
  String get rcvLevelAlone => 'seule classe classée du niveau';

  @override
  String rcvTied(String detail) {
    return 'ex æquo · $detail';
  }

  @override
  String rcvNoNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sans note',
      zero: 'tous classés',
    );
    return '$_temp0';
  }

  @override
  String get rcvTabs => 'Vues de la classe';

  @override
  String rcvExamPartial(int saisis, int total, String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'L’examen n’est saisi que pour $saisis cours sur $total : les autres cours comptent sur leurs étapes seulement.',
      'other':
          'L’examen n’est saisi que pour $saisis cours sur $total : les autres cours comptent sur leurs périodes seulement.',
    });
    return '$_temp0';
  }

  @override
  String rcvOngoing(String libelle) {
    return 'Provisoire. $libelle : saisie en cours, rangs et moyennes bougeront jusqu’à la clôture.';
  }

  @override
  String get rcvProvisionalPlain =>
      'Provisoire. Rangs et moyennes bougeront jusqu’à la clôture.';

  @override
  String get rcvSeeFilling => 'Voir le remplissage';

  @override
  String get rcvRise => 'Plus forte progression';

  @override
  String get rcvDrop => 'Plus forte baisse';

  @override
  String get rcvNear => 'Plus proche du seuil';

  @override
  String rcvSince(String code) {
    return 'depuis $code';
  }

  @override
  String rcvToPass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'à $count pts de la réussite',
      one: 'à 1 pt de la réussite',
      zero: 'à moins d’un pt de la réussite',
    );
    return '$_temp0';
  }

  @override
  String get rcvNoComparison => 'Pas de comparaison';

  @override
  String get rcvNoComparisonYear => 'Pas de comparaison pour l’année';

  @override
  String rcvFirstStep(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Première étape de l’année',
      'other': 'Première période de l’année',
    });
    return '$_temp0';
  }

  @override
  String rcvYearWhole(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Les étapes se comparent entre elles',
      'other': 'Les périodes se comparent entre elles',
    });
    return '$_temp0';
  }

  @override
  String get rcvNoRise => 'Aucune progression';

  @override
  String rcvNobodyRises(String code) {
    return 'Personne ne progresse depuis $code';
  }

  @override
  String get rcvNoDrop => 'Aucune baisse';

  @override
  String rcvNobodyDrops(String code) {
    return 'Personne ne baisse depuis $code';
  }

  @override
  String get rcvNoneUnder => 'Personne sous le seuil';

  @override
  String get rcvAllPass => 'Tous les élèves classés réussissent';

  @override
  String get rcvFilterAll => 'Tous';

  @override
  String get rcvFilterSupport => 'À accompagner';

  @override
  String get rcvFilterRising => 'En progrès';

  @override
  String get rcvFilterFalling => 'En baisse';

  @override
  String get rcvFilterUnranked => 'Non classés';

  @override
  String get rcvNoMatch => 'Aucun élève ne correspond.';

  @override
  String get rcvColRank => 'Rang';

  @override
  String get rcvColExam => 'Exam.';

  @override
  String get rcvColDetail => 'Détail';

  @override
  String get rcvUnranked => 'Non classé · aucune note';

  @override
  String rcvFootMoves(String code, int seuil) {
    return '▲▼ places gagnées ou perdues depuis $code. Le trait dans la barre marque le seuil de $seuil %. L’œil ouvre le détail de l’élève.';
  }

  @override
  String rcvFoot(int seuil) {
    return 'Le trait dans la barre marque le seuil de $seuil %. L’œil ouvre le détail de l’élève.';
  }

  @override
  String rcvRowRanked(String student, int place, int count, String value) {
    return '$student, $place sur $count, $value %';
  }

  @override
  String rcvRowUnranked(String student) {
    return '$student, non classé';
  }

  @override
  String rcvRanksUpdated(String cible) {
    return 'Rangs mis à jour : $cible';
  }

  @override
  String get rcvEmptyTitle => 'Aucun résultat pour cette classe';

  @override
  String rcvEmptyText(String temps) {
    return 'Aucune note n’a encore été saisie pour $temps dans cette classe.';
  }

  @override
  String rcvCoursesTitle(String classe) {
    return 'Où la $classe est forte, où elle décroche';
  }

  @override
  String get rcvCoursesText =>
      'Moyenne de la classe par cours, comparée au niveau (trait). Touchez un cours pour voir ses élèves.';

  @override
  String get rcvWeakestFirst => 'Du plus faible';

  @override
  String get rcvReportOrder => 'Ordre du bulletin';

  @override
  String rcvVsLevel(String delta) {
    return '$delta pts vs niveau';
  }

  @override
  String rcvVsLevelShort(String delta) {
    return '$delta vs niveau';
  }

  @override
  String rcvUnderHalf(int count, int seuil) {
    return '$count sous $seuil %';
  }

  @override
  String rcvPassRate(String value) {
    return '$value % de réussite';
  }

  @override
  String get rcvForbidden =>
      'Votre compte ne permet pas de voir les résultats de cette classe. Adressez-vous à la direction si vous en avez besoin.';

  @override
  String get rcvNoTeacher => 'Enseignant non affecté';

  @override
  String get rcvCourseEmpty => 'Aucune note dans ce cours.';

  @override
  String get rcvHeatTitle => 'Carte de chaleur élèves × cours';

  @override
  String rcvHeatText(int seuil) {
    return 'Rouge : sous $seuil %. Survolez pour suivre une ligne et une colonne, touchez un nom pour ouvrir la fiche.';
  }

  @override
  String rcvHeatTextTouch(int seuil) {
    return 'Rouge : sous $seuil %. Touchez une case pour la lire, un nom pour ouvrir la fiche.';
  }

  @override
  String get rcvColAverage => 'Moy.';

  @override
  String rcvSheetEyebrow(String classe, String temps) {
    return 'Classe $classe · $temps';
  }

  @override
  String rcvSheetRank(int place, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      place,
      locale: localeName,
      other: '${place}e',
      one: '1er',
    );
    return '$_temp0 sur $count';
  }

  @override
  String rcvSheetMove(int delta, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      delta,
      locale: localeName,
      other: '$delta places depuis $code',
      one: '1 place depuis $code',
    );
    return '$_temp0';
  }

  @override
  String get rcvSheetAverage => 'Moyenne';

  @override
  String rcvSheetSince(String code) {
    return 'Depuis $code';
  }

  @override
  String rcvSheetPeriods(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Par étape',
      'other': 'Par période',
    });
    return '$_temp0';
  }

  @override
  String get rcvSheetPeriodsHint => 'barre : l’élève · trait : la classe';

  @override
  String get rcvSheetStrong => 'Points forts';

  @override
  String get rcvSheetWeak => 'À travailler';

  @override
  String get rcvSheetCourses => 'Tous les cours';

  @override
  String get rcvSheetCoursesHint => 'trait : moyenne de la classe';

  @override
  String get rcvSheetEvolution => 'Évolution';

  @override
  String get rcvSheetUnranked =>
      'Aucune note pour cet élève : il n’est pas classé.';

  @override
  String bulletinsHeroEyebrow(String niveau) {
    return 'Résultats · Bulletins · $niveau';
  }

  @override
  String bulletinsStatusSealed(String date) {
    return 'scellés le $date';
  }

  @override
  String get bulletinsStatusProvisional => 'bulletins provisoires';

  @override
  String bulletinsStatusToday(String date) {
    return 'au $date';
  }

  @override
  String get bulletinsStepsGroup => 'Étapes de l\'année';

  @override
  String get bulletinsHanded => 'en main propre';

  @override
  String get bulletinsVisible => 'Visible par les parents';

  @override
  String get bulletinsVisibleDetail => 'sur le portail';

  @override
  String get bulletinsToHand => 'à remettre';

  @override
  String get bulletinsSealedOnLabel => 'Scellés le';

  @override
  String bulletinsNumbered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bulletins numérotés',
      one: '1 bulletin numéroté',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsComplete => 'Bulletins complets';

  @override
  String get bulletinsCompleteDetail => 'toutes notes saisies';

  @override
  String get bulletinsIncomplete => 'Incomplets';

  @override
  String bulletinsIncompleteUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'élèves',
      one: 'élève',
      zero: 'élève',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsIncompleteDetail => 'notes manquantes';

  @override
  String get bulletinsMissing => 'Notes manquantes';

  @override
  String bulletinsMissingUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'notes',
      one: 'note',
      zero: 'note',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsMissingExam => 'dont l\'examen';

  @override
  String bulletinsMissingCourses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count cours',
      one: 'dans 1 cours',
      zero: 'aucun cours',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsStep => 'Étape';

  @override
  String get bulletinsStepNext => 'la prochaine à sceller';

  @override
  String get bulletinsStepLater => 'pas encore à sceller';

  @override
  String get bulletinsColDetail => 'Détail';

  @override
  String get bulletinsColStatus => 'État';

  @override
  String get bulletinsNumberPending => 'attribué au scellement';

  @override
  String bulletinsRank(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '${n}e',
      one: '1er',
    );
    return '$_temp0';
  }

  @override
  String bulletinsRankTied(String rang) {
    return '$rang ex';
  }

  @override
  String get bulletinsUnrankedShort => 'NC';

  @override
  String bulletinsPreviewEyebrow(String classe, String etape) {
    return 'Bulletin · Classe $classe · $etape';
  }

  @override
  String bulletinsPreviewSealed(String date) {
    return 'Scellé le $date';
  }

  @override
  String get bulletinsPreviewVisible => 'visible par les parents';

  @override
  String bulletinsPreviewRectified(int n) {
    return 'rectificatif R$n';
  }

  @override
  String get bulletinsPreviewProvisional => 'Provisoire · non scellé';

  @override
  String get bulletinsPreviewComplete =>
      'Complet, en attente du scellement de l\'étape.';

  @override
  String bulletinsPreviewMissing(String cours) {
    return 'Il manque : $cours.';
  }

  @override
  String get bulletinsPreviewNoGrade =>
      'Aucune note saisie : l\'élève ne sera pas classé.';

  @override
  String get bulletinsPreviewSays => 'Ce que dit le bulletin';

  @override
  String get bulletinsPreviewNoCourse => 'Aucun cours compté sur cette étape.';

  @override
  String get bulletinsPreviewOpen => 'Voir le bulletin';

  @override
  String bulletinsDocumentBack(String classe) {
    return 'Bulletins · Classe $classe';
  }

  @override
  String get bulletinsDocumentProvisional => 'Provisoire : non scellé';

  @override
  String bulletinsRectifiedLead(int n) {
    return 'Bulletin rectificatif R$n';
  }

  @override
  String bulletinsRectifiedBody(String date, String numero, String ancien) {
    return ', scellé le $date après réouverture de l\'étape. Il remplace le bulletin N° $numero du $ancien, conservé dans l\'historique avec la mention « Remplacé ».';
  }

  @override
  String get bulletinsSealReadyNote =>
      'Toutes les notes sont saisies : les bulletins sont prêts.';

  @override
  String get bulletinsCloseExamRequired =>
      'Personne n\'a de note d\'examen dans ces cours : saisissez-les, ou déclarez le cours « sans examen », puis scellez.';

  @override
  String rpvEyebrow(String level) {
    return 'Résultats · Palmarès · $level';
  }

  @override
  String rpvTitle(String step) {
    return 'Palmarès · $step';
  }

  @override
  String rpvStatus(String classe, String year, String day, int seuil) {
    return 'Classe $classe · année scolaire $year · au $day · seuil de réussite $seuil %';
  }

  @override
  String get rpvLaunch => 'Lancer la cérémonie';

  @override
  String get rpvLocked =>
      'La cérémonie se lance quand le palmarès est définitif : les rangs peuvent encore bouger.';

  @override
  String get rpvFinalText =>
      'Les rangs ne bougent plus : prêt à proclamer et à imprimer.';

  @override
  String get rpvProvisionalText =>
      'Imprimable avec le filigrane « Provisoire ». Les rangs peuvent encore bouger.';

  @override
  String rpvPeriodsClosed(int closed, int total, String unit) {
    String _temp0 = intl.Intl.pluralLogic(
      closed,
      locale: localeName,
      other: '$closed étapes clôturées',
      one: '1 étape clôturée',
      zero: '0 étape clôturée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      closed,
      locale: localeName,
      other: '$closed périodes clôturées',
      one: '1 période clôturée',
      zero: '0 période clôturée',
    );
    String _temp2 = intl.Intl.selectLogic(unit, {
      'etape': '$_temp0 sur $total',
      'other': '$_temp1 sur $total',
    });
    return '$_temp2';
  }

  @override
  String rpvExamIn(int done, int total) {
    return 'Examen saisi dans $done cours sur $total';
  }

  @override
  String rpvExamInOf(int done, int total, String step) {
    return 'Examen saisi dans $done cours sur $total ($step)';
  }

  @override
  String get rpvExamsDone => 'Examens complets';

  @override
  String rpvToClose(String step) {
    return '$step à clôturer';
  }

  @override
  String get rpvCompleteExam => 'Compléter l’examen';

  @override
  String get rpvSeeClosing => 'Voir la clôture';

  @override
  String get rpvFigProclaim => 'Élèves à proclamer';

  @override
  String rpvFigPassed(int seuil) {
    return 'à $seuil % ou plus';
  }

  @override
  String get rpvFigDistinction => 'Distinction ou plus';

  @override
  String rpvFigDistinctionDetail(int top, int great) {
    return '$top plus grande · $great grande';
  }

  @override
  String get rpvFigPrinted => 'imprimés, non cités';

  @override
  String get rpvFigNoGrade => 'aucune note';

  @override
  String rpvFigStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'élèves',
      one: 'élève',
      zero: 'élève',
    );
    return '$_temp0';
  }

  @override
  String get rpvTabs => 'Vues du palmarès';

  @override
  String get rpvTabPrizes => 'Prix';

  @override
  String get rpvTabGrid => 'Feuille de cotes';

  @override
  String get rpvTabGridShort => 'Cotes';

  @override
  String rpvListTitle(String classe) {
    return 'Proclamation · Classe $classe';
  }

  @override
  String rpvListText(String place, int ranked) {
    String _temp0 = intl.Intl.pluralLogic(
      ranked,
      locale: localeName,
      other: '$ranked élèves classés',
      one: '1 élève classé',
    );
    return '$place · $_temp0 · dans l’ordre de lecture, par mention';
  }

  @override
  String rpvBelowText(String students) {
    return '$students · imprimés, non cités à la cérémonie';
  }

  @override
  String get rpvUnranked => 'Non classés (aucune note) :';

  @override
  String get rpvWatermark => 'PROVISOIRE';

  @override
  String rpvRow(String name, String place, String percent) {
    return '$name, $place, $percent. Voir le détail';
  }

  @override
  String rpvPrizeRow(
    String branch,
    String name,
    String classe,
    String percent,
  ) {
    return '$branch : $name, $classe, $percent. Voir le détail';
  }

  @override
  String rpvSheetEyebrow(String classe, String step) {
    return 'Palmarès · Classe $classe · $step';
  }

  @override
  String rpvPlaceOf(String place, int count) {
    return '$place sur $count';
  }

  @override
  String rpvPoints(String points) {
    return '$points points';
  }

  @override
  String get rpvColBranch => 'Branche';

  @override
  String get rpvColPoints => 'Points';

  @override
  String get rpvColTotal => 'Total';

  @override
  String rpvSheetExam(String periods, String step) {
    return '$periods + Examen · $step. L’examen compte double.';
  }

  @override
  String rpvSheetExamPartial(String periods, String step, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cours saisis',
      one: '1 cours saisi',
      zero: 'aucun cours saisi',
    );
    return '$periods + Examen · $step ($_temp0). L’examen compte double.';
  }

  @override
  String get rpvAwardedFor => 'Prix décernés pour';

  @override
  String get rpvWholeSchool => 'Toute l’école';

  @override
  String rpvExcellence(String scope) {
    return 'Prix d’excellence · $scope';
  }

  @override
  String rpvExcellenceText(String step) {
    return 'Les 10 premiers, toutes classes confondues · $step.';
  }

  @override
  String rpvExcellenceTextProvisional(String step) {
    return 'Les 10 premiers, toutes classes confondues · $step · provisoire.';
  }

  @override
  String rpvBranchPrizes(String scope) {
    return 'Prix par branche · $scope';
  }

  @override
  String get rpvBranchPrizesText => 'Le lauréat de chaque cours, avec sa note.';

  @override
  String get rpvBranchPrizesTextProvisional =>
      'Le lauréat de chaque cours, avec sa note · provisoire.';

  @override
  String get rpvBranchPrizesNone => 'Aucune note : pas encore de lauréat.';

  @override
  String get rpvBranchPrizesLevel =>
      'Les cours changent d’un niveau à l’autre : les prix par branche se décernent niveau par niveau.';

  @override
  String rpvBranchPrizesSeeLevel(String level) {
    return 'Voir les prix · $level';
  }

  @override
  String get rpvPrizesNotOffered => 'Ce temps n’existe pas partout';

  @override
  String get rpvPrizesNotOfferedText =>
      'Les cycles n’ont pas tous le même découpage de l’année. Choisissez l’année entière, ou un périmètre plus étroit.';

  @override
  String get rpvEmptyTitle => 'Aucun élève classé';

  @override
  String rpvEmptyText(String step) {
    return 'Aucune note n’a encore été saisie pour $step. Le palmarès s’établit à partir des notes.';
  }

  @override
  String rpvCeremonyText(String place, int ranked) {
    String _temp0 = intl.Intl.pluralLogic(
      ranked,
      locale: localeName,
      other: '$ranked élèves classés',
      one: '1 élève classé',
    );
    return '$place · $_temp0';
  }

  @override
  String docEyebrow(String year) {
    return 'Résultats · Documents · année scolaire $year';
  }

  @override
  String get docMenu => 'Documents';

  @override
  String get docTitle => 'Documents à imprimer';

  @override
  String get docIntro =>
      'Bulletins, fiches centralisatrices, palmarès, feuilles de cotes, classements, fiches d’évolution et prix : tout s’imprime et se retrouve ici.';

  @override
  String get docTileGenerated => 'Documents générés';

  @override
  String get docTileThisYear => 'cette année';

  @override
  String docTileLast(String date) {
    return 'dernier : $date';
  }

  @override
  String get docTileNone => 'aucun pour l’instant';

  @override
  String get docTileOutdated => 'À régénérer';

  @override
  String docTileDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'documents',
      one: 'document',
      zero: 'document',
    );
    return '$_temp0';
  }

  @override
  String docTileOutdatedNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'provisoires, étape clôturée',
      'other': 'provisoires, période clôturée',
    });
    return '$_temp0';
  }

  @override
  String get docTileUpToDate => 'tout est à jour';

  @override
  String docTileClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Étapes clôturées',
      'other': 'Périodes clôturées',
    });
    return '$_temp0';
  }

  @override
  String docTileOf(int total) {
    return '/ $total';
  }

  @override
  String docTileCurrent(String period) {
    return '$period en cours de saisie';
  }

  @override
  String get docTileYearClosed => 'année clôturée';

  @override
  String get docTileNoCurrent => 'aucune saisie en cours';

  @override
  String get docTabs => 'Vues de la page Documents';

  @override
  String get docTabGenerate => 'Générer';

  @override
  String get docTabHistory => 'Déjà générés';

  @override
  String get docTabHistoryShort => 'Générés';

  @override
  String docTabHistoryBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Déjà générés, $count à régénérer',
      one: 'Déjà générés, 1 à régénérer',
    );
    return '$_temp0';
  }

  @override
  String get docReady => 'Prêt à imprimer';

  @override
  String docReadyBulletins(String period) {
    return 'Bulletins de $period';
  }

  @override
  String docReadyBulletinsNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Toute l’école · étape clôturée',
      'other': 'Toute l’école · période clôturée',
    });
    return '$_temp0';
  }

  @override
  String docReadyPalmares(String term) {
    return 'Palmarès du $term';
  }

  @override
  String get docReadyPalmaresNote => 'Toute l’école · une page par classe';

  @override
  String docReadyFiche(String period) {
    return 'Fiches centralisatrices de $period';
  }

  @override
  String docReadyFicheNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Étape en cours · provisoire',
      'other': 'Période en cours · provisoire',
    });
    return '$_temp0';
  }

  @override
  String get docStepWhat => 'Quel document ?';

  @override
  String get docStepWho => 'Pour qui ?';

  @override
  String docStepWhen(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Pour quelle étape ?',
      'other': 'Pour quelle période ?',
    });
    return '$_temp0';
  }

  @override
  String get docWhoPrizes =>
      'Les prix se décernent pour un niveau, un cycle ou l’école.';

  @override
  String docWhoSchool(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count classes de l’école, de tous les cycles.',
      one: 'La seule classe de l’école.',
    );
    return '$_temp0';
  }

  @override
  String docWhoSchoolTwo(int count) {
    return 'Les $count classes de l’école, des deux cycles.';
  }

  @override
  String get docWhenNote => 'La frise du bandeau suit votre choix.';

  @override
  String docWhenFiche(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Une fiche centralisatrice porte sur une étape.',
      'other':
          'Une fiche centralisatrice porte sur une étape : une période ou un trimestre.',
    });
    return '$_temp0';
  }

  @override
  String docWhenEvolution(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'La fiche d’évolution reprend toutes les étapes déjà ouvertes : pas de choix ici.',
      'other':
          'La fiche d’évolution reprend toutes les périodes déjà ouvertes : pas de choix ici.',
    });
    return '$_temp0';
  }

  @override
  String get docScopeSchool => 'Toute l’école';

  @override
  String get docScopeCycle => 'Un cycle';

  @override
  String get docScopeLevel => 'Un niveau';

  @override
  String get docScopeClassroom => 'Une classe';

  @override
  String get docScopeStudent => 'Un élève';

  @override
  String get docPickStudent => 'Élève';

  @override
  String get docPickStudentHint => 'Choisir un élève';

  @override
  String get docNoStudent => 'Aucun élève dans cette classe.';

  @override
  String get docKindBulletins => 'Bulletins';

  @override
  String get docKindBulletinsNote =>
      'Une page par élève : points par branche, total, place, mention.';

  @override
  String get docKindFiche => 'Fiche centralisatrice';

  @override
  String get docKindFicheNote =>
      'Les notes d’une classe pour une étape, élève par élève, branche par branche.';

  @override
  String get docKindPalmares => 'Palmarès';

  @override
  String get docKindPalmaresNote =>
      'La liste de proclamation, par mention, une page par classe.';

  @override
  String get docKindCotes => 'Feuille de cotes';

  @override
  String get docKindCotesNote =>
      'La grille officielle des points, total et pourcentage.';

  @override
  String get docKindClassement => 'Classement';

  @override
  String get docKindClassementNote =>
      'Rang, moyenne et mention de chaque élève.';

  @override
  String get docKindEvolution => 'Fiches d’évolution';

  @override
  String docKindEvolutionNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Une page par élève : ses pourcentages étape par étape.',
      'other': 'Une page par élève : ses pourcentages période par période.',
    });
    return '$_temp0';
  }

  @override
  String get docKindPrix => 'Prix';

  @override
  String get docKindPrixNote =>
      'Prix d’excellence et prix par branche, pour un niveau, un cycle ou l’école.';

  @override
  String get docPreview => 'Aperçu';

  @override
  String get docYearCurrent => 'année en cours';

  @override
  String get docYear => 'année';

  @override
  String docUnitClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'classes',
      one: 'classe',
    );
    return '$_temp0';
  }

  @override
  String docUnitStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'élèves',
      one: 'élève',
    );
    return '$_temp0';
  }

  @override
  String docUnitPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pages',
      one: 'page',
    );
    return '$_temp0';
  }

  @override
  String get docFinal => 'Définitif';

  @override
  String get docFinalNote => 'Rangs figés : document officiel.';

  @override
  String get docProvisional => 'Provisoire';

  @override
  String docProvisionalSome(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes sur $total provisoires',
      one: '1 classe sur $total provisoire',
    );
    return '$_temp0';
  }

  @override
  String get docProvisionalNote => 'Imprimé avec le filigrane « Provisoire ».';

  @override
  String get docClassFinal => 'définitif';

  @override
  String docClassExam(String step, int done, int total) {
    return 'examen $step : $done cours sur $total';
  }

  @override
  String docClassExamAny(int done, int total) {
    return 'examen : $done cours sur $total';
  }

  @override
  String docClassOpen(String step) {
    return '$step pas encore clôturé';
  }

  @override
  String get docClassAhead => 'étapes encore à venir';

  @override
  String get docClassToSeal => 'notes closes, à sceller';

  @override
  String docIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count classes ne sont pas comprises : autre rythme, sans cours ou sans élève.',
      one:
          '1 classe n’est pas comprise : autre rythme, sans cours ou sans élève.',
    );
    return '$_temp0';
  }

  @override
  String get docOrder => 'Ordre des élèves';

  @override
  String get docOrderRank => 'Par rang';

  @override
  String get docOrderAlpha => 'Alphabétique';

  @override
  String get docFile => 'Fichier';

  @override
  String get docFileSingle => 'Un seul fichier';

  @override
  String get docFilePerClass => 'Un par classe';

  @override
  String docGenerate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Générer $count pages',
      one: 'Générer le document',
    );
    return '$_temp0';
  }

  @override
  String get docGenerateAny => 'Générer le document';

  @override
  String docAlready(String date) {
    return 'Déjà généré le $date';
  }

  @override
  String get docReopen => 'Rouvrir le document';

  @override
  String get docRunning => 'Génération…';

  @override
  String docRunningCount(int done, int total) {
    return '$done / $total classes';
  }

  @override
  String docRunningOther(String document) {
    return 'Une génération est déjà en cours dans l’école : $document. La vôtre pourra partir ensuite.';
  }

  @override
  String get docRunningLost =>
      'Connexion perdue : la génération continue sur le serveur.';

  @override
  String get docDone => 'Prêt · ajouté aux documents générés';

  @override
  String get docDoneAlready => 'Ce document définitif existait déjà.';

  @override
  String docSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir les $count pages',
      one: 'Voir la page',
      zero: 'Voir le document',
    );
    return '$_temp0';
  }

  @override
  String get docSeeHistory => 'Voir l’historique';

  @override
  String get docRetry => 'Réessayer';

  @override
  String get docErrorOffline =>
      'Pas de connexion : les documents se génèrent en ligne.';

  @override
  String get docErrorForbidden =>
      'Votre compte ne permet pas d’imprimer ce document.';

  @override
  String get docErrorBusy =>
      'Une autre génération est en cours dans l’école. Réessayez quand elle sera finie.';

  @override
  String get docErrorNoStudent => 'Aucun élève à imprimer pour ce choix.';

  @override
  String get docErrorNotStarted => 'Cette étape n’a pas encore commencé.';

  @override
  String docErrorNotOffered(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Ce choix n’est pas proposé pour ce document. Changez l’étape ou le périmètre.',
      'other':
          'Ce choix n’est pas proposé pour ce document. Changez la période ou le périmètre.',
    });
    return '$_temp0';
  }

  @override
  String get docErrorNotFound =>
      'Ce choix n’existe plus. Changez la classe ou l’élève.';

  @override
  String get docErrorInterrupted =>
      'La génération a été interrompue. Relancez-la.';

  @override
  String get docErrorExpired =>
      'Ce fichier n’est plus gardé : un document provisoire se garde 24 heures. Régénérez-le.';

  @override
  String get docErrorOpenBusy =>
      'Le serveur prépare un autre document. Réessayez dans un instant.';

  @override
  String get docErrorAny => 'Le document n’a pas pu être préparé. Réessayez.';

  @override
  String get docFilterAll => 'Tous les documents';

  @override
  String docFilterOutdated(int count) {
    return 'À régénérer ($count)';
  }

  @override
  String get docFilterLabel => 'Filtrer par document';

  @override
  String docSearch(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Classe, niveau, étape…',
      'other': 'Classe, niveau, période…',
    });
    return '$_temp0';
  }

  @override
  String get docOutdated => 'À régénérer';

  @override
  String get docFailed => 'Échec';

  @override
  String get docInProgress => 'En cours';

  @override
  String docRowSize(int classes, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      classes,
      locale: localeName,
      other: '$classes classes',
      one: '1 classe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pages',
      one: '1 page',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String docRowSheet(int classes) {
    String _temp0 = intl.Intl.pluralLogic(
      classes,
      locale: localeName,
      other: '$classes classes',
      one: '1 classe',
    );
    return '$_temp0 · Excel';
  }

  @override
  String get docYou => 'Vous';

  @override
  String docOpenDetail(String document) {
    return 'Voir le détail de $document';
  }

  @override
  String get docHistoryEmpty => 'Aucun document ne correspond.';

  @override
  String get docHistoryNone => 'Aucun document généré cette année.';

  @override
  String get docClearFilters => 'Effacer les filtres';

  @override
  String get docShowMore => 'Afficher la suite';

  @override
  String docDetailEyebrow(String date) {
    return 'Document généré · $date';
  }

  @override
  String get docDetailClasses => 'Classes';

  @override
  String get docDetailStudents => 'Élèves';

  @override
  String get docDetailPages => 'Pages';

  @override
  String get docDetailStatus => 'Statut';

  @override
  String get docDetailBy => 'Généré par';

  @override
  String docDetailByValue(String author, String date) {
    return '$author, le $date';
  }

  @override
  String get docDetailContent => 'Contenu';

  @override
  String get docDetailFrom => 'Depuis';

  @override
  String get docDetailFromHere => 'Documents';

  @override
  String get docDetailFromScreen => 'Un autre écran des résultats';

  @override
  String get docDetailPart => 'Partie';

  @override
  String get docDetailReplaced => 'Refait depuis';

  @override
  String get docProvisionalMark => 'Provisoire · avec filigrane';

  @override
  String docOutdatedNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'L’étape a été clôturée, ou ses résultats ont changé, depuis cette génération. Régénérez ce document pour en avoir la version à jour.',
      'other':
          'La période a été clôturée, ou ses résultats ont changé, depuis cette génération. Régénérez ce document pour en avoir la version à jour.',
    });
    return '$_temp0';
  }

  @override
  String get docExpiredNote =>
      'Le fichier n’est plus gardé : un document provisoire se garde 24 heures.';

  @override
  String get docScreenNote =>
      'Imprimé depuis un autre écran : son fichier n’est pas gardé ici.';

  @override
  String get docRegenerate => 'Régénérer';

  @override
  String get docOpenOrigin => 'Ouvrir l’écran d’origine';

  @override
  String get docFilesTitle => 'Un fichier par classe';

  @override
  String docFilesPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get docNothingTitle => 'Rien à imprimer pour l’instant';

  @override
  String docNothingNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Les documents seront proposés dès que la première étape aura commencé.',
      'other':
          'Les documents seront proposés dès que la première période aura commencé.',
    });
    return '$_temp0';
  }

  @override
  String get docForbidden =>
      'Votre compte ne permet pas de voir les documents des résultats. Adressez-vous à la direction si vous en avez besoin.';

  @override
  String get bulletinsPartial =>
      'Le scellement s\'est arrêté avant la fin : des élèves n\'ont pas encore leur bulletin.';

  @override
  String bulletinsPartialCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count élèves n\'ont pas encore leur bulletin.',
      one: '1 élève n\'a pas encore son bulletin.',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPartialResume => 'Reprendre le scellement';

  @override
  String get bulletinsNextNotStarted => 'Elle n\'a pas encore commencé.';

  @override
  String get bulletinsPrepNotStarted =>
      'Cette étape n\'a pas encore commencé : il n\'y a rien à sceller pour l\'instant.';

  @override
  String get bulletinsRowProvisional => 'Provisoire';

  @override
  String get bulletinsPreviewUnknown => 'En attente du scellement de l\'étape.';

  @override
  String bulletinsSealZeros(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes manquantes compteront 0.',
      one: '1 note manquante comptera 0.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsSealExams(String cours) {
    return 'Personne n\'a de note d\'examen en $cours. Le scellement sera refusé tant que l\'examen n\'est pas saisi, ou le cours déclaré « sans examen ».';
  }

  @override
  String get bulletinsSealKeepNumbers =>
      'les bulletins **gardent leur numéro**, avec une nouvelle date et un nouveau code QR ;';

  @override
  String docRunningThis(String document) {
    return 'En cours : $document.';
  }

  @override
  String docOutcomeOther(String document, String reason) {
    return '$document : $reason';
  }

  @override
  String docDoneOther(String document) {
    return 'Prêt : $document';
  }

  @override
  String get docOtherFinished =>
      'L’autre génération est finie : la vôtre peut partir.';

  @override
  String get docRegenerateBusy =>
      'Une génération est déjà en cours. Régénérez ce document quand elle sera finie.';
}
