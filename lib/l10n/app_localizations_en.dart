// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get hello => 'Hello';

  @override
  String get login => 'Login';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign In';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get loginEyebrow => 'Management area';

  @override
  String get loginSubtitle => 'Access your school\'s dashboard.';

  @override
  String get loginEmailLabel => 'Email address';

  @override
  String get loginSubmitting => 'Signing in…';

  @override
  String get loginSignature => 'eteyelo · the school, in Lingala';

  @override
  String get loginBrandTitle => 'The Congolese school, now digital.';

  @override
  String get loginBrandTitleCondensed => 'The school, now digital.';

  @override
  String get loginBrandTitleHighlight => 'digital';

  @override
  String get loginBrandSubtitle =>
      'Registrations, finances, classes and attendance — one app, on every screen.';

  @override
  String get loginEmailRequired => 'Email address is required.';

  @override
  String get loginEmailInvalid => 'Invalid email format.';

  @override
  String get loginPasswordRequired => 'Password is required.';

  @override
  String get loginErrorInvalidCredentials =>
      'Incorrect email or password. Check your credentials and try again.';

  @override
  String get loginErrorNetwork => 'No connection. Check your network.';

  @override
  String get loginErrorAccountDisabled =>
      'Account disabled. Contact your school administrator.';

  @override
  String get loginErrorServer => 'Server error. Please try again shortly.';

  @override
  String loginErrorRateLimited(int seconds) {
    return 'Too many attempts. Try again in ${seconds}s';
  }

  @override
  String get loginContactAdmin => 'Contact the administrator';

  @override
  String get loginErrorOfflineFirstLogin =>
      'No connection, and this account has never signed in on this tablet. A first online sign-in is required.';

  @override
  String get loginErrorOfflineWindowExpired =>
      'Offline work period expired. Sign in online as soon as the network is back.';

  @override
  String get showPassword => 'Show';

  @override
  String get hidePassword => 'Hide';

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
  String get splashTagline => 'Simplify your school management';

  @override
  String get splashSemanticsLabel => 'ETEELO CONNECT — splash screen';

  @override
  String get schoolLogoSemanticsLabel => 'School logo';

  @override
  String get sessionOfflineBanner => 'Offline session — verified locally';

  @override
  String get sessionWarningBanner => 'Session needs refresh — reconnect soon';

  @override
  String get sessionReadOnlyBanner =>
      'Read-only — online reconnection required';

  @override
  String get splashErrorTitle => 'Connection failed';

  @override
  String get splashErrorMessage =>
      'Unable to load the application data. Check your connection, then try again.';

  @override
  String get webOfflineTitle => 'Connection required';

  @override
  String get webOfflineMessage =>
      'The web version only works online. Check your connection: the application will resume on its own as soon as it is back.';

  @override
  String get splashErrorRetry => 'Retry';

  @override
  String get accueilUnknownRightsTitle => 'Rights not known';

  @override
  String get accueilUnknownRightsMessage =>
      'Your rights are not known on this device yet. Sign in online to retrieve them.';

  @override
  String get accueilNoAccessTitle => 'No module available';

  @override
  String get accueilNoAccessMessage =>
      'Your account has access to no module. Contact your school administrator to have your rights adjusted.';

  @override
  String get accueilNoAccessOfflineMessage =>
      'Your session was opened offline and no rights are known for this account. Sign in online as soon as the network is available.';

  @override
  String get splashForbiddenTitle => 'Access not allowed';

  @override
  String get splashForbiddenMessage =>
      'Your account does not have the rights needed to open the application. Contact your school administrator.';

  @override
  String get splashNotProvisionedTitle => 'School not set up yet';

  @override
  String get splashNotProvisionedMessage =>
      'This school has no open academic year yet. Setup declares the year, the classes and the fees, then brings the school into service.';

  @override
  String get splashNotProvisionedAction => 'Set up the school';

  @override
  String get splashNotProvisionedWaitMessage =>
      'This school has no open academic year yet. Only school management can set it up — check with them before retrying.';

  @override
  String get configurationTitle => 'Setup';

  @override
  String get configurationSubtitle => 'Bringing the school into service';

  @override
  String configurationStepCounter(int current, int total) {
    return 'Step $current / $total';
  }

  @override
  String get configurationExitTooltip => 'Leave setup';

  @override
  String get configurationStepSchool => 'School';

  @override
  String get configurationStepAcademicYear => 'Year';

  @override
  String get configurationStepStructure => 'Structure';

  @override
  String get configurationStepFees => 'Fees';

  @override
  String get configurationStepActivation => 'Activation';

  @override
  String configurationStepSemantics(int current, int total, String title) {
    return 'Step $current of $total, $title';
  }

  @override
  String get configurationBack => 'Back';

  @override
  String get configurationSave => 'Save';

  @override
  String get configurationContinue => 'Continue';

  @override
  String get configurationSaving => 'Saving…';

  @override
  String get configurationSaved => 'Saved';

  @override
  String get configurationDraftSaved => 'Draft saved';

  @override
  String get configurationSaveBarDefaultHint =>
      'Fill in the required fields to continue';

  @override
  String get configurationSchoolSectionTitle => 'School identity';

  @override
  String get configurationSchoolSectionSubtitle =>
      'This information appears on certificates, receipts and report cards.';

  @override
  String get configurationSchoolName => 'School name';

  @override
  String get configurationSchoolCountry => 'Country';

  @override
  String get configurationSchoolCity => 'City';

  @override
  String get configurationSchoolDistrict => 'District';

  @override
  String get configurationSchoolMunicipality => 'Municipality';

  @override
  String get configurationSchoolMunicipalityPlaceholder =>
      'Pick a district first';

  @override
  String get configurationSchoolAddress => 'Address';

  @override
  String get configurationSchoolPhone => 'School phone';

  @override
  String get configurationSchoolTillPhone => 'Till phone number';

  @override
  String get configurationSchoolTicketCopies => 'Copies per ticket';

  @override
  String get configurationSchoolTicketCopiesHelper =>
      'Number offered by default when printing a collection or sale ticket. The cashier can adjust it for each ticket.';

  @override
  String configurationSchoolTicketCopiesDefault(int count) {
    return '$count (default)';
  }

  @override
  String get configurationSchoolEmail => 'School email';

  @override
  String configurationSchoolMissingHint(String fields) {
    return 'Still needed: $fields';
  }

  @override
  String get configurationSchoolReadOnlyNote =>
      'Country and city are fixed: the application is deployed in Kinshasa.';

  @override
  String get configurationYearSectionTitle => 'Academic year';

  @override
  String get configurationYearSectionSubtitle =>
      'A first year is proposed from today\'s date — adjust the dates if needed.';

  @override
  String get configurationYearProposed => 'Proposed automatically';

  @override
  String get configurationYearEdited => 'Edited';

  @override
  String get configurationYearRestore => 'Restore the proposal';

  @override
  String get configurationYearStart => 'First day of class';

  @override
  String get configurationYearEnd => 'End of year';

  @override
  String get configurationYearDuration => 'Length';

  @override
  String configurationYearDurationValue(int months) {
    return '≈ $months months';
  }

  @override
  String get configurationYearRangeError => 'The end must follow the start';

  @override
  String get configurationYearPeriodsNote =>
      'Terms and semesters are set later, in Results.';

  @override
  String get configurationStructureTitle => 'Cycles, levels and classes';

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
      other: 'levels',
      one: 'level',
    );
    return '$_temp0';
  }

  @override
  String configurationTotalClassrooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'classes',
      one: 'class',
    );
    return '$_temp0';
  }

  @override
  String configurationTotalCourses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'courses',
      one: 'course',
    );
    return '$_temp0';
  }

  @override
  String get configurationCycleClassroomsPerLevel => 'Classes per level';

  @override
  String get configurationCycleNotOffered => 'Not offered';

  @override
  String configurationCycleSummary(int open, int total, int classrooms) {
    String _temp0 = intl.Intl.pluralLogic(
      classrooms,
      locale: localeName,
      other: '$classrooms classes',
      one: '$classrooms class',
    );
    return '$open / $total · $_temp0';
  }

  @override
  String get configurationLevelNotOffered => 'Level not offered this year';

  @override
  String get configurationLevelNoGrid =>
      'No official grid — these classes will have no courses.';

  @override
  String configurationSectionsServed(String level) {
    return 'Grids served on $level';
  }

  @override
  String configurationSectionCourses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '$count course',
    );
    return '$_temp0';
  }

  @override
  String configurationStructureHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes will be created for the year',
      one: '$count class will be created for the year',
    );
    return '$_temp0';
  }

  @override
  String get configurationStructureEmptyHint => 'Tick at least one level';

  @override
  String get configurationStructureEmptyTitle => 'No level selected';

  @override
  String get configurationStructureEmptyMessage =>
      'A school needs at least one class to open enrolments. Restore the default proposal, or tick the levels you are opening.';

  @override
  String get configurationStructureRestore => 'Restore the proposal';

  @override
  String get configurationFeesTitle => 'School fees';

  @override
  String get configurationFeeNew => 'New fee';

  @override
  String get configurationFeeFormTitle => 'New fee';

  @override
  String get configurationFeeFormEditTitle => 'Edit fee';

  @override
  String get configurationFeeType => 'Fee type';

  @override
  String configurationFeeTypeOthers(int count) {
    return 'Other types ($count)';
  }

  @override
  String get configurationFeeLabel => 'Label shown to parents';

  @override
  String get configurationFeeAmount => 'Amount';

  @override
  String get configurationFeeCurrency => 'Currency';

  @override
  String get configurationFeeDueAt => 'Due date';

  @override
  String get configurationFeeScope => 'Applies to';

  @override
  String get configurationFeeScopeAll => 'All opened levels';

  @override
  String get configurationFeeScopeSome => 'Selected levels';

  @override
  String configurationFeeScopeAllHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open levels',
      one: '$count open level',
    );
    return 'Will apply to $_temp0';
  }

  @override
  String configurationFeeScopeCount(int selected, int total) {
    return '$selected / $total selected';
  }

  @override
  String get configurationFeeScopeWholeCycle => 'Whole cycle';

  @override
  String get configurationFeeAdd => 'Add the fee';

  @override
  String get configurationFeeUpdate => 'Update';

  @override
  String get configurationFeeCancel => 'Cancel';

  @override
  String configurationFeeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fees defined',
      one: '$count fee defined',
      zero: 'No fee defined',
    );
    return '$_temp0';
  }

  @override
  String configurationFeeCatalogTotal(String total) {
    return 'Catalogue total: $total';
  }

  @override
  String get configurationFeePerStudent => 'per student';

  @override
  String configurationFeeLevelsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levels',
      one: '$count level',
    );
    return '$_temp0';
  }

  @override
  String configurationFeeDueLabel(String date) {
    return 'due $date';
  }

  @override
  String configurationFeeDeleted(String label) {
    return 'Fee \"$label\" deleted';
  }

  @override
  String get configurationFeeEdit => 'Edit fee';

  @override
  String get configurationFeeDelete => 'Delete fee';

  @override
  String configurationFeeSaved(String label) {
    return 'Fee \"$label\" saved';
  }

  @override
  String get configurationFeesEmptyTitle => 'No fees yet';

  @override
  String get configurationFeesEmptyMessage =>
      'Add at least one fee — registration, tuition, canteen — so billing can generate collection notes.';

  @override
  String get configurationFeesEmptyAction => 'Create the first fee';

  @override
  String get configurationFeesEmptyHint => 'Add at least one fee to continue';

  @override
  String get configurationFeesDraftHint => 'Finish the fee you are editing';

  @override
  String configurationFeesValidHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fees will be attached to the open levels',
      one: '$count fee will be attached to the open levels',
    );
    return '$_temp0';
  }

  @override
  String get configurationSummaryTitle => 'Summary';

  @override
  String get configurationSummaryEdit => 'Edit';

  @override
  String get configurationSummarySchool => 'School';

  @override
  String get configurationSummaryYear => 'Academic year';

  @override
  String configurationSummaryStructure(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '$count class',
    );
    return 'Structure · $_temp0';
  }

  @override
  String get configurationSummaryFees => 'School fees';

  @override
  String get configurationSummaryMissing => 'to be filled in';

  @override
  String configurationSummaryCycleLine(int levels, int classrooms) {
    String _temp0 = intl.Intl.pluralLogic(
      levels,
      locale: localeName,
      other: '$levels levels',
      one: '$levels level',
    );
    String _temp1 = intl.Intl.pluralLogic(
      classrooms,
      locale: localeName,
      other: '$classrooms classes',
      one: '$classrooms class',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get configurationSummaryNoGrid => 'no official grid';

  @override
  String get configurationCheckSchool => 'School identity complete';

  @override
  String get configurationCheckYear => 'Academic year dated';

  @override
  String configurationCheckClassrooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes ready to open',
      one: '$count class ready to open',
      zero: 'No class to open',
    );
    return '$_temp0';
  }

  @override
  String configurationCheckFees(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fees attached to levels',
      one: '$count fee attached to levels',
      zero: 'No fee attached to levels',
    );
    return '$_temp0';
  }

  @override
  String get configurationActivate => 'Bring the school into service';

  @override
  String get configurationActivating => 'Activating…';

  @override
  String get configurationActivateBlocked =>
      'Complete the amber items to activate.';

  @override
  String get configurationActivateFailed => 'Activation failed — try again.';

  @override
  String configurationActivatedTitle(String school) {
    return '$school is in service';
  }

  @override
  String configurationActivatedMessage(String year, int classrooms, int fees) {
    String _temp0 = intl.Intl.pluralLogic(
      classrooms,
      locale: localeName,
      other: '$classrooms classes',
      one: '$classrooms class',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fees,
      locale: localeName,
      other: '$fees fees',
      one: '$fees fee',
    );
    return 'The $year year is open with $_temp0 and $_temp1. You can enrol your first students.';
  }

  @override
  String get configurationGoHome => 'Go to the dashboard';

  @override
  String get configurationReviewSetup => 'Review the setup';

  @override
  String get configurationWarningsTitle => 'Worth knowing before activating';

  @override
  String get menuConfiguration => 'Setup';

  @override
  String get subMenuConfigurationSchool => 'School settings';

  @override
  String get configurationSettingsTitle => 'School setup';

  @override
  String configurationSettingsInService(String school) {
    return '$school · in service';
  }

  @override
  String configurationSettingsSummary(String year, int classrooms, int levels) {
    String _temp0 = intl.Intl.pluralLogic(
      classrooms,
      locale: localeName,
      other: '$classrooms classes',
      one: '$classrooms class',
    );
    String _temp1 = intl.Intl.pluralLogic(
      levels,
      locale: localeName,
      other: '$levels levels',
      one: '$levels level',
    );
    return '$year year · $_temp0 · $_temp1';
  }

  @override
  String get configurationSettingsNextYear => 'Prepare next year';

  @override
  String get configurationSettingsNextYearTooltip =>
      'Not available yet: the wizard cannot be replayed, as the server would refuse an already open year. A dedicated action is still to be delivered.';

  @override
  String get configurationSettingsTabIdentity => 'School identity';

  @override
  String get configurationSettingsTabStructure => 'Cycles, levels and classes';

  @override
  String get configurationSettingsTabFees => 'School fees';

  @override
  String get configurationSettingsReadOnly => 'read-only';

  @override
  String get configurationSettingsStructureReadOnlyNote =>
      'The structure can no longer be changed once the school is in service. The server cannot yet cleanly refuse deleting a populated level: wiring it here would risk breaking ongoing enrolments.';

  @override
  String get configurationSettingsSaved => 'Changes saved';

  @override
  String get configurationSettingsSave => 'Save';

  @override
  String get configurationSettingsNoYear => 'No open year';

  @override
  String configurationSettingsTariffsForLevel(String level) {
    return 'Tariffs for $level';
  }

  @override
  String get configurationSettingsTariffOne =>
      'Here a tariff carries a single level: each row is edited on its own.';

  @override
  String get configurationSectionsTitle => 'Fee sections';

  @override
  String get configurationSectionsSubtitle =>
      'The name your school gives each fee nature. Every tariff of the same nature is shown under that title.';

  @override
  String get configurationSectionsSave => 'Save sections';

  @override
  String get configurationSectionsSaved => 'Sections saved';

  @override
  String get configurationSectionsHiddenHint =>
      'Hidden: no longer offered for input, but still counted in the statistics.';

  @override
  String get configurationSectionsLabelRequired =>
      'Every section must have a name.';

  @override
  String get configurationSectionsReorderHint =>
      'Drag a section to move it up; this order is the tariff picker\'s.';

  @override
  String get configurationTariffAdd => 'Add a tariff';

  @override
  String get configurationTariffEdit => 'Edit tariff';

  @override
  String get configurationTariffNew => 'New tariff';

  @override
  String get configurationTariffDelete => 'Delete tariff';

  @override
  String configurationTariffDeleteConfirm(String label) {
    return 'Delete \"$label\"? Charges already generated are not affected.';
  }

  @override
  String get configurationTariffSaved => 'Tariff saved';

  @override
  String get configurationTariffDeleted => 'Tariff deleted';

  @override
  String get configurationTariffNone => 'No tariff on this level';

  @override
  String get configurationFeeTypesUnavailableTitle => 'Fee types unavailable';

  @override
  String get configurationFeeTypesUnavailableMessage =>
      'The fee type reference was not loaded. Reload it to enter the school fees.';

  @override
  String get configurationLoadingA11yLabel => 'Loading the step data';

  @override
  String get configurationErrorNetworkTitle => 'Connection lost';

  @override
  String get configurationErrorNetworkMessage =>
      'The setup was not sent. Check your connection, then try again.';

  @override
  String get configurationErrorSessionTitle => 'Your session has expired';

  @override
  String get configurationErrorSessionMessage =>
      'Sign in again to pick up where you left off. Your entries are kept.';

  @override
  String get configurationErrorForbiddenTitle => 'Access denied';

  @override
  String get configurationErrorForbiddenMessage =>
      'Only the school owner can set up the school. Contact your school administrator.';

  @override
  String get configurationErrorServerTitle => 'The server could not save';

  @override
  String get configurationErrorServerMessage =>
      'Something broke. Try again, and quote the code below to support if it persists.';

  @override
  String get configurationErrorRateTitle => 'Too many requests';

  @override
  String get configurationErrorRateMessage =>
      'The server is asking for a pause. Wait a few moments before carrying on.';

  @override
  String get configurationErrorYearExistsTitle =>
      'This academic year already exists';

  @override
  String get configurationErrorYearExistsMessage =>
      'Setup is a bootstrapping gesture: it does not add a year to a school that already has one. Go back to the year step to declare a different one.';

  @override
  String get configurationErrorYearExistsAction => 'Back to the year';

  @override
  String get configurationErrorRetry => 'Try again';

  @override
  String get configurationErrorSignIn => 'Sign in again';

  @override
  String get configurationErrorContact => 'Contact the administrator';

  @override
  String get configurationErrorIncident => 'Incident code';

  @override
  String get configurationErrorReloadCatalog => 'Reload the referential';

  @override
  String splashVersion(String version, String build) {
    return 'v$version (build $build)';
  }

  @override
  String get logout => 'Logout';

  @override
  String welcome(String name) {
    return 'Welcome$name!';
  }

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get receiveOtp => 'Receive an OTP code';

  @override
  String get enterEmailToReceiveOtp =>
      'Enter your email to receive a verification code.';

  @override
  String get sendCode => 'Send code';

  @override
  String get otpValidation => 'OTP Validation';

  @override
  String get enterSixDigitCode => 'Enter the 6-digit code';

  @override
  String codeSentTo(String email) {
    return 'Code sent to $email';
  }

  @override
  String get otpCodeLabel => 'OTP Code';

  @override
  String get validateCode => 'Validate code';

  @override
  String get otpMustBeSixDigits => 'OTP code must contain 6 digits';

  @override
  String get newPassword => 'New password';

  @override
  String get chooseNewPassword => 'Choose a new password';

  @override
  String account(String email) {
    return 'Account: $email';
  }

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get validateAndLogin => 'Validate and Login';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get pleaseConfirmPassword => 'Please confirm your password';

  @override
  String get resetEyebrow => 'Password reset';

  @override
  String get resetBrandTitle => 'Recover your access securely.';

  @override
  String get resetBrandTitleCondensed => 'Account access recovery.';

  @override
  String get resetBrandTitleHighlight => 'access';

  @override
  String get resetBrandSubtitle => 'Reset your password safely.';

  @override
  String resetStepIndicator(int step, int total, String label) {
    return 'Step $step of $total · $label';
  }

  @override
  String get resetStepLabelEmail => 'Email';

  @override
  String get resetStepLabelCode => 'Code';

  @override
  String get resetStepLabelPassword => 'New password';

  @override
  String get resetBackToLogin => 'Back';

  @override
  String get menuInscriptions => 'Registrations';

  @override
  String get menuFinances => 'Finances';

  @override
  String get menuClasses => 'Classes';

  @override
  String get menuDisciplines => 'Disciplines';

  @override
  String get subMenuDashboard => 'Dashboard';

  @override
  String get subMenuPreRegistrations => 'Pre-Registrations';

  @override
  String get subMenuReRegistrations => 'Re-Registrations';

  @override
  String get subMenuFirstRegistration => 'First Registration';

  @override
  String get subMenuBilling => 'Student accounts';

  @override
  String get menuRecouvrement => 'Collections';

  @override
  String get subMenuFeeControl => 'Control by fee';

  @override
  String get menuBoutique => 'Shop';

  @override
  String get subMenuBoutiqueTill => 'Point of sale';

  @override
  String get subMenuOrganization => 'Class\ncomposition';

  @override
  String get classesOrganisationHeroTitle => 'Class composition';

  @override
  String get classesOrganisationHeroSubtitle =>
      'Distribute students from one level into sub-classes (e.g. Grade 1 A, Grade 1 B, Grade 1 C) and view the student list for each sub-class.';

  @override
  String get classesOrganisationSearchTitle =>
      'Level selection for class distribution';

  @override
  String classesOrganisationHeaderEyebrow(String schoolYear) {
    return 'Class composition · Year $schoolYear';
  }

  @override
  String get classesOrganisationLevelPlaceholder => 'Choose a cycle first';

  @override
  String get classesOrganisationSearchHint =>
      'Select the cycle and level to organize, then run the search to view the current distribution or prepare sub-class distribution.';

  @override
  String get classesOrganisationClassroomFieldLabel => 'Classroom';

  @override
  String get classesOrganisationDistributionLabel => 'Distribution criterion';

  @override
  String get classesOrganisationDistributionByGender => 'Distribute by gender';

  @override
  String get classesOrganisationDistributionByPercentage =>
      'Distribute by average';

  @override
  String get classesOrganisationDistributeByGenderAction =>
      'Start gender-based distribution';

  @override
  String get classesOrganisationDistributeOfflineHint =>
      'You seem to be offline. A connection is required to start the distribution.';

  @override
  String get classesOrganisationDistributeLoadErrorHint =>
      'Unable to compute the headcount to distribute right now. Please try again later.';

  @override
  String get classesDistributionResultEyebrow => 'Gender distribution';

  @override
  String get classesDistributionProcessingTitle => 'Distribution in progress…';

  @override
  String get classesDistributionSuccessTitle => 'Distribution complete';

  @override
  String get classesDistributionSuccessSubtitle =>
      'Students were evenly distributed by gender.';

  @override
  String get classesDistributionRecapTitle => 'Headcount per class';

  @override
  String classesDistributionClassHeadcount(int count) {
    return '$count students';
  }

  @override
  String get classesDistributionErrorTitle => 'Distribution failed';

  @override
  String get classesDistributionErrorMessage =>
      'The classes were left intact. You can try again.';

  @override
  String get classesDistributionRetry => 'Retry';

  @override
  String get classesDistributionClose => 'Close';

  @override
  String get classesDistributionKpiHeadcount => 'Headcount';

  @override
  String get classesDistributionKpiClasses => 'Classes';

  @override
  String get classesDistributionKpiBoys => 'Boys';

  @override
  String get classesDistributionKpiGirls => 'Girls';

  @override
  String get classesDistributionViewGrid => 'Grid';

  @override
  String get classesDistributionViewList => 'List';

  @override
  String classesDistributionClassLabel(String code) {
    return 'Class $code';
  }

  @override
  String classesDistributionClassCapacity(int count, int capacity) {
    return '$count students · capacity $capacity';
  }

  @override
  String get classesDistributionCapacityFull => 'full';

  @override
  String get classesOrganisationDistributionSuccess =>
      'Distribution completed successfully.';

  @override
  String get classesOrganisationSplitInfo =>
      'Split mode enabled: classroom grid with members and stats.';

  @override
  String get classesOrganisationNonSplitInfo =>
      'Non-split mode enabled: student list for the selected level.';

  @override
  String get classesOrganisationLoadingTitle => 'Loading classes…';

  @override
  String get classesOrganisationEmptyTitle => 'No student to distribute';

  @override
  String get classesOrganisationEmptyInvite =>
      'Enroll students in this level to start the distribution.';

  @override
  String get classesOrganisationOverviewErrorTitle => 'Unable to load';

  @override
  String get classesOrganisationTransferDialogTitle => 'Transfer student';

  @override
  String get classesReassignCurrentClassState => 'Current class';

  @override
  String get classesReassignUnassignedState => 'Unassigned';

  @override
  String get classesReassignCurrentBadge => 'Current';

  @override
  String get classesReassignFullBadge => 'Full';

  @override
  String classesReassignOptionStats(int eff, int cap, int boys, int girls) {
    return '$eff/$cap · B $boys · G $girls';
  }

  @override
  String get classesOrganisationTransferAction => 'Transfer';

  @override
  String get classesOrganisationTransferInProgress => 'Transfer in progress...';

  @override
  String get classesOrganisationTransferQueued =>
      'Transfer saved — pending synchronization.';

  @override
  String get classesOrganisationTransferPendingBadge => 'Pending';

  @override
  String get classesOrganisationTransferNoTarget =>
      'No destination classroom is available.';

  @override
  String get classesOrganisationSelectCycleAndLevelTitle =>
      'Select a cycle and a level';

  @override
  String get classesOrganisationSelectCycleAndLevelSubtitle =>
      'Start by selecting a cycle, then a level to display class composition.';

  @override
  String get classesOrganisationSelectLevelTitle => 'Select a level';

  @override
  String classesOrganisationSelectLevelSubtitle(String cycleName) {
    return 'Now select a level in the $cycleName cycle.';
  }

  @override
  String get classesOrganisationPendingTitle => 'Level not distributed yet';

  @override
  String classesOrganisationPendingMessage(int count, String levelName) {
    return '$count students in $levelName aren\'\'t assigned to any class. Automatic distribution balances the classes by gender.';
  }

  @override
  String classesOrganisationPendingStudentsToDistribute(int count) {
    return '$count students to distribute';
  }

  @override
  String classesOrganisationGenderBoysPill(int count) {
    return 'B · $count';
  }

  @override
  String classesOrganisationGenderGirlsPill(int count) {
    return 'G · $count';
  }

  @override
  String get classesOrganisationUnassignedTitle => 'Unassigned students';

  @override
  String get classesOrganisationUnassignedSubtitle =>
      'New arrivals, cancelled transfers…';

  @override
  String get classesOrganisationUnassignedBadge => 'To assign';

  @override
  String get classesOrganisationNoMembers => 'No student in this classroom.';

  @override
  String get classesOrganisationAssignAction => 'Assign';

  @override
  String get classesOrganisationAssignDialogTitle => 'Assign the student';

  @override
  String get classesOrganisationAssignSuccess =>
      'Student assigned to the class.';

  @override
  String get classesOrganisationAssignRejected =>
      'Assignment refused: this student already has a class, or their enrolment is not on this level. Refresh the list.';

  @override
  String get classesOrganisationAssignNotFound =>
      'Class or enrolment not found. Refresh the list.';

  @override
  String classesOrganisationLoadingClassroomsCount(int count) {
    return 'Loading members for $count classrooms...';
  }

  @override
  String get classesOrganisationStudentDetailSoon =>
      'Student details will be available in the next batch.';

  @override
  String get classesOrganisationErrorNetwork =>
      'Check your internet connection.';

  @override
  String get classesOrganisationErrorNotFound =>
      'No data found for these criteria.';

  @override
  String get classesOrganisationErrorValidation =>
      'Some entered information is invalid.';

  @override
  String get classesOrganisationErrorUnauthorized =>
      'Access is not authorized.';

  @override
  String get classesOrganisationErrorInvalidCredentials =>
      'Invalid credentials.';

  @override
  String get classesOrganisationErrorServer => 'Server error, try again later.';

  @override
  String get classesOrganisationErrorStorage => 'Local storage error.';

  @override
  String get classesOrganisationErrorAuth =>
      'Session is not valid, please sign in again.';

  @override
  String get classesOrganisationErrorUnknown => 'An error occurred.';

  @override
  String get classesListSearchTitle => 'Search form';

  @override
  String get classesListSearchHint => '';

  @override
  String get classesListClassroomOptionalLabel => 'Classroom (optional)';

  @override
  String get classesListClassroomPlaceholder => 'Pick a level first';

  @override
  String get classesListClassroomNonePlaceholder =>
      'No classroom for this level';

  @override
  String get classesListSearchLevelPlaceholder => 'Pick a cycle';

  @override
  String get classesListLevelColumnLabel => 'Level';

  @override
  String get classesListLevelUnknown => '—';

  @override
  String get classesListInitialEmptyTitle => 'No search in progress';

  @override
  String get classesListInitialEmptyMessage =>
      'Pick a level, or fill in a student\'s full identity, to display results.';

  @override
  String get classesListNoMatchTitle => 'No student matches the criteria';

  @override
  String get classesListNoMatchMessage =>
      'Try broadening your filters or adjusting your search.';

  @override
  String classesListResultsSummary(int count, String criteria) {
    return '$count students found — $criteria';
  }

  @override
  String classesListResultsSummaryWithoutCriteria(int count) {
    return '$count students found';
  }

  @override
  String get classesListClassroomChipLabel => 'Classroom';

  @override
  String get classesListLoadingClassroomMembers =>
      'Loading classroom members...';

  @override
  String get classesListClassroomEmptyMessage =>
      'No student is currently assigned to this classroom.';

  @override
  String get classesListClassroomFilteredEmptyMessage =>
      'No student in this classroom matches the entered filters.';

  @override
  String get classesListStudentDetailSoon =>
      'Student details will be available in a future release.';

  @override
  String get classesListExportSuccess => 'Export copied to clipboard.';

  @override
  String get classesListExportFailed =>
      'Unable to prepare the export right now.';

  @override
  String get classesListExportNothingToExport =>
      'There is no data to export for this search.';

  @override
  String get classesListCopyCsv => 'Copy as CSV';

  @override
  String get subMenuClassesList => 'Class lists';

  @override
  String get subMenuAttendance => 'Attendance';

  @override
  String get subMenuDisciplinesList => 'Disciplines List';

  @override
  String get menuCourses => 'Courses';

  @override
  String get subMenuMyCourses => 'My assessments';

  @override
  String get subMenuTimetable => 'Timetable';

  @override
  String myCoursesCount(int classCount, int courseCount) {
    String _temp0 = intl.Intl.pluralLogic(
      classCount,
      locale: localeName,
      other: '$classCount classes',
      one: '1 class',
      zero: '0 classes',
    );
    String _temp1 = intl.Intl.pluralLogic(
      courseCount,
      locale: localeName,
      other: '$courseCount courses',
      one: '1 course',
      zero: '0 courses',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String myCoursesUnsyncedClassroomNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses hidden — classroom not synchronised',
      one: '1 course hidden — classroom not synchronised',
    );
    return '$_temp0';
  }

  @override
  String get myCoursesUnsyncedClassroomName => 'Unsynced class';

  @override
  String myCoursesDegradedClassroomNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count courses shown without their class — the class sync has not completed yet',
      one:
          '1 course shown without its class — the class sync has not completed yet',
    );
    return '$_temp0';
  }

  @override
  String get myCoursesExpandAll => 'Expand all';

  @override
  String get myCoursesCollapseAll => 'Collapse all';

  @override
  String myCoursesClassCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
      zero: '0 courses',
    );
    return '$_temp0';
  }

  @override
  String myCoursesStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: 'No students',
    );
    return '$_temp0';
  }

  @override
  String get myCoursesLoadingA11yLabel => 'Loading your courses';

  @override
  String get myCoursesEmptyTitle => 'No course assigned';

  @override
  String get myCoursesEmptyDescription =>
      'No course is linked to you yet. The courses you teach will appear here, grouped by class.';

  @override
  String get myCoursesErrorNetworkTitle => 'No connection';

  @override
  String get myCoursesErrorNetworkMessage =>
      'You appear to be offline. Check your internet connection, then try again.';

  @override
  String get myCoursesErrorUnauthorizedTitle => 'Session expired';

  @override
  String get myCoursesErrorUnauthorizedMessage =>
      'Your session has expired. Sign in again to view your courses.';

  @override
  String get myCoursesErrorForbiddenTitle => 'Access denied';

  @override
  String get myCoursesErrorForbiddenMessage =>
      'You do not have the required permissions to view these courses.';

  @override
  String get myCoursesErrorServerTitle => 'Server error';

  @override
  String get myCoursesErrorServerMessage =>
      'Something went wrong on our side. Please try again in a moment.';

  @override
  String get myCoursesErrorUnknownTitle => 'Unable to load';

  @override
  String get myCoursesErrorUnknownMessage =>
      'An unexpected error occurred while loading your courses.';

  @override
  String get myCoursesErrorRetry => 'Try again';

  @override
  String get myCoursesErrorReconnect => 'Sign in again';

  @override
  String get myCoursesErrorContactAdmin => 'Contact the administrator';

  @override
  String myCoursesErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get courseDetailBackToCourses => 'My assessments';

  @override
  String courseDetailEvaluationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count evaluations',
      one: '1 evaluation',
      zero: 'No evaluation',
    );
    return '$_temp0';
  }

  @override
  String courseDetailToGrade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to grade',
      one: '1 to grade',
      zero: '0 to grade',
    );
    return '$_temp0';
  }

  @override
  String get courseDetailNextEvalEyebrow => 'Next evaluation';

  @override
  String courseDetailEvalMetaShort(String date, String max) {
    return '$date · /$max pts';
  }

  @override
  String courseDetailEvalMeta(String date, String max, int poids) {
    return '$date · /$max pts · weight $poids';
  }

  @override
  String courseDetailSemesterLabel(int ordre) {
    return 'Semester $ordre';
  }

  @override
  String courseDetailTrimesterLabel(int ordre) {
    return 'Term $ordre';
  }

  @override
  String courseDetailPeriodLabel(int ordre) {
    return 'Period $ordre';
  }

  @override
  String get courseDetailExamLabel => 'Exam';

  @override
  String get courseDetailStatutClosed => 'Closed';

  @override
  String get courseDetailStatutCurrent => 'In progress';

  @override
  String get courseDetailStatutUpcoming => 'Upcoming';

  @override
  String courseDetailBucketNotes(int saisies, int total, int evals) {
    String _temp0 = intl.Intl.pluralLogic(
      evals,
      locale: localeName,
      other: '$evals evals.',
      one: '1 eval.',
      zero: '0 eval.',
    );
    return '$saisies/$total marks · $_temp0';
  }

  @override
  String get courseDetailBucketNoEval => 'No evaluation';

  @override
  String get courseDetailExamToPlan => 'To be scheduled';

  @override
  String courseDetailNoteGlobaleTitle(String label) {
    return 'Overall mark — $label';
  }

  @override
  String get courseDetailProvisional => 'provisional';

  @override
  String get courseDetailCoteSaisie => 'Entered grade';

  @override
  String get courseDetailClassAverageLabel => 'Class average';

  @override
  String courseDetailAbove50(int count, int total) {
    return '$count/$total students ≥ 50%';
  }

  @override
  String get courseDetailNoAverage => 'No average yet';

  @override
  String get courseDetailByStudent => 'By student';

  @override
  String get courseDetailBadgeGraded => 'Graded';

  @override
  String courseDetailBadgeInProgress(int saisies, int total) {
    return 'In progress · $saisies/$total';
  }

  @override
  String get courseDetailBadgeUpcoming => 'Upcoming';

  @override
  String courseDetailEvalExpected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students expected',
      one: '1 student expected',
      zero: '0 students expected',
    );
    return '$_temp0';
  }

  @override
  String courseDetailReleveTitle(String label) {
    return 'Overall marks — $label';
  }

  @override
  String get courseDetailReleveKpiAverage => 'Average';

  @override
  String get courseDetailReleveKpiAbove50 => '≥ 50%';

  @override
  String get courseDetailReleveKpiEvals => 'Evals';

  @override
  String get courseDetailSortRanking => 'Ranking';

  @override
  String get courseDetailSortAlpha => 'Alphabetical';

  @override
  String get courseDetailReleveMethod =>
      'Overall mark = points earned ÷ maximum, weighted by coefficient.';

  @override
  String get courseDetailReleveEmpty => 'No marks entered';

  @override
  String get courseDetailLoadingA11yLabel => 'Loading course';

  @override
  String get courseDetailEmptyTitle => 'No evaluation';

  @override
  String get courseDetailEmptyDescription =>
      'This course has no evaluation yet.';

  @override
  String get courseDetailBucketEmptyUpcoming =>
      'Upcoming selection — no evaluation scheduled yet.';

  @override
  String get courseDetailBucketEmptyNone =>
      'No evaluation attached to this selection.';

  @override
  String get courseDetailErrorNetworkMessage =>
      'You appear to be offline. Check your connection, then try again.';

  @override
  String get courseDetailErrorUnauthorizedMessage =>
      'Your session has expired. Sign in again to view this course.';

  @override
  String get courseDetailErrorForbiddenMessage =>
      'You do not have the required permissions to view this course.';

  @override
  String get courseDetailErrorServerMessage =>
      'Something went wrong on our side. Try again in a moment.';

  @override
  String get courseDetailErrorUnknownMessage =>
      'An unexpected error occurred while loading the course.';

  @override
  String get courseDetailErrorNotFoundTitle => 'Course not found';

  @override
  String get courseDetailErrorNotFoundMessage =>
      'This course no longer exists or is not accessible.';

  @override
  String get evalTypeInterro => 'Quiz';

  @override
  String get evalTypeDevoir => 'Assignment';

  @override
  String get evalTypeExamen => 'Exam';

  @override
  String get evalCreateTitle => 'New evaluation';

  @override
  String get evalCreateFieldSemestre => 'Semester';

  @override
  String get evalCreateFieldTrimestre => 'Term';

  @override
  String get evalCreateFieldSousPeriode => 'Period';

  @override
  String get evalCreateExamPlaceholder => 'Term exam';

  @override
  String get evalCreateFieldDate => 'Date';

  @override
  String get evalCreateFieldDateHint => 'dd/mm/yyyy';

  @override
  String get evalCreateFieldMax => 'Maximum';

  @override
  String get evalCreateFieldPoids => 'Weight';

  @override
  String get evalCreateFieldChapitres => 'Related chapters';

  @override
  String get evalCreateChapitresEmpty =>
      'No chapters available for this course';

  @override
  String get evalCreateCancel => 'Cancel';

  @override
  String get evalCreateSubmit => 'Create evaluation';

  @override
  String evalCreateHint(int count, String classroom) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count students in $classroom will be added',
      one: 'The student in $classroom will be added',
      zero: 'No student in $classroom will be added',
    );
    return '$_temp0 with the “Pending” status.';
  }

  @override
  String get evalCreateSuccessToast => 'Evaluation created';

  @override
  String get evalCreateErrorToast =>
      'Creating the evaluation failed. Please try again.';

  @override
  String get evalCreateNoExamError => 'No exam for this course in this period.';

  @override
  String get evalCreateClosedPeriodError =>
      'Closed period: you can\'t add an evaluation to it.';

  @override
  String get evalCreateMaxReachedError => 'Entry cap reached for this date.';

  @override
  String get evalCreateSujetHint =>
      'Questions, their points and the expected answers are written afterwards in the Subject section.';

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
    return '$type of $date';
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
  String get dureeOther => 'Other';

  @override
  String get dureeUndefined => 'Not set';

  @override
  String get dureeOtherMinutes => 'Minutes';

  @override
  String dureeEquivalent(String duree) {
    return 'that is $duree';
  }

  @override
  String get sujetDureeLabel => 'Duration';

  @override
  String get sujetProgrammeLabel => 'To revise';

  @override
  String get sujetProgrammeFromChapters => 'Use the chapters';

  @override
  String sujetProgrammeLine(int number) {
    return 'Item $number to revise';
  }

  @override
  String get sujetProgrammeHint => 'What students should revise';

  @override
  String get sujetProgrammeRemove => 'Remove this item';

  @override
  String get sujetProgrammeAdd => 'Add an item';

  @override
  String get sujetConsignesLabel => 'Instructions';

  @override
  String get sujetConsignesHint => 'Allowed materials, documents provided…';

  @override
  String get formOptionalMark => '(optional)';

  @override
  String get sujetSectionTitle => 'Subject';

  @override
  String sujetSummaryQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
      zero: 'No questions',
    );
    return '$_temp0';
  }

  @override
  String sujetPointsOf(String total, String max) {
    return '$total / $max pts';
  }

  @override
  String get sujetShowAnswers => 'Show answers';

  @override
  String get sujetHideAnswers => 'Hide answers';

  @override
  String get sujetRevealAnswer => 'Show the answer';

  @override
  String get sujetHideAnswer => 'Hide the answer';

  @override
  String get sujetEdit => 'Edit';

  @override
  String get sujetEmptyTitle => 'Subject to write';

  @override
  String get sujetEmptyDescription =>
      'Add the questions, their points and the expected answers.';

  @override
  String get sujetEmptyAction => 'Write the subject';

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
    return 'Points for question $number';
  }

  @override
  String sujetQuestionEnonceLabel(int number) {
    return 'Question $number text';
  }

  @override
  String get sujetQuestionEnonceHint => 'Question text';

  @override
  String get sujetAnswerHeader =>
      'Expected answer · visible to the teacher only';

  @override
  String get sujetAnswerHint => 'Expected answer (optional)';

  @override
  String sujetAnswerRead(String answer) {
    return 'Expected answer — $answer';
  }

  @override
  String get sujetMoveUp => 'Move up';

  @override
  String get sujetMoveDown => 'Move down';

  @override
  String get sujetDuplicate => 'Duplicate';

  @override
  String get sujetDelete => 'Delete';

  @override
  String get sujetIncomplete => 'To complete';

  @override
  String sujetIncompleteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions to complete',
      one: '1 question to complete',
    );
    return '$_temp0';
  }

  @override
  String get sujetAddQuestion => 'Add a question';

  @override
  String get sujetAddFirstQuestion => 'Add the first question';

  @override
  String sujetBaremeValue(String total, String max) {
    return 'Marking $total / $max pts';
  }

  @override
  String get sujetBaremeEmpty => 'No points assigned';

  @override
  String sujetBaremeUnder(String gap) {
    return '$gap pts left to assign';
  }

  @override
  String get sujetBaremeComplete => 'Marking complete';

  @override
  String sujetBaremeOver(String gap) {
    return 'Exceeds the maximum by $gap pts';
  }

  @override
  String sujetBaremeAdjust(String max) {
    return 'Set the maximum to $max';
  }

  @override
  String get sujetBaremeLocked => 'Maximum locked: grades have been entered';

  @override
  String get sujetCancel => 'Cancel';

  @override
  String get sujetClose => 'Close';

  @override
  String get sujetSave => 'Save the subject';

  @override
  String get sujetSaving => 'Saving…';

  @override
  String sujetSavedToast(String summary) {
    return 'Subject saved — $summary';
  }

  @override
  String get sujetSaveError =>
      'Saving the subject failed. Your changes are kept.';

  @override
  String get sujetRejectedMaxLocked =>
      'The server refused the subject: the maximum can no longer change, grades have been entered.';

  @override
  String get sujetRejectedQuestionMismatch =>
      'The server refused the subject: a question already belongs to another assessment. Edit the subject, then save it.';

  @override
  String get sujetRejectedGeneric =>
      'The server refused the subject. Edit it, then save it.';

  @override
  String get sujetRejectedEmptyPublished =>
      'A published subject keeps at least one question: add one, or withdraw the publication first.';

  @override
  String get sujetResendWithoutMax => 'Resend without changing the maximum';

  @override
  String get sujetPendingSend => 'Waiting to be sent';

  @override
  String get sujetResentToast => 'Subject resent without changing the maximum';

  @override
  String get sujetDiscardTitle => 'Discard the changes to the subject?';

  @override
  String get sujetDiscardMessage =>
      'The subject is not saved. Leaving will lose your changes.';

  @override
  String get sujetDiscardConfirm => 'Discard';

  @override
  String get sujetDiscardCancel => 'Keep editing';

  @override
  String publicationConfirmItem(String item) {
    return '✓ $item';
  }

  @override
  String copieViewerScope(String branche, String classroom) {
    return '$branche · $classroom';
  }

  @override
  String get copieSectionTitle => 'Copy';

  @override
  String copiePrintedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Printed $count times',
      one: 'Printed once',
      zero: 'Never printed',
    );
    return '$_temp0';
  }

  @override
  String copieSharedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'shared $count times',
      one: 'shared once',
      zero: 'never shared',
    );
    return '$_temp0';
  }

  @override
  String get copieOptionsLabel => 'Show on the copy';

  @override
  String get copieOptionProgramme => 'To revise';

  @override
  String get copieOptionPoints => 'Points';

  @override
  String get copieOptionConsignes => 'Instructions';

  @override
  String get copieOptionDuree => 'Duration';

  @override
  String get copieOptionReponses => 'Answers';

  @override
  String get copieCorrigeWarning =>
      'This is an answer key — do not hand it out before the test.';

  @override
  String get copieShow => 'Show the copy';

  @override
  String get copieShowCorrige => 'Show the answer key';

  @override
  String get copieNeedsQuestion => 'Add at least one question to the subject.';

  @override
  String copiePrintCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prints',
      one: '1 print',
    );
    return '$_temp0';
  }

  @override
  String copieShareCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares',
      one: '1 share',
    );
    return '$_temp0';
  }

  @override
  String copieLastDiffusion(String label) {
    return 'Last shared: $label';
  }

  @override
  String get copieHistory => 'History';

  @override
  String get copieCorrigePill => 'answer key';

  @override
  String copieDiffusionPrinted(String date) {
    return 'printed on $date';
  }

  @override
  String copieDiffusionShared(String canal, String date) {
    return 'shared ($canal) on $date';
  }

  @override
  String get copieCanalSysteme => 'system share';

  @override
  String get copieCanalWhatsapp => 'WhatsApp';

  @override
  String get copieCanalEmail => 'email';

  @override
  String get copieCanalLien => 'link';

  @override
  String copieViewerTitle(String scope) {
    return 'Student copy — $scope';
  }

  @override
  String copieViewerTitleCorrige(String scope) {
    return 'Answer key — $scope';
  }

  @override
  String get copieViewerCorrigeWarning =>
      'Answer key: do not hand out before the test';

  @override
  String get copieBuildError => 'The copy could not be prepared. Try again.';

  @override
  String get copiePrintedToast => 'Copy sent to the printer';

  @override
  String get copieSharedToast => 'Copy shared';

  @override
  String copieSheetDuree(String duree) {
    return 'Duration: $duree';
  }

  @override
  String copieSheetNotedOn(String max) {
    return 'Marked out of $max pts';
  }

  @override
  String get copieSheetName => 'Name:';

  @override
  String copieSheetGrade(String max) {
    return 'Grade: ____ / $max';
  }

  @override
  String copieSheetQuestionPoints(String points) {
    return '($points pts)';
  }

  @override
  String copieSheetCorrige(String answer) {
    return 'Answer — $answer';
  }

  @override
  String get publicationSectionTitle => 'Publishing to parents';

  @override
  String get publicationSubtitlePublished => 'sent by WhatsApp';

  @override
  String get publicationKindSujet => 'Homework subject';

  @override
  String get publicationKindCorrige => 'Answer key (questions + answers)';

  @override
  String get publicationKindNotes => 'Grades';

  @override
  String get publicationInClass => 'In class';

  @override
  String get publicationNotPublished => 'Not published';

  @override
  String publicationPublishedOn(String date) {
    return 'Published on $date';
  }

  @override
  String publicationUpdatedOn(String published, String date) {
    return '$published · updated $date';
  }

  @override
  String get publicationSujetInClass =>
      'The subject of a quiz or an exam is done in class: it is not published.';

  @override
  String publicationSujetDue(String date) {
    return 'Due on $date.';
  }

  @override
  String publicationCorrigeWaiting(int saisies, int total) {
    return 'Available once the assessment is fully graded — $saisies/$total grades entered.';
  }

  @override
  String get publicationPendingWrites =>
      'Changes are waiting to be sent: publishing will be possible once online.';

  @override
  String get publicationPublish => 'Publish';

  @override
  String get publicationWithdraw => 'Withdraw';

  @override
  String get publicationPublishNotes => 'Publish grades';

  @override
  String get publicationNotesPublished => 'Grades published';

  @override
  String publicationNotesPublishedOn(String date) {
    return 'Grades published on $date';
  }

  @override
  String get publicationNotesReady => 'Ready to publish';

  @override
  String get publicationNotesWaiting =>
      'Publishing is possible once every grade is entered';

  @override
  String get publicationConfirmTitle => 'Publish to parents?';

  @override
  String publicationConfirmAudience(int count, String classroom) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sent by WhatsApp to the parents of the $count students of $classroom.',
      one: 'Sent by WhatsApp to the parents of the student of $classroom.',
    );
    return '$_temp0';
  }

  @override
  String get publicationConfirmSujetItems =>
      'The questions, points, syllabus, instructions and duration';

  @override
  String get publicationConfirmSujetNote => 'Never the expected answers';

  @override
  String get publicationConfirmCorrigeItems =>
      'The questions and their expected answers';

  @override
  String get publicationConfirmNotesItems =>
      'Each parent only receives their own child\'s grade';

  @override
  String publicationSentToast(String kind) {
    return 'Published to parents — $kind';
  }

  @override
  String publicationWithdrawnToast(String kind) {
    return 'Publication withdrawn — $kind';
  }

  @override
  String get publicationRefusedIncomplete =>
      'The assessment is not fully graded.';

  @override
  String publicationRefusedIncompleteCount(int saisies, int effectif) {
    return 'The assessment is not fully graded: $saisies/$effectif grades.';
  }

  @override
  String get publicationRefusedEmpty => 'The subject has no questions.';

  @override
  String get publicationRefusedNotOwned =>
      'You cannot publish for this course.';

  @override
  String get publicationOffline => 'Offline: publishing needs a connection.';

  @override
  String get publicationFailed => 'Publishing failed. Try again.';

  @override
  String get evalRejectionPeriodClosed => 'Rejected: closed period';

  @override
  String get evalRejectionExamNotAllowed => 'Rejected: exam not allowed';

  @override
  String get evalRejectionMaxReached => 'Rejected: cap reached';

  @override
  String get evalRejectionGeneric => 'Rejected by the server';

  @override
  String get noteRejectionUnknownEvaluation =>
      'Evaluation unknown to the server';

  @override
  String get noteRejectionNoExam => 'Course declared without an exam';

  @override
  String get noteRejectionPeriodeClose => 'Closed period';

  @override
  String get noteRejectionInvalid => 'Invalid grade';

  @override
  String get noteRejectionPointsMissing => 'Points missing';

  @override
  String get noteRejectionPointsOutOfRange => 'Points out of range';

  @override
  String get noteRejectionCommentTooLong => 'Comment too long';

  @override
  String get noteRejectionContextUnavailable => 'Context unavailable';

  @override
  String get noteRejectionGeneric => 'Rejected by the server';

  @override
  String get evalDetailBack => 'Back to course';

  @override
  String get evalSaisieBack => 'Back to the assessment';

  @override
  String get evalSaisiePageTitle => 'Grade entry';

  @override
  String evalChipDuree(String duree) {
    return 'Duration: $duree';
  }

  @override
  String evalDetailNotesProgress(int saisies, int total) {
    return '$saisies / $total grades entered';
  }

  @override
  String get evalDetailSaisirNotes => 'Enter grades';

  @override
  String get evalDetailSaisieNotes => 'Grade entry';

  @override
  String get evalBadgeComplete => 'Closed';

  @override
  String evalBadgePartial(int done, int total) {
    return 'Grading · $done/$total';
  }

  @override
  String get evalBadgeUpcoming => 'Upcoming';

  @override
  String evalChipMax(String max) {
    return 'Maximum: $max pts';
  }

  @override
  String evalChipPoids(int poids) {
    return 'Weight: $poids';
  }

  @override
  String get evalModeTable => 'Table';

  @override
  String get evalModeFocus => 'Focus';

  @override
  String evalCountNotee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count graded',
      one: '$count graded',
      zero: '$count graded',
    );
    return '$_temp0';
  }

  @override
  String evalCountEnAttente(int count) {
    return '$count pending';
  }

  @override
  String evalCountAbsJust(int count) {
    return '$count exc. abs.';
  }

  @override
  String evalCountAbsNonJust(int count) {
    return '$count unexc. abs.';
  }

  @override
  String get evalStatutNotee => 'Graded';

  @override
  String get evalStatutEnAttente => 'Pending';

  @override
  String get evalStatutAbsJust => 'Exc. abs.';

  @override
  String get evalStatutAbsNonJust => 'Unexc. abs.';

  @override
  String evalNoteMaxError(String max) {
    return 'max $max';
  }

  @override
  String get evalAbsenceJustifieTooltip => 'Excused absence';

  @override
  String get evalAbsenceNonJustifieTooltip => 'Unexcused absence';

  @override
  String get evalFocusClear => 'Clear · pending';

  @override
  String get evalFocusPrevious => 'Previous';

  @override
  String get evalFocusNext => 'Next';

  @override
  String get evalFocusLast => 'Last student';

  @override
  String evalFocusPosition(int index, int total) {
    return 'Student $index / $total';
  }

  @override
  String evalSaveCounter(int done, int total) {
    return '$done / $total entered';
  }

  @override
  String evalSaveErrorsAlert(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grades above the maximum',
      one: '1 grade above the maximum',
      zero: '0 grades above the maximum',
    );
    return '$_temp0';
  }

  @override
  String get evalSaveButton => 'Save grades';

  @override
  String get evalSaveButtonSaving => 'Saving…';

  @override
  String evalSaveSuccessToast(int notees, int enAttente) {
    String _temp0 = intl.Intl.pluralLogic(
      notees,
      locale: localeName,
      other: '$notees graded',
      one: '$notees graded',
      zero: '$notees graded',
    );
    return 'Grades saved — $_temp0 · $enAttente pending';
  }

  @override
  String get evalSaveErrorToast => 'Saving failed. Your entries are kept.';

  @override
  String get evalSaisieEmptyTitle => 'No students';

  @override
  String get evalSaisieEmptyDescription =>
      'No students are enrolled in this class.';

  @override
  String get evalSaisieLoadingA11y => 'Loading grade entry';

  @override
  String get evalSaisieErrorNetworkMessage =>
      'You appear to be offline. Check your connection, then try again.';

  @override
  String get evalSaisieErrorUnauthorizedMessage =>
      'Your session has expired. Sign in again to enter grades.';

  @override
  String get evalSaisieErrorForbiddenMessage =>
      'You don\'t have the required permissions to enter these grades.';

  @override
  String get evalSaisieErrorServerMessage =>
      'Something went wrong on our side. Try again in a moment.';

  @override
  String get evalSaisieErrorUnknownMessage =>
      'An unexpected error occurred while loading grade entry.';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get home => 'Home';

  @override
  String accueilBannerGreeting(String firstName) {
    return 'Hello, $firstName';
  }

  @override
  String get accueilBannerGreetingGeneric => 'Hello';

  @override
  String accueilBannerSchoolLocation(String school, String locality) {
    return '$school · $locality';
  }

  @override
  String accueilBannerSchoolYear(String year) {
    return 'School year $year';
  }

  @override
  String get accueilModulesEyebrow => 'Your modules';

  @override
  String get accueilModulesTitle => 'Where would you like to go?';

  @override
  String get accueilModulesIntro =>
      'These modules cover the life of the school — each block opens its dashboard or its pages.';

  @override
  String get accueilModuleInscriptionsDescription =>
      'New enrolments, re-enrolments and pre-enrolments for your students.';

  @override
  String get accueilModuleFinancesDescription =>
      'School payments received, student billing and ticket printing.';

  @override
  String get accueilModuleFeeControlDescription =>
      'For a given fee: who has settled it, who has paid only part of it, who has paid nothing.';

  @override
  String get accueilModuleBoutiqueDescription =>
      'Cash till for school items, and sales follow-up.';

  @override
  String get accueilModuleClassesDescription =>
      'Class composition and student lists by cycle.';

  @override
  String get accueilModuleCoursDescription =>
      'Weekly timetable and follow-up of your courses.';

  @override
  String get accueilModuleResultatsDescription =>
      'Percentages by period, for a whole class or a single student.';

  @override
  String get accueilModuleDisciplinesDescription =>
      'Daily attendance, disciplinary records and student follow-up.';

  @override
  String get accueilModuleConfigurationDescription =>
      'School identity, cycles and levels, and the school fee schedule.';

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
    return '$module — open $page';
  }

  @override
  String accueilSubModuleSemantics(String module, String page) {
    return '$page — $module module';
  }

  @override
  String get accueilSignature => 'eteyelo · l\'école en lingala';

  @override
  String get homeTopBarPendingSubtitle => 'Pending files follow-up';

  @override
  String get homeTopBarNotificationsTooltip => 'Notifications';

  @override
  String get homeUserMenuTooltip => 'User menu';

  @override
  String get homeSidebarCollapseTooltip => 'Collapse menu';

  @override
  String get homeSidebarExpandTooltip => 'Expand menu';

  @override
  String get homeOpenNavigationDrawerTooltip => 'Open menu';

  @override
  String get homeSidebarFooterLabel => 'School dashboard';

  @override
  String get homeSidebarNavigationLabel => 'Main navigation';

  @override
  String get searchCollapsedEdit => 'Edit search';

  @override
  String searchCollapsedSemantics(String criteria) {
    return 'Search: $criteria';
  }

  @override
  String get pageUnderConstruction => 'This page is under development';

  @override
  String get shellBackAgainToExit => 'Press Back again to exit';

  @override
  String get preRegistrations => 'Pre-Registrations';

  @override
  String get searchStudents => 'Search Students';

  @override
  String get reRegistrationSearchHint =>
      'Find a student or a class from the previous year to re-enroll';

  @override
  String get reRegistrationSearchTitle => 'Search a student';

  @override
  String get reRegistrationSearchLevelPlaceholder => 'Choose a cycle first';

  @override
  String get reRegistrationAcademicInfoHelp =>
      'Select the target cycle and level to filter results.';

  @override
  String get reRegistrationSearchNoOptions =>
      'No cycle/level is available for this search.';

  @override
  String get reRegistrationSearchNeedCriteria =>
      'Provide either First name, Last name and Surname, or Cycle/Level.';

  @override
  String get reRegistrationSearchReady =>
      'Valid criteria, you can run the search.';

  @override
  String get reRegistrationSearchInvitationTitle =>
      'Start a re-registration search';

  @override
  String get reRegistrationSearchInvitationMessage =>
      'Fill the form above then click Search to display enrollment files.';

  @override
  String get preRegistrationSearchHint =>
      'Find a pre-registration by student or by desired cycle/level';

  @override
  String get preRegistrationSearchTitle => 'Search a pre-registration';

  @override
  String get preRegistrationSearchLevelPlaceholder => 'Choose a cycle first';

  @override
  String get preRegistrationSearchInvitationTitle =>
      'Start a pre-registration search';

  @override
  String get preRegistrationSearchInvitationMessage =>
      'Fill the form above then click Search to display requests.';

  @override
  String get firstName => 'First Name';

  @override
  String get lastName => 'Last Name';

  @override
  String get surname => 'Surname';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get search => 'Search';

  @override
  String get clear => 'Clear';

  @override
  String get searchModeSwitchLabel => 'Search by';

  @override
  String get searchModeSemantics => 'Search mode';

  @override
  String get searchModeByClass => 'By class';

  @override
  String get searchModeByIdentity => 'By identity';

  @override
  String get searchModeClassHint =>
      'Pick a cycle then a level to list the whole class; a name, even partial, narrows that list. To find a student without knowing their class, switch to “By identity”.';

  @override
  String get searchModeIdentityHint =>
      'One name is enough: last name, middle name or first name. To list a whole class, switch to “By class”.';

  @override
  String get searchRefineByNameLabel => 'Refine by last name (optional)';

  @override
  String get searchRefineByNamePlaceholder =>
      'Student\'s last name, even partial';

  @override
  String get viewDetails => 'View details';

  @override
  String get editEnrollment => 'Edit';

  @override
  String get exportData => 'Export';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get enrollmentNoResultsDescription =>
      'No student matches your search criteria.';

  @override
  String get enrollmentEmptyTitle => 'No results';

  @override
  String get enrollmentEmptyDescription =>
      'No enrollment matches these criteria. Adjust your search, or create the record if the student is not yet registered.';

  @override
  String get enrollmentEmptyWithoutFilterDescription => 'No enrollment yet.';

  @override
  String get enrollmentEmptyCreateAction => 'Enroll a new student';

  @override
  String get enrollmentErrorRetry => 'Retry';

  @override
  String get enrollmentErrorReconnect => 'Sign in again';

  @override
  String get enrollmentErrorContactAdmin => 'Contact administrator';

  @override
  String get enrollmentErrorNetworkTitle => 'No connection';

  @override
  String get enrollmentErrorNetworkMessage =>
      'You appear to be offline. Check your internet connection, then retry.';

  @override
  String get enrollmentErrorUnauthorizedTitle => 'Session expired';

  @override
  String get enrollmentErrorUnauthorizedMessage =>
      'Your session expired. Sign in again to continue.';

  @override
  String get enrollmentErrorForbiddenTitle => 'Access denied';

  @override
  String get enrollmentErrorForbiddenMessage =>
      'You do not have the required permissions to view this list.';

  @override
  String get enrollmentErrorServerTitle => 'Server error';

  @override
  String get enrollmentErrorServerMessage =>
      'An error occurred on our side. Please try again in a moment.';

  @override
  String enrollmentErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get enrollmentErrorUnknownTitle => 'Unable to load';

  @override
  String get enrollmentErrorUnknownMessage =>
      'An unexpected error occurred while loading results.';

  @override
  String get loadingStudents => 'Loading students...';

  @override
  String enrollmentResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results',
      one: '1 result',
      zero: '0 result',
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
      other: '$count results',
      one: '1 result',
      zero: '0 result',
    );
    return '$_temp0';
  }

  @override
  String paginationRange(int start, int end, int total, String unit) {
    return '$start–$end of $total $unit';
  }

  @override
  String get paginationNavigationLabel => 'Pagination';

  @override
  String get unitStudents => 'students';

  @override
  String enrollmentResultCardOpenLabel(String name, String status) {
    return 'Open $name\'s record, status $status';
  }

  @override
  String get refresh => 'Refresh';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusValidated => 'Validated';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get enrollmentCode => 'Enrollment Code';

  @override
  String get enrollmentDetailTitle => 'Enrollment file';

  @override
  String get enrollmentUnknownStudent => 'Student not specified';

  @override
  String get enrollmentDetailLoadingTitle => 'Loading enrollment file';

  @override
  String get enrollmentDetailLoadingMessage =>
      'Please wait while enrollment details are being loaded.';

  @override
  String get enrollmentDetailLoadErrorTitle => 'Unable to load enrollment file';

  @override
  String get enrollmentDetailRetryAction => 'Retry';

  @override
  String get gender => 'Gender';

  @override
  String get actions => 'Actions';

  @override
  String get personalInformation => 'Personal Information';

  @override
  String get address => 'Address';

  @override
  String get previousYear => 'Previous Year';

  @override
  String get targetYear => 'Target Year';

  @override
  String get guardianInformation => 'Guardian Information';

  @override
  String get guardianAddAction => 'Add guardian/contact';

  @override
  String get guardianSaveAction => 'Save';

  @override
  String get guardianRelationshipLabel => 'Relationship';

  @override
  String get guardianMarkAsPrimary => 'Set as primary guardian';

  @override
  String get guardianPrimaryRequiredHint =>
      'At least one primary guardian is required';

  @override
  String get guardianPrincipalBadge => 'Primary';

  @override
  String get guardianToggleCard => 'Open or close guardian card';

  @override
  String get guardianIncompleteHint => 'Incomplete profile';

  @override
  String get guardianEmailOptionalInline => '(optional)';

  @override
  String get guardianDeleteAction => 'Remove this guardian';

  @override
  String get guardianDeleteConfirmTitle => 'Confirm removal';

  @override
  String get guardianDeleteConfirmMessage =>
      'Do you really want to remove this guardian? This action cannot be undone.';

  @override
  String get guardianDeleteConfirmAction => 'Remove';

  @override
  String get guardianUnlinkSuccess => 'Guardian removed successfully.';

  @override
  String guardianUnlinkError(String message) {
    return 'Failed to remove guardian: $message';
  }

  @override
  String get guardianSearchDialogTitle => 'Search for an existing parent';

  @override
  String get guardianSearchDialogEyebrow => 'Guardians';

  @override
  String get guardianSearchModeSemantics => 'Search mode';

  @override
  String get guardianSearchModeByPhone => 'By number';

  @override
  String get guardianSearchModeByIdentity => 'By identity';

  @override
  String get guardianSearchPhoneHint =>
      'The number is enough, even partial: \"8169\" brings up every matching guardian.';

  @override
  String get guardianSearchIdentityHint =>
      'Last name and first name are required. The middle name narrows the search when known.';

  @override
  String get guardianSearchResultsPlaceholder =>
      'Matching guardians will appear here.';

  @override
  String get guardianSearchEmptyTitle => 'No guardian found';

  @override
  String get guardianSearchEmptyDescription =>
      'No guardian matches these criteria. Check your input or add them as a new guardian.';

  @override
  String get guardianSearchAlreadyAddedError =>
      'This guardian has already been added to this enrollment.';

  @override
  String get guardianSearchIdentityLockedHint =>
      'Details from an existing record — not editable here.';

  @override
  String get guardianSearchErrorRetry => 'Retry';

  @override
  String get guardianLinkExistingBannerTitle =>
      'Is this guardian already on file?';

  @override
  String get guardianLinkExistingBannerDescription =>
      'Find their record instead of typing it again: it will replace what this card holds.';

  @override
  String get guardianLinkExistingAction => 'Search for a record';

  @override
  String get guardianPhoneConflictDialogEyebrow => 'Guardians';

  @override
  String get guardianPhoneConflictDialogTitle =>
      'This number is already in use';

  @override
  String guardianPhoneConflictDialogMessage(String phoneNumber) {
    return '$phoneNumber already belongs to an existing record. Link it to the student, or correct the number you entered.';
  }

  @override
  String get guardianPhoneConflictUseAction => 'Use this record';

  @override
  String get guardianPhoneConflictFixPhoneAction => 'Correct the number';

  @override
  String get guardianPhoneConflictNotFoundTitle => 'Record not found';

  @override
  String get guardianPhoneConflictNotFoundDescription =>
      'No record carrying this number could be found. Correct the number you entered.';

  @override
  String get guardianPhoneDuplicateInFormError =>
      'This number is already entered for another guardian in this file.';

  @override
  String get guardianLinkTargetGoneError =>
      'This guardian is no longer in the file: the record was not linked.';

  @override
  String get schoolFees => 'School Fees';

  @override
  String get summary => 'Summary';

  @override
  String get summaryYes => 'Yes';

  @override
  String get summaryNo => 'No';

  @override
  String get summaryChargesTotalDue => 'Total due';

  @override
  String get summaryChargesUnavailable => 'Amounts are unavailable for now.';

  @override
  String get summaryValidationNoticeTitle => 'Before validation';

  @override
  String get summaryValidationNoticeBody =>
      'You certify that the information is accurate. The file will move to validated status and a receipt can be generated.';

  @override
  String get nextPage => 'Next page';

  @override
  String get previousPage => 'Previous page';

  @override
  String get finish => 'Finish';

  @override
  String get personalInfoSubtitle => 'Editable personal information';

  @override
  String get firstNameHelp => 'The student\'s official first name.';

  @override
  String get lastNameHelp => 'The student\'s family name.';

  @override
  String get surnameHelp => 'The middle name or other common name.';

  @override
  String get dateOfBirthHelp => 'Use the selector to choose the date of birth.';

  @override
  String get birthPlace => 'Place of birth';

  @override
  String get birthPlaceHelp => 'City or locality of birth.';

  @override
  String get nationality => 'Nationality';

  @override
  String get nationalityHelp => 'The student\'s main nationality.';

  @override
  String get genderHelp => 'Gender recorded in the administrative file.';

  @override
  String get selectDateOfBirthHelpText => 'Select a date of birth';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String enterFieldHint(String label) {
    return 'Enter $label';
  }

  @override
  String get firstNameExample => 'Claudine';

  @override
  String get lastNameExample => 'Furah';

  @override
  String get surnameExample => 'Sifiwe';

  @override
  String get selectPlaceholderChoose => 'Choose';

  @override
  String get requiredSemanticSuffix => 'required';

  @override
  String get selectSearchPlaceholder => 'Search…';

  @override
  String get selectSearchClear => 'Clear search';

  @override
  String get selectNoOptionMatches => 'No option matches';

  @override
  String get selectNoOptionAvailable => 'No option available';

  @override
  String get selectOpenPanelSemantic => 'Open the option list';

  @override
  String get dateHint => 'dd/mm/yyyy';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get city => 'City';

  @override
  String get cityHelp => 'Student\'s city of residence.';

  @override
  String get district => 'District';

  @override
  String get districtHelp => 'District or borough.';

  @override
  String get municipality => 'Municipality';

  @override
  String get municipalityHelp => 'Municipality of residence.';

  @override
  String get neighborhood => 'Neighborhood';

  @override
  String get neighborhoodHelp => 'Neighborhood or street of residence.';

  @override
  String get addressComplementary => 'Additional address';

  @override
  String get addressComplementaryHelp =>
      'Add street, avenue and number when needed.';

  @override
  String get addressComplementaryPlaceholder => 'Ex: 10, Avenue La source';

  @override
  String get fullAddress => 'Full address';

  @override
  String get fullAddressHelp => 'Full residential address.';

  @override
  String get academicYearLabel => 'Academic year';

  @override
  String get academicYearLabelHelp => 'Reference academic year.';

  @override
  String get schoolLabel => 'School';

  @override
  String get schoolLabelHelp => 'Name of the previous school.';

  @override
  String get schoolCycle => 'Cycle';

  @override
  String get schoolCycleHelp => 'Previous teaching cycle.';

  @override
  String get schoolLevelLabel => 'Level';

  @override
  String get schoolLevelLabelHelp => 'Previous study level.';

  @override
  String get averageLabel => 'Average';

  @override
  String get averageLabelHelp => 'Annual average obtained.';

  @override
  String get rankingLabel => 'Ranking';

  @override
  String get rankingLabelHelp => 'Class ranking.';

  @override
  String get yearValidated => 'Year validated';

  @override
  String get yearValidatedHelp =>
      'Indicates whether the student validated the previous school year.';

  @override
  String get yearNotValidated => 'Not validated';

  @override
  String get yearValidationUnknown => 'Not specified';

  @override
  String get guardianEmergencyContactLabel => 'Emergency contact';

  @override
  String get guardianEmergencyContactBadge => 'Emergency';

  @override
  String get guardianEmergencyContactHint =>
      'One guardian per pupil: designating one clears the previous designation.';

  @override
  String get guardianEmergencyContactAmbiguous =>
      'Only one guardian can be the emergency contact for this pupil.';

  @override
  String get guardianEmergencyContactSaved => 'Emergency contact updated.';

  @override
  String get guardianEmergencyContactCleared => 'Emergency contact cleared.';

  @override
  String get guardianEmergencyContactRetry => 'Retry';

  @override
  String get guardianEmergencyContactFailed =>
      'Setting the emergency contact failed.';

  @override
  String get medicalNotesLabel => 'Health information';

  @override
  String get medicalNotesHelp =>
      'Allergies, ongoing treatment, what to do. Optional.';

  @override
  String get medicalNotesSectionTitle => 'Health';

  @override
  String get formerStudentLabel => 'Former pupil of this school';

  @override
  String get formerStudentHelp =>
      'Tick if the child has already been enrolled in this school, even before the app.';

  @override
  String get formerStudentLockedHelp =>
      'Re-enrolment: the child comes from last year\'s file in this school.';

  @override
  String get previousSchoolOptionalHint =>
      'Optional — leave blank if the child has not been to school yet.';

  @override
  String get averageOutOfRangeError => 'The average must be between 0 and 100.';

  @override
  String get currentAcademicYearLabel => 'Academic year';

  @override
  String get currentAcademicYearHelp => 'Target academic year.';

  @override
  String get targetCycleLabel => 'Target cycle';

  @override
  String get targetCycleLabelHelp => 'Target cycle for this enrollment.';

  @override
  String get targetLevelLabel => 'Target level';

  @override
  String get targetLevelLabelHelp => 'Target level for this enrollment.';

  @override
  String get targetLevelAutoBadge => 'Auto';

  @override
  String get targetLevelAutoBadgeHelp =>
      'Class automatically computed from last year\'s class. Change the cycle or level to override it.';

  @override
  String get optionLabel => 'Option';

  @override
  String get optionLabelHelp => 'Desired option or specialization.';

  @override
  String get toDefine => 'To be defined';

  @override
  String get primaryGuardian => 'Primary Guardian';

  @override
  String guardianNumber(int number) {
    return 'Guardian $number';
  }

  @override
  String get noGuardianInfo => 'No guardian information available';

  @override
  String get identificationNumberLabel => 'Identification number';

  @override
  String get identificationNumberHelp => 'Official identification number.';

  @override
  String get phoneNumberLabel => 'Phone';

  @override
  String get guardianPhoneNumberAbsent => 'No phone number';

  @override
  String get guardianPhoneNumberOptionalNotice =>
      'Used to sign in to the parent portal: the link arrives by WhatsApp on this number, and a wrong number gives no access, with no error message. Optional: without a number, this guardian gets no notification and cannot be reused for a sibling.';

  @override
  String get phoneNumberHelp => 'Guardian\'s phone number.';

  @override
  String get phoneNumberCountryCodeLabel => 'Country dialling code';

  @override
  String phoneNumberInvalidError(int expectedDigits) {
    return 'Invalid phone number ($expectedDigits digits expected after the dialling code).';
  }

  @override
  String get emailLabel => 'Email';

  @override
  String get emailLabelHelp => 'Guardian\'s email address.';

  @override
  String get relationshipFather => 'Father';

  @override
  String get relationshipMother => 'Mother';

  @override
  String get relationshipGuardian => 'Guardian';

  @override
  String get relationshipUncle => 'Uncle';

  @override
  String get relationshipAunt => 'Aunt';

  @override
  String get relationshipGrandparent => 'Grandparent';

  @override
  String get relationshipOther => 'Other';

  @override
  String get stepPersonalInfoSubtitle => 'General student information';

  @override
  String get stepAddressSubtitle => 'Location and full address';

  @override
  String get stepAddressTitle => 'Student\'s address';

  @override
  String get stepAcademicSubtitle => 'Academic history and goals';

  @override
  String get stepAcademicPreviousSubtitle => 'Previous year academic history';

  @override
  String get stepAcademicTargetSubtitle => 'Target year academic objectives';

  @override
  String get stepGuardianSubtitle => 'Legal guardians and contacts';

  @override
  String get stepSummarySubtitle => 'Final enrollment summary';

  @override
  String get wizardStepShortPersonal => 'Identity';

  @override
  String get wizardStepShortAddress => 'Address';

  @override
  String get wizardStepShortPrevious => 'Prev. year';

  @override
  String get wizardStepShortTarget => 'Target year';

  @override
  String get wizardStepShortCharges => 'Fees';

  @override
  String get wizardStepShortGuardian => 'Guardians';

  @override
  String get wizardStepShortSummary => 'Summary';

  @override
  String stepIndicator(int current, int total) {
    return 'Step $current / $total';
  }

  @override
  String wizardStepNumberShort(int number) {
    return 'Step $number';
  }

  @override
  String get stepForwardHint => 'Click Continue to advance step by step.';

  @override
  String get journeyModeNew => 'New';

  @override
  String get journeyModeEdit => 'Edit';

  @override
  String get journeyModeView => 'View';

  @override
  String get journeyCloseAction => 'Close';

  @override
  String get wizardExitConfirmTitle => 'Leave the enrollment?';

  @override
  String get wizardExitConfirmMessage =>
      'An enrollment is in progress. Unsaved changes on the current step will be lost; steps already saved remain available as a draft.';

  @override
  String get wizardExitConfirmAction => 'Leave';

  @override
  String get wizardExitStayAction => 'Keep editing';

  @override
  String get enrollmentFinalizeConfirmEyebrow => 'Final step';

  @override
  String get enrollmentFinalizeConfirmTitle => 'Validate the enrollment?';

  @override
  String get enrollmentFinalizeConfirmMessage =>
      'This action confirms the file and queues it for synchronization. Review the summary before validating.';

  @override
  String get enrollmentFinalizeProcessingTitle => 'Validating enrollment…';

  @override
  String get enrollmentFinalizeSuccessTitle => 'Enrollment validated';

  @override
  String get enrollmentFinalizeErrorTitle => 'Validation failed';

  @override
  String get enrollmentFinalizeRetryAction => 'Retry';

  @override
  String get enrollmentFinalizeCloseAction => 'Close';

  @override
  String get enrollmentFinalizeContinueAction => 'Continue';

  @override
  String get stepSaveStateIdle => 'No input yet';

  @override
  String get stepSaveStateIncomplete => 'Incomplete fields';

  @override
  String get stepSaveStatePending => 'Unsaved changes';

  @override
  String get stepSaveStateSaving => 'Saving...';

  @override
  String get stepSaveStateSaved => 'Step saved';

  @override
  String get validatePersonalInfoHint =>
      'Please complete the personal information.';

  @override
  String get validateAddressHint => 'Please complete the student\'s address.';

  @override
  String get validateAcademicInfoHint =>
      'Please complete the academic information.';

  @override
  String get validateGuardianInfoHint =>
      'Please check the guardian information.';

  @override
  String get enrollmentReadyForValidation => 'File ready for final validation.';

  @override
  String get completedEnrollmentRedirecting =>
      'This enrollment is already completed. Redirecting to First Registration.';

  @override
  String get validateEnrollment => 'Validate enrollment';

  @override
  String get validatingEnrollment => 'Validating...';

  @override
  String get goToFirstRegistration => 'Go to First Registration';

  @override
  String get personalInfoSaveHintBeforeContinue =>
      'Please save your changes before continuing.';

  @override
  String get personalInfoValidationReasonsTitle =>
      'Please correct the following fields:';

  @override
  String requiredFieldError(String field) {
    return 'The $field field is required.';
  }

  @override
  String invalidNumberFieldError(String field) {
    return 'The $field field must contain a valid number.';
  }

  @override
  String get savePersonalInfo => 'Save';

  @override
  String get savingPersonalInfo => 'Saving...';

  @override
  String get personalInfoSaveSuccess =>
      'Personal information updated successfully.';

  @override
  String personalInfoSaveError(String message) {
    return 'Update failed: $message';
  }

  @override
  String get saveAddress => 'Save address';

  @override
  String get savingAddress => 'Saving address...';

  @override
  String get saveAcademicInfo => 'Save academic info';

  @override
  String get savingAcademicInfo => 'Saving...';

  @override
  String get saveGuardianInfo => 'Save guardian';

  @override
  String get savingGuardianInfo => 'Saving guardian...';

  @override
  String get academicInfoValidationReasonsTitle =>
      'Please correct the following academic fields:';

  @override
  String get academicInfoSaveHintBeforeContinue =>
      'Please save academic changes before continuing.';

  @override
  String get academicInfoSaveSuccess =>
      'Academic information updated successfully.';

  @override
  String academicInfoSaveError(String message) {
    return 'Academic info update failed: $message';
  }

  @override
  String get addressValidationReasonsTitle =>
      'Please correct the following address fields:';

  @override
  String get addressNoCityAvailable => 'No city is available in the catalog.';

  @override
  String get addressSelectCityFirst => 'Select a city first.';

  @override
  String get addressNoDistrictAvailable =>
      'No district is available for this city.';

  @override
  String get addressSelectDistrictFirst => 'Select a district first.';

  @override
  String get addressNoMunicipalityAvailable =>
      'No municipality is available for this district.';

  @override
  String get addressSelectMunicipalityFirst => 'Select a municipality first.';

  @override
  String get addressNoNeighborhoodAvailable =>
      'No neighborhood is available for this municipality.';

  @override
  String get addressSaveHintBeforeContinue =>
      'Please save address changes before continuing.';

  @override
  String get addressSaveSuccess => 'Address updated successfully.';

  @override
  String addressSaveError(String message) {
    return 'Address update failed: $message';
  }

  @override
  String get enrollmentStudentColumnLabel => 'Student';

  @override
  String get enrollmentStatusFilterLabel => 'Status';

  @override
  String get enrollmentStatusFilterAll => 'All statuses';

  @override
  String get enrollmentStatusInProgress => 'In Progress';

  @override
  String get enrollmentDraftBadge => 'Draft';

  @override
  String get enrollmentTypeReEnrollment => 'Re-enrollment';

  @override
  String get enrollmentReenrollmentCandidateBadge => 'To re-enroll';

  @override
  String get enrollmentReRegisteredBadge => 'Re-enrolled';

  @override
  String get enrollmentStatusAdminCompleted => 'Admin Completed';

  @override
  String get enrollmentStatusFinancialCompleted => 'Financial Completed';

  @override
  String get enrollmentStatusCompleted => 'Completed';

  @override
  String get enrollmentStatusValidated => 'Validated';

  @override
  String get enrollmentStatusRejected => 'Rejected';

  @override
  String get enrollmentStatusCancelled => 'Cancelled';

  @override
  String get enrollmentReadOnlyTitle => 'View-only mode';

  @override
  String get enrollmentReadOnlyMessage =>
      'Student already enrolled — record can be viewed but not edited. Browse the steps to review the information.';

  @override
  String get enrollmentReeditAction => 'Edit';

  @override
  String get enrollmentReeditReadOnlyMessage =>
      'Completed record. You may correct it: saving will move it back to in progress and queue it for sending.';

  @override
  String get enrollmentReeditExitTitle => 'Correction not validated';

  @override
  String get enrollmentReeditExitMessage =>
      'This record is being corrected and has not been validated. Until it is, the pupil no longer appears in billing.';

  @override
  String get enrollmentReeditExitConfirm => 'Leave anyway';

  @override
  String get enrollmentReeditExitResume => 'Resume correction';

  @override
  String get enrollmentEditableTitle => 'Edit mode';

  @override
  String get enrollmentEditableMessage =>
      'This enrollment is in progress (IN_PROGRESS). Information can be updated.';

  @override
  String get studentChargesStepTitle => 'Student charges';

  @override
  String get studentChargesStepSubtitle =>
      'Financial charges applied to the student';

  @override
  String get studentChargesLoading => 'Loading student charges...';

  @override
  String get studentChargesRetry => 'Retry';

  @override
  String get studentChargesEmpty =>
      'No charges are available for this student.';

  @override
  String get studentChargesFeeGridUnavailable =>
      'The fee grid is not available on this device for this year. Synchronise before continuing.';

  @override
  String get studentChargesTariffsWithheld =>
      'Fees cannot be computed: your account has no access to the fee grid. Ask an authorised account to synchronise this device.';

  @override
  String get studentChargesUnavailable =>
      'Student charges cannot be loaded without a student or target level.';

  @override
  String get studentChargesAmountColumn => 'Amount';

  @override
  String get studentChargesLabelColumn => 'Charge label';

  @override
  String get studentChargesActionsColumn => 'Actions';

  @override
  String get studentChargesAmountPaidLabel => 'Paid amount';

  @override
  String get studentChargesSaveAction => 'Save charges';

  @override
  String get studentChargesSavingAction => 'Saving charges...';

  @override
  String get studentChargesSaveSuccess => 'Charges saved successfully.';

  @override
  String get studentChargesSaveHintBeforeContinue =>
      'Please save charge changes before continuing.';

  @override
  String get enrollmentReductionsSectionTitle => 'Reductions';

  @override
  String get studentChargesTotalLabel => 'Total';

  @override
  String get studentChargesHelperText =>
      'Amounts can be updated later from the student\'s profile.';

  @override
  String get studentChargesNetworkError =>
      'Unable to load charges. Please check your internet connection.';

  @override
  String get studentChargesNotFound =>
      'No charges were found for this student.';

  @override
  String get studentChargesValidationError =>
      'The requested charge data is invalid.';

  @override
  String get studentChargesUnauthorizedError =>
      'You are not allowed to access these charges.';

  @override
  String get studentChargesInvalidCredentialsError =>
      'Your credentials do not allow access to these charges.';

  @override
  String get studentChargesServerError =>
      'The server is currently unavailable.';

  @override
  String get studentChargesStorageError =>
      'A local error prevents charges from being displayed.';

  @override
  String get studentChargesAuthError =>
      'An authentication error prevents charges from loading.';

  @override
  String get studentChargesUnknownError =>
      'An unexpected error occurred while loading charges.';

  @override
  String get studentChargeStatusDue => 'To settle';

  @override
  String get studentChargeStatusPartial => 'Partial';

  @override
  String get studentChargeStatusPaid => 'Paid';

  @override
  String get studentChargeFeeCodeTuition => 'Tuition';

  @override
  String get studentChargeFeeCodeRegistration => 'Registration';

  @override
  String get studentChargeFeeCodeEnrollment => 'Enrollment';

  @override
  String get studentChargeFeeCodeApplication => 'Application';

  @override
  String get studentChargeFeeCodeAdmission => 'Admission';

  @override
  String get studentChargeFeeCodeCanteen => 'Canteen';

  @override
  String get studentChargeFeeCodeTransport => 'Transport';

  @override
  String get studentChargeFeeCodeBoarding => 'Boarding';

  @override
  String get studentChargeFeeCodeBooks => 'Books & Materials';

  @override
  String get studentChargeFeeCodeUniform => 'Uniform';

  @override
  String get studentChargeFeeCodeExamination => 'Examination';

  @override
  String get studentChargeFeeCodeLabFee => 'Laboratory Fee';

  @override
  String get studentChargeFeeCodeActivity => 'Activity Fee';

  @override
  String get studentChargeFeeCodeSports => 'Sports Fee';

  @override
  String get studentChargeFeeCodeLibrary => 'Library Fee';

  @override
  String get studentChargeFeeCodeTechnology => 'Technology / IT Fee';

  @override
  String get studentChargeFeeCodeDevelopment =>
      'Development / Infrastructure Fee';

  @override
  String get studentChargeFeeCodeInsurance => 'Insurance';

  @override
  String get studentChargeFeeCodeSecurityDeposit => 'Security Deposit';

  @override
  String get studentChargeFeeCodeProcessingFee => 'Processing Fee';

  @override
  String get studentChargeFeeCodeLatePaymentFee => 'Late Payment Fee';

  @override
  String get studentChargeFeeCodeRefund => 'Refund';

  @override
  String get studentChargeFeeCodeOther => 'Other';

  @override
  String studentChargeDueAtLabel(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Due: $dateString';
  }

  @override
  String chargeDesignationWithTariffCode(String label, String code) {
    return '$label ($code)';
  }

  @override
  String get studentChargeFeeCodeFallback => 'School fee';

  @override
  String get finBillSubMenu => 'Cash desk';

  @override
  String finBillOvertitle(String year) {
    return 'Finances · cash desk · $year';
  }

  @override
  String get finBillTitle => 'Collect from a parent';

  @override
  String get finBillSubtitle =>
      'Pick the cycle then the class, or type the student’s name directly.';

  @override
  String finBillToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receipts',
      one: '1 receipt',
      zero: '0 receipts',
    );
    return 'Collected today · $_temp0';
  }

  @override
  String get finBillCycleLabel => '1 · Cycle';

  @override
  String get finBillAllCycles => 'All cycles';

  @override
  String get finBillLevelLabel => '2 · Class';

  @override
  String get finBillLevelNeedsCycle => 'Pick a cycle';

  @override
  String get finBillWholeLevel => 'Whole class…';

  @override
  String get finBillStudentLabel => '3 · Student';

  @override
  String get finBillAssistedSchool => 'assisted search';

  @override
  String get finBillAssistedCycle => 'assisted search in the cycle';

  @override
  String get finBillAssistedLevel => 'assisted search in the class';

  @override
  String get finBillStudentHint =>
      'Student’s last name, middle name or first name';

  @override
  String finBillSuggestHead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students found',
      one: '1 student found',
    );
    return '$_temp0 · ↑ ↓ to pick, Enter to open';
  }

  @override
  String get finBillSuggestOpen => 'Open';

  @override
  String get finBillClearSearch => 'Clear the search';

  @override
  String get finBillStartTitle => 'Which student are you collecting for?';

  @override
  String get finBillStartHint =>
      'Start with the cycle, or type the student’s name directly.';

  @override
  String finBillClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return '$_temp0';
  }

  @override
  String finBillStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: 'No students',
    );
    return '$_temp0';
  }

  @override
  String finBillLevelsTitle(String cycle) {
    return 'Which class in $cycle?';
  }

  @override
  String get finBillLevelsHint =>
      'Open the student’s class, or type their name.';

  @override
  String get finBillBackToCycles => 'Cycles';

  @override
  String finBillListTitle(String students, String scope) {
    return '$students · $scope';
  }

  @override
  String get finBillColStudent => 'Student';

  @override
  String get finBillColLevel => 'Class';

  @override
  String get finBillColPaid => 'Already paid';

  @override
  String get finBillColRemaining => 'Left to pay';

  @override
  String get finBillNothingToPay => 'Nothing to pay';

  @override
  String finBillOpenAccount(String name) {
    return 'Open $name’s account';
  }

  @override
  String finBillRemoveFilter(String label) {
    return 'Remove the $label filter';
  }

  @override
  String finBillRange(String from, String to, String total) {
    return '$from–$to of $total students';
  }

  @override
  String get finBillEmptyTitle => 'No student matches';

  @override
  String get finBillEmptyHint =>
      'Check the spelling: last name, middle name or first name.';

  @override
  String get finBillEmptyInScope =>
      'Nobody by that name here. Search the whole school?';

  @override
  String get finBillSearchWholeSchool => 'Search the whole school';

  @override
  String get finBillLoading => 'Loading students';

  @override
  String get finBillErrorTitle => 'The students could not be read';

  @override
  String get finBillErrorBody =>
      'Reading the students stored on this tablet failed. Try again; if it happens again, report the code below.';

  @override
  String get finBillRetry => 'Try again';

  @override
  String finBillAccountOvertitle(String level) {
    return 'Pupil account · $level';
  }

  @override
  String get finBillAccountCall => 'Call';

  @override
  String get finBillAccountCost => 'Cost of the year';

  @override
  String get finBillAccountCostDetail => 'all the pupil\'s fees';

  @override
  String get finBillAccountPaid => 'Already paid';

  @override
  String finBillAccountPaidPercent(int percent) {
    return '$percent% of the total';
  }

  @override
  String get finBillAccountRemaining => 'Left to pay';

  @override
  String get finBillAccountRemainingDetail => 'until the end of the year';

  @override
  String get finBillAccountCollect => 'Collect a payment';

  @override
  String get finBillAccountStatement => 'Account statement';

  @override
  String get finBillAccountBack => 'Back to the list';

  @override
  String finBillAccountWhere(String name) {
    return 'Where does $name stand?';
  }

  @override
  String finBillAccountLateCount(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late payments',
      one: '1 late payment',
    );
    return '$name has $_temp0.';
  }

  @override
  String get finBillAccountDueNowLabel => 'To settle now: ';

  @override
  String get finBillAccountDueNowTail =>
      '. Here is what was expected and is not paid yet.';

  @override
  String finBillAccountLateSince(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
      zero: 'today',
    );
    return 'Due on $date · $_temp0';
  }

  @override
  String get finBillAccountCollectLate => 'Collect these late payments';

  @override
  String get finBillAccountUpcoming => 'Next, the upcoming due dates';

  @override
  String finBillAccountUpcomingWhen(String date, String when) {
    return 'On $date · $when';
  }

  @override
  String get finBillAccountNoLate => 'Every past due date is settled.';

  @override
  String get finBillAccountSettled =>
      'Nothing left to collect for this pupil: every fee of the year is settled. Thank the parent!';

  @override
  String get finBillAccountNoFees =>
      'No fee is billed to this pupil for the year yet.';

  @override
  String get finBillAccountFees => 'Pupil\'s fees';

  @override
  String finBillAccountFeesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fees',
      one: '1 fee',
    );
    return 'What each fee costs, what is paid, what is left · $_temp0';
  }

  @override
  String get finBillAccountFeeCost => 'Cost';

  @override
  String get finBillAccountFeePaid => 'Paid';

  @override
  String get finBillAccountFeeLeft => 'Left';

  @override
  String get finBillAccountSingleDue => 'Due date';

  @override
  String finBillAccountInstallment(int rank) {
    return 'Installment $rank';
  }

  @override
  String get finBillAccountStatePaid => 'Paid';

  @override
  String get finBillAccountStatePartial => 'Part paid';

  @override
  String finBillAccountAlreadyPaid(String amount) {
    return '$amount already paid';
  }

  @override
  String finBillAccountStatePartialOf(String amount) {
    return 'Partly paid · $amount';
  }

  @override
  String finBillAccountAnd(String first, String second) {
    return '$first and $second';
  }

  @override
  String get finBillAccountStateToSettle => 'To settle';

  @override
  String get finBillAccountStateUpcoming => 'Upcoming';

  @override
  String get finBillAccountFeeSettled => 'Settled';

  @override
  String get finBillAccountFeeOpen => 'See the payments of this fee';

  @override
  String get finBillAccountPayments => 'Latest payments';

  @override
  String finBillAccountPaymentsHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receipts',
      one: '1 receipt',
    );
    return '$_temp0 · newest first';
  }

  @override
  String get finBillAccountNoPayments =>
      'No payment recorded for this pupil. The first receipt will show here.';

  @override
  String get finBillAccountToday => 'Today';

  @override
  String finBillAccountReceipt(String number) {
    return 'Receipt $number';
  }

  @override
  String get finBillAccountReceiptPending => 'Receipt awaiting its number';

  @override
  String finBillAccountPaidBy(String name) {
    return 'paid by $name';
  }

  @override
  String finBillAccountCollectedBy(String name) {
    return 'collected by $name';
  }

  @override
  String finBillAccountLineSettled(String fee) {
    return '$fee · settled';
  }

  @override
  String finBillAccountLinePartial(String fee) {
    return '$fee · part paid';
  }

  @override
  String get finBillAccountCancelled => 'Cancelled';

  @override
  String get finBillAccountOpenReceipt => 'Open the receipt';

  @override
  String get finBillAccountErrorTitle => 'The account does not open';

  @override
  String get finBillAccountNotEnrolled =>
      'This pupil is not enrolled in the year shown.';

  @override
  String finBillAccountInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String finBillAccountInMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'in $months months',
      one: 'in 1 month',
    );
    return '$_temp0';
  }

  @override
  String get finBillAccountNoDueDate => 'no due date';

  @override
  String finBillAccountPercent(int percent) {
    return '$percent%';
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
    return '$amount already paid';
  }

  @override
  String finCollectDoneSub(String amount, String number) {
    return '$amount · receipt $number';
  }

  @override
  String finCollectDoneReceipt(String number, String time) {
    return 'Receipt $number · $time';
  }

  @override
  String finCollectDonePending(String receipt, String time) {
    return '$receipt · $time';
  }

  @override
  String get finCollectBackToAccount => 'Back to the account';

  @override
  String get finCollectGivenOpen => 'Work out the change';

  @override
  String finCollectShortInstallment(int rank) {
    return 'T$rank';
  }

  @override
  String finCorrectRate(String level, String day, String rate) {
    return '$level · rate on $day: 1 \$ = $rate FC';
  }

  @override
  String finCorrectReceivedOn(String day, String time) {
    return 'Received on $day at $time';
  }

  @override
  String finCorrectMotive(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get finCorrectChooseStudent =>
      'Choose the student this payment belongs to';

  @override
  String get finCorrectAmount => 'Cash of the corrected payment';

  @override
  String get finCorrectFailed =>
      'The correction was not saved. The original payment has not changed.';

  @override
  String get finCorrectOriginMissing =>
      'This payment cannot be re-entered from this tablet. It has not been cancelled.';

  @override
  String get finCorrectInProgress => 'Correction in progress';

  @override
  String get finCorrectAbandonTitle => 'Abandon this correction?';

  @override
  String get finCorrectAbandonBody =>
      'Your changes will be lost. The original payment still stands: nothing was cancelled.';

  @override
  String get finCorrectAbandonStay => 'Keep correcting';

  @override
  String get finCorrectClose => 'Close the correction';

  @override
  String get finCorrectBalanceChanged =>
      'The amount left to pay has just changed: a payment probably arrived from another device. Nothing was cancelled, check the amounts.';

  @override
  String get finCollectOvertitle => 'Collect a payment · cash';

  @override
  String finCollectRate(String level, String rate) {
    return '$level · today\'s rate \$1 = $rate FC';
  }

  @override
  String finCollectNoRate(String level) {
    return '$level · no rate today: each fee is paid in its own currency';
  }

  @override
  String get finCollectClose => 'Close the collection';

  @override
  String get finCollectCrumb => 'Collect';

  @override
  String get finCollectStep1Title => 'What is the parent paying?';

  @override
  String get finCollectStep1Hint =>
      'Tick the fees, then say for each one whether it is paid in dollars or francs.';

  @override
  String get finCollectDueGroup => 'Due now';

  @override
  String get finCollectUpcomingGroup => 'Upcoming instalments';

  @override
  String get finCollectCheckAll => 'Tick all';

  @override
  String get finCollectUncheckAll => 'Untick all';

  @override
  String finCollectDueOn(String date) {
    return 'Due since $date';
  }

  @override
  String finCollectDueAt(String date, String until) {
    return 'Due $date · $until';
  }

  @override
  String get finCollectSettledWhole => 'paid in full';

  @override
  String get finCollectDeposit => 'part payment';

  @override
  String finCollectOutOf(String amount) {
    return 'out of $amount';
  }

  @override
  String get finCollectSplitTitle =>
      'Spread over the installments, oldest first';

  @override
  String finCollectSplitLeft(String amount) {
    return '$amount left';
  }

  @override
  String get finCollectRemaining => 'left to pay';

  @override
  String get finCollectPaysIn => 'Paid in';

  @override
  String get finCollectDollars => '\$ · Dollars';

  @override
  String get finCollectFrancs => 'FC · Francs';

  @override
  String get finCollectConverted => 'converted';

  @override
  String get finCollectAmountPaid => 'Amount paid';

  @override
  String finCollectAll(String amount) {
    return 'All: $amount';
  }

  @override
  String get finCollectAllShort => 'All';

  @override
  String get finCollectValueUsd => 'Value to settle in dollars';

  @override
  String get finCollectValueCdf => 'Value to settle in francs';

  @override
  String get finCollectGivesCdf => 'The parent gives in francs';

  @override
  String get finCollectGivesUsd => 'The parent gives in dollars';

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
    return '$due ÷ $rate → $given · change $change';
  }

  @override
  String get finCollectSwap => 'Type the other amount';

  @override
  String get finCollectStep2Title => 'Who is paying?';

  @override
  String get finCollectStep2Hint =>
      'Optional: the name printed on the receipt.';

  @override
  String get finCollectNoPayer => 'No payer · optional';

  @override
  String get finCollectNewPayer => 'New payer';

  @override
  String finCollectPaidBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String get finCollectPayerLastName => 'Last name';

  @override
  String get finCollectPayerMiddleName => 'Middle name';

  @override
  String get finCollectPayerFirstName => 'First name';

  @override
  String get finCollectPayerPhone => 'Phone';

  @override
  String get finCollectPayerLink => 'Relationship to the pupil';

  @override
  String get finCollectLinkUncle => 'Uncle / aunt';

  @override
  String get finCollectLinkSibling => 'Brother / sister';

  @override
  String get finCollectPayerSave => 'Use this payer';

  @override
  String get finCollectPayerRequired =>
      'Last name, first name and phone are required.';

  @override
  String get finCollectSummary => 'Summary';

  @override
  String get finCollectToReceive => 'To receive';

  @override
  String get finCollectToGiveBack => 'Change for the parent';

  @override
  String get finCollectSubmit => 'Collect';

  @override
  String finCollectSubmitAmount(String amount) {
    return 'Collect $amount';
  }

  @override
  String get finCollectNeedOne => 'Tick at least one fee';

  @override
  String get finCollectBadAmount => 'An amount is empty or above what is left';

  @override
  String get finCollectConfirmOvertitle => 'Check before collecting';

  @override
  String get finCollectConfirmTitle => 'Confirm the collection';

  @override
  String get finCollectSettledFees => 'Fees paid';

  @override
  String get finCollectSettled => 'settled';

  @override
  String finCollectPartLeft(String amount) {
    return 'part payment · $amount left';
  }

  @override
  String get finCollectCashToReceive => 'Cash to receive';

  @override
  String get finCollectInDollars => 'In dollars';

  @override
  String get finCollectInFrancs => 'In francs';

  @override
  String get finCollectEdit => 'Edit';

  @override
  String get finCollectDone => 'Payment collected';

  @override
  String get finCollectInProgress => 'Collection in progress';

  @override
  String get finCollectAbandonTitle => 'Abandon this collection?';

  @override
  String get finCollectAbandonBody =>
      'The ticked fees and typed amounts will be lost. Nothing has been collected.';

  @override
  String get finCollectAbandonStay => 'Keep collecting';

  @override
  String get finCollectAbandonLeave => 'Abandon';

  @override
  String get finCollectNothing => 'Nothing to collect: every fee is settled.';

  @override
  String get finCollectBalanceChanged =>
      'The balance has just changed: a payment probably came in from another device. Nothing was collected, check the amounts.';

  @override
  String get finDashCorrectNotCash =>
      'This payment is not in cash: it cannot be re-entered here. Cancel it, then collect again.';

  @override
  String finDashKeptFigures(String date) {
    return 'Could not refresh: these figures date from $date.';
  }

  @override
  String finBillAccountRefundTitle(String amount) {
    return 'Refund due: $amount';
  }

  @override
  String get finBillAccountRefundBody =>
      'A fee went down after it had been paid. This amount is still to be given back to the parent.';

  @override
  String get finFeesNotReread =>
      'The displayed schedule could not be refreshed: it will update at the next sync.';

  @override
  String get finCollectFailed =>
      'The collection was not saved. Nothing was collected.';

  @override
  String get finCollectGiven => 'Money handed over';

  @override
  String get finCollectChangeDue => 'Change due';

  @override
  String finCollectGivenShort(String amount) {
    return '$amount short';
  }

  @override
  String get finBillFeeSheetNone => 'No payment on this fee yet.';

  @override
  String get finBillFeeSheetCollect => 'Collect this fee';

  @override
  String get finBillFeeSheetClose => 'Close';

  @override
  String get finBillStatementConfirmTitle => 'Issue the account statement?';

  @override
  String get finBillStatementConfirmBody =>
      'Each statement gets a number: issue only one per request from the parent.';

  @override
  String get finBillStatementConfirmAction => 'Issue the statement';

  @override
  String get finBillStatementOffline =>
      'The statement is issued online: reconnect the tablet.';

  @override
  String get facturationSearchTitle => 'Search Students';

  @override
  String get facturationSearchHint =>
      'Enter First name, Last name, Surname and/or Cycle/Level to filter results.';

  @override
  String get facturationSearchInvitationTitle => 'No search in progress';

  @override
  String get facturationSearchInvitationMessage =>
      'Enter a name or level above to display matching students.';

  @override
  String get communicationPickAnnouncementTitle => 'Pick an announcement';

  @override
  String get communicationPickAnnouncementMessage =>
      'Its message, audience and delivery show here, next to the list.';

  @override
  String get facturationPickStudentTitle => 'Pick a student';

  @override
  String get facturationPickStudentMessage =>
      'Their account shows here, next to the list: fees, payments and balance.';

  @override
  String get facturationViewChargesLabel => 'View charges';

  @override
  String get facturationActionsColumnLabel => 'Actions';

  @override
  String get facturationNoResultsDescription =>
      'No student matches these criteria. Update the form and try again.';

  @override
  String get facturationEmptyEnrollmentWithheld =>
      'The student list belongs to the Enrolment module, which this profile cannot access: no student can be shown here, whatever the criteria. Your administrator can grant that access.';

  @override
  String get facturationEmptyTitle => 'No student found';

  @override
  String get facturationSearchHelpBanner =>
      'Search a whole class (cycle + level), or one specific student (one name is enough).';

  @override
  String get facturationSearchCycleLabel => 'Cycle';

  @override
  String get facturationSearchLevelLabel => 'Level';

  @override
  String get facturationSearchLevelPlaceholder => 'Pick a cycle first';

  @override
  String get feeControlSearchTitle => 'Control a fee';

  @override
  String get feeControlSearchHelpBanner =>
      'Pick the class, then the fee to control. The payment status applies to that fee only.';

  @override
  String get feeControlSearchClassGroupTitle => 'Class and fee';

  @override
  String get feeControlSearchStudentGroupTitle => 'Narrow by student';

  @override
  String get feeControlSearchStudentGroupHint => 'Optional';

  @override
  String get feeControlSearchCycleLabel => 'Cycle';

  @override
  String get feeControlSearchLevelLabel => 'Level';

  @override
  String get feeControlSearchLevelPlaceholder => 'Pick a cycle first';

  @override
  String get feeControlClassroomLabel => 'Class';

  @override
  String get feeControlClassroomPlaceholder => 'Pick a level first';

  @override
  String get feeControlClassroomAll => 'All classes of the level';

  @override
  String get feeControlClassroomEmptyForLevel =>
      'No class has been composed for this level: the control covers the whole level.';

  @override
  String get feeControlClassroomWithheld =>
      'Classes belong to a module this profile cannot access: the control covers the whole level.';

  @override
  String get feeControlFeeLabel => 'Fee';

  @override
  String get feeControlFeePlaceholder => 'Pick a level first';

  @override
  String get feeControlFeeEmptyForLevel => 'No fee is defined for this level.';

  @override
  String get feeControlFeeGridMissing =>
      'The fee schedule has not reached this device yet. Sync to control a fee.';

  @override
  String get feeControlFeeGridWithheld =>
      'The fee schedule belongs to a module this profile cannot access: it will not reach this device, however often you sync. Your administrator can grant that access.';

  @override
  String get feeControlFeeLoadFailed =>
      'The fees for this level could not be read on this device. Try again; if it keeps failing, close and reopen the app.';

  @override
  String get feeControlFeeLoadRetry => 'Try again';

  @override
  String feeControlFeeTrancheCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments',
      one: '$count instalment',
    );
    return '$_temp0';
  }

  @override
  String get feeControlPaymentStatusLabel => 'Payment status';

  @override
  String get feeControlPaymentStatusAll => 'All';

  @override
  String get feeControlViewDetailLabel => 'Open the financial record';

  @override
  String get feeControlSummaryA11yLabel => 'Fee control summary';

  @override
  String get feeControlSummaryStudents => 'Students concerned';

  @override
  String get feeControlInvitationTitle => 'No control under way';

  @override
  String get feeControlInvitationMessage =>
      'Pick a class then a fee above to see who has settled it.';

  @override
  String get feeControlEmptyTitle => 'No student found';

  @override
  String get feeControlNoResultsDescription =>
      'No student matches these criteria. Adjust the form and search again.';

  @override
  String get feeControlEmptyEnrollmentWithheld =>
      'Students belong to the Enrolment module, which this profile cannot access: the control cannot cover anyone, whatever the criteria. Your administrator can grant that access.';

  @override
  String get feeControlEmptyClassroomWithheld =>
      'Class composition belongs to a module this profile cannot access: checking by class is not possible. Search again without a class filter to cover the whole level.';

  @override
  String get feeControlEmptyRosterMissing =>
      'This class\'s student list has not reached this device yet. Sync, then run the control again.';

  @override
  String get feeControlEmptyNoLocalEnrollment =>
      'No student in this class has a local enrollment record for this year. Sync enrollments, then run the control again.';

  @override
  String get feeControlNoChargeDescription =>
      'No student in this class carries this fee: it has not been generated for them yet, or it does not apply to this level.';

  @override
  String get feeControlEmptyNoEnrollmentForLevel =>
      'No student enrolled at this level on this device. If enrolments were entered elsewhere, sync and run the control again.';

  @override
  String get feeControlNoChargeForLevelDescription =>
      'No student at this level carries this fee: it has not been generated for them yet, or it does not apply to them.';

  @override
  String get feeControlDashboardCycleAll => 'All cycles';

  @override
  String get recouvrementCyclesTitle => 'Where each level stands';

  @override
  String get recouvrementCyclesHint =>
      'By cycle, in the school\'s order. Open a cycle to see its levels.';

  @override
  String get recouvrementCycleUnplaced => 'Not linked to a cycle';

  @override
  String get recouvrementCycleExpand => 'Show the levels of this cycle';

  @override
  String get recouvrementCycleCollapse => 'Hide the levels';

  @override
  String recouvrementCountSettled(int count) {
    return '$count fully paid';
  }

  @override
  String recouvrementCountPartial(int count) {
    return '$count partly paid';
  }

  @override
  String recouvrementCountNone(int count) {
    return '$count paid nothing';
  }

  @override
  String recouvrementCountTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '$count student',
    );
    return '$_temp0';
  }

  @override
  String recouvrementSettledPercent(int percent) {
    return '$percent%';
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
    return '$name: $settled of $total students paid in full ($percent%), $partial partly, $none nothing';
  }

  @override
  String recouvrementLevelView(String level) {
    return 'View details: $level';
  }

  @override
  String get recouvrementControlBack => 'Back to the dashboard';

  @override
  String get facturationOffShellBack => 'Back';

  @override
  String get feeControlDashboardLevelUnknown => 'Level not recorded';

  @override
  String get feeControlDashboardLevelMissing =>
      'Level missing from the reference data';

  @override
  String get feeControlDashboardNoFeesTitle => 'No fee billed';

  @override
  String get feeControlDashboardNoFeesDescription =>
      'No charge exists on this device for this year. Sync, then reopen the dashboard.';

  @override
  String get feeControlDashboardEmptyTitle => 'No student concerned';

  @override
  String get feeControlDashboardEmptyDescription =>
      'Nobody carries this fee in this scope: it has not been generated yet, or it does not apply here.';

  @override
  String feeControlDashboardUnbilled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enrolled students do not carry this fee',
      one: '$count enrolled student does not carry this fee',
    );
    return '$_temp0';
  }

  @override
  String feeControlDashboardRemaining(String amounts) {
    return 'Left to collect: $amounts';
  }

  @override
  String feeControlCriteriaFee(String label) {
    return 'Fee: $label';
  }

  @override
  String feeControlCriteriaClassroom(String label) {
    return 'Class: $label';
  }

  @override
  String feeControlCriteriaStatus(String label) {
    return 'Status: $label';
  }

  @override
  String facturationBalanceDuePill(String amount) {
    return '$amount due';
  }

  @override
  String get facturationBalanceDueMultiCurrencyPill => 'Balance due';

  @override
  String get facturationBalanceUpToDatePill => 'Up to date';

  @override
  String get pendingSyncBadge => 'Pending sync';

  @override
  String facturationFreshnessAt(String time) {
    return 'Account up to date at $time';
  }

  @override
  String get facturationFreshnessNever => 'Account never synced on this device';

  @override
  String facturationChargeLineRemainingSuffix(String amount) {
    return '$amount remaining';
  }

  @override
  String facturationPaymentRecordedToast(String amount) {
    return 'Payment of $amount recorded';
  }

  @override
  String get facturationChargeStatementCopied =>
      'Statement copied to clipboard';

  @override
  String get facturationChargeStatementEmpty =>
      'No payment to export for this fee.';

  @override
  String get facturationCsvHeaderFee => 'Fee';

  @override
  String get facturationCsvHeaderImputedAmount => 'Imputed amount (USD)';

  @override
  String get facturationDetailBackLabel => 'Back to student accounts';

  @override
  String get facturationDetailContextErrorTitle => 'Detail context unavailable';

  @override
  String get facturationDetailContextErrorMessage =>
      'Required context for this detail view is missing. Go back to the student accounts and open the detail again.';

  @override
  String get facturationDetailUnknownValue => '-';

  @override
  String get facturationDetailStudentSectionTitle => 'Student information';

  @override
  String get facturationDetailStudentLastName => 'Last name';

  @override
  String get facturationDetailStudentFirstName => 'First name';

  @override
  String get facturationDetailStudentSurname => 'Surname';

  @override
  String get facturationDetailStudentLevelGroup => 'Level group';

  @override
  String get facturationDetailStudentLevel => 'Level';

  @override
  String get facturationDetailInfoTitle => 'Financial record';

  @override
  String get facturationDetailEyebrow => 'Student account';

  @override
  String get facturationDetailInfoSubtitle =>
      'Review recent payments and student charge status for this student.';

  @override
  String get facturationDetailHeaderKpiTotalDue => 'Total due';

  @override
  String get facturationDetailHeaderKpiAlreadyPaid => 'Already paid';

  @override
  String get facturationDetailHeaderKpiRemaining => 'Remaining due';

  @override
  String get facturationDetailInfoChipPayments => 'Payments';

  @override
  String get facturationDetailInfoChipCharges => 'Charges';

  @override
  String get facturationDetailPaymentsSectionTitle => 'Payments';

  @override
  String get facturationDetailPaymentsSectionSubtitle =>
      'Recorded payment history for this student.';

  @override
  String facturationDetailPaymentsRecordedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments recorded',
      one: '1 payment recorded',
      zero: 'No payment recorded',
    );
    return '$_temp0';
  }

  @override
  String facturationDetailPaymentsRecordedWithTotal(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments · $total',
      one: '1 payment · $total',
      zero: 'No payment recorded',
    );
    return '$_temp0';
  }

  @override
  String get facturationPaymentMethodCash => 'Cash';

  @override
  String get facturationDetailCollectPaymentAction => 'Collect payment';

  @override
  String get facturationDetailPaymentsRetry => 'Retry';

  @override
  String get facturationDetailPaymentsEmpty =>
      'No payment has been recorded for this student.';

  @override
  String get facturationDetailPaymentsWithheldSubtitle =>
      'Tracked by the cash desk.';

  @override
  String get facturationDetailPaymentsWithheld =>
      'Payment detail belongs to the cash desk: it is not shown for this profile. The already-paid total at the top of the record is still accurate.';

  @override
  String get facturationDetailPaymentPayerColumn => 'Payer';

  @override
  String get facturationDetailPaymentPaidAtColumn => 'Date';

  @override
  String get facturationDetailPaymentAmountColumn => 'Amount';

  @override
  String get facturationDetailPaymentActionsColumn => 'Actions';

  @override
  String get facturationDetailViewPaymentLabel => 'View payment detail';

  @override
  String get facturationDetailViewChargeLabel => 'View charge detail';

  @override
  String get facturationPaymentDetailHeroTitle => 'Payment detail';

  @override
  String get facturationPaymentDetailHeroSubtitle =>
      'Review this payment information and the breakdown of allocated amounts.';

  @override
  String get facturationPaymentInfoSectionTitle => 'Payment information';

  @override
  String get facturationPaymentPayerLabel => 'Payer';

  @override
  String get facturationPaymentPayerUnnamed => 'No payer named';

  @override
  String get facturationPaymentLineReceiptPending =>
      'Receipt awaiting its number';

  @override
  String get facturationPaymentAmountLabel => 'Total paid amount';

  @override
  String get facturationPaymentPaidAtLabel => 'Paid at';

  @override
  String get facturationPaymentAmountPaidLabel => 'Amount paid';

  @override
  String get facturationPaymentMethodLabel => 'Payment method';

  @override
  String get facturationPaymentCollectedByLabel => 'Collected by';

  @override
  String get facturationPaymentTicketNotPrinted =>
      'Never printed from this tablet.';

  @override
  String facturationPaymentTicketPrintedAt(String date) {
    return 'Printed on $date';
  }

  @override
  String get facturationPaymentPrintTicketAction => 'Print now';

  @override
  String get facturationPaymentReprintTicketAction => 'Reprint the ticket';

  @override
  String get facturationPaymentReceiptLabel => 'Receipt no.';

  @override
  String get facturationPaymentStudentLabel => 'Student';

  @override
  String get facturationPaymentDownloadReceiptLabel => 'Download receipt';

  @override
  String get facturationPaymentReceiptForbiddenHint =>
      'You are not allowed to issue this document.';

  @override
  String get facturationPaymentReceiptPendingSyncHint =>
      'The receipt will be available once the payment has been synchronised.';

  @override
  String get facturationPaymentReceiptNumberPending =>
      'Awaiting synchronisation';

  @override
  String get facturationPaymentCloseLabel => 'Close';

  @override
  String get facturationPaymentAllocationsSectionTitle => 'Breakdown by fee';

  @override
  String get facturationPaymentAllocationsSectionSubtitle =>
      'List of charges covered by this payment.';

  @override
  String get facturationPaymentAllocationsTotalLabel => 'Allocated total';

  @override
  String get facturationPaymentAllocationsEmpty =>
      'No allocation was found for this payment.';

  @override
  String get facturationPaymentAllocationsConsistencyOk =>
      'Allocation sum is consistent with the total paid amount.';

  @override
  String get facturationPaymentAllocationsConsistencyWarning =>
      'Inconsistency detected: allocation sum does not match the total paid amount.';

  @override
  String get facturationPaymentAllocationsNetworkError =>
      'Unable to load payment allocations. Please check your internet connection.';

  @override
  String get facturationPaymentAllocationsNotFound =>
      'No allocation found for this payment.';

  @override
  String get facturationPaymentAllocationsValidationError =>
      'Requested allocation data is invalid.';

  @override
  String get facturationPaymentAllocationsUnauthorizedError =>
      'You are not allowed to access allocations for this payment.';

  @override
  String get facturationPaymentAllocationsInvalidCredentialsError =>
      'Your credentials do not allow access to allocations for this payment.';

  @override
  String get facturationPaymentAllocationsServerError =>
      'The server is currently unavailable.';

  @override
  String get facturationPaymentAllocationsStorageError =>
      'A local error prevents allocations from being displayed.';

  @override
  String get facturationPaymentAllocationsAuthError =>
      'An authentication error prevents allocations from loading.';

  @override
  String get facturationPaymentAllocationsUnknownError =>
      'An unexpected error occurred while loading allocations.';

  @override
  String get facturationDetailChargesSectionTitle => 'Charges';

  @override
  String get facturationDetailChargesSectionSubtitle =>
      'Breakdown of expected, paid and remaining amounts.';

  @override
  String facturationDetailChargesSummary(
    int feeCount,
    int trancheCount,
    int unsettledCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      feeCount,
      locale: localeName,
      other: '$feeCount fees',
      one: '1 fee',
      zero: 'No fee',
    );
    String _temp1 = intl.Intl.pluralLogic(
      trancheCount,
      locale: localeName,
      other: '$trancheCount instalments',
      one: '1 instalment',
    );
    String _temp2 = intl.Intl.pluralLogic(
      unsettledCount,
      locale: localeName,
      other: '$unsettledCount left to settle',
      one: '1 left to settle',
      zero: 'all settled',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String get facturationDetailChargesRetry => 'Retry';

  @override
  String get facturationDetailChargesEmpty =>
      'No charge was found for this student.';

  @override
  String get facturationDetailChargeLabelColumn => 'Label';

  @override
  String get facturationDetailChargeExpectedAmountColumn => 'Expected';

  @override
  String get facturationDetailChargePaidAmountColumn => 'Paid';

  @override
  String get facturationDetailChargeRemainingAmountColumn => 'Remaining';

  @override
  String get facturationDetailChargeStatusColumn => 'Status';

  @override
  String get facturationDetailChargeTotalsLabel => 'Totals';

  @override
  String get facturationPaymentsNetworkError =>
      'Unable to load payments. Please check your internet connection.';

  @override
  String get facturationPaymentsNotFound =>
      'No payment was found for this student.';

  @override
  String get facturationPaymentsValidationError =>
      'Requested payment data is invalid.';

  @override
  String get facturationPaymentsUnauthorizedError =>
      'You are not allowed to access these payments.';

  @override
  String get facturationPaymentsInvalidCredentialsError =>
      'Your credentials do not allow access to these payments.';

  @override
  String get facturationPaymentsServerError =>
      'The server is currently unavailable.';

  @override
  String get facturationPaymentsStorageError =>
      'A local error prevents payments from being displayed.';

  @override
  String get facturationPaymentsAuthError =>
      'An authentication error prevents payments from loading.';

  @override
  String get facturationPaymentsUnknownError =>
      'An unexpected error occurred while loading payments.';

  @override
  String get facturationCopyStatementLabel => 'Copy statement';

  @override
  String get facturationChargeDetailBackLabel =>
      'Back to the student\'s account';

  @override
  String get facturationChargeDetailHeroTitle => 'Fee details';

  @override
  String get facturationChargeDetailHeroSubtitle =>
      'Review this charge status and the payments allocated to it.';

  @override
  String get facturationChargeDetailInfoSectionTitle => 'Charge information';

  @override
  String get facturationChargeDetailExpectedAmountLabel => 'Expected amount';

  @override
  String get facturationChargeDetailPaidAmountLabel => 'Paid amount';

  @override
  String get facturationChargeDetailRemainingAmountLabel => 'Remaining amount';

  @override
  String get facturationChargeDetailStatusLabel => 'Status';

  @override
  String get facturationChargeDetailAllocationsSectionTitle =>
      'Applied payments';

  @override
  String get facturationChargeDetailAllocationsSectionSubtitle =>
      'Breakdown of payments allocated to this charge.';

  @override
  String get facturationChargeDetailAllocationLabelColumn => 'Allocation';

  @override
  String get facturationChargeDetailAllocationsTotalLabel => 'Allocated total';

  @override
  String get facturationChargeDetailAllocationsEmpty =>
      'No allocation was found for this charge.';

  @override
  String get facturationChargeDetailAllocationsWithheld =>
      'Payment allocation belongs to the cash desk: it is not detailed for this profile. The already-paid amount above is still accurate.';

  @override
  String get facturationChargeDetailAllocationsRetry => 'Retry';

  @override
  String get facturationChargeDetailAllocationsNetworkError =>
      'Unable to load allocations. Please check your internet connection.';

  @override
  String get facturationChargeDetailAllocationsNotFound =>
      'No allocation found for this charge.';

  @override
  String get facturationChargeDetailAllocationsValidationError =>
      'Requested allocation data is invalid.';

  @override
  String get facturationChargeDetailAllocationsUnauthorizedError =>
      'You are not allowed to access allocations for this charge.';

  @override
  String get facturationChargeDetailAllocationsInvalidCredentialsError =>
      'Your credentials do not allow access to allocations for this charge.';

  @override
  String get facturationChargeDetailAllocationsServerError =>
      'The server is currently unavailable.';

  @override
  String get facturationChargeDetailAllocationsStorageError =>
      'A local error prevents allocations from being displayed.';

  @override
  String get facturationChargeDetailAllocationsAuthError =>
      'An authentication error prevents allocations from loading.';

  @override
  String get facturationChargeDetailAllocationsUnknownError =>
      'An unexpected error occurred while loading allocations.';

  @override
  String get facturationChargeDetailContextErrorTitle =>
      'Charge detail context unavailable';

  @override
  String get facturationChargeDetailContextErrorMessage =>
      'Required context for this charge detail view is missing. Go back and open the detail again.';

  @override
  String get facturationCreatePaymentBackLabel =>
      'Back to the student\'s account';

  @override
  String get facturationCreatePaymentHeroTitle => 'New payment';

  @override
  String get facturationCreatePaymentHeroSubtitle =>
      'Fill in the payer information and allocations to record a payment.';

  @override
  String get facturationCreatePaymentPayerSectionTitle => 'Payer information';

  @override
  String get facturationCreatePaymentEyebrow => 'Payment collection';

  @override
  String get facturationCreatePaymentContextErrorTitle =>
      'Collection unavailable';

  @override
  String get facturationCreatePaymentContextErrorMessage =>
      'The information required for this collection is missing. Go back to the student file and start the collection again.';

  @override
  String get facturationCreatePaymentPayerLastNameLabel => 'Last name';

  @override
  String get facturationCreatePaymentPayerLastNameHint => 'Enter last name';

  @override
  String get facturationCreatePaymentPayerFirstNameLabel => 'First name';

  @override
  String get facturationCreatePaymentPayerFirstNameHint => 'Enter first name';

  @override
  String get facturationCreatePaymentPayerMiddleNameLabel =>
      'Surname (optional)';

  @override
  String get facturationCreatePaymentPayerMiddleNameHint => 'Enter surname';

  @override
  String get facturationCreatePaymentPayerFieldRequired =>
      'This field is required';

  @override
  String get facturationCreatePaymentPayerPhoneLabel => 'Payer\'s phone number';

  @override
  String get facturationCreatePaymentPayerOptionalNotice =>
      'These details are optional: a payment can be collected without naming the payer. The receipt still carries the student and the fees settled.';

  @override
  String get facturationCreatePaymentPayerPickAction => 'Choose a payer';

  @override
  String get facturationCreatePaymentKnownPayerLabel => 'Known payer';

  @override
  String get facturationCreatePaymentKnownPayerPlaceholder =>
      'Choose from the list';

  @override
  String get facturationCreatePaymentOtherPayerAction => 'Find another payer';

  @override
  String get facturationCreatePaymentPayerPickHelp =>
      'Reuse a payer who has already been to the desk, or enter one below.';

  @override
  String get facturationPayerSearchDialogEyebrow => 'Collection';

  @override
  String get facturationPayerSearchDialogTitle => 'Choose a payer';

  @override
  String get facturationPayerSearchModeSemantics => 'Search mode';

  @override
  String get facturationPayerSearchModeByPhone => 'By phone number';

  @override
  String get facturationPayerSearchModeByIdentity => 'By name';

  @override
  String get facturationPayerSearchPhoneHint =>
      'A partial number is enough: “8169” brings up every matching payer.';

  @override
  String get facturationPayerSearchIdentityHint =>
      'A single word is enough — last, middle or first name. Accents are ignored.';

  @override
  String get facturationPayerSearchAction => 'Search';

  @override
  String get facturationPayerSearchSuggestionsTitle =>
      'Already known for this student';

  @override
  String get facturationPayerSearchResultsTitle => 'Results';

  @override
  String get facturationPayerSearchResultsPlaceholder =>
      'Matching payers will appear here.';

  @override
  String get facturationPayerSearchEmptyTitle => 'No payer found';

  @override
  String get facturationPayerSearchEmptyDescription =>
      'No payer matches these criteria. Check what you typed, or close this window to enter the payer by hand.';

  @override
  String get facturationPayerSearchErrorRetry => 'Retry';

  @override
  String get facturationPayerSearchOriginGuardian =>
      'Student\'s guardian — has never paid yet';

  @override
  String facturationPayerSearchPaymentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String facturationPayerSearchLastPaidAt(String date) {
    return 'last one on $date';
  }

  @override
  String get facturationPayerSearchUnknownPhone => 'Phone number unknown';

  @override
  String facturationPayerSearchSelectSemantics(String name) {
    return 'Choose $name as the payer';
  }

  @override
  String get facturationCreatePaymentDetailsSectionTitle => 'Payment details';

  @override
  String get facturationCreatePaymentDetailsSectionSubtitle =>
      'Enter the received amount, currency and payment date.';

  @override
  String get facturationCreatePaymentReceivedAmountLabel => 'Amount received';

  @override
  String get facturationCreatePaymentReceivedAmountHint => 'E.g.: 200';

  @override
  String get facturationCreatePaymentCurrencyLabel => 'Currency';

  @override
  String get facturationCreatePaymentCurrencyReadOnlyHint =>
      'Multiple currencies detected: read-only value.';

  @override
  String get facturationCreatePaymentCurrencyUnavailable =>
      'Currency unavailable';

  @override
  String get facturationCreatePaymentDateLabel => 'Payment date';

  @override
  String get facturationCreatePaymentAllocationSectionTitle =>
      'Payment allocations';

  @override
  String get facturationCreatePaymentAllocationSectionSubtitle =>
      'Associate an amount to one or more student charges.';

  @override
  String get facturationCreatePaymentAddAllocationLabel => 'Add allocation';

  @override
  String get facturationCreatePaymentAllChargesPaid =>
      'All student charges are already paid.';

  @override
  String get facturationCreatePaymentChargesUnavailable =>
      'No charges available. Go back to the list and try again.';

  @override
  String get facturationCollectPreflightMessage => 'Checking recent payments…';

  @override
  String get facturationCreatePaymentChargeDropdownHint => 'Select a charge';

  @override
  String get facturationCreatePaymentAmountLabel => 'Amount to pay';

  @override
  String get facturationCreatePaymentAmountHint => 'E.g.: 5000';

  @override
  String get facturationCreatePaymentAmountRequired => 'Amount is required';

  @override
  String get facturationCreatePaymentAmountInvalid =>
      'Please enter a valid number';

  @override
  String get facturationCreatePaymentAmountExceedsRemaining =>
      'Amount cannot exceed remaining balance';

  @override
  String get facturationCreatePaymentAmountMustBePositive =>
      'Amount must be greater than zero';

  @override
  String get facturationCreatePaymentBeforeLabel => 'Before payment';

  @override
  String get facturationCreatePaymentAfterLabel => 'After payment';

  @override
  String get facturationCreatePaymentRemoveAllocationConfirmTitle =>
      'Confirm removal';

  @override
  String facturationCreatePaymentRemoveAllocationConfirmMessage(
    int allocationIndex,
  ) {
    return 'Do you really want to remove allocation #$allocationIndex? This action cannot be undone.';
  }

  @override
  String get facturationCreatePaymentRemoveAllocationConfirmAction => 'Remove';

  @override
  String get facturationCreatePaymentSubmitLabel => 'Validate payment';

  @override
  String get facturationCreatePaymentNoAllocations =>
      'Add at least one allocation to validate the payment.';

  @override
  String get facturationCreatePaymentConfirmTitle => 'Confirm payment';

  @override
  String get facturationCreatePaymentConfirmMessage =>
      'This operation is irreversible. Do you confirm recording this payment?';

  @override
  String get facturationCreatePaymentConfirmCancel => 'Cancel';

  @override
  String get facturationCreatePaymentConfirmValidate => 'Confirm';

  @override
  String get facturationCreatePaymentCloseConfirmTitle =>
      'Close this collection?';

  @override
  String get facturationCreatePaymentCloseConfirmMessage =>
      'The information you entered will be lost if you close now.';

  @override
  String get facturationCreatePaymentCloseConfirmAction => 'Close';

  @override
  String get facturationCreatePaymentCloseConfirmCancel => 'Keep editing';

  @override
  String get facturationCreatePaymentSuccessMessage =>
      'Payment successfully recorded.';

  @override
  String get facturationCreatePaymentExpectedLabel => 'Expected';

  @override
  String get facturationCreatePaymentPaidLabel => 'Already paid';

  @override
  String get facturationCreatePaymentRemainingLabel => 'Remaining';

  @override
  String get facturationCreatePaymentStatusLabel => 'Status';

  @override
  String get facturationCreatePaymentChargeImpactTitle => 'Impact on charge';

  @override
  String facturationCreatePaymentChargeRemainingHelper(String remainingAmount) {
    return 'Remaining on this charge: $remainingAmount';
  }

  @override
  String get facturationCreatePaymentPayAllAction => 'Pay all';

  @override
  String get facturationCreatePaymentDistributionTrackerIdle =>
      'Enter at least one allocation to compute total payments.';

  @override
  String facturationCreatePaymentFooterTotalPayments(String allocatedAmount) {
    return 'Total payments: $allocatedAmount';
  }

  @override
  String get facturationCreatePaymentNetworkError =>
      'Check your connection and try again.';

  @override
  String get facturationCreatePaymentNotFoundError =>
      'The requested resource was not found.';

  @override
  String get facturationCreatePaymentValidationError =>
      'Submitted data is invalid. Please review the form.';

  @override
  String get facturationCreatePaymentUnauthorizedError =>
      'You are not authorized to perform this operation.';

  @override
  String get facturationCreatePaymentInvalidCredentialsError =>
      'Your credentials do not allow recording this payment.';

  @override
  String get facturationCreatePaymentServerError =>
      'Server is unavailable. Please try again later.';

  @override
  String get facturationCreatePaymentStorageError =>
      'A storage error occurred.';

  @override
  String get facturationCreatePaymentAuthError =>
      'An authentication error occurred.';

  @override
  String get facturationCreatePaymentUnknownError =>
      'An unexpected error occurred.';

  @override
  String get facturationCreatePaymentNoChargesAvailable =>
      'No unpaid charges available for this student.';

  @override
  String get facturationCreatePaymentChargesToSettleTitle => 'Fees to settle';

  @override
  String get facturationCreatePaymentChargesToSettleSubtitle =>
      'Check the fees to settle and adjust the amounts.';

  @override
  String get facturationCreatePaymentAllFeesSettled =>
      'All fees are already settled.';

  @override
  String facturationCreatePaymentChargeDue(String amount) {
    return 'Due $amount';
  }

  @override
  String facturationCreatePaymentChargePaid(String amount) {
    return 'Already paid $amount';
  }

  @override
  String facturationCreatePaymentChargeRemaining(String amount) {
    return 'Remaining $amount';
  }

  @override
  String get finFeesSubMenu => 'Fees and schedules';

  @override
  String finFeesOvertitle(String year) {
    return 'Finances · school year $year';
  }

  @override
  String get finFeesTitle => 'Fees and schedules';

  @override
  String get finFeesSubtitle =>
      'What a class costs over the year, and when each instalment is due.';

  @override
  String get finFeesViewByClass => 'By class';

  @override
  String get finFeesViewGrid => 'School grid';

  @override
  String get finFeesViewsA11y => 'Fee schedule view';

  @override
  String get finFeesGridIntro =>
      'Every class of the school and its fees. Tap an amount to edit it, an empty cell to add the fee to the class.';

  @override
  String get finFeesPrintClass => 'Print for parents';

  @override
  String get finFeesPrintGrid => 'Print the fee grid';

  @override
  String get finFeesNewFee => 'New fee';

  @override
  String get finFeesCycle => 'Cycle';

  @override
  String get finFeesClass => 'Class';

  @override
  String get finFeesNeedsNetwork =>
      'Network required: the fee schedule is saved online.';

  @override
  String get finFeesPrintNeedsNetwork =>
      'Network required: the document is composed by the server.';

  @override
  String get finFeesOfflineNote =>
      'Offline: last known fee schedule. Editing and printing need the network.';

  @override
  String get finFeesMarkerTotal => 'Year total';

  @override
  String finFeesMarkerTotalDetail(int fees, int installments) {
    String _temp0 = intl.Intl.pluralLogic(
      fees,
      locale: localeName,
      other: '$fees fees',
      one: '1 fee',
    );
    String _temp1 = intl.Intl.pluralLogic(
      installments,
      locale: localeName,
      other: '$installments instalments',
      one: '1 instalment',
      zero: 'no instalment',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get finFeesMarkerEnrollment => 'Due at enrolment';

  @override
  String get finFeesMarkerEnrollmentDetail => 'before the first day of class';

  @override
  String finFeesMarkerDue(String date) {
    return 'Already due on $date';
  }

  @override
  String get finFeesMarkerDueDetail => 'due from an up-to-date pupil';

  @override
  String get finFeesMarkerNext => 'Next instalment';

  @override
  String finFeesMarkerNextDetail(String fee, int rank, String amount) {
    return '$fee · instalment $rank · $amount';
  }

  @override
  String get finFeesYearOver => 'year over';

  @override
  String finFeesMarkerA11y(String label, String value, String detail) {
    return '$label: $value. $detail. Tap to find the fee.';
  }

  @override
  String finFeesPanelTitle(String level) {
    return 'Fees · $level';
  }

  @override
  String get finFeesPanelSubtitle =>
      'Each fee and how it splits into instalments';

  @override
  String get finFeesCurrencyUsd => 'dollars';

  @override
  String get finFeesCurrencyCdf => 'francs';

  @override
  String get finFeesOnce => 'in one payment';

  @override
  String finFeesInstallmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments',
      one: '1 instalment',
    );
    return '$_temp0';
  }

  @override
  String get finFeesDuePill => 'due';

  @override
  String get finFeesYearTotal => 'Year total';

  @override
  String get finFeesEmptyTitle => 'No fee for this class';

  @override
  String get finFeesEmptyMessage => 'Create the first fee and its schedule.';

  @override
  String finFeesEditFeeA11y(String fee) {
    return 'Edit $fee';
  }

  @override
  String finFeesFoldA11y(String fee) {
    return 'Collapse or expand $fee';
  }

  @override
  String finFeesPercent(int percent) {
    return '$percent%';
  }

  @override
  String get finFeesScheduleTitle => 'Schedule of the year';

  @override
  String get finFeesScheduleSubtitle => 'Tap an instalment to find its fee';

  @override
  String finFeesScheduleHover(String fee) {
    return 'Hovering: “$fee”';
  }

  @override
  String get finFeesFilterAll => 'All';

  @override
  String get finFeesFilterDue => 'Due';

  @override
  String get finFeesFilterUpcoming => 'Upcoming';

  @override
  String finFeesCumulative(String amount) {
    return 'running total: $amount';
  }

  @override
  String get finFeesNextPill => 'next instalment';

  @override
  String finFeesInstallmentOf(int index, int count) {
    return 'Instalment $index of $count';
  }

  @override
  String get finFeesSinglePayment => 'Single payment';

  @override
  String get finFeesPayable => 'payable';

  @override
  String get finFeesScheduleEmpty => 'No instalment for this filter';

  @override
  String finFeesCompareTitle(String cycle) {
    return 'Compare classes · $cycle';
  }

  @override
  String get finFeesCompareSubtitle =>
      'Total of each fee per class; tap a class to show it';

  @override
  String get finFeesCompareFee => 'Fee';

  @override
  String get finFeesCompareTotal => 'Total';

  @override
  String finFeesGridCycleMeta(int classes, int fees) {
    String _temp0 = intl.Intl.pluralLogic(
      classes,
      locale: localeName,
      other: '$classes classes',
      one: '1 class',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fees,
      locale: localeName,
      other: '$fees fees',
      one: '1 fee',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get finFeesGridForCycle => 'Fee for this cycle';

  @override
  String finFeesGridCalendar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments',
      one: '1 instalment',
    );
    return 'Instalment calendar · $_temp0';
  }

  @override
  String get finFeesGridClass => 'Class';

  @override
  String finFeesGridInCurrency(String currency) {
    return 'in $currency';
  }

  @override
  String finFeesGridAdd(String fee, String level) {
    return 'Add $fee to $level';
  }

  @override
  String get finFeesGridEmpty => 'No fee in this cycle';

  @override
  String finFeesEditorNewEyebrow(String year) {
    return 'New fee · year $year';
  }

  @override
  String finFeesEditorEditEyebrow(String level) {
    return 'Edit the fee · $level';
  }

  @override
  String finFeesEditorAddEyebrow(String level) {
    return 'Add the fee · $level';
  }

  @override
  String get finFeesEditorName => 'Fee name';

  @override
  String get finFeesEditorNameHint => 'E.g. State exam fee';

  @override
  String finFeesEditorTotal(String symbol) {
    return 'Total amount ($symbol)';
  }

  @override
  String get finFeesEditorNature => 'Fee category';

  @override
  String get finFeesEditorCurrency => 'Fee currency';

  @override
  String get finFeesEditorUsd => '\$ · dollars';

  @override
  String get finFeesEditorCdf => 'FC · francs';

  @override
  String finFeesEditorInstallments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments',
      one: '1 instalment',
    );
    return 'Instalments · $_temp0';
  }

  @override
  String get finFeesEditorSplit => 'Split equally';

  @override
  String get finFeesEditorDueDate => 'Due date';

  @override
  String finFeesEditorAmount(String symbol) {
    return 'Amount ($symbol)';
  }

  @override
  String get finFeesEditorAddInstallment => 'Add an instalment';

  @override
  String finFeesEditorRemoveInstallment(int index) {
    return 'Remove instalment $index';
  }

  @override
  String get finFeesEditorTotalFirst => 'Enter the total first';

  @override
  String finFeesEditorRemaining(String amount) {
    return '$amount left';
  }

  @override
  String finFeesEditorExceeded(String amount) {
    return 'Over by $amount';
  }

  @override
  String finFeesEditorBalanced(String amount) {
    return '✓ Instalments = total ($amount)';
  }

  @override
  String get finFeesEditorLevels => 'For which levels?';

  @override
  String finFeesEditorLevelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levels',
      one: '1 level',
      zero: 'no level',
    );
    return '$_temp0';
  }

  @override
  String get finFeesEditorClasses => 'Classes';

  @override
  String get finFeesEditorClassesHint => 'Choose one or more classes';

  @override
  String get finFeesEditorCycleHint =>
      'Switch cycle to add classes from another cycle: the selection is kept.';

  @override
  String finFeesEditorRemoveLevel(String level) {
    return 'Remove $level';
  }

  @override
  String get finFeesEditorScope => 'Apply the change to';

  @override
  String get finFeesEditorScopeIdentity =>
      'The name, category and currency apply to every class with this fee; this choice only sets the schedule.';

  @override
  String finFeesEditorScopeLevel(String level) {
    return '$level only';
  }

  @override
  String finFeesEditorScopeCycle(String cycle, int count) {
    return 'All classes of $cycle ($count)';
  }

  @override
  String get finFeesEditorRetro =>
      'The change also applies to pupils already enrolled: their amounts change.';

  @override
  String get finFeesEditorRetroNew =>
      'Pupils already enrolled in the chosen levels will be billed this fee as soon as it is saved.';

  @override
  String get finFeesEditorRetroLower =>
      'An amount goes down: any overpayment moves to the next open instalment in the same currency, otherwise it becomes a refund to make.';

  @override
  String get finFeesEditorDelete => 'Delete this fee';

  @override
  String finFeesEditorDeleteTitle(String fee, String level) {
    return 'Delete “$fee” from $level?';
  }

  @override
  String get finFeesEditorDeleteMessage =>
      'Payments already received for this fee stay in the till.';

  @override
  String get finFeesEditorDeleteRetro =>
      'Unpaid instalments are removed from pupils; a part payment moves to the next open instalment in the same currency, otherwise it becomes a refund to make.';

  @override
  String get finFeesEditorKeep => 'Keep the fee';

  @override
  String get finFeesEditorConfirmDelete => 'Delete';

  @override
  String get finFeesEditorCancel => 'Cancel';

  @override
  String get finFeesEditorSave => 'Save';

  @override
  String get finFeesEditorCreate => 'Create the fee';

  @override
  String get finFeesEditorAdd => 'Add the fee';

  @override
  String get finFeesEditorClose => 'Close';

  @override
  String get finFeesErrName => 'Give the fee a name.';

  @override
  String get finFeesErrTotal => 'Enter the total amount.';

  @override
  String get finFeesErrDate => 'Each instalment needs a date.';

  @override
  String finFeesErrOutOfYear(String year) {
    return 'Dates must fall within the year $year.';
  }

  @override
  String get finFeesErrOrder => 'Instalments must follow one another in time.';

  @override
  String get finFeesErrAmount => 'Each instalment needs an amount.';

  @override
  String finFeesErrSum(String sum, String total) {
    return 'The sum of instalments ($sum) must equal the total ($total).';
  }

  @override
  String get finFeesErrLevels => 'Choose at least one level.';

  @override
  String get finFeesErrCurrencyLocked =>
      'This fee has already been billed: its currency can no longer change.';

  @override
  String get finFeesErrCodeLocked =>
      'This fee has already been billed: its category can no longer change.';

  @override
  String get finFeesErrRanks =>
      'Installments must be numbered from 1 to the last one, with no gap or duplicate.';

  @override
  String get finFeesErrYearRequired =>
      'The fee\'s school year is missing. Close the window, then try again.';

  @override
  String get finFeesErrUnknownLevel =>
      'One of the chosen classes no longer exists on the server. Sync, then try again.';

  @override
  String get finFeesErrDuplicateLevel =>
      'A class is chosen twice. Remove the duplicate.';

  @override
  String get finFeesErrNetwork =>
      'No network: your entry is kept. Try again once connected.';

  @override
  String get finFeesErrForbidden =>
      'Your account cannot change the fee schedule.';

  @override
  String get finFeesErrSession =>
      'Your session has expired: sign in again. Your entry is kept.';

  @override
  String get finFeesErrNotFound =>
      'This fee no longer exists on the server. Close the window to reload the schedule.';

  @override
  String get finFeesErrServer =>
      'The server could not save. Your entry is kept.';

  @override
  String finFeesErrIncident(String code) {
    return 'Incident code: $code';
  }

  @override
  String finFeesSaved(String fee) {
    return '“$fee” is saved.';
  }

  @override
  String finFeesCreated(String fee) {
    return '“$fee” is created.';
  }

  @override
  String finFeesDeleted(String fee, String level) {
    return '“$fee” is removed from $level.';
  }

  @override
  String get finFeesArchived =>
      'Already billed: it is archived and its unpaid instalments are removed from pupils.';

  @override
  String finFeesTouched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pupil charges updated',
      one: '1 pupil charge updated',
    );
    return '$_temp0';
  }

  @override
  String finFeesIssued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count charges issued to pupils already enrolled',
      one: '1 charge issued to a pupil already enrolled',
    );
    return '$_temp0';
  }

  @override
  String finFeesCarried(String amount) {
    return 'Carried to the next instalment: $amount';
  }

  @override
  String finFeesRefunds(String amount) {
    return 'Refunds to make: $amount';
  }

  @override
  String get finFeesLoading => 'Loading the fee schedule';

  @override
  String get finFeesLoadErrorTitle => 'Fee schedule unreadable';

  @override
  String get finFeesLoadErrorMessage =>
      'The fee schedule stored on the tablet could not be read.';

  @override
  String get finFeesNetworkTitle => 'Fee schedule unavailable offline';

  @override
  String get finFeesNetworkMessage =>
      'Connect the tablet once to download the fee schedule.';

  @override
  String get finFeesForbiddenTitle => 'Access denied';

  @override
  String get finFeesForbiddenMessage =>
      'Your account cannot view the fee schedule. Contact the administrator.';

  @override
  String get finFeesSessionTitle => 'Session expired';

  @override
  String get finFeesSessionMessage => 'Sign in again to continue.';

  @override
  String get finFeesRetry => 'Retry';

  @override
  String get finFeesReconnect => 'Sign in again';

  @override
  String finFeesClassSheetTitle(String level) {
    return 'Fee schedule · $level';
  }

  @override
  String get finFeesGridSheetTitle => 'School fee grid';

  @override
  String finFeesDocEyebrow(String year) {
    return 'School year $year';
  }

  @override
  String get finFeesPrintFailed => 'The server could not compose the document.';

  @override
  String get finFeesPrintForbidden =>
      'Your account cannot print this document.';

  @override
  String get finFeesPrintBusy =>
      'The server is already rendering a long document: try again in a moment.';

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
  String get facturationCreatePaymentTenderCurrency => 'Parent pays in';

  @override
  String get facturationCreatePaymentTenderAmountLabel =>
      'Received at the counter';

  @override
  String facturationCreatePaymentChangeDue(String amount) {
    return 'Change due · $amount';
  }

  @override
  String get facturationCreatePaymentAmountToSettleLabel => 'Amount to settle';

  @override
  String facturationCreatePaymentGroupRemainingTranches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments left',
      one: '1 instalment left',
    );
    return '$_temp0';
  }

  @override
  String get facturationCreatePaymentGroupAmountLabel => 'Amount settled';

  @override
  String get facturationCreatePaymentGroupAmountHint =>
      'What the parent is paying on this fee';

  @override
  String facturationCreatePaymentGroupVentilation(String detail) {
    return 'Breakdown: $detail';
  }

  @override
  String facturationCreatePaymentGroupVentilationItem(
    String label,
    String amount,
  ) {
    return '$label $amount';
  }

  @override
  String get facturationCreatePaymentGroupExpandAction => 'Show instalments';

  @override
  String get facturationCreatePaymentGroupCollapseAction => 'Hide instalments';

  @override
  String get facturationCreatePaymentSettleAllAction => 'Settle all';

  @override
  String facturationCreatePaymentAmountClampedWarning(String amount) {
    return 'Amount capped to the remaining balance ($amount).';
  }

  @override
  String facturationCreatePaymentRemainingAfter(String amount) {
    return 'Remaining after: $amount';
  }

  @override
  String get facturationCreatePaymentSettledChip => 'Settled';

  @override
  String get facturationCreatePaymentTotalToCollect => 'Total to collect';

  @override
  String get facturationSettlementLabel => 'The parent pays in';

  @override
  String get exchangeRateSettingsTitle => 'Counter exchange rate';

  @override
  String get exchangeRateSettingsSubtitle =>
      'The rate offered to the cashier when a parent pays in another currency. Each save adds a step: payments already taken keep theirs.';

  @override
  String get exchangeRateSettingsFromLabel => '1 unit of';

  @override
  String get exchangeRateSettingsToLabel => 'is worth, in';

  @override
  String get exchangeRateSettingsValueLabel => 'Rate';

  @override
  String get exchangeRateSettingsSave => 'Save rate';

  @override
  String get exchangeRateSettingsSaved => 'Rate saved.';

  @override
  String get exchangeRateSettingsNone =>
      'No rate set: at the counter, each fee is paid in its own currency.';

  @override
  String exchangeRateSettingsCurrent(String base, String value, String quote) {
    return 'In force: 1 $base = $value $quote';
  }

  @override
  String get facturationSettlementPerCharge => 'Each fee';

  @override
  String get facturationSettlementRateLabel => 'Today\'s rate';

  @override
  String get facturationSettlementCountedLabel => 'Amount counted';

  @override
  String facturationSettlementCountedHint(String expected) {
    return 'Conversion: $expected';
  }

  @override
  String facturationSettlementCountedMismatch(String expected) {
    return 'Too far from the conversion ($expected). Adjust the amount or the rate.';
  }

  @override
  String get facturationSettlementRateEdit => 'Change';

  @override
  String get facturationSettlementRateFieldLabel => 'Applied rate';

  @override
  String facturationSettlementRateHint(String quote, String base) {
    return '$quote for 1 $base';
  }

  @override
  String facturationSettlementRateDiverges(String reference) {
    return 'This rate differs from the school\'s ($reference). The payment can still be taken; it will be flagged.';
  }

  @override
  String get facturationSettlementNoRate =>
      'No rate set: each fee is paid in its own currency.';

  @override
  String facturationSettlementDerived(String amount) {
    return 'i.e. $amount';
  }

  @override
  String get facturationCreatePaymentToPerceive => 'To collect';

  @override
  String facturationCreatePaymentImputes(String amount) {
    return 'settles $amount';
  }

  @override
  String facturationCreatePaymentCollectAmountAction(String amount) {
    return 'Collect $amount';
  }

  @override
  String facturationCreatePaymentConfirmCollectTitle(String amount) {
    return 'Collect $amount?';
  }

  @override
  String facturationCreatePaymentConfirmSentence(
    String amount,
    String student,
    String payer,
  ) {
    return 'You are about to collect $amount for $student, paid by $payer.';
  }

  @override
  String facturationCreatePaymentConfirmSentenceNoPayer(
    String amount,
    String student,
  ) {
    return 'You are about to collect $amount for $student.';
  }

  @override
  String get facturationCreatePaymentConfirmDistributionTitle => 'Breakdown';

  @override
  String get facturationCollectStepConfirm => 'Confirmation';

  @override
  String get facturationCollectStepResult => 'Result';

  @override
  String get facturationCollectSimulateFailure => 'Simulate a failure';

  @override
  String get facturationCollectProcessing => 'Recording the payment…';

  @override
  String get facturationCollectSuccessTitle => 'Payment recorded';

  @override
  String facturationCollectReceiptChip(String code) {
    return 'Receipt no. $code';
  }

  @override
  String get facturationCollectErrorTitle => 'Collection failed';

  @override
  String get facturationCollectErrorNoDebit => 'No amount was debited.';

  @override
  String facturationCollectIncidentChip(String code) {
    return 'Incident code: $code';
  }

  @override
  String get facturationCollectEditAction => 'Edit';

  @override
  String get facturationCollectRetryAction => 'Retry';

  @override
  String get attendanceHeroTitle => 'Attendance';

  @override
  String get attendanceHeroSubtitle =>
      'View class attendance by date for reliable daily tracking.';

  @override
  String get attendanceHeroChipClass => 'Class-based search';

  @override
  String get attendanceHeroChipDate => 'Date filter';

  @override
  String get attendanceEmptyStudentsTitle => 'No students in this class';

  @override
  String get attendanceEmptyStudentsDescription =>
      'This class has no students yet. Add students from the class Composition to take attendance.';

  @override
  String get attendanceEmptyOpenComposition => 'Open Composition';

  @override
  String get attendanceDateTooltip => 'Choose the attendance date';

  @override
  String get attendanceErrorRetry => 'Retry';

  @override
  String get attendanceErrorReconnect => 'Sign in again';

  @override
  String get attendanceErrorContactAdmin => 'Contact the administrator';

  @override
  String get attendanceErrorNetworkTitle => 'No connection';

  @override
  String get attendanceErrorNetworkMessage =>
      'You appear to be offline. Check your internet connection, then try again.';

  @override
  String get attendanceErrorUnauthorizedTitle => 'Session expired';

  @override
  String get attendanceErrorUnauthorizedMessage =>
      'Your session has expired. Sign in again to resume attendance.';

  @override
  String get attendanceErrorForbiddenTitle => 'Access denied';

  @override
  String get attendanceErrorForbiddenMessage =>
      'You do not have the required permissions to view this class\'s attendance.';

  @override
  String get attendanceErrorServerTitle => 'Server error';

  @override
  String get attendanceErrorServerMessage =>
      'Something went wrong on our end. Try again in a moment.';

  @override
  String attendanceErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get attendanceErrorUnknownTitle => 'Unable to load';

  @override
  String get attendanceErrorUnknownMessage =>
      'An unexpected error occurred while loading attendance.';

  @override
  String get absenceReasonSickness => 'Sickness';

  @override
  String get absenceReasonFamilyEmergency => 'Family reason';

  @override
  String get absenceReasonPersonal => 'Personal';

  @override
  String get absenceReasonUnknown => 'Not justified';

  @override
  String get absenceReasonVacation => 'Vacation';

  @override
  String get absenceReasonUnderGraduateLeave => 'Study leave';

  @override
  String get absenceReasonMarriageLeave => 'Marriage leave';

  @override
  String get absenceReasonParentalLeave => 'Parental leave';

  @override
  String get absenceReasonWorkLeave => 'Work leave';

  @override
  String get absenceReasonUnjustified => 'Unjustified absence';

  @override
  String get absenceReasonOther => 'Other';

  @override
  String get absenceReasonUnsupported => 'Unrecognised reason';

  @override
  String get bootstrapContextUnavailableTitle =>
      'Enrollment context unavailable';

  @override
  String get bootstrapContextUnavailableMessage =>
      'Bootstrap data (academic year / school) is missing. Please sign out and sign in again to reload the configuration.';

  @override
  String get signOutAction => 'Sign out';

  @override
  String get disciplinaryDetailBackLabel => 'Back to disciplines';

  @override
  String get disciplinaryFollowUpTitle => 'Disciplinary follow-up';

  @override
  String get disciplinaryHeroTitle => 'Disciplinary case file detail';

  @override
  String get disciplinaryHeroChipCases => 'Disciplinary cases';

  @override
  String get disciplinaryDetailContextErrorTitle =>
      'Detail context unavailable';

  @override
  String get disciplinaryDetailContextErrorMessage =>
      'Required context for this detail view is missing. Go back to the list and open the detail again.';

  @override
  String get disciplinaryTabCasesLabel => 'Disciplinary cases';

  @override
  String get disciplinaryTabAttendanceHistoryLabel => 'Attendance history';

  @override
  String get presenceStatusPresent => 'Present';

  @override
  String get presenceStatusJustified => 'Justified absence';

  @override
  String get presenceStatusUnjustified => 'Unjustified absence';

  @override
  String get presenceSummaryTitle => 'Attendance summary';

  @override
  String presenceSummaryA11yLabel(int rate) {
    return 'Attendance summary, rate $rate%';
  }

  @override
  String get presenceKpiRate => 'Attendance rate';

  @override
  String presenceRateValue(int rate) {
    return '$rate%';
  }

  @override
  String presenceSchoolDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count school days',
      one: '1 school day',
      zero: '0 school days',
    );
    return '$_temp0';
  }

  @override
  String get presenceDistributionA11yLabel => 'Distribution of days by status';

  @override
  String presencePresentOutOfTotal(int present, int total) {
    return '$present days present out of $total';
  }

  @override
  String get presenceAbsenceListTitle => 'Absences detail';

  @override
  String presenceAbsenceDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get presencePerfectTitle => 'Perfect attendance';

  @override
  String get presencePerfectMessage => 'No absence on this period.';

  @override
  String get presenceLoadingA11yLabel => 'Loading attendance summary…';

  @override
  String get presencePeriodWeek => 'Week';

  @override
  String get presencePeriodMonth => 'Month';

  @override
  String get presencePeriodYear => 'Year';

  @override
  String get presencePeriodFilterA11yLabel => 'Attendance period';

  @override
  String get presenceEmptyTitle => 'No school days';

  @override
  String get presenceEmptyMessage =>
      'No school days on this period. Pick another period to view attendance.';

  @override
  String presenceRangeYear(String name) {
    return 'School year $name';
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

    return 'Week of $dateString';
  }

  @override
  String get presenceOfflineSyncPendingTitle => 'Sync in progress';

  @override
  String get presenceOfflineSyncPendingMessage =>
      'Local attendance data isn\'t complete enough yet to compute a reliable statistic. Try again in a moment.';

  @override
  String get disciplinaryUnknownValue => '-';

  @override
  String get disciplinaryCaseCreateAction => 'New case';

  @override
  String get disciplinaryCaseCreateCtaSubtitle =>
      'Document a new disciplinary incident for this student.';

  @override
  String disciplinaryCasesSummary(int total, int open) {
    return '$total recorded cases - $open open';
  }

  @override
  String get disciplinaryCasesTableTitleColumn => 'Title';

  @override
  String get disciplinaryCasesTableStatusColumn => 'Status';

  @override
  String get disciplinaryCasesTableActionColumn => 'Actions';

  @override
  String get disciplinaryCasesDateUnavailable => 'Date unavailable';

  @override
  String get disciplinaryCaseViewLabel => 'View case';

  @override
  String get disciplinaryCasesLoadingMessage => 'Loading disciplinary cases...';

  @override
  String get disciplinaryCasesEmptyMessage =>
      'No disciplinary cases for this student.';

  @override
  String get disciplinaryCaseViewDialogTitle => 'Disciplinary case detail';

  @override
  String get disciplinaryCaseViewDialogSectionTitle => 'Case information';

  @override
  String get disciplinaryCaseViewDialogTitleField => 'Title';

  @override
  String get disciplinaryCaseViewDialogStatusField => 'Status';

  @override
  String get disciplinaryCaseViewDialogContentField => 'Content';

  @override
  String get disciplinaryCaseViewDialogLoadingMessage =>
      'Loading case detail...';

  @override
  String get disciplinaryCaseViewDialogErrorMessage =>
      'Unable to load case detail';

  @override
  String get disciplinaryCaseCreateDialogTitle => 'Create disciplinary case';

  @override
  String get disciplinaryCaseCreateDialogTitleField => 'Case title';

  @override
  String get disciplinaryCaseCreateDialogTitleHint =>
      'Give a brief case description';

  @override
  String get disciplinaryCaseCreateDialogContentField => 'Content';

  @override
  String get disciplinaryCaseCreateDialogContentHint =>
      'Disciplinary case details';

  @override
  String get disciplinaryCaseCreateDialogCaseDateField => 'Case date';

  @override
  String get disciplinaryCaseCreateDialogCaseDateHint => 'Select date';

  @override
  String get disciplinaryCaseCreateDialogSubmitAction => 'Create case';

  @override
  String get disciplinaryCaseCreateDialogCreatingMessage => 'Creating...';

  @override
  String get disciplinaryCaseCreateDialogSuccessMessage =>
      'Disciplinary case created successfully.';

  @override
  String get disciplinaryCaseCreateDialogRequiredFieldError =>
      'This field is required.';

  @override
  String get disciplinaryCasesNetworkError =>
      'Check your internet connection and try again.';

  @override
  String get disciplinaryCasesNotFound => 'No disciplinary cases found.';

  @override
  String get disciplinaryCasesValidationError => 'Requested data is invalid.';

  @override
  String get disciplinaryCasesUnauthorizedError =>
      'You are not authorized to access these cases.';

  @override
  String get disciplinaryCasesInvalidCredentialsError =>
      'Your credentials do not allow access to cases.';

  @override
  String get disciplinaryCasesServerError =>
      'Server is unavailable. Please try again later.';

  @override
  String get disciplinaryCasesStorageError => 'A local storage error occurred.';

  @override
  String get disciplinaryCasesAuthError =>
      'An authentication error prevents loading cases.';

  @override
  String get disciplinaryCasesUnknownError => 'An unexpected error occurred.';

  @override
  String get disciplinaryCaseStatusOpen => 'Open';

  @override
  String get disciplinaryCaseStatusInProgress => 'In progress';

  @override
  String get disciplinaryCaseStatusClosed => 'Closed';

  @override
  String get disciplinaryCaseStatusUnknown => 'Unknown';

  @override
  String get disciplinarySeverityMinor => 'Minor';

  @override
  String get disciplinarySeverityMajor => 'Major';

  @override
  String get disciplinarySeveritySerious => 'Serious';

  @override
  String get disciplinarySeverityUnknown => 'Unspecified';

  @override
  String get disciplinaryCategoryDisruptiveBehavior => 'Disruptive behavior';

  @override
  String get disciplinaryCategoryLateness => 'Lateness';

  @override
  String get disciplinaryCategoryRepeatedLateness => 'Repeated lateness';

  @override
  String get disciplinaryCategoryUnjustifiedAbsence => 'Unjustified absence';

  @override
  String get disciplinaryCategoryInsolence => 'Insolence';

  @override
  String get disciplinaryCategoryCheating => 'Cheating';

  @override
  String get disciplinaryCategoryFighting => 'Fighting';

  @override
  String get disciplinaryCategoryDressCodeViolation => 'Dress code violation';

  @override
  String get disciplinaryCategoryTalkingInClass => 'Talking in class';

  @override
  String get disciplinaryCategoryUnknown => 'Other';

  @override
  String get disciplinarySanctionOralWarning => 'Oral warning';

  @override
  String get disciplinarySanctionWrittenWarning => 'Written warning';

  @override
  String get disciplinarySanctionDetention => 'Detention';

  @override
  String get disciplinarySanctionParentsSummoned => 'Parents summoned';

  @override
  String get disciplinarySanctionTemporaryExclusion => 'Temporary exclusion';

  @override
  String get disciplinarySanctionDisciplinaryCouncil => 'Disciplinary council';

  @override
  String get disciplinarySanctionPermanentExclusion => 'Permanent exclusion';

  @override
  String get disciplinarySanctionUnknown => 'No sanction';

  @override
  String disciplinaryCaseSeverityChip(String severity) {
    return 'Severity $severity';
  }

  @override
  String get disciplinaryAdvanceTakeCharge => 'Take charge';

  @override
  String get disciplinaryAdvanceClose => 'Close';

  @override
  String get disciplinaryStatusOfflinePending => 'In progress';

  @override
  String get disciplinaryStatusOfflineResolved => 'Resolved';

  @override
  String get disciplinaryStatusOfflineDismissed => 'Dismissed';

  @override
  String get disciplinaryAdvanceResolve => 'Resolve';

  @override
  String get disciplinaryAdvanceDismiss => 'Dismiss';

  @override
  String get disciplinaryCaseResolvedLabel => 'Case resolved';

  @override
  String get disciplinaryCaseDismissedLabel => 'Dismissed';

  @override
  String get disciplinaryCaseClosedLabel => 'Case closed';

  @override
  String disciplinaryCommentsCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
      zero: '0 comments',
    );
    return '$_temp0';
  }

  @override
  String get disciplinaryCommentsDialogTitle => 'Comments';

  @override
  String get disciplinaryCommentsEmpty => 'No comments yet.';

  @override
  String get disciplinaryCommentAddHint => 'Add a comment…';

  @override
  String get disciplinaryCommentAddAction => 'Add';

  @override
  String get disciplinaryCommentsCloseAction => 'Close';

  @override
  String get disciplinaryFreshnessSynced => 'Up to date';

  @override
  String get disciplinaryFreshnessLocal => 'This device only';

  @override
  String disciplinaryCasesCountPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cases',
      one: '1 case',
      zero: '0 case',
    );
    return '$_temp0';
  }

  @override
  String disciplinaryCasesOpenPill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open',
      one: '1 open',
      zero: '0 open',
    );
    return '$_temp0';
  }

  @override
  String disciplinaryCasesGravePill(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serious',
      one: '1 serious',
      zero: '0 serious',
    );
    return '$_temp0';
  }

  @override
  String get disciplinaryCasesEmptyTitle => 'No discipline case';

  @override
  String get disciplinaryCasesEmptyDescription =>
      'No incident recorded for this student. All good.';

  @override
  String get disciplinaryFieldCategory => 'Category';

  @override
  String get disciplinaryFieldSeverity => 'Severity';

  @override
  String get disciplinaryFieldSanction => 'Sanction';

  @override
  String get disciplinaryStatusAtCreationLabel => 'Status at creation';

  @override
  String get disciplinaryStatusAtCreationHint =>
      'The case will be created as Open. You will then advance it from the record.';

  @override
  String get disciplinaryErrorNetworkTitle => 'No connection';

  @override
  String get disciplinaryErrorUnauthorizedTitle => 'Session expired';

  @override
  String get disciplinaryErrorForbiddenTitle => 'Access denied';

  @override
  String get disciplinaryErrorServerTitle => 'Server error';

  @override
  String get disciplinaryErrorUnknownTitle => 'Unable to load';

  @override
  String get disciplinaryErrorRetry => 'Retry';

  @override
  String get disciplinaryErrorReconnect => 'Sign in again';

  @override
  String get disciplinaryErrorContactAdmin => 'Contact the administrator';

  @override
  String get enrollmentStatusPreRegistered => 'Pre-registered';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusPartial => 'Partial';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusPresent => 'Present';

  @override
  String get statusAbsentJustified => 'Justified';

  @override
  String get statusAbsentUnjustified => 'Absent';

  @override
  String get statusSynced => 'Up to date';

  @override
  String get statusPartiallySynced => 'Partly up to date';

  @override
  String get statusSyncing => 'Syncing…';

  @override
  String get statusOffline => 'Offline';

  @override
  String get statusPendingUpload => 'Pending upload';

  @override
  String get statusSyncConflict => 'Conflict';

  @override
  String get statusAuthRequired => 'Sign-in required';

  @override
  String get syncLastSyncJustNow => 'Just now';

  @override
  String syncLastSyncMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
      zero: '0 min ago',
    );
    return '$_temp0';
  }

  @override
  String syncLastSyncHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
      one: '1 h ago',
      zero: '0 h ago',
    );
    return '$_temp0';
  }

  @override
  String syncLastSyncDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
      zero: '0 days ago',
    );
    return '$_temp0';
  }

  @override
  String get syncRowSynced => 'Synced with the server';

  @override
  String get syncRowPending => 'Waiting to be synced';

  @override
  String get syncRowError =>
      'Rejected by the server — will not retry on its own';

  @override
  String get syncErrorsTitle => 'Failed writes';

  @override
  String get syncErrorsSubtitle =>
      'These records were rejected by the server. They will not be sent again on their own.';

  @override
  String get syncErrorsRetry => 'Retry';

  @override
  String get syncErrorsRetryAll => 'Retry all';

  @override
  String get syncErrorsEmptyLabel => 'No failed writes';

  @override
  String get syncErrorsEmptyDescription =>
      'Everything entered has been sent or is waiting its turn.';

  @override
  String get syncErrorsLoadFailedTitle => 'List unavailable';

  @override
  String get syncErrorsLoadFailedMessage =>
      'Could not read the local send queue.';

  @override
  String get syncErrorsNotReplayable =>
      'This attendance record cannot be resent as is: the absence list may have changed since. Reopen the day and validate it again.';

  @override
  String get syncErrorsClose => 'Close';

  @override
  String syncErrorsQueuedAt(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return '$dateString at $timeString';
  }

  @override
  String get syncHeldAwaitingPermission =>
      'A permission was withdrawn from this account: the write is kept and will be sent once it is restored.';

  @override
  String get syncAggregateEnrollment => 'Enrollment';

  @override
  String get syncAggregatePayment => 'Payment';

  @override
  String get syncAggregateBoutiqueSale => 'Shop sale';

  @override
  String get syncAggregateBoutiqueDelivery => 'Item handover';

  @override
  String get syncAggregateBoutiqueStock => 'Stock movement';

  @override
  String get syncAggregateSaleReceipt => 'Sale receipt';

  @override
  String get syncAggregatePaymentReceipt => 'Payment receipt';

  @override
  String get syncAggregateAttendance => 'Attendance';

  @override
  String get syncAggregateDisciplinaryCase => 'Disciplinary case';

  @override
  String get syncAggregateNotesBatch => 'Grade batch';

  @override
  String get syncAggregateEvaluation => 'Assessment';

  @override
  String get syncAggregateClassroomTransfer => 'Class transfer';

  @override
  String get offlineQueuedGeneric => 'Saved — pending synchronization';

  @override
  String get offlinePaymentQueued => 'Payment saved — pending synchronization';

  @override
  String get offlineEnrollmentQueued =>
      'Enrollment saved — pending synchronization';

  @override
  String get offlineDisciplinaryCaseQueued =>
      'Disciplinary case saved — pending synchronization';

  @override
  String get offlineDisciplinaryCaseUpdatedQueued =>
      'Case updated — pending synchronization';

  @override
  String get offlineWriteError => 'Local save failed';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get componentGalleryTitle => 'Component gallery';

  @override
  String get enrollmentStatsDashboardTitle => 'Enrollment Dashboard';

  @override
  String get enrollmentStatsPeriodYear => 'Year';

  @override
  String get enrollmentStatsPeriodMonth => 'Month';

  @override
  String get enrollmentStatsPeriodWeek => 'Week';

  @override
  String get enrollmentStatsKpiTotal => 'Total';

  @override
  String get enrollmentStatsKpiFirst => 'First enrollments';

  @override
  String get enrollmentStatsKpiRe => 'Re-enrollments';

  @override
  String get enrollmentStatsKpiPre => 'Pre-enrollments';

  @override
  String get enrollmentStatsKpiInProgress => 'In progress';

  @override
  String get enrollmentStatsSectionEvolution => 'Evolution';

  @override
  String get enrollmentStatsSectionCycle => 'By cycle';

  @override
  String get enrollmentStatsSectionGender => 'By gender';

  @override
  String get enrollmentStatsSectionEvolutionEnrollments =>
      'Enrollment evolution';

  @override
  String get enrollmentStatsSectionLevelDistribution =>
      'Enrollment distribution by class';

  @override
  String get enrollmentStatsSectionGenderEvolution => 'Evolution by gender';

  @override
  String get enrollmentStatsGenderMale => 'Boys';

  @override
  String get enrollmentStatsGenderFemale => 'Girls';

  @override
  String get enrollmentStatsGenderOther => 'Other';

  @override
  String get enrollmentStatsNoData => 'No data available for this period';

  @override
  String get enrollmentStatsLoadingError => 'Unable to load statistics';

  @override
  String get enrollmentStatsRetry => 'Retry';

  @override
  String get enrollmentStatsStudents => 'students';

  @override
  String enrollmentStatsPercent(int percent) {
    return '$percent %';
  }

  @override
  String get enrollmentStatsPeriodWeekCurrent => 'This week';

  @override
  String get enrollmentStatsPeriodMonthCurrent => 'This month';

  @override
  String get enrollmentStatsPeriodYearCurrent => 'This year';

  @override
  String get enrollmentStatsSchoolYearUnavailable => 'School year unavailable';

  @override
  String enrollmentStatsHeaderA11yLabel(String schoolYear) {
    return 'Enrollment dashboard, school year $schoolYear';
  }

  @override
  String enrollmentStatsPeriodFilterA11yLabel(String selectedPeriod) {
    return 'Enrollment statistics time filter, active period: $selectedPeriod';
  }

  @override
  String enrollmentStatsContextSchoolYear(String schoolYear) {
    return 'Overview - School year $schoolYear';
  }

  @override
  String get classesStatsDashboardTitle => 'Classes Overview - School year';

  @override
  String get classesStatsSchoolYearUnavailable => 'School year unavailable';

  @override
  String classesStatsHeaderA11yLabel(String schoolYear) {
    return 'Classes dashboard, school year $schoolYear';
  }

  @override
  String get classesStatsKpiTotalStudents => 'TOTAL STUDENTS';

  @override
  String get classesStatsKpiActiveGirls => 'TOTAL GIRLS';

  @override
  String get classesStatsKpiActiveBoys => 'BOYS';

  @override
  String get classesStatsKpiInactiveStudents => 'TOTAL INACTIVE STUDENTS';

  @override
  String get classesStatsSectionCycleDistribution =>
      'Active students distribution by cycle';

  @override
  String classesStatsSectionLevelDistribution(String cycleCode) {
    return 'Levels distribution - $cycleCode';
  }

  @override
  String get classesStatsSectionClassroomDetail => 'Classrooms detail';

  @override
  String get classesStatsDetailColumnClassroom => 'Classroom';

  @override
  String get classesStatsDetailColumnCycle => 'Cycle';

  @override
  String get classesStatsDetailColumnLevel => 'Level';

  @override
  String get classesStatsDetailColumnTotal => 'Total';

  @override
  String get classesStatsDetailColumnGirls => 'Girls';

  @override
  String get classesStatsDetailColumnBoys => 'Boys';

  @override
  String get classesStatsNoData => 'No data available for this period';

  @override
  String get classesStatsKpiBandA11yLabel =>
      'Classes key performance indicators band';

  @override
  String get classesStatsCycleChartA11yLabel =>
      'Chart of active students distribution by cycle';

  @override
  String classesStatsLevelChartA11yLabel(String cycleCode) {
    return 'Chart of active students distribution by level for cycle $cycleCode';
  }

  @override
  String get classesStatsDetailA11yLabel =>
      'Detailed classrooms table with gender breakdown';

  @override
  String get classesStatsLoadingA11yLabel => 'Loading classes statistics';

  @override
  String get classesStatsErrorTitle => 'Loading error';

  @override
  String get classesStatsRetry => 'Retry';

  @override
  String get classesStatsRetryHint => 'Retry loading classes statistics';

  @override
  String classesStatsErrorA11yLabel(String message) {
    return 'Classes statistics loading error: $message';
  }

  @override
  String get classesStatsNetworkError =>
      'Unable to load classes statistics. Check your internet connection.';

  @override
  String get classesStatsNotFoundError => 'No classes statistics available.';

  @override
  String get classesStatsValidationError =>
      'The requested parameters are invalid.';

  @override
  String get classesStatsUnauthorizedError =>
      'You are not authorized to view these statistics.';

  @override
  String get classesStatsInvalidCredentialsError =>
      'Invalid session, please sign in again.';

  @override
  String get classesStatsServerError => 'The server is currently unavailable.';

  @override
  String get classesStatsStorageError =>
      'A local error prevents displaying statistics.';

  @override
  String get classesStatsAuthError =>
      'An authentication error prevents loading statistics.';

  @override
  String get classesStatsUnknownError =>
      'An unexpected error occurred while loading statistics.';

  @override
  String get financeStatsRetry => 'Retry';

  @override
  String get financeStatsNetworkError =>
      'Unable to load finance statistics. Check your internet connection.';

  @override
  String get financeStatsNotFoundError => 'No finance statistics available.';

  @override
  String get financeStatsValidationError =>
      'The requested parameters are invalid.';

  @override
  String get financeStatsUnauthorizedError =>
      'You are not authorized to view these statistics.';

  @override
  String get financeStatsInvalidCredentialsError =>
      'Invalid session, please sign in again.';

  @override
  String get financeStatsServerError => 'The server is currently unavailable.';

  @override
  String get financeStatsStorageError =>
      'A local error prevents displaying statistics.';

  @override
  String get financeStatsAuthError =>
      'An authentication error prevents loading statistics.';

  @override
  String get financeStatsUnknownError =>
      'An unexpected error occurred while loading statistics.';

  @override
  String get financeStatsErrorNetworkTitle => 'No connection';

  @override
  String get financeStatsErrorUnauthorizedTitle => 'Session expired';

  @override
  String get financeStatsErrorForbiddenTitle => 'Access denied';

  @override
  String get financeStatsErrorServerTitle => 'Could not load';

  @override
  String get financeStatsErrorReconnect => 'Sign in again';

  @override
  String financeStatsErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get financeDashboardTabsA11yLabel => 'Finance dashboard tabs';

  @override
  String get financeDashboardTabRecoveryLabel => 'Recovery';

  @override
  String get financeDashboardTabRecoveryDescription =>
      'What is still to be collected this year';

  @override
  String get financeDashboardTabTillLabel => 'Till';

  @override
  String get financeDashboardTabTillDescription => 'What went into the drawer';

  @override
  String financeTillRateValue(String base, String value, String quote) {
    return '1 $base = $value $quote';
  }

  @override
  String get financeTillRateNone => 'No rate configured';

  @override
  String financeTillRateA11yLabel(String rate) {
    return 'Today\'s rate: $rate';
  }

  @override
  String get financeTillRateNoneA11yLabel =>
      'Today\'s rate: no rate configured';

  @override
  String get enrollmentResults => 'Results';

  @override
  String get sort => 'Sort';

  @override
  String get switchToTableView => 'Switch to table view';

  @override
  String get switchToGridView => 'Switch to grid view';

  @override
  String get enrollmentViewTable => 'Table';

  @override
  String get enrollmentViewGrid => 'Grid';

  @override
  String get enrollmentResultsA11yLabel => 'Enrollment results';

  @override
  String get dataTableSortAscending => 'Ascending sort';

  @override
  String get dataTableSortDescending => 'Descending sort';

  @override
  String get dataTableSortNone => 'No sort';

  @override
  String openDetailsForStudent(String studentName) {
    return 'Open student file for $studentName';
  }

  @override
  String removeFilterNamed(String filter) {
    return 'Remove filter $filter';
  }

  @override
  String get attendanceOverviewEyebrow => 'Discipline · Attendance';

  @override
  String get attendanceOverviewTitle => 'Dashboard';

  @override
  String get attendanceOverviewContextSchoolYear => 'School year';

  @override
  String get attendanceOverviewContextWindow => 'Window';

  @override
  String get attendanceOverviewContextGeneratedAt => 'Generated on';

  @override
  String get attendanceOverviewContextA11yLabel =>
      'Attendance statistics context';

  @override
  String get attendanceOverviewKpiPresence => 'Attendance rate';

  @override
  String get attendanceOverviewKpiJustified => 'Justified absences';

  @override
  String get attendanceOverviewKpiUnjustified => 'Unjustified absences';

  @override
  String get attendanceOverviewKpiRecordedDays => 'Recorded days';

  @override
  String attendanceOverviewRateValue(String rate) {
    return '$rate%';
  }

  @override
  String attendanceOverviewStudentDays(String count) {
    return '$count student-days';
  }

  @override
  String get attendanceOverviewKpiBandA11yLabel => 'Key attendance indicators';

  @override
  String get attendanceOverviewSplitTitle => 'Attendance / absence breakdown';

  @override
  String get attendanceOverviewSplitSumHint => 'sum = 100%';

  @override
  String get attendanceOverviewSplitPresence => 'Present';

  @override
  String get attendanceOverviewSplitJustified => 'Justified absences';

  @override
  String get attendanceOverviewSplitUnjustified => 'Unjustified absences';

  @override
  String attendanceOverviewSplitA11yLabel(
    String presence,
    String justified,
    String unjustified,
  ) {
    return 'Present $presence%, justified $justified%, unjustified $unjustified%';
  }

  @override
  String get attendanceOverviewEvolutionTitle => 'Attendance rate trend';

  @override
  String get attendanceOverviewEvolutionHintMonth => 'by month';

  @override
  String get attendanceOverviewEvolutionHintWeek => 'by week';

  @override
  String get attendanceOverviewEvolutionHintDay => 'by day';

  @override
  String attendanceOverviewEvolutionTarget(String rate) {
    return 'Target $rate%';
  }

  @override
  String get attendanceOverviewReasonsTitle => 'Absence reasons';

  @override
  String get attendanceOverviewReasonsHint => 'school';

  @override
  String get attendanceOverviewReasonsCenterLabel => 'absences';

  @override
  String get attendanceOverviewReasonUnjustified => 'Unjustified';

  @override
  String get attendanceOverviewReasonUnjustifiedNote => 'UNKNOWN/null';

  @override
  String get attendanceOverviewWeekdayTitle => 'Absences by day';

  @override
  String get attendanceOverviewWeekdayHint => 'Mon → Fri';

  @override
  String get attendanceWeekdayMon => 'Mon';

  @override
  String get attendanceWeekdayTue => 'Tue';

  @override
  String get attendanceWeekdayWed => 'Wed';

  @override
  String get attendanceWeekdayThu => 'Thu';

  @override
  String get attendanceWeekdayFri => 'Fri';

  @override
  String get attendanceOverviewTopAbsentTitle => 'Most absent classes';

  @override
  String get attendanceOverviewTopAbsentHint => 'top 5';

  @override
  String get attendanceOverviewByClassTitle => 'Attendance by class';

  @override
  String get attendanceOverviewColClass => 'Class';

  @override
  String get attendanceOverviewColLevel => 'Level';

  @override
  String get attendanceOverviewColPresence => 'Attendance';

  @override
  String get attendanceOverviewColJustified => 'Justified';

  @override
  String get attendanceOverviewColUnjustified => 'Unjustified';

  @override
  String get attendanceOverviewColDistribution => 'Breakdown';

  @override
  String get attendanceOverviewEmptyTitle => 'No attendance data';

  @override
  String get attendanceOverviewEmptyDescription =>
      'No attendance has been recorded for this window. Statistics will appear as soon as the first attendance is taken.';

  @override
  String get attendanceOverviewEmptyAction => 'Take attendance';

  @override
  String get attendanceOverviewLoadingA11yLabel =>
      'Loading the attendance dashboard';

  @override
  String get dossierTabsA11yLabel => 'Student folder tabs';

  @override
  String get dossierTabDisciplineLabel => 'Discipline';

  @override
  String get dossierTabDisciplineDescription => 'Cases, sanctions & follow-up';

  @override
  String get dossierTabPresenceLabel => 'Attendance';

  @override
  String get dossierTabPresenceDescription => 'Absences & lateness';

  @override
  String dossierOpenCasesChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open cases',
      one: '1 open case',
      zero: '0 open case',
    );
    return '$_temp0';
  }

  @override
  String get dossierNoOpenCases => 'No open case';

  @override
  String get genderOther => 'Other';

  @override
  String get scheduleErrorNoTeacher => 'No teacher is linked to your account.';

  @override
  String get scheduleErrorConflict =>
      'This time slot is already taken (teacher or class).';

  @override
  String get scheduleErrorGeneric =>
      'An error occurred while loading the timetable.';

  @override
  String get scheduleEmpty => 'No session scheduled.';

  @override
  String get scheduleEyebrow => 'Courses';

  @override
  String get scheduleTitle => 'My timetable';

  @override
  String get scheduleViewWeek => 'Week';

  @override
  String get scheduleViewDay => 'Day';

  @override
  String get scheduleViewToggleSemantics => 'Switch between Week and Day view';

  @override
  String get scheduleWeekTitle => 'Typical week';

  @override
  String scheduleLoadSummary(int count, double hours) {
    final intl.NumberFormat hoursNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '$count session',
      zero: '$count sessions',
    );
    return '$_temp0 · $hoursString h of class';
  }

  @override
  String get scheduleToday => 'today';

  @override
  String get scheduleTodaySemantics => 'Today';

  @override
  String get scheduleBreak => 'Break';

  @override
  String get scheduleLoadingSemantics => 'Loading the timetable';

  @override
  String get scheduleEmptyDescription =>
      'No slot is scheduled for you this week. The timetable is managed by the academic office.';

  @override
  String get scheduleEmptyDayTitle => 'No class this day';

  @override
  String scheduleEmptyDayDescription(String day) {
    return 'No session is scheduled on $day.';
  }

  @override
  String get scheduleWeekdayLongMon => 'Monday';

  @override
  String get scheduleWeekdayLongTue => 'Tuesday';

  @override
  String get scheduleWeekdayLongWed => 'Wednesday';

  @override
  String get scheduleWeekdayLongThu => 'Thursday';

  @override
  String get scheduleWeekdayLongFri => 'Friday';

  @override
  String get scheduleWeekdayLongSat => 'Saturday';

  @override
  String get scheduleWeekdayShortMon => 'Mon';

  @override
  String get scheduleWeekdayShortTue => 'Tue';

  @override
  String get scheduleWeekdayShortWed => 'Wed';

  @override
  String get scheduleWeekdayShortThu => 'Thu';

  @override
  String get scheduleWeekdayShortFri => 'Fri';

  @override
  String get scheduleWeekdayShortSat => 'Sat';

  @override
  String get scheduleErrorNetworkTitle => 'Connection lost';

  @override
  String get scheduleErrorNetworkMessage =>
      'We couldn\'t reach the server. Check your connection and try again.';

  @override
  String get scheduleErrorUnauthorizedTitle => 'Session expired';

  @override
  String get scheduleErrorUnauthorizedMessage =>
      'Your session has expired. Reconnect to view the timetable.';

  @override
  String get scheduleErrorForbiddenTitle => 'Access denied';

  @override
  String get scheduleErrorForbiddenMessage =>
      'You don\'t have permission to view this timetable. Contact your administrator.';

  @override
  String get scheduleErrorServerTitle => 'Server error';

  @override
  String get scheduleErrorServerMessage =>
      'Something went wrong on the server. Try again in a moment.';

  @override
  String get scheduleErrorUnknownTitle => 'Something went wrong';

  @override
  String get scheduleErrorUnknownMessage =>
      'The timetable can\'t be loaded right now. Try again.';

  @override
  String get scheduleErrorRetry => 'Retry';

  @override
  String get scheduleErrorReconnect => 'Reconnect';

  @override
  String get scheduleErrorContactAdmin => 'Contact administrator';

  @override
  String scheduleErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get menuResultats => 'Results';

  @override
  String get subMenuResultatsClasse => 'Results by class';

  @override
  String get resultatsFieldClassroom => 'Class';

  @override
  String get resultatsErrorRetry => 'Try again';

  @override
  String get resultatsErrorReconnect => 'Sign in again';

  @override
  String get resultatsErrorContactAdmin => 'Contact the administrator';

  @override
  String resultatsErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get resultatsErrorNetworkTitle => 'Connection lost';

  @override
  String get resultatsErrorNetworkMessage =>
      'Check your internet connection and try again.';

  @override
  String get resultatsErrorUnauthorizedTitle => 'Session expired';

  @override
  String get resultatsErrorUnauthorizedMessage =>
      'Your session has expired. Sign in again to continue.';

  @override
  String get resultatsErrorForbiddenTitle => 'Access denied';

  @override
  String get resultatsErrorForbiddenMessage =>
      'You don\'t have the required permissions to view these results.';

  @override
  String get resultatsErrorServerTitle => 'Server error';

  @override
  String get resultatsErrorServerMessage =>
      'Something went wrong on our side. Please try again shortly.';

  @override
  String get resultatsErrorUnknownTitle => 'Something went wrong';

  @override
  String get resultatsErrorUnknownMessage =>
      'An unexpected problem occurred. Please try again.';

  @override
  String get syncErrorsOtherAccountTitle => 'Waiting for another account';

  @override
  String syncErrorsOtherAccountNamed(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count writes waiting for $name',
      one: '$count write waiting for $name',
    );
    return '$_temp0';
  }

  @override
  String syncErrorsOtherAccountAnonymous(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count writes waiting for another account',
      one: '$count write waiting for another account',
    );
    return '$_temp0';
  }

  @override
  String syncErrorsOtherAccountOldest(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'oldest from $dateString';
  }

  @override
  String get syncErrorsOtherAccountHint =>
      'They will be sent when that account signs back in on this tablet.';

  @override
  String syncErrorsForeignEntry(String name) {
    return 'Written by $name — it has to be retried from their own session.';
  }

  @override
  String get syncErrorsForeignEntryAnonymous =>
      'Written by another account — it has to be retried from that session.';

  @override
  String get syncSheetStatusTitle => 'Sync status';

  @override
  String get syncSheetStatusSubtitle =>
      'What this tablet has not received, and the writes the server refused — those will not go back on their own.';

  @override
  String get syncIncompleteReadTitle => 'Some data is not coming down';

  @override
  String get syncIncompleteReadDescription =>
      'The last update did not bring everything back. Some screens may therefore look empty without really being so. Nothing you have entered is lost. If this persists, your administrator can check your account\'s access rights.';

  @override
  String get syncIncompleteReadRetriableDescription =>
      'The last update stopped before bringing everything back. Some screens may therefore look empty without really being so. Nothing you have entered is lost.';

  @override
  String get syncIncompleteReadRetry => 'Try again';

  @override
  String get syncReadDiagnosticsTitle => 'Failing flows';

  @override
  String get syncReadDiagnosticsHint =>
      'Visible to super administrators only. Pass these lines on to support.';

  @override
  String get syncReadDiagnosticFailed => 'Failed';

  @override
  String get syncReadDiagnosticBlocked => 'Blocked by a failing flow';

  @override
  String get syncReadDiagnosticForbidden => 'Missing right';

  @override
  String get syncReadDiagnosticNotPulled =>
      'Announced by the server, not pulled by this version';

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
    return '$resource — $cause: $detail';
  }

  @override
  String get syncErrorsHeldTitle => 'Waiting';

  @override
  String get syncErrorsHeldSubtitle =>
      'These writes are kept and will be sent as soon as their condition clears.';

  @override
  String get documentViewerPrintLabel => 'Print';

  @override
  String get documentViewerShareLabel => 'Share';

  @override
  String get documentViewerDownloadLabel => 'Download';

  @override
  String get documentViewerCloseLabel => 'Close';

  @override
  String get documentViewerActionFailed =>
      'This action could not be completed on this device.';

  @override
  String get documentViewerRenderFailedTitle => 'Preview unavailable';

  @override
  String get documentViewerRenderFailedMessage =>
      'The document is here, but this device could not display its pages. You can still print or share it.';

  @override
  String get recouvrementRelanceListTitle => 'Reminder list';

  @override
  String get editiqueViewerReceiptTitle => 'Payment receipt';

  @override
  String get editiqueViewerLoadingTitle => 'Preparing the document…';

  @override
  String get editiqueViewerLoadingMessage =>
      'The server is producing the document. This may take a few seconds.';

  @override
  String get editiqueViewerActionFailed =>
      'This action could not be completed on this device.';

  @override
  String editiqueViewerDocumentNumberLabel(String number) {
    return 'Document no. $number';
  }

  @override
  String get editiqueErrorNetworkTitle => 'No connection';

  @override
  String get editiqueErrorNetworkMessage =>
      'The document is produced by the server. Reconnect and try again — nothing was issued.';

  @override
  String get editiqueErrorUncertainTitle => 'Undetermined outcome';

  @override
  String get editiqueErrorUncertainMessage =>
      'The server did not answer in time. The document may have been issued: check before generating a new one.';

  @override
  String get editiqueErrorSessionExpiredTitle => 'Session expired';

  @override
  String get editiqueErrorSessionExpiredMessage =>
      'Sign in again to resume issuing the document.';

  @override
  String get editiqueErrorForbiddenTitle => 'Access denied';

  @override
  String get editiqueErrorForbiddenMessage =>
      'You do not have the rights required to issue this document.';

  @override
  String get editiqueErrorNotFoundTitle => 'Document unavailable';

  @override
  String get editiqueErrorNotFoundMessage =>
      'The server cannot find the elements required for this document.';

  @override
  String get editiqueErrorInvalidTitle => 'Cannot be issued';

  @override
  String get editiqueErrorInvalidMessage =>
      'The server rejected the request. Check the file before trying again.';

  @override
  String get editiqueErrorServerTitle => 'Server error';

  @override
  String get editiqueErrorServerMessage =>
      'The document could not be produced. Try again shortly.';

  @override
  String get editiqueErrorRetryLabel => 'Try again';

  @override
  String get editiqueErrorReconnectLabel => 'Sign in again';

  @override
  String get editiqueViewerStatementTitle => 'Account statement';

  @override
  String get editiqueViewerAttestationTitle => 'Enrolment certificate';

  @override
  String get editiqueViewerNotePerceptionTitle => 'Fee notice';

  @override
  String get editiqueViewerClearanceTitle => 'Financial clearance';

  @override
  String editiqueErrorServerDetailLabel(String detail) {
    return 'Reason returned by the server: $detail';
  }

  @override
  String get facturationDetailStatementLabel => 'Account statement';

  @override
  String get facturationDetailStatementNoChargesHint =>
      'No fee for the year: the statement cannot be produced.';

  @override
  String get facturationDetailStatementPendingSyncHint =>
      'Student not synced yet: the statement will be available after the next sync.';

  @override
  String get facturationDetailStatementOfflineHint =>
      'Offline: the statement is produced by the server.';

  @override
  String get facturationDetailStatementConfirmTitle =>
      'Generate an account statement?';

  @override
  String get facturationDetailStatementConfirmMessage =>
      'The server will produce a new numbered document, dated now. Statements already handed out remain valid — they are not replaced.';

  @override
  String get facturationDetailStatementConfirmAction => 'Generate';

  @override
  String get facturationDetailStatementConfirmCancel => 'Cancel';

  @override
  String get menuDocuments => 'Documents';

  @override
  String get subMenuDocumentsStudent => 'Student documents';

  @override
  String get documentsSearchTitle => 'Student documents';

  @override
  String get documentsSearchHelpBanner =>
      'Search for one student, or a whole class, then open their document catalogue.';

  @override
  String get documentsSearchCycleLabel => 'Cycle';

  @override
  String get documentsSearchLevelLabel => 'Level';

  @override
  String get documentsSearchLevelPlaceholder => 'Pick a cycle first';

  @override
  String get documentsSearchInvitationTitle =>
      'Find the student, open their documents';

  @override
  String get documentsSearchInvitationMessage =>
      'Enrolment certificate, fee notice, payment receipt, account statement and financial clearance: the documents issuable for a student.';

  @override
  String get documentsEmptyTitle => 'No student found';

  @override
  String get documentsNoResultsDescription =>
      'No student enrolled this year matches these criteria.';

  @override
  String get documentsOpenCatalogLabel => 'Open documents';

  @override
  String get documentsCatalogEyebrow => 'Documents';

  @override
  String get documentsCatalogUnknownStudent => 'Student';

  @override
  String get documentsGroupScolariteTitle => 'Schooling';

  @override
  String get documentsGroupScolariteSubtitle => 'Enrolment file';

  @override
  String get documentsGroupFinancesTitle => 'Finance';

  @override
  String get documentsGroupFinancesSubtitle =>
      'Fee notices, receipts and settlement certificates';

  @override
  String get documentsNatureArchivedLabel => 'Archived';

  @override
  String get documentsNatureTimestampedLabel => 'Timestamped';

  @override
  String get documentsHintAttestation =>
      'Archived document: asking again serves exactly the same file, under the same number.';

  @override
  String get documentsHintNotePerception =>
      'Immutable accounting document, issued once per student and per year.';

  @override
  String get documentsHintReceipt =>
      'One receipt per payment. It is issued from Student accounts, when the payment is collected.';

  @override
  String get documentsHintStatement =>
      'Snapshot of the account at the time of the request: every issue produces a new numbered document.';

  @override
  String get documentsHintClearance =>
      'Certifies the student is settled as of the request date. Not archived, renumbered on every issue.';

  @override
  String get documentsActionEmitLabel => 'Issue';

  @override
  String get documentsActionConsultLabel => 'View';

  @override
  String get documentsActionGenerateLabel => 'Generate now';

  @override
  String get documentsActionBusyLabel => 'Generating…';

  @override
  String get documentsActionFailedNotice =>
      'Generation failed. The document was not produced.';

  @override
  String get documentsBlockedPendingSyncNotice =>
      'Student not synced yet: the document will be available after the next sync.';

  @override
  String get documentsBlockedEnrollmentPendingSyncNotice =>
      'Enrolment not synced yet: the certificate will be available after the next sync.';

  @override
  String get documentsBlockedMissingEnrollmentNotice =>
      'Enrolment not reachable from this link: reopen the student from the list.';

  @override
  String get documentsBlockedOfflineNotice =>
      'Offline: this document is produced by the server.';

  @override
  String documentsConfirmGenerateTitle(String document) {
    return 'Generate: $document?';
  }

  @override
  String get documentsConfirmGenerateMessage =>
      'The server will produce a new numbered document, dated now. Documents already handed out remain valid — they are not replaced.';

  @override
  String get documentsConfirmClearanceWarning =>
      'The clearance is issued whatever the balance: a student who is not settled will receive a document marked “NOT SETTLED”.';

  @override
  String get documentsConfirmGenerateAction => 'Generate';

  @override
  String get documentsConfirmGenerateCancel => 'Cancel';

  @override
  String documentsLastIssueSubtitle(String date, String reference) {
    return 'Last issued $date · ref. $reference';
  }

  @override
  String documentsCancelledNotice(String date) {
    return 'Document cancelled by the school on $date.';
  }

  @override
  String documentsCancelledWithReasonNotice(String date, String reason) {
    return 'Document cancelled by the school on $date — $reason';
  }

  @override
  String get facturationPaymentCancelledBadge => 'Reversed';

  @override
  String facturationReceiptCancelledNotice(String date) {
    return 'Receipt cancelled by the school on $date.';
  }

  @override
  String facturationReceiptCancelledWithReasonNotice(
    String date,
    String reason,
  ) {
    return 'Receipt cancelled by the school on $date — $reason';
  }

  @override
  String get ticketDocumentTitle => 'Collection ticket';

  @override
  String get ticketProvisionalMention => 'provisional';

  @override
  String get ticketReferenceLabel => 'Ref.';

  @override
  String get ticketDateLabel => 'Date:';

  @override
  String get ticketEnteredAtLabel => 'Entered on';

  @override
  String get ticketEditionLabel => 'Edition:';

  @override
  String get ticketVerifyNotice => 'Scan to verify this receipt';

  @override
  String get ticketPayerLabel => 'PAYER:';

  @override
  String get ticketPhoneLabel => 'Tel.';

  @override
  String get ticketCashierLabel => 'Cashier:';

  @override
  String get ticketSchoolPhoneLabel => 'Promoter tel.:';

  @override
  String get ticketTillPhoneLabel => 'Till tel.:';

  @override
  String get ticketStudentLabel => 'Student:';

  @override
  String get ticketMatriculationLabel => 'Student no.:';

  @override
  String get ticketAnnualMatriculationLabel => 'Annual no.:';

  @override
  String get ticketClassroomLabel => 'Class:';

  @override
  String get ticketAmountReceivedLabel => 'Amount received';

  @override
  String get ticketAllocationsLabel => 'Breakdown';

  @override
  String get ticketRateLabel => 'Rate';

  @override
  String get ticketDerivedAmountPrefix => 'i.e.';

  @override
  String get ticketAdvanceLabel => 'Advance (unallocated)';

  @override
  String get ticketBalanceLabel => 'Balance of these fees after this payment';

  @override
  String get ticketBalanceTotalLabel => 'Total';

  @override
  String get ticketHistoryLabel => 'Payment history';

  @override
  String get ticketHistoryTotalLabel => 'Total paid';

  @override
  String get ticketThanksNotice => 'Thank you for your trust.';

  @override
  String get ticketEditorNotice => 'Receipt issued by ETEELO CONNECT';

  @override
  String get ticketEditorSite => 'eteeloconnect.com';

  @override
  String get ticketKeepNotice =>
      'Keep this ticket until you receive your final receipt.';

  @override
  String get ticketSignatureLabel => 'Cashier\'s signature';

  @override
  String get ticketPrintLabel => 'Print collection ticket';

  @override
  String get ticketPrintFailed =>
      'Printing unavailable: the ticket could not be produced.';

  @override
  String get ticketAwaitingNumber =>
      'The receipt has no number yet: the ticket will print after sync, from “Tickets to print”.';

  @override
  String get ticketCancellationTitle => 'Cancellation ticket';

  @override
  String get ticketCancellationReceiptLabel => 'Receipt no.';

  @override
  String get ticketCancellationMark => 'Cancelled';

  @override
  String get ticketCancellationIssuedAtLabel => 'Issued:';

  @override
  String get ticketCancellationAmountLabel => 'Amount cancelled:';

  @override
  String get ticketCancellationCancelledAtLabel => 'Cancelled:';

  @override
  String get ticketCancellationReasonLabel => 'Reason:';

  @override
  String get ticketCancellationDetailLabel => 'Detail:';

  @override
  String get ticketCancellationCashReturnedLabel => 'Cash returned:';

  @override
  String get ticketCancellationYes => 'Yes';

  @override
  String get ticketCancellationNo => 'No';

  @override
  String get ticketCancellationByLabel => 'By:';

  @override
  String get ticketsToPrintEyebrow => 'Finance';

  @override
  String get ticketsToPrintTitle => 'Tickets to print';

  @override
  String get ticketsToPrintBack => 'Back';

  @override
  String get ticketsToPrintIntroTitle => 'This station\'s tickets';

  @override
  String get ticketsToPrintIntroMessage =>
      'Payments entered on this station whose ticket has not been printed yet.';

  @override
  String get ticketsToPrintReadyHint =>
      'Tick the tickets, check the preview, then print.';

  @override
  String get ticketsToPrintPaperOutTitle => 'Did the tickets come out?';

  @override
  String get ticketsToPrintPaperOutMessage =>
      'The app cannot tell whether the printer really produced the paper. Confirm to remove them from the list.';

  @override
  String get ticketsToPrintPaperOutYes => 'Yes, remove from the list';

  @override
  String get ticketsToPrintPaperOutNo => 'No, keep them';

  @override
  String ticketsToPrintReadySection(int count) {
    return 'Ready to print ($count)';
  }

  @override
  String ticketsToPrintAwaitingSection(int count) {
    return 'Awaiting number ($count)';
  }

  @override
  String get ticketsToPrintAwaitingHint =>
      'They become printable after sync, with their receipt\'s final number.';

  @override
  String get ticketsToPrintSelectAll => 'Select all';

  @override
  String ticketsToPrintPrintAction(int count) {
    return 'Print ($count)';
  }

  @override
  String get ticketsToPrintRefresh => 'Refresh';

  @override
  String get ticketsToPrintEmptyTitle => 'No ticket waiting';

  @override
  String get ticketsToPrintEmptyDescription =>
      'Every ticket from this device has been printed.';

  @override
  String get ticketsToPrintLoadErrorTitle => 'Ticket queue unreadable';

  @override
  String get ticketsToPrintLoadErrorMessage =>
      'The list of tickets to print could not be read on this device.';

  @override
  String get ticketsToPrintRetry => 'Try again';

  @override
  String get ticketsToPrintKindReceipt => 'Payment ticket';

  @override
  String get ticketsToPrintKindCancellation => 'Cancellation ticket';

  @override
  String get ticketsToPrintNumberPending => 'Number pending';

  @override
  String get ticketsToPrintUnknownStudent => 'Student not synced yet';

  @override
  String get ticketsToPrintReceiptMissing =>
      'The server did not seal the receipt: the tablet is asking for it again.';

  @override
  String get ticketsToPrintRetryReceipt => 'Retry';

  @override
  String get ticketsToPrintRetryPending =>
      'Receipt not recovered yet: the tablet will try again at the next sync.';

  @override
  String ticketsToPrintLastProblem(String problem) {
    return 'Last failure: $problem';
  }

  @override
  String ticketsToPrintDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets printed',
      one: '1 ticket printed',
    );
    return '$_temp0';
  }

  @override
  String ticketsToPrintStopped(String problem) {
    return 'Printing stopped: $problem The remaining tickets are still selected.';
  }

  @override
  String ticketsToPrintSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tickets skipped: not printable for now, they stay in the queue.',
      one: '1 ticket skipped: not printable for now, it stays in the queue.',
    );
    return '$_temp0';
  }

  @override
  String ticketsToPrintBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets ready to print',
      one: '1 ticket ready to print',
    );
    return '$_temp0';
  }

  @override
  String get ticketsToPrintBannerAction => 'See tickets';

  @override
  String get paymentCancelTicketPrint => 'Print the cancellation ticket';

  @override
  String get paymentCancelTicketReprint => 'Reprint the cancellation ticket';

  @override
  String get paymentCancelTicketWaiting =>
      'The cancellation ticket will be ready once the server has recorded the cancellation…';

  @override
  String get paymentCancelTicketDeferred =>
      'Cancellation ticket to print after sync, from “Tickets to print”.';

  @override
  String get facturationCollectReceiptWaiting =>
      'Assigning the receipt number…';

  @override
  String get facturationCollectTicketDeferred =>
      'Ticket to print after sync, from “Tickets to print”. The parent will get the receipt on WhatsApp if a number is on file.';

  @override
  String get ticketRefusedUnknownStudent =>
      'Printing refused: this tablet does not know the student\'s name. The payment is recorded — print again after the next sync.';

  @override
  String get ticketCutNotice => 'Cut along the frame.';

  @override
  String get ticketPrinterPickerTitle => 'Choose the printer';

  @override
  String get ticketPrinterUnnamed => 'Unnamed printer';

  @override
  String get ticketCopiesLabel => 'Copies';

  @override
  String get ticketCopiesDecrease => 'One copy fewer';

  @override
  String get ticketCopiesIncrease => 'One copy more';

  @override
  String get ticketPrinterProblemPermission =>
      'Nearby devices permission denied — printing as PDF instead.';

  @override
  String get ticketPrinterProblemBluetoothOff =>
      'Bluetooth is off — printing as PDF instead.';

  @override
  String get ticketPrinterProblemNoPrinter =>
      'No paired printer — printing as PDF instead.';

  @override
  String get ticketPrinterProblemUnreachable =>
      'Printer unreachable, off or out of range — printing as PDF instead.';

  @override
  String get ticketPrinterCausePermission =>
      'the Nearby devices permission is not granted to the app.';

  @override
  String get ticketPrinterCauseBluetoothOff => 'Bluetooth is off.';

  @override
  String get ticketPrinterCauseNoPrinter =>
      'no printer is paired with this tablet.';

  @override
  String get ticketPrinterCauseUnreachable =>
      'the printer is unreachable, off or out of range.';

  @override
  String ticketSentToPrinter(String printer) {
    return 'Ticket sent to $printer.';
  }

  @override
  String ticketsPrinterUsed(String printer) {
    return 'Printer: $printer.';
  }

  @override
  String get subMenuTicketPrinter => 'Ticket printer';

  @override
  String ticketPrinterPermissionMissing(String permissions) {
    return 'The Nearby devices permission is missing ($permissions): without it, no ticket reaches the printer.';
  }

  @override
  String get ticketPrinterPermissionAllow => 'Allow';

  @override
  String get ticketPrinterPermissionOpenSettings => 'Open Android settings';

  @override
  String get ticketPrinterPermissionManagedHint =>
      'Tablet managed by a device management console: grant these permissions in the app\'s policy (\"Automatically granted\"); Android will not ask for them.';

  @override
  String get finPrinterOvertitle => 'Finance · printing';

  @override
  String get finPrinterSubtitle =>
      'Where this device prints its tickets, how many copies, and under which number.';

  @override
  String get finPrinterSystem => 'The computer\'s';

  @override
  String get finPrinterSystemDetail => 'chosen when printing';

  @override
  String get finPrinterReadyDetail => 'tickets go there without asking';

  @override
  String get finPrinterTodoDetail => 'to set up below';

  @override
  String get finPrinterToAllow => 'Needs permission';

  @override
  String get finPrinterBluetoothOff => 'Bluetooth is off';

  @override
  String get finPrinterNonePaired => 'None paired';

  @override
  String get finPrinterUnreadable => 'List unavailable';

  @override
  String get finPrinterToChoose => 'To be chosen';

  @override
  String get finPrinterCopiesDevice => 'set on this device';

  @override
  String get finPrinterCopiesDefault => 'default setting';

  @override
  String finPrinterTill(String code) {
    return 'Till $code';
  }

  @override
  String get finPrinterNotEnrolled => 'Not registered';

  @override
  String get finPrinterRevoked => 'Revoked';

  @override
  String get finPrinterProvisional => 'provisional numbers';

  @override
  String get finPrinterPanelHint =>
      'This counter\'s printer, among the paired ones.';

  @override
  String get finPrinterSystemPanelHint => 'The one this computer offers.';

  @override
  String get finPrinterReload => 'Refresh the list';

  @override
  String get finPrinterTestNothing =>
      'Nothing came out? Check that the printer is on and has paper.';

  @override
  String get finPrinterCopiesPanelHint =>
      'Saved as soon as you change the number.';

  @override
  String get finPrinterBookPanelHint =>
      'The till code and the official number of each receipt.';

  @override
  String get finPrinterRegistryPanelHint =>
      'Registered tills, each with its code.';

  @override
  String get ticketPrinterTitle => 'Printer';

  @override
  String get ticketPrinterChoose =>
      'Choose this desk\'s printer: tickets will go to it without a question.';

  @override
  String ticketPrinterGone(String printer) {
    return 'The saved printer ($printer) is no longer paired. Choose another one.';
  }

  @override
  String get ticketPrinterPairHint =>
      'No printer is paired: pair it in Android\'s Bluetooth settings, then come back here.';

  @override
  String get ticketPrinterBluetoothOffHint =>
      'Bluetooth is off: turn it on to see the printers.';

  @override
  String get ticketPrinterUnreachableHint =>
      'The printer list could not be read.';

  @override
  String get ticketPrinterTestPrint => 'Print a test ticket';

  @override
  String ticketPrinterTestSent(String printer) {
    return 'Test ticket sent to $printer.';
  }

  @override
  String ticketPrinterTestFailed(String cause) {
    return 'The test ticket did not print: $cause';
  }

  @override
  String get ticketPrinterTestHeading => 'TEST TICKET';

  @override
  String get ticketPrinterTestBody => 'This printer is ready for tickets.';

  @override
  String get ticketCopiesDefaultTitle => 'Default copies';

  @override
  String get ticketCopiesDefaultHint =>
      'Each ticket prints this many copies. For a given ticket, the number can be changed when printing.';

  @override
  String get ticketPrinterSpoolerNote =>
      'On this computer, tickets go through the system printer: only the number of copies is set here.';

  @override
  String get ticketPrinterLoading => 'Reading print settings';

  @override
  String get ticketCopiesUseSchool => 'Use the school\'s setting';

  @override
  String boutiqueReceiptPrintedOn(String printer) {
    return 'Ticket printed on $printer.';
  }

  @override
  String get paymentAnomalyBannerTitle => 'Overpayment to arbitrate';

  @override
  String get paymentAnomalyBannerFallback =>
      'A payment exceeds the amount still due.';

  @override
  String get paymentAnomalyAcknowledgeLabel => 'Handled';

  @override
  String paymentAnomalyOthersPending(int count) {
    return '$count more pending';
  }

  @override
  String get documentsBlockedEnrollmentUnreadableNotice =>
      'Enrolment not readable on this tablet: the certificate is unavailable here.';

  @override
  String get boutiqueFamilyUniforme => 'Uniform';

  @override
  String get boutiqueFamilyFournitures => 'Supplies';

  @override
  String get boutiqueFamilyActivites => 'Activities';

  @override
  String get boutiqueFamilyActes => 'Administrative';

  @override
  String boutiqueArticleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String boutiqueSizeAge(int age) {
    return '$age yrs';
  }

  @override
  String get boutiqueStepperMore => 'Add one';

  @override
  String get boutiqueStepperLess => 'Remove one';

  @override
  String get boutiquePayerSection => 'Payer';

  @override
  String get boutiquePayerPhoneLabel => 'Phone';

  @override
  String get boutiquePayerLastNameLabel => 'Last name';

  @override
  String get boutiquePayerMiddleNameLabel => 'Middle name';

  @override
  String get boutiquePayerFirstNameLabel => 'First name';

  @override
  String get boutiqueEmptyCatalogTitle => 'No item in the catalogue';

  @override
  String get boutiqueEmptyCatalogMessage =>
      'The shop has no item yet. Create one in the catalogue to be able to make a sale.';

  @override
  String get boutiqueWithheldCatalogTitle => 'Catalogue not shared';

  @override
  String get boutiqueWithheldCatalogMessage =>
      'Your account is not allowed to read the shop catalogue. Ask the head office for it: without it, nothing can be sold from this till.';

  @override
  String get boutiqueErrorNetworkTitle => 'No connection';

  @override
  String get boutiqueErrorNetwork =>
      'The catalogue could not be read. The cart in progress is kept: a network drop never loses a sale being composed.';

  @override
  String get boutiqueErrorUnauthorizedTitle => 'Session expired';

  @override
  String get boutiqueErrorUnauthorized =>
      'Sign in again to resume the till. The cart is kept.';

  @override
  String get boutiqueErrorForbiddenTitle => 'Access denied';

  @override
  String get boutiqueErrorForbidden =>
      'Your account lacks the rights to run the shop till. Contact the head office.';

  @override
  String get boutiqueErrorServerTitle => 'Catalogue unreadable';

  @override
  String get boutiqueErrorServer =>
      'The local catalogue could not be read. Try again; if it does not come back, a sync will rebuild it.';

  @override
  String get boutiqueErrorRetry => 'Try again';

  @override
  String get boutiqueErrorReconnect => 'Sign in again';

  @override
  String boutiqueErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get boutiqueBeneficiaryNotSynced =>
      'Enrolment not synced yet — sell by level, without a recipient: the price is the same.';

  @override
  String get boutiqueBeneficiaryNoLevel =>
      'This enrolment carries no level — sell by level, without a recipient.';

  @override
  String get boutiqueBeneficiaryLoadFailed =>
      'The student list could not be read.';

  @override
  String boutiquePayerDirectoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sales',
      one: '1 sale',
    );
    return 'Already in the directory · $_temp0';
  }

  @override
  String get boutiquePayerUse => 'Use';

  @override
  String get boutiqueSaleFailed =>
      'The sale could not be recorded. Nothing was collected — try again.';

  @override
  String get editiqueViewerSaleReceiptTitle => 'Sale receipt';

  @override
  String get documentsHintSaleReceipt =>
      'Receipt for a shop sale. It concerns neither tuition nor school fees, and is found from the till — not from a student\'s file.';

  @override
  String get boutiqueTicketTitle => 'Sale receipt — Shop';

  @override
  String get boutiqueTicketAwaitingNumber =>
      'This sale\'s receipt has no number yet: the ticket will print after sync.';

  @override
  String get boutiqueTicketArticlesLabel => 'Items';

  @override
  String get boutiqueTicketTotalLabel => 'Total';

  @override
  String get boutiqueTicketRemainingLabel => 'Remaining';

  @override
  String get boutiqueTicketBeneficiaryPrefix => 'for';

  @override
  String get boutiqueTicketSizePrefix => 'Sz.';

  @override
  String get boutiqueTicketUnitSuffix => '/ea';

  @override
  String get boutiqueTicketNoRefundNotice =>
      'No refund once the item is handed over.';

  @override
  String get boutiqueReceiptPrintFailed =>
      'The ticket could not be printed. The sale is recorded — you can try again.';

  @override
  String get boutiqueReceiptPrinted => 'Ticket printed.';

  @override
  String boutiqueOpenCartWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'View the cart, $_temp0';
  }

  @override
  String get boutiqueHistoryErrorServerTitle => 'Unreadable sale';

  @override
  String get boutiqueHistoryErrorServer =>
      'The sale could not be read back on this device. Try again; it is not lost — it is written to the database, reading it back failed.';

  @override
  String get boutiqueHistoryErrorNetwork =>
      'A sale is read locally and does not need the network. Try again; if it does not come back, the local database is at fault.';

  @override
  String get dashboardPeriodToday => 'Today';

  @override
  String get dashboardPeriodWeek => 'This week';

  @override
  String get dashboardPeriodMonth => 'This month';

  @override
  String get dashboardPeriodYear => 'Year';

  @override
  String get dashboardPeriodCustom => 'Custom range';

  @override
  String get dashboardRangeFieldFrom => 'From';

  @override
  String get dashboardRangeFieldTo => 'To';

  @override
  String get dashboardPeriodA11y => 'Dashboard period';

  @override
  String get boutiqueDashboardErrorServerTitle => 'Figures unavailable';

  @override
  String get boutiqueDashboardErrorServer =>
      'The server could not compute the shop figures. Try again; no sale is lost.';

  @override
  String get boutiqueDashboardErrorNetwork =>
      'Shop figures are computed on the server, and no snapshot is kept on this device yet. Try again once the connection is back.';

  @override
  String get boutiqueSaleDetailReceiptTitle => 'Sale receipt';

  @override
  String get enrollmentDuplicateDialogEyebrow => 'Check';

  @override
  String get enrollmentDuplicateDialogTitle => 'This pupil may already exist';

  @override
  String get enrollmentDuplicateDialogMessage =>
      'A pupil with the same details is already in our records. Make sure this is not the same child before you continue.';

  @override
  String enrollmentDuplicateIdentityLine(String name, String dateOfBirth) {
    return '$name · born on $dateOfBirth';
  }

  @override
  String get enrollmentDuplicateSourceCurrentYear =>
      'Enrolment for the current year';

  @override
  String get enrollmentDuplicateSourcePreviousYear =>
      'Last year\'s pupil — belongs to Re-enrolment';

  @override
  String enrollmentDuplicateOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count other pupils',
      one: 'and $count other pupil',
    );
    return '$_temp0';
  }

  @override
  String get enrollmentDuplicateFixAction => 'Fix the details';

  @override
  String get enrollmentDuplicateContinueAction => 'Continue anyway';

  @override
  String get enrollmentDashboardErrorNetworkTitle => 'No connection';

  @override
  String get enrollmentDashboardErrorUnauthorizedTitle => 'Session expired';

  @override
  String get enrollmentDashboardErrorForbiddenTitle => 'Access denied';

  @override
  String get enrollmentDashboardErrorServerTitle => 'Unable to load';

  @override
  String get enrollmentDashboardErrorRetry => 'Retry';

  @override
  String enrollmentDashboardErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get enrollmentDashboardNetworkError =>
      'Check your internet connection, then try again.';

  @override
  String get enrollmentDashboardNotFoundError =>
      'No statistics are available for this school year.';

  @override
  String get enrollmentDashboardValidationError =>
      'The requested window is invalid.';

  @override
  String get enrollmentDashboardUnauthorizedError =>
      'You are not allowed to view enrolment analytics. Contact your administrator.';

  @override
  String get enrollmentDashboardInvalidCredentialsError =>
      'Your session has expired. Sign in again to continue.';

  @override
  String get enrollmentDashboardServerError =>
      'The server could not respond. Try again in a moment.';

  @override
  String get enrollmentDashboardStorageError => 'Local data could not be read.';

  @override
  String get enrollmentDashboardAuthError => 'Authentication failed.';

  @override
  String get enrollmentDashboardUnknownError => 'An unexpected error occurred.';

  @override
  String get enrollmentDashboardLevelTitle => 'Breakdown by level';

  @override
  String enrollmentDashboardLevelSubtitle(String when) {
    return 'Where the students enrolled $when went';
  }

  @override
  String enrollmentDashboardLevelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levels involved',
      one: '1 level involved',
    );
    return '$_temp0';
  }

  @override
  String get enrollmentDashboardLevelToday => 'today';

  @override
  String get enrollmentDashboardCycleTitle => 'By cycle';

  @override
  String get recouvrementFeePickerLabel => 'Selected fees';

  @override
  String get recouvrementFeePickerA11yLabel =>
      'Selected fees — multiple choice, at least one';

  @override
  String recouvrementFeeChipLockedA11y(String fee) {
    return '$fee — only selected fee, cannot be unchecked';
  }

  @override
  String get recouvrementScopeLabel => 'Scope';

  @override
  String get recouvrementScopeAll => 'Whole school';

  @override
  String get recouvrementExpectedLabel => 'Expected on these fees';

  @override
  String get recouvrementExpectedMixedSubline =>
      'Two currencies — never added together';

  @override
  String get recouvrementCollectedLabel => 'Collected to date';

  @override
  String get recouvrementRemainingLabel => 'Left to collect';

  @override
  String recouvrementSettledSubline(int count, int percent) {
    return '$count students have settled in full, $percent% of the cohort';
  }

  @override
  String get recouvrementNothingPaidLabel => 'Nothing paid';

  @override
  String get recouvrementNothingPaidSubline => 'Priority follow-up target';

  @override
  String get recouvrementPartialLabel => 'Partial payment';

  @override
  String get recouvrementPartialSubline => 'A first step has been taken';

  @override
  String get recouvrementNoAmountDash => '—';

  @override
  String recouvrementContextLine(int count) {
    return '$count students concerned · every figure on this page covers the checked fees';
  }

  @override
  String recouvrementRateLine(String rate) {
    return 'today\'s rate 1 \$ = $rate FC';
  }

  @override
  String get recouvrementRateMissing => 'no rate has been set for today';

  @override
  String get recouvrementFiguresA11yLabel => 'Recovery key figures';

  @override
  String get recouvrementRatesTitle => 'Recovery rate by fee';

  @override
  String get recouvrementRatesSubtitleOne =>
      'One fee selected · the rate reads in its own currency';

  @override
  String recouvrementRatesSubtitleMany(int count) {
    return '$count fees selected · each currency reads separately — bar length = weight of the fee, fill = what has been collected';
  }

  @override
  String recouvrementRatesGroupHeader(String paid, String expected, int rate) {
    return '$paid of $expected · $rate% recovered';
  }

  @override
  String recouvrementRatesGroupHeaderNoExpectation(String paid) {
    return '$paid collected · nothing was owed in this currency';
  }

  @override
  String recouvrementRateRemaining(String amount) {
    return '$amount left';
  }

  @override
  String recouvrementRateExpected(String amount) {
    return '$amount expected';
  }

  @override
  String get recouvrementRateNoExpectation => 'no fee owed';

  @override
  String get recouvrementRatesA11yLabel => 'Recovery rate by fee and currency';

  @override
  String recouvrementRateBarA11y(String fee, int rate, String amount) {
    return '$fee: $rate% recovered, $amount left';
  }

  @override
  String recouvrementCurrencyGroupTitle(String currency) {
    return 'Fees in $currency';
  }

  @override
  String recouvrementUnbilledNote(int count) {
    return '$count enrolled students carry none of these fees';
  }

  @override
  String get recouvrementSimulationTitle => 'Dismissal simulation';

  @override
  String get recouvrementSimulationSubtitle =>
      'Nothing is applied — a dismissal goes through Enrolments, file by file';

  @override
  String get recouvrementSimulationWho => 'We dismiss students who…';

  @override
  String get recouvrementCriterionNoPayment => 'Have paid nothing';

  @override
  String get recouvrementCriterionNotSettled => 'Have not settled in full';

  @override
  String get recouvrementCriterionBelowThreshold => 'Have paid less than…';

  @override
  String get recouvrementThresholdLabel => 'Minimum amount';

  @override
  String recouvrementThresholdMixedWarning(String currency) {
    return 'The floor is compared in $currency equivalent: the selection mixes two currencies. That is a judgement call, not a measurement.';
  }

  @override
  String get recouvrementThresholdNoRate =>
      'No rate has been set for today: the comparison is impossible on a mixed selection.';

  @override
  String recouvrementCriticalLabel(int percent) {
    return 'Unmanageable group threshold: $percent% of the cohort';
  }

  @override
  String recouvrementCriticalA11y(int percent) {
    return '$percent% of the cohort';
  }

  @override
  String get recouvrementSimHeadcount => 'Cohort today';

  @override
  String get recouvrementSimHeadcountSubline => 'students carrying these fees';

  @override
  String get recouvrementSimTargeted => 'Students targeted';

  @override
  String get recouvrementSimRemaining => 'Cohort left';

  @override
  String recouvrementSimRemainingSubline(int percent) {
    return '$percent% of the cohort kept';
  }

  @override
  String get recouvrementSimCritical => 'Unmanageable groups';

  @override
  String get recouvrementSimTableGroup => 'Group';

  @override
  String get recouvrementSimTableHeadcount => 'Cohort';

  @override
  String get recouvrementSimTableLeaving => 'To dismiss';

  @override
  String get recouvrementSimTableRemaining => 'Left';

  @override
  String get recouvrementSimTableKept => 'Cohort kept';

  @override
  String get recouvrementSimTableVerdict => 'Verdict';

  @override
  String get recouvrementVerdictManageable => 'Manageable';

  @override
  String get recouvrementVerdictFragile => 'Fragile';

  @override
  String get recouvrementVerdictCritical => 'Unmanageable';

  @override
  String recouvrementSimFootNothingLost(String missing) {
    return 'These students have paid nothing: dismissal would lose no income, but it definitively writes off $missing.';
  }

  @override
  String recouvrementSimFootWithLoss(String lost, String missing) {
    return 'Dismissal would void $lost already collected, and write off $missing never paid.';
  }

  @override
  String get recouvrementSimA11yLabel => 'Dismissal simulation — no writes';

  @override
  String recouvrementSimRowA11y(String group, int kept, String verdict) {
    return '$group: $kept% of the cohort kept, $verdict';
  }

  @override
  String get recouvrementRelanceListPreparing => 'Preparing the list…';

  @override
  String recouvrementRelanceListBusy(int seconds) {
    return 'A document is already being produced on this server — try again in ${seconds}s';
  }

  @override
  String recouvrementRelanceListTooLarge(int lines, int cap) {
    return '$lines lines for a cap of $cap: narrow the scope or the criterion.';
  }

  @override
  String recouvrementRelanceListUnknownStudents(int count) {
    return '$count students on this list are not attached to this school for this year.';
  }

  @override
  String get recouvrementRelanceListInconsistent =>
      'The list could not be produced: some rows contradict themselves. Refresh the screen.';

  @override
  String get recouvrementRelanceListForbidden =>
      'You are not allowed to produce a named list.';

  @override
  String get recouvrementRelanceListFailed => 'The list could not be produced.';

  @override
  String recouvrementRelanceListA11y(String group) {
    return 'Produce the named list for $group';
  }

  @override
  String get recouvrementInsightWorstFeeTitle => 'The fee furthest behind';

  @override
  String recouvrementInsightWorstFeeBody(String fee, int rate, String amount) {
    return '$fee tops out at $rate% recovered: $amount are still missing. This is the fee to check group by group.';
  }

  @override
  String get recouvrementInsightControlAction => 'Check the students';

  @override
  String get recouvrementInsightSpreadTitle => 'Spread between groups';

  @override
  String recouvrementInsightSpreadBody(
    int bestRate,
    String bestGroup,
    int worstRate,
    String worstGroup,
  ) {
    return 'The spread runs from $bestRate% ($bestGroup) to $worstRate% ($worstGroup). A gap this wide says more about follow-up practice than about what families can pay.';
  }

  @override
  String get recouvrementInsightSimulationTitle => 'What the simulation says';

  @override
  String recouvrementInsightSimulationSafe(int remaining, int percent) {
    return 'The measure would hold everywhere: $remaining students would remain, $percent% of the cohort kept.';
  }

  @override
  String recouvrementInsightSimulationCritical(int count, int percent) {
    return 'Dismissal would push $count groups below $percent% of their cohort. Staggered follow-up costs less than an emptied class.';
  }

  @override
  String get recouvrementEmptyResultDescription =>
      'Nobody carries these fees in this scope: they have not been generated yet, or they do not apply here. Change the selection or the cycle.';

  @override
  String get recouvrementRelanceListNotDeployed =>
      'This version of the server cannot produce a call list yet. The rest of the dashboard works: it reads from the device.';

  @override
  String recouvrementCallListTitle(String group) {
    return 'Students targeted — $group';
  }

  @override
  String recouvrementCallListSubtitle(int count, String criterion) {
    return '$count students · $criterion';
  }

  @override
  String get recouvrementCallListStudent => 'Student';

  @override
  String get recouvrementCallListDue => 'Due';

  @override
  String get recouvrementCallListPaid => 'Paid';

  @override
  String get recouvrementCallListRemaining => 'Left';

  @override
  String recouvrementCallListUnnamed(String id) {
    return 'Student $id';
  }

  @override
  String get recouvrementCallListUnnamedNote =>
      'Some students are no longer on the enrolment list: they keep their debt, and the document will name them from the referential.';

  @override
  String get recouvrementCallListEmit => 'Produce the list to sign';

  @override
  String get recouvrementCallListClose => 'Close';

  @override
  String get recouvrementCallListEmpty => 'No student targeted in this group.';

  @override
  String get feeControlFeeLoading => 'Reading the fee schedule…';

  @override
  String get feeControlFeesLabel => 'Fees checked';

  @override
  String get feeControlFeesA11yLabel =>
      'Fees checked — multiple selection, at least one';

  @override
  String get feeControlSituationLabel => 'Situation looked for';

  @override
  String get feeControlSituationThreshold => 'Paid at least…';

  @override
  String get feeControlSituationUpToDate => 'Up to date';

  @override
  String get feeControlThresholdMixedWarning =>
      'The selected fees do not share one currency: a single floor amount would mean nothing. Keep only one currency.';

  @override
  String get feeControlColumnStudent => 'Student';

  @override
  String feeControlResultTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: 'no student',
    );
    return 'Result · $_temp0';
  }

  @override
  String get feeControlResultOrder => 'sorted from least to most advanced';

  @override
  String feeControlCriteriaThreshold(String amount) {
    return 'Floor: $amount';
  }

  @override
  String get feeControlSelectPage => 'Select the page';

  @override
  String get feeControlDeselectPage => 'Deselect the page';

  @override
  String get feeControlMarkedBadge => 'to send home';

  @override
  String get feeControlSummaryCollected => 'Collected on these fees';

  @override
  String feeControlSummaryCollectedOn(String expected) {
    return 'of $expected due';
  }

  @override
  String feeControlSelectionCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students selected',
      one: '1 student selected',
    );
    return '$_temp0';
  }

  @override
  String get feeControlCallListAction => 'Call sheet';

  @override
  String get feeControlMarkAction => 'Mark to send home';

  @override
  String get feeControlDeselectAction => 'Deselect';

  @override
  String feeControlMarkedTitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students marked to send home',
      one: '1 student marked to send home',
    );
    return '$_temp0';
  }

  @override
  String get feeControlMarkedNote =>
      'These marks are saved and shared between devices. A mark lifts by itself as soon as the student is in order under its question; a payment promise suspends it until its date. Nothing is sent to the families.';

  @override
  String get feeControlMarkedClear => 'Lift all marks';

  @override
  String get feeControlMarkedCleared => 'Marks lifted.';

  @override
  String feeControlMarkedDone(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students marked to send home.',
      one: '1 student marked to send home.',
    );
    return '$_temp0';
  }

  @override
  String feeControlSheetDossier(String code) {
    return 'File $code';
  }

  @override
  String feeControlSheetPaidOf(String paid, String expected, int percent) {
    return '$paid of $expected · $percent%';
  }

  @override
  String feeControlSheetRemaining(String amount) {
    return '$amount left';
  }

  @override
  String get feeControlSheetNoExpectation => 'No amount expected on this fee';

  @override
  String get feeControlSheetMixedNote =>
      'Each fee is settled in its own currency: the lines do not add up.';

  @override
  String get feeControlSheetOpenRecord => 'Open the full record';

  @override
  String get feeControlSheetUnmark => 'Lift the mark';

  @override
  String feeControlSheetMarked(String name) {
    return '$name marked to send home.';
  }

  @override
  String feeControlSheetUnmarked(String name) {
    return '$name\'s mark lifted.';
  }

  @override
  String get feeControlCallSheetTitle => 'School fee control';

  @override
  String feeControlCallSheetIssuedOn(String date) {
    return 'Issued on $date';
  }

  @override
  String feeControlCallSheetRate(String rate) {
    return 'Rate applied: $rate';
  }

  @override
  String get feeControlCallSheetNumber => 'No.';

  @override
  String get feeControlCallSheetSignature => 'Parent signature';

  @override
  String get feeControlCallSheetVisaCollector => 'Collector\'s signature';

  @override
  String get feeControlCallSheetVisaDirection => 'Management\'s signature';

  @override
  String get feeControlCallSheetFailed =>
      'The call sheet could not be prepared.';

  @override
  String get feeControlEmptyWiden => 'See all students';

  @override
  String get feeControlEmptyBilling => 'Open student accounts';

  @override
  String get menuExpenses => 'Expenses';

  @override
  String get subMenuExpenseRegister => 'Operating costs';

  @override
  String get subMenuExpenseQueue => 'Approvals';

  @override
  String get accueilModuleExpenseDescription =>
      'What the school pays out: the operating costs register and its dashboard.';

  @override
  String get expenseNewAction => 'New expense';

  @override
  String get expenseOpenRegister => 'Open the register';

  @override
  String get expenseShowWholeMonth => 'See the whole month';

  @override
  String get expenseResetFilters => 'Reset filters';

  @override
  String get expenseTypeUnknown => 'Unknown type';

  @override
  String get expenseNoSupplier => '—';

  @override
  String get expenseNoValue => '—';

  @override
  String get expenseNumberPending => 'No. pending';

  @override
  String get expenseStatusTitle => 'Status';

  @override
  String get expenseStatusAll => 'All';

  @override
  String get expenseStatusPending => 'Pending';

  @override
  String get expenseStatusApproved => 'Approved';

  @override
  String get expenseStatusPaid => 'Paid';

  @override
  String get expenseStatusRefused => 'Refused';

  @override
  String get expenseStatusRetracted => 'Retracted';

  @override
  String get expenseSyncRejected => 'Needs fixing';

  @override
  String get expenseTypesTitle => 'Expense types';

  @override
  String get expenseTypesShowAll => 'show all';

  @override
  String expenseTypeChipA11y(String type, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
      zero: 'no expense',
    );
    return '$type: $_temp0 in the period';
  }

  @override
  String get expenseSearchLabel => 'Search';

  @override
  String get expenseSearchPlaceholder => 'title, supplier, expense no.…';

  @override
  String get expenseGranularityDay => 'Day';

  @override
  String get expenseGranularityWeek => 'Week';

  @override
  String get expenseGranularityMonth => 'Month';

  @override
  String get expenseGranularitySchoolYear => 'Year';

  @override
  String get expensePeriodGranularityA11y => 'Period size';

  @override
  String get expensePeriodPrevious => 'Previous period';

  @override
  String get expensePeriodNext => 'Next period';

  @override
  String get expensePeriodBackToCurrent => 'Back to the current period';

  @override
  String get expensePeriodToday => 'Today';

  @override
  String get expensePeriodYesterday => 'Yesterday';

  @override
  String get expensePeriodDay => 'Day';

  @override
  String get expensePeriodThisWeek => 'This week';

  @override
  String get expensePeriodLastWeek => 'Last week';

  @override
  String get expensePeriodWeek => 'Week';

  @override
  String get expensePeriodThisMonth => 'This month';

  @override
  String get expensePeriodLastMonth => 'Last month';

  @override
  String get expensePeriodMonth => 'Month';

  @override
  String get expensePeriodThisSchoolYear => 'This school year';

  @override
  String get expensePeriodLastSchoolYear => 'Previous school year';

  @override
  String get expensePeriodSchoolYear => 'School year';

  @override
  String expensePeriodWeekRange(String from, String to) {
    return 'from $from to $to';
  }

  @override
  String expensePeriodSchoolYearRange(String start, String end) {
    return '$start-$end';
  }

  @override
  String expensePeriodDemonstrative(String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'day': 'this day',
      'week': 'this week',
      'month': 'this month',
      'other': 'this school year',
    });
    return '$_temp0';
  }

  @override
  String expensePreviousPeriod(String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'day': 'the day before',
      'week': 'the previous week',
      'month': 'the previous month',
      'other': 'the previous school year',
    });
    return '$_temp0';
  }

  @override
  String expenseKpiApprovedCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses approved',
      one: '1 expense approved',
      zero: 'no expense approved',
    );
    return '$_temp0';
  }

  @override
  String get expenseKpiTotalSpent => 'Total spent';

  @override
  String get expenseKpiRemaining => 'Still to pay';

  @override
  String get expenseKpiRecorded => 'Expenses recorded';

  @override
  String expenseKpiAverage(String amount) {
    return 'i.e. $amount on average';
  }

  @override
  String get expenseKpiMainType => 'Main cost item';

  @override
  String get expenseKpiMainTypeNone => 'no expense';

  @override
  String expenseKpiMainTypeShare(String amount, int percent) {
    return '$amount · $percent% of the total';
  }

  @override
  String expenseVariation(String variation, String previous) {
    return '$variation% vs $previous';
  }

  @override
  String expenseVariationElapsed(String variation, String previous) {
    return '$variation% vs $previous, same elapsed time';
  }

  @override
  String expenseDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
      zero: 'no expense',
    );
    return '$_temp0';
  }

  @override
  String expenseUsdEquivalent(String amount) {
    return '≈ $amount';
  }

  @override
  String expenseUsdEquivalentOfDay(String amount) {
    return '≈ $amount at today\'s rate';
  }

  @override
  String expenseShowMore(int count, int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more expenses',
      one: '1 more expense',
    );
    String _temp1 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining left',
      one: '1 left',
    );
    return 'Show $_temp0 ($_temp1)';
  }

  @override
  String expenseEmptyPeriodTitle(String period) {
    return 'No expense in $period';
  }

  @override
  String expenseEmptyPeriodMessage(String detail) {
    return 'Nothing was paid out in $detail. Record an expense, or change the period.';
  }

  @override
  String get expenseEmptySearchTitle => 'No matching expense';

  @override
  String expenseEmptySearchMessage(String detail) {
    return 'The active filters let nothing through in $detail. Widen the search or record the missing expense.';
  }

  @override
  String expenseDashboardEmptyMessage(String detail) {
    return 'Nothing was paid out in $detail. Widen the period or record the missing expense.';
  }

  @override
  String get expenseErrorStorageTitle => 'Register unreadable';

  @override
  String get expenseErrorStorage =>
      'The expense register could not be read on this device. Try again; if the problem persists, contact support.';

  @override
  String get expenseErrorNetworkTitle => 'Cannot connect';

  @override
  String get expenseErrorNetwork =>
      'The server could not be reached. Check the connection, then try again.';

  @override
  String get expenseErrorUnauthorizedTitle => 'Session expired';

  @override
  String get expenseErrorUnauthorized =>
      'Your session has expired. Sign in again to view the register.';

  @override
  String get expenseErrorForbiddenTitle => 'Access denied';

  @override
  String get expenseErrorForbidden =>
      'The expense register is not open to your account. Contact the school administrator.';

  @override
  String get expenseErrorRetry => 'Try again';

  @override
  String get expenseErrorReconnect => 'Sign in again';

  @override
  String expenseErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get expenseActionDuplicate => 'Duplicate';

  @override
  String get expenseActionEdit => 'Edit';

  @override
  String get expenseActionDelete => 'Delete';

  @override
  String get expenseDialogClose => 'Close';

  @override
  String expenseToastCreated(String amount) {
    return 'Request submitted · $amount — awaiting a decision.';
  }

  @override
  String expenseToastUpdated(String name) {
    return 'Expense $name updated.';
  }

  @override
  String expenseToastWithdrawn(String name) {
    return 'Expense $name deleted.';
  }

  @override
  String expenseToastRestored(String name) {
    return 'Expense $name restored.';
  }

  @override
  String get expenseToastUndo => 'Undo';

  @override
  String get expenseWriteFailed =>
      'The expense could not be saved on this device. Try again.';

  @override
  String get expenseFundingCash => 'Main cash box';

  @override
  String get expenseFundingBank => 'Bank';

  @override
  String get expenseFundingMobileMoney => 'Mobile money';

  @override
  String get expenseRejectedUnknownType =>
      'the expense type does not exist for this school';

  @override
  String get expenseRejectedDateInFuture => 'the expense date is in the future';

  @override
  String get expenseRejectedPaidOnInFuture =>
      'the payment date is in the future';

  @override
  String get expenseRejectedForbidden =>
      'your account is not allowed to record this expense';

  @override
  String get expenseRejectedGeneric => 'the expense was not accepted';

  @override
  String expenseDetailEyebrow(String number) {
    return 'Expense $number';
  }

  @override
  String get expenseDetailEyebrowPending => 'Expense · no. pending';

  @override
  String get expenseDetailType => 'Type';

  @override
  String get expenseDetailSupplier => 'Supplier / payee';

  @override
  String get expenseDetailFunding => 'Source of funds';

  @override
  String get expenseDetailRecordedBy => 'Recorded by';

  @override
  String get expenseDetailDate => 'Expense date';

  @override
  String get expenseDetailPaidOn => 'Paid on';

  @override
  String get expenseDetailNumber => 'Number';

  @override
  String get expenseDetailNumberPending => 'Waiting for synchronisation';

  @override
  String get expenseDetailNoDescription => 'No description recorded.';

  @override
  String expenseDetailRejected(String reason) {
    return 'Rejected by the server: $reason. Edit the expense to fix it.';
  }

  @override
  String get expenseChainRequested => 'Requested';

  @override
  String get expenseChainAwaiting => 'awaiting';

  @override
  String get expenseChainNeverPaid => 'will not be paid';

  @override
  String get expenseSituationDecide =>
      'Yours to decide: approve, or refuse with a reason.';

  @override
  String get expenseSituationAwaitingDecision =>
      'Awaiting a decision from the approver.';

  @override
  String expenseRefusalReasonBy(String decider) {
    return 'Reason for refusal — $decider';
  }

  @override
  String get expenseGestureApprove => 'Approve';

  @override
  String get expenseGestureRefuse => 'Refuse';

  @override
  String get expenseGesturePay => 'Mark as paid';

  @override
  String get expenseGestureRetract => 'Withdraw';

  @override
  String get expenseGestureResubmit => 'Correct and resend';

  @override
  String get expenseGestureReopen => 'Undo the decision';

  @override
  String get expenseGestureRemind => 'Send a reminder';

  @override
  String get expenseGestureComment => 'Send';

  @override
  String get expenseRefusalTitle => 'Refuse the request';

  @override
  String get expenseRefusalReasonLabel => 'Reason for refusal (required)';

  @override
  String get expenseRefusalReasonHint =>
      'Tell the requester what is missing or blocking — they can correct it and resend.';

  @override
  String get expenseRefusalReasonMissing =>
      'A refusal without a reason leaves the requester with no way out.';

  @override
  String get expenseRefusalConfirm => 'Confirm the refusal';

  @override
  String get expenseRefusalSuggestionQuote =>
      'Quote missing: attach at least two offers before committing the spend again.';

  @override
  String get expenseRefusalSuggestionAmount =>
      'Too high for this budget line this month — reschedule to next term.';

  @override
  String get expenseRefusalSuggestionDuplicate =>
      'Already covered by an entry recorded last week.';

  @override
  String expenseToastApproved(String name) {
    return 'Request $name approved.';
  }

  @override
  String expenseToastRefused(String name) {
    return 'Request $name refused.';
  }

  @override
  String expenseToastPaid(String name) {
    return 'Expense $name marked as paid.';
  }

  @override
  String expenseToastRetracted(String name) {
    return 'Request $name withdrawn.';
  }

  @override
  String expenseToastResubmitted(String name) {
    return 'Request $name sent back for a decision.';
  }

  @override
  String expenseToastReopened(String name) {
    return 'Decision undone: $name is pending again.';
  }

  @override
  String expenseToastReminded(String name) {
    return 'Reminder sent for $name.';
  }

  @override
  String expenseToastCommented(String name) {
    return 'Message added to the thread for $name.';
  }

  @override
  String get expenseGestureVisa => 'Sign off';

  @override
  String get expenseGestureFlag => 'Flag';

  @override
  String get expenseGestureCancelDeclaration => 'Cancel the declaration';

  @override
  String expenseToastVisaed(String name) {
    return '$name signed off.';
  }

  @override
  String expenseToastFlagged(String name) {
    return '$name flagged.';
  }

  @override
  String expenseToastDeclarationCancelled(String name) {
    return 'Declaration $name cancelled.';
  }

  @override
  String get expenseModeLabel => 'This expense is';

  @override
  String get expenseModeSemantics => 'Expense mode';

  @override
  String get expenseModeDeclaration => 'Already paid';

  @override
  String get expenseModeAuthorization => 'For approval';

  @override
  String get expenseModeDeclarationHint =>
      'The money is already out: declare it with the voucher photo, and the promoter signs it off afterwards. To ask for approval before paying, choose “For approval”.';

  @override
  String get expenseModeAuthorizationHint =>
      'A request, approved before it is paid. If the money is already out, choose “Already paid”.';

  @override
  String get expenseDisbursedNowNotice =>
      'Paid now: the disbursement time is the moment you save it. It cannot be changed.';

  @override
  String expenseDisbursedRedeclaredNotice(String date, String time) {
    return 'Paid on $date at $time: the original disbursement time is kept.';
  }

  @override
  String get expenseVoucherLabel => 'Voucher photo';

  @override
  String get expenseVoucherAdd => 'Add the voucher photo';

  @override
  String get expenseVoucherReplace => 'Replace the photo';

  @override
  String get expenseVoucherRequired =>
      'The voucher photo is required to declare.';

  @override
  String expenseVoucherSize(int size) {
    return '$size KB';
  }

  @override
  String get expenseVoucherCaptureTitle => 'Payment voucher';

  @override
  String get expenseDeclarationNoteLabel => 'Approval received';

  @override
  String get expenseDeclarationNotePlaceholder =>
      'Promoter\'s approval by WhatsApp, in person…';

  @override
  String get expenseFormDeclareTitle => 'Declare an expense';

  @override
  String get expenseFormDeclareSubtitle =>
      'An expense already paid, for the promoter to sign off.';

  @override
  String get expenseFormDeclareSubmit => 'Declare';

  @override
  String expenseToastDeclared(String amount) {
    return 'Expense declared: $amount.';
  }

  @override
  String get expenseDeclareFailed =>
      'The declaration could not be saved on this device.';

  @override
  String expenseDeclaredAfterDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Declared $days days after the disbursement',
      one: 'Declared 1 day after the disbursement',
    );
    return '$_temp0';
  }

  @override
  String get expenseFlagTitle => 'Flag this declaration';

  @override
  String get expenseFlagDialogHint =>
      'The expense stays paid and counted in the cash register. The reason shows on its record, for the cashier.';

  @override
  String get expenseFlagReasonLabel => 'Reason for the flag';

  @override
  String get expenseFlagReasonHint => 'What is wrong, for the cashier';

  @override
  String get expenseFlagReasonMissing => 'A reason is required to flag.';

  @override
  String get expenseFlagConfirm => 'Flag';

  @override
  String get expenseFlagSuggestionQuote => 'Amount above the quote';

  @override
  String get expenseFlagSuggestionVoucher => 'Voucher unreadable or incomplete';

  @override
  String get expenseFlagSuggestionApproval =>
      'No approval given for this expense';

  @override
  String get expenseVisaPending => 'To sign off';

  @override
  String get expenseVisaVisaed => 'Signed off';

  @override
  String get expenseVisaFlagged => 'Flagged';

  @override
  String get expenseVisaFilterTitle => 'Sign-off';

  @override
  String get expenseVisaFilterAll => 'All';

  @override
  String get expenseStatusCancelled => 'Cancelled';

  @override
  String get expenseSyncToRegularize => 'To regularise';

  @override
  String get expenseVoucherMissingTitle => 'No voucher photo';

  @override
  String get expenseVoucherMissing =>
      'The server has no photo for this declaration.';

  @override
  String get expenseVoucherPdf => 'Voucher as PDF';

  @override
  String get expenseVisaNeedsVoucher =>
      'The voucher photo must have been loaded on this tablet before signing off.';

  @override
  String expenseFlaggedNote(String reason) {
    return 'Flagged: $reason';
  }

  @override
  String get expenseToRegularizeNote =>
      'The server refused this declaration: the money is out, but it is not recorded. Declare it again.';

  @override
  String get expenseCancelBlockedNote =>
      'The cash day is closed: this outflow can no longer be cancelled here, it is corrected by a cash adjustment.';

  @override
  String get expenseActionRedeclare => 'Declare again';

  @override
  String get expenseQueueTabRequests => 'Requests';

  @override
  String get expenseQueueTabVisa => 'To sign off';

  @override
  String expenseQueueTabVisaCount(int count) {
    return 'To sign off · $count';
  }

  @override
  String get expenseQueueVisaEmptyTitle => 'Nothing to sign off';

  @override
  String get expenseQueueVisaEmpty => 'Every declaration is signed off.';

  @override
  String get expenseGestureRefused =>
      'That gesture is no longer possible on this request: its state has changed.';

  @override
  String get expenseThreadComposerLabel => 'Add a comment';

  @override
  String get expenseThreadComposerHint =>
      'A detail, a question for the requester, a payment instruction…';

  @override
  String get expenseThreadPending => 'not sent yet';

  @override
  String get expenseThreadSendFailed =>
      'The message could not be written on this device. Try again.';

  @override
  String get expenseQueueTitle => 'Request approvals';

  @override
  String get expenseQueueSubtitle =>
      'The queue of pending requests, from the oldest to the most recent.';

  @override
  String get expenseQueueWaitingToday => 'today';

  @override
  String expenseQueueWaitingDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'for $count days',
      one: 'for 1 day',
    );
    return '$_temp0';
  }

  @override
  String expenseQueueReminderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders',
      one: '1 reminder',
    );
    return '$_temp0';
  }

  @override
  String expenseQueueDepositedOn(String date) {
    return 'Submitted on $date';
  }

  @override
  String get expenseQueueYou => 'you';

  @override
  String expenseQueueMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count msgs',
      one: '1 msg',
    );
    return '$_temp0';
  }

  @override
  String get expenseQueueSelectAll => 'Select all';

  @override
  String get expenseQueueSortTitle => 'Sort by';

  @override
  String get expenseQueueSortAge => 'Age';

  @override
  String get expenseQueueSortAmount => 'Amount';

  @override
  String get expenseQueueSortRequester => 'Requester';

  @override
  String get expenseQueueOrderNote =>
      'Delay shows up first: the queue opens on the request that has waited longest.';

  @override
  String get expenseQueueReadOnlyNote =>
      'You can see the queue but not decide. On your own requests you can still correct, withdraw or send a reminder.';

  @override
  String get expenseQueueStatPending => 'Awaiting a decision';

  @override
  String expenseQueueStatPendingSub(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count requests — nothing is committed until something is decided',
      one: '1 request — nothing is committed until something is decided',
      zero: 'no request',
    );
    return '$_temp0';
  }

  @override
  String get expenseQueueStatOverdue => 'Waiting 5 days or more';

  @override
  String expenseQueueStatOverdueSub(int days) {
    return 'the oldest has waited $days days';
  }

  @override
  String get expenseQueueStatNoOverdue => 'nothing overdue';

  @override
  String get expenseQueueStatReminded => 'Requests with a reminder';

  @override
  String get expenseQueueStatRemindedSub =>
      'the requester is waiting for an answer';

  @override
  String get expenseQueueStatNoReminder => 'no reminder';

  @override
  String get expenseQueueStatApproved => 'Approved, left to pay';

  @override
  String expenseQueueStatApprovedSub(String amount) {
    return '$amount already granted';
  }

  @override
  String get expenseQueueEmptyTitle => 'The queue is empty';

  @override
  String get expenseQueueEmptyMessage =>
      'No request is awaiting a decision: everything submitted has been settled.';

  @override
  String expenseQueueEmptyWithApproved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count approved expenses are',
      one: '1 approved expense is',
    );
    return 'No request is awaiting a decision. $_temp0 left to pay.';
  }

  @override
  String get expenseQueueOpenRequest => 'Open the request';

  @override
  String get expenseQueueOpenRegister => 'Open the register';

  @override
  String expenseQueueSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests selected',
      one: '1 request selected',
    );
    return '$_temp0';
  }

  @override
  String get expenseQueueDeselect => 'Deselect';

  @override
  String get expenseQueueApproveBatch => 'Approve as a batch';

  @override
  String get expenseQueueRefuseBatch => 'Refuse as a batch';

  @override
  String expenseQueueBatchReasonLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Shared reason for refusal — $count requests',
      one: 'Reason for refusal — 1 request',
    );
    return '$_temp0';
  }

  @override
  String get expenseQueueBatchReasonHint =>
      'The same reason will be written into every thread, with your name and the date.';

  @override
  String expenseQueueBatchConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confirm the refusal of $count requests',
      one: 'Confirm the refusal',
    );
    return '$_temp0';
  }

  @override
  String expenseQueueBatchDone(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count requests handled',
      one: '1 request handled',
    );
    return '$_temp0 · $amount';
  }

  @override
  String expenseQueueBatchPartial(int done, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done requests handled',
      one: '1 request handled',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed could not be',
      one: '1 could not be',
    );
    return '$_temp0 — $_temp1.';
  }

  @override
  String get expenseQueueBatchNone =>
      'No request could be handled: their state has changed.';

  @override
  String get expenseQueueApprovedTitle => 'Approved, awaiting payment';

  @override
  String expenseQueueApprovedSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count granted expenses',
      one: '1 granted expense',
    );
    return '$_temp0 — payment is recorded here or from the detail sheet.';
  }

  @override
  String expenseQueueApprovedOn(String date, String name) {
    return 'approved on $date by $name';
  }

  @override
  String get expenseQueueApprovedUndated =>
      'approved — this device does not know the decider yet';

  @override
  String expenseQueueSeeAllApproved(int count) {
    return 'See all $count approved expenses in the register';
  }

  @override
  String get expenseRejectedAlreadyDecided =>
      'a colleague had already settled it';

  @override
  String get expenseRejectedSelfApproval =>
      'one does not approve one\'s own request';

  @override
  String get expenseRejectedNotOwner => 'that gesture belongs to the requester';

  @override
  String get expenseRejectedReasonRequired => 'a refusal needs its reason';

  @override
  String get expenseRejectedOutOfOrder =>
      'an earlier gesture has not gone out yet';

  @override
  String get expenseRejectedStaffAdvanceForbidden =>
      'a staff advance needs payroll access';

  @override
  String get expenseRejectedStaffAdvanceDetails =>
      'the advance is missing its staff member or first deduction month';

  @override
  String get expenseRejectedStaffAdvanceInvalid =>
      'invalid advance: instalments or first deduction month';

  @override
  String get expenseRejectedStaffAdvanceLocked =>
      'an approved or paid advance can no longer be edited';

  @override
  String get expenseRejectedStaffAdvancePaid =>
      'a paid advance can be neither withdrawn nor deleted';

  @override
  String get expenseRejectedAdvanceMonthLocked =>
      'the first deduction month\'s payroll is already closed: pay again on a later month';

  @override
  String get expenseRejectedAdvanceDeducted =>
      'a deduction of this advance is already frozen';

  @override
  String get expenseRejectedAdvanceSignature =>
      'a cash advance needs the signed debt acknowledgement';

  @override
  String get expenseRejectedAdvanceProof =>
      'first deduction month in the past, or payment reference too short';

  @override
  String get expenseRejectedAdvanceCurrency =>
      'the advance currency is not the one of the staff member\'s contract';

  @override
  String get expenseRejectedAdvanceNoContract =>
      'the staff member has no contract that pays them';

  @override
  String expenseDetailGestureRejected(String reason) {
    return 'Gesture refused by the server: $reason. The request stayed as it was.';
  }

  @override
  String get expenseThreadRejected => 'not sent';

  @override
  String get expenseThreadTitle => 'Request thread';

  @override
  String expenseThreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
      zero: 'no message',
    );
    return '$_temp0';
  }

  @override
  String get expenseThreadEmpty =>
      'No message yet — every decision will be written here.';

  @override
  String get expenseThreadUnreadable =>
      'The thread could not be read on this device.';

  @override
  String get expenseActDeposit => 'Request submitted';

  @override
  String get expenseActReminder => 'Reminder';

  @override
  String get expenseActApproval => 'Approval';

  @override
  String get expenseActRefusal => 'Refusal';

  @override
  String get expenseActPayment => 'Payment recorded';

  @override
  String get expenseActRetraction => 'Request retracted';

  @override
  String get expenseActReopening => 'Decision cancelled';

  @override
  String get expenseActCorrection => 'Request corrected and resubmitted';

  @override
  String get expenseActEdit => 'Request edited';

  @override
  String get expenseActDeclaration => 'Expense declared';

  @override
  String get expenseActVisa => 'Sign-off';

  @override
  String get expenseActFlag => 'Flag';

  @override
  String get expenseFormCreateTitle => 'Record an operating expense';

  @override
  String get expenseFormCreateSubtitle =>
      'What the school paid out: a title, a type, an amount, a status.';

  @override
  String get expenseFormEditEyebrow => 'Edit the expense';

  @override
  String expenseFormEditSubtitle(String number) {
    return 'Expense $number';
  }

  @override
  String get expenseFormTitle => 'Expense title';

  @override
  String get expenseFormTitlePlaceholder => 'e.g. SNEL bill — August';

  @override
  String get expenseFormTitleRequired =>
      'A title is needed to find the expense again.';

  @override
  String get expenseFormDescription => 'Description (optional)';

  @override
  String get expenseFormDescriptionPlaceholder =>
      'Details useful for control: period covered, payee, invoice reference…';

  @override
  String get expenseFormType => 'Type';

  @override
  String get expenseFormDate => 'Expense date';

  @override
  String get expenseFormAmount => 'Amount';

  @override
  String get expenseFormAmountPlaceholderCdf => 'e.g. 250 000';

  @override
  String get expenseFormAmountPlaceholderUsd => 'e.g. 120';

  @override
  String get expenseFormAmountRequired => 'Enter the amount actually paid out.';

  @override
  String get expenseFormCurrency => 'Commitment currency';

  @override
  String expenseFormUsdHint(String amount, String rate) {
    return '≈ $amount at today\'s rate ($rate per \$1) — the recorded amount stays in francs.';
  }

  @override
  String get expenseFormFunding => 'Source of funds';

  @override
  String get expenseFormFundingNote =>
      'The source of funds is recorded for traceability, but it does not yet debit the cash balance of the Finance module.';

  @override
  String get expenseFormSupplier => 'Supplier / payee (optional)';

  @override
  String get expenseFormSupplierPlaceholder => 'e.g. SNEL, Papyrus bookshop…';

  @override
  String get expenseFormNoTypes =>
      'Expense types have not reached this device yet. Synchronise, then try again.';

  @override
  String expenseAdvancePayTitle(String amount) {
    return 'Pay out the advance · $amount';
  }

  @override
  String expenseAdvancePayApprovedBy(String name) {
    return 'Approved by $name';
  }

  @override
  String expenseAdvancePayMode(String mode) {
    return 'Mode: $mode';
  }

  @override
  String get expenseAdvancePayAcknowledged =>
      'The staff member signed the acknowledgement of debt';

  @override
  String get expenseAdvancePayReference =>
      'Transaction reference (at least 6 characters)';

  @override
  String get expenseAdvancePayFirstMonth => 'First deduction on the payroll of';

  @override
  String expenseAdvancePayConfirm(String amount) {
    return 'Pay out $amount';
  }

  @override
  String get expenseFormCancel => 'Cancel';

  @override
  String get expenseFormSaveCreate => 'Save the expense';

  @override
  String get expenseFormSaveEdit => 'Save changes';

  @override
  String get expenseEvolutionTitle => 'Spending over time';

  @override
  String expenseEvolutionByMonth(String detail) {
    return 'Month by month, over school year $detail';
  }

  @override
  String expenseEvolutionByDayOf(String detail) {
    return 'Day by day, over $detail';
  }

  @override
  String expenseEvolutionByDay(String detail) {
    return 'Day by day, $detail';
  }

  @override
  String expenseEvolutionLastSevenDays(String detail) {
    return 'The seven days up to $detail';
  }

  @override
  String get expenseEvolutionNoRate =>
      'No daily rate is published: amounts in francs and dollars do not add up, so the trend is not drawn. Totals per currency remain in the key figures.';

  @override
  String expenseEvolutionNoteRate(String rate) {
    return 'Each bar adds up the period\'s payments, read in dollars at today\'s rate ($rate per \$1). Recorded amounts stay in their commitment currency.';
  }

  @override
  String expenseEvolutionA11y(String detail) {
    return 'Spending over time, $detail';
  }

  @override
  String expenseMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      'other': 'Dec',
    });
    return '$_temp0';
  }

  @override
  String expenseWeekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      'other': 'Sun',
    });
    return '$_temp0';
  }

  @override
  String get expenseBreakdownTitle => 'Breakdown by type';

  @override
  String get expenseBreakdownSubtitle =>
      'Share of each cost item in the total paid out';

  @override
  String get expenseTopTypesTitle => 'The 5 costliest items';

  @override
  String get expenseTopTypesSubtitle =>
      'Tap an item to open it in the register';

  @override
  String expenseTopTypeA11y(String type) {
    return 'Open $type in the register';
  }

  @override
  String get expenseSharesByCountNote =>
      'Without a published daily rate, cost items compare by number of expenses: francs and dollars do not add up.';

  @override
  String expensePercent(int percent) {
    return '$percent%';
  }

  @override
  String get expenseInsightWhereTitle => 'Where the money goes';

  @override
  String expenseInsightWhereBody(String types, int percent) {
    return 'The top three items ($types) weigh $percent% of the total. That is where any cost negotiation happens.';
  }

  @override
  String expenseInsightWhereByCount(String types) {
    return 'The most frequent items: $types. Without a published rate, their weight in money does not compare across currencies.';
  }

  @override
  String expenseInsightWhereNone(String period) {
    return 'No cost item has moved yet in $period.';
  }

  @override
  String get expenseInsightRemainingTitle => 'What is left to pay';

  @override
  String expenseInsightUnpaidBody(int count, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses are still awaiting payment',
      one: '1 expense is still awaiting payment',
    );
    return '$_temp0, for $amount. The oldest dates from $date.';
  }

  @override
  String expenseInsightAllPaid(String period) {
    return 'Everything committed in $period has been paid. No supplier arrears.';
  }

  @override
  String get expenseInsightCurrencyTitle => 'Two-currency reading';

  @override
  String expenseInsightCurrencyBody(
    String francs,
    String dollars,
    String rate,
  ) {
    return '$francs were paid out in francs and $dollars in dollars. The total shown is a reading in dollars at today\'s rate ($rate per \$1), not an accounting conversion.';
  }

  @override
  String get expenseInsightNoRateBody =>
      'No daily rate is published: each amount stays in its currency and totals do not add up. The rate is published in Configuration.';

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
    return 'Amounts read in dollars at today\'s rate: $rate per \$1. A reading, not an accounting conversion — each expense stays in its currency.';
  }

  @override
  String get paymentCorrectionEntryTitle =>
      'Something wrong with this payment?';

  @override
  String get paymentCorrectionEntryHint =>
      'A payment is never edited or deleted: it is cancelled, and a new one takes its place. Works offline.';

  @override
  String get paymentCorrectionCancelAction => 'Cancel payment';

  @override
  String get paymentCorrectionCorrectAction => 'Correct';

  @override
  String get paymentCorrectionReasonLabel => 'Reason';

  @override
  String get paymentCorrectionReasonRefunded => 'Money returned to the payer';

  @override
  String get paymentCorrectionReasonDuplicate => 'Entered twice';

  @override
  String get paymentCorrectionReasonWrongDevice => 'Wrong tablet';

  @override
  String get paymentCorrectionReasonWrongAmount => 'Wrong amount';

  @override
  String get paymentCorrectionReasonWrongAllocation => 'Wrong instalments';

  @override
  String get paymentCorrectionReasonWrongStudent => 'Wrong student';

  @override
  String get paymentCorrectionReasonOther => 'Other';

  @override
  String get paymentCorrectionDetailLabel => 'Details (optional)';

  @override
  String get paymentCorrectionDetailRequiredLabel => 'Specify the reason';

  @override
  String get paymentCorrectionCashMovedLabel => 'Money actually changed hands';

  @override
  String get paymentCorrectionCashMovedHint =>
      'Tick only if money was returned or received. A typing mistake does not move any money.';

  @override
  String get paymentCorrectionCancelTitle => 'Cancel a payment';

  @override
  String get paymentCorrectionCancelIntro =>
      'Use this when the payment should never have existed. If it exists but is wrong, use Correct instead.';

  @override
  String get paymentCorrectionCancelConsequence =>
      'The payment leaves the balances and its instalments reopen. It stays in the list, struck through.';

  @override
  String get paymentCorrectionBack => 'Back';

  @override
  String get paymentCorrectionSavedOnTablet =>
      'Saved on this tablet. It will be sent automatically at the next sync.';

  @override
  String get paymentCorrectionCancelledDone => 'Payment cancelled';

  @override
  String get paymentCorrectionCorrectedDone => 'Payment corrected';

  @override
  String paymentCorrectionFailed(String reason) {
    return 'The correction was not saved: $reason';
  }

  @override
  String get paymentCorrectionCorrectEyebrow => 'Correct a payment';

  @override
  String get paymentCorrectionOriginLabel =>
      'Original payment · will be cancelled';

  @override
  String get paymentCorrectionSubmit => 'Cancel and replace';

  @override
  String paymentCorrectionConfirmTitle(String amount) {
    return 'Replace with $amount?';
  }

  @override
  String get paymentCorrectionConfirmNotice =>
      'The original payment will be cancelled, and this one will replace it.';

  @override
  String paymentCorrectionGap(String amount) {
    return 'Difference with the original: $amount';
  }

  @override
  String get paymentCorrectionNoChange =>
      'Change at least one thing. Otherwise, Cancel is the right gesture.';

  @override
  String get paymentCorrectionLoadFailed =>
      'This payment cannot be corrected from this tablet.';

  @override
  String get paymentCorrectionPendingBadge => 'Cancelled · to sync';

  @override
  String get paymentCorrectionLocalBadge => 'Cancelled on this tablet';

  @override
  String get paymentCorrectionRejectedBadge => 'Correction refused';

  @override
  String get paymentCorrectionReplacementBadge => 'Replaces a payment';

  @override
  String paymentCorrectionPendingNotice(String reason) {
    return 'Cancellation waiting to sync. Reason: $reason';
  }

  @override
  String paymentCorrectionLocalNotice(String reason) {
    return 'Cancelled on this tablet. Reason: $reason';
  }

  @override
  String paymentCorrectionRejectedNotice(String code) {
    return 'The correction was refused ($code). The payment counts again.';
  }

  @override
  String get paymentCorrectionAlreadyCorrectedNotice =>
      'This payment was already corrected from another device. The replacement entered here was removed: if its ticket was handed over, it is no longer valid.';

  @override
  String get paymentCorrectionReplacementNotice =>
      'This payment cancels and replaces a corrected payment.';

  @override
  String paymentServerCancelledNotice(String date) {
    return 'Payment cancelled on $date.';
  }

  @override
  String paymentServerCancelledByNotice(String date, String name) {
    return 'Payment cancelled on $date by $name.';
  }

  @override
  String paymentCancellationMotive(String motive) {
    return 'Reason: $motive';
  }

  @override
  String get paymentCorrectionStudentLabel => 'Student';

  @override
  String get paymentCorrectionChangeStudent => 'Change';

  @override
  String get paymentCorrectionRestoreStudent => 'Restore';

  @override
  String get paymentCorrectionStudentSearchLabel =>
      'Search a student: last, middle or first name';

  @override
  String get paymentCorrectionStudentNoResult =>
      'No student matches. Check the spelling.';

  @override
  String paymentCorrectionMovedFrom(String name) {
    return 'The payment will be moved from $name.';
  }

  @override
  String paymentCorrectionTargetSettled(String name) {
    return 'All of $name\'s fees are settled. Choose another student, or use Cancel.';
  }

  @override
  String get paymentCorrectionTargetLoadFailed =>
      'This student\'s fees could not be read.';

  @override
  String get facturationPaymentPrintTicketPrimary => 'Print the ticket';

  @override
  String get documentCaptureScan => 'Scan';

  @override
  String get documentCaptureScanHint =>
      'Photograph the document with the camera';

  @override
  String get documentCaptureImportImage => 'Import a photo';

  @override
  String get documentCaptureImportImageHint =>
      'Choose an image already on the tablet';

  @override
  String get documentCaptureImportPdf => 'Import a PDF';

  @override
  String get documentCaptureImportPdfHint =>
      'Choose a PDF already on the tablet';

  @override
  String documentCaptureLimits(int maxMegabytes) {
    return 'JPEG, PNG or PDF · $maxMegabytes MB max';
  }

  @override
  String get documentCaptureCameraUnavailable =>
      'The camera is not available on this tablet. Import a file instead.';

  @override
  String documentCaptureTooLarge(int maxMegabytes) {
    return 'This file is larger than $maxMegabytes MB. Choose a lighter one.';
  }

  @override
  String get documentCaptureUnsupported =>
      'Only JPEG, PNG and PDF files are accepted.';

  @override
  String get documentCaptureReadError =>
      'The file could not be read. Try again.';

  @override
  String get staffFileTitle => 'Staff file';

  @override
  String get staffFileSubtitle =>
      'Everyone who works at the school: teachers, administrative and support staff.';

  @override
  String get staffSearchLabel => 'Search';

  @override
  String get staffSearchPlaceholder =>
      'Name, middle name, first name, staff number or job';

  @override
  String get staffCategoryLabel => 'Category';

  @override
  String get staffCategoryAll => 'All categories';

  @override
  String get staffCategoryTeacher => 'Teacher';

  @override
  String get staffCategoryAdministrative => 'Administrative';

  @override
  String get staffCategorySupport => 'Support';

  @override
  String get collectionViewLabel => 'View';

  @override
  String get collectionViewGrid => 'Cards';

  @override
  String get collectionViewList => 'List';

  @override
  String get staffContractLabel => 'Contract';

  @override
  String get staffContractPermanent => 'Permanent';

  @override
  String get staffContractVacataire => 'Part-time';

  @override
  String get staffContractConventionne => 'State-paid';

  @override
  String get staffContractNone => 'No contract yet';

  @override
  String get staffDossierComplete => 'File complete';

  @override
  String staffDossierProgress(int done, int total) {
    return '$done/$total documents';
  }

  @override
  String get staffNumberPending => 'Staff number pending';

  @override
  String get recordSyncSynced => 'Synced';

  @override
  String get recordSyncPending => 'On this tablet';

  @override
  String get recordSyncFailed => 'Not sent';

  @override
  String get staffTableAgent => 'Staff member';

  @override
  String get staffTableJob => 'Job';

  @override
  String get staffTableDossier => 'File';

  @override
  String get staffTableSync => 'Sync';

  @override
  String get staffEmptyFileTitle => 'No staff in the file';

  @override
  String get staffEmptySearchTitle => 'No staff member found';

  @override
  String get staffErrorNetworkTitle => 'No connection';

  @override
  String get staffErrorNetwork =>
      'The network is unavailable. Try again once connected.';

  @override
  String get staffErrorStorageTitle => 'Cannot read the file';

  @override
  String get staffErrorStorage =>
      'The staff file could not be read on this tablet. Try again; if it keeps failing, contact support.';

  @override
  String get staffErrorForbiddenTitle => 'Access denied';

  @override
  String get staffErrorForbidden =>
      'Your profile does not allow you to view staff records.';

  @override
  String get staffErrorUnauthorizedTitle => 'Session expired';

  @override
  String get staffErrorUnauthorized =>
      'Offline entries stay on this tablet; sign in again to send them.';

  @override
  String get staffErrorRetry => 'Try again';

  @override
  String get staffErrorReconnect => 'Sign in again';

  @override
  String staffErrorIncidentCode(String code) {
    return 'Incident code: $code';
  }

  @override
  String get staffAgentNew => 'New staff member';

  @override
  String staffAgentStepEyebrow(int step, int total) {
    return 'New staff member · step $step of $total';
  }

  @override
  String get staffAgentEditEyebrow => 'Editing the profile';

  @override
  String get staffStepIdentity => 'Identity & contacts';

  @override
  String get staffStepAddress => 'Address';

  @override
  String get staffStepJob => 'Job & contract';

  @override
  String get staffStepDocuments => 'Diplomas & documents';

  @override
  String get staffBlockIdentification => 'Identification';

  @override
  String get staffBlockIdentificationHint =>
      'As written on the identity document';

  @override
  String get staffBlockContacts => 'Contacts';

  @override
  String get staffFieldLastName => 'Last name';

  @override
  String get staffFieldMiddleName => 'Middle name';

  @override
  String get staffFieldFirstName => 'First name';

  @override
  String get staffFieldSex => 'Sex';

  @override
  String get staffSexMale => 'Male';

  @override
  String get staffSexFemale => 'Female';

  @override
  String get staffFieldBirthDate => 'Date of birth';

  @override
  String get staffFieldPhone => 'Phone';

  @override
  String get staffFieldEmail => 'Email';

  @override
  String get staffFieldStaffNumber => 'Staff number';

  @override
  String get staffBlockAddress => 'Home address';

  @override
  String get staffBlockAddressHint =>
      'District, municipality then neighbourhood — the postcode follows';

  @override
  String get staffFieldCity => 'City';

  @override
  String get staffFieldDistrict => 'District';

  @override
  String get staffFieldMunicipality => 'Municipality';

  @override
  String get staffFieldNeighborhood => 'Neighbourhood';

  @override
  String get staffFieldAddress => 'Address details';

  @override
  String get staffFieldAddressPlaceholder => 'Number and street, landmark…';

  @override
  String get staffPickDistrictFirst => 'Choose a district first';

  @override
  String get staffPickMunicipalityFirst => 'Choose a municipality first';

  @override
  String get staffBlockJob => 'Job';

  @override
  String get staffBlockJobHint => 'What the staff member does at the school';

  @override
  String get staffFieldCategory => 'Category';

  @override
  String get staffFieldGrade => 'Grade';

  @override
  String get staffFieldGradeHint => 'E.g. L2, G3, A2';

  @override
  String get staffFieldJob => 'Job';

  @override
  String get staffPickCategoryFirst => 'Choose a category first';

  @override
  String get staffFieldEntryDate => 'Start date';

  @override
  String staffSeniority(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years of service',
      one: '1 year of service',
      zero: 'Less than a year of service',
    );
    return '$_temp0';
  }

  @override
  String get staffFieldBranches => 'Subjects';

  @override
  String get staffBranchAdd => 'Add a subject';

  @override
  String get staffBranchPlaceholder => 'E.g. Mathematics';

  @override
  String get staffBranchAddAction => 'Add';

  @override
  String get staffValueNotSet => 'Not provided';

  @override
  String get staffBlockDiplomas => 'Diplomas';

  @override
  String get staffBlockDiplomasHint => 'From the highest to the oldest';

  @override
  String get staffBlockDiplomasCreateHint =>
      'Optional now — the file can be completed later';

  @override
  String get staffFieldDiplomaLevel => 'Level';

  @override
  String get staffFieldDiplomaTitle => 'Title';

  @override
  String get staffFieldDiplomaInstitution => 'Institution';

  @override
  String get staffFieldDiplomaYear => 'Year';

  @override
  String get staffDiplomaAdd => 'Add a diploma';

  @override
  String get staffDiplomaRemove => 'Remove this diploma';

  @override
  String get staffDiplomasNone => 'No diploma recorded';

  @override
  String get staffFieldRequired => 'Required field';

  @override
  String get staffFieldPhoneIncomplete =>
      'Incomplete number (+243 and 9 digits)';

  @override
  String get staffFieldEmailInvalid => 'Invalid email address';

  @override
  String get staffFieldDateInFuture => 'The date cannot be in the future';

  @override
  String get staffFieldDiplomaIncomplete =>
      'A diploma needs a level and a title';

  @override
  String get staffDuplicateWarning =>
      'A staff member already has this full name — check it is not a duplicate.';

  @override
  String staffErrorsToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fields to fix',
      one: '1 field to fix',
    );
    return '$_temp0';
  }

  @override
  String get staffActionPrevious => 'Previous';

  @override
  String get staffActionNext => 'Next';

  @override
  String get staffActionCreate => 'Save the staff member';

  @override
  String get staffActionCancel => 'Cancel';

  @override
  String get staffActionSave => 'Save';

  @override
  String get staffActionEdit => 'Edit profile';

  @override
  String get staffActionBack => 'Back';

  @override
  String get staffActionNewAgent => 'New staff member';

  @override
  String get staffActionAddFirst => 'Add the first staff member';

  @override
  String get staffActionCreateFromSearch => 'Create this staff member';

  @override
  String staffSavedCreated(String name) {
    return '$name added to the file';
  }

  @override
  String get staffSavedUpdated => 'Record updated';

  @override
  String get staffSaveError =>
      'The record could not be saved on this tablet. Try again.';

  @override
  String get discardChangesTitle => 'Discard your changes?';

  @override
  String get staffDiscardMessage => 'The changes to this record will be lost.';

  @override
  String get discardChangesConfirm => 'Discard';

  @override
  String get discardChangesKeep => 'Keep editing';

  @override
  String get discardChangesMessage => 'What you entered will be lost.';

  @override
  String get evalSaisieDiscardMessage =>
      'The marks entered and not saved will be lost.';

  @override
  String get communicationEditorDiscardMessage =>
      'The announcement being written is not saved. Your changes will be lost.';

  @override
  String get staffBlockContract => 'Contract';

  @override
  String get staffBlockContractHint =>
      'A new contract takes over from the previous one on its effective date; the previous one stays in the history.';

  @override
  String get staffContractAdd => 'New contract';

  @override
  String get staffContractAddTitle => 'New contract';

  @override
  String get staffContractAddSubmit => 'Record the contract';

  @override
  String get staffContractCorrect => 'Correct';

  @override
  String get staffContractCorrectTitle => 'Correct a period';

  @override
  String get staffContractCorrectSubmit => 'Replace the period';

  @override
  String get staffContractCancelOnly => 'Cancel only';

  @override
  String get staffInitialContractHint =>
      'Optional: choose a status to set the contract with the record. Without a status, the staff member is saved as \"contract to set\".';

  @override
  String get staffInitialContractNoRight =>
      'The contract will be set by whoever manages payroll, once the record is saved.';

  @override
  String get staffContractSectionKind => 'Status';

  @override
  String get staffContractSectionPay => 'Pay';

  @override
  String get staffContractSectionPeriod => 'Period';

  @override
  String get staffContractPayPending =>
      'Choose a status first: the pay depends on it.';

  @override
  String get staffContractPayModeHint =>
      'Hourly: a rate per hour worked. Monthly flat: a fixed amount each month.';

  @override
  String get staffContractPeriodHint =>
      'Without an end date, it stays in force until the next contract.';

  @override
  String staffContractRecap(String summary) {
    return 'Will be set: $summary';
  }

  @override
  String get staffInitialContractSkip => 'Save without a contract';

  @override
  String get staffContractNoneYet =>
      'No contract: this staff member has no contract yet.';

  @override
  String get staffContractCurrent => 'Current';

  @override
  String staffContractFrom(String from) {
    return 'Since $from';
  }

  @override
  String staffContractBetween(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String staffContractRejected(String reason) {
    return 'Rejected by the server: $reason';
  }

  @override
  String get staffContractAmountRequired =>
      'An amount is required for this contract.';

  @override
  String get staffContractAmountInvalid => 'Invalid amount.';

  @override
  String get staffContractSecopeRequired => 'The SECOPE number is required.';

  @override
  String get staffContractEndBeforeStart =>
      'The end date is before the start date.';

  @override
  String get staffContractReasonRequired => 'Say what was wrong.';

  @override
  String get staffContractPermanentHint => 'School employee, paid monthly.';

  @override
  String get staffContractVacataireHint =>
      'Paid by the hour or a monthly flat fee.';

  @override
  String get staffContractConventionneHint =>
      'Paid by the State (SECOPE), with an optional local bonus.';

  @override
  String get staffContractSaved => 'Contract saved on the tablet.';

  @override
  String get staffContractSaveFailed => 'The contract could not be saved.';

  @override
  String get staffFieldPayMode => 'Pay mode';

  @override
  String get staffPayModeHourly => 'Hourly';

  @override
  String get staffPayModeFlat => 'Monthly flat fee';

  @override
  String get staffFieldEffectiveFrom => 'Effective from';

  @override
  String get staffFieldEndsOn => 'Ends on (optional)';

  @override
  String get staffFieldSalary => 'Monthly salary';

  @override
  String get staffFieldHourlyRate => 'Hourly rate';

  @override
  String get staffFieldMonthlyFlat => 'Monthly flat fee';

  @override
  String get staffFieldBonusCurrency => 'Bonus currency';

  @override
  String get staffFieldCurrency => 'Currency';

  @override
  String get staffFieldSecope => 'SECOPE number';

  @override
  String get staffFieldBonus => 'Local bonus (optional)';

  @override
  String get staffFieldCorrectionReason => 'Reason for the correction';

  @override
  String staffPaySalary(String amount) {
    return 'Salary: $amount';
  }

  @override
  String staffPayHourlyRate(String amount) {
    return 'Hourly rate: $amount';
  }

  @override
  String staffPayMonthlyFlat(String amount) {
    return 'Flat fee: $amount';
  }

  @override
  String staffPaySecope(String number) {
    return 'SECOPE: $number';
  }

  @override
  String staffPayBonus(String amount) {
    return 'Bonus: $amount';
  }

  @override
  String get staffBlockDossier => 'File documents';

  @override
  String get staffBlockDossierHint =>
      'Those the contract requires, then the others';

  @override
  String get staffDossierUnknown =>
      'The document list has not reached this tablet yet.';

  @override
  String get staffDocumentRequired => 'Required';

  @override
  String get staffDocumentOptional => 'Optional';

  @override
  String get staffDocumentMissing => 'To be filed';

  @override
  String staffDocumentFiled(String date) {
    return 'Filed on $date';
  }

  @override
  String staffDocumentRejected(String reason) {
    return 'Rejected: $reason';
  }

  @override
  String get staffDocumentWaitingMember =>
      'Waiting for the staff record to be sent';

  @override
  String get staffDocumentPending => 'Waiting to be sent';

  @override
  String get staffDocumentView => 'View';

  @override
  String get staffDocumentAdd => 'File';

  @override
  String get staffDocumentReplace => 'Replace';

  @override
  String staffDocumentCaptureTitle(String label) {
    return 'File: $label';
  }

  @override
  String get staffDocumentSaved => 'Document saved on the tablet.';

  @override
  String get staffDocumentSaveFailed => 'The document could not be saved.';

  @override
  String get staffDocumentOpenFailed =>
      'Document unavailable: it is not on this tablet and the server did not return it.';

  @override
  String get staffDocumentOpenOffline =>
      'Offline: this document is not on the tablet yet.';

  @override
  String get staffDocumentOpenForbidden =>
      'This account is not allowed to read this document.';

  @override
  String get staffDocumentOpenCorrupt =>
      'The document received does not match its fingerprint: it is neither shown nor kept.';

  @override
  String get staffSaveNoSession => 'No open session: sign in again to save.';

  @override
  String get staffDossierLoading => 'Loading file documents';

  @override
  String get staffContractCancelConfirmTitle => 'Cancel this period?';

  @override
  String get staffContractCancelConfirmMessage =>
      'It will leave the calculation, with no replacement. The change is sent to the server and cannot be undone from the tablet.';

  @override
  String get staffContractCancelConfirmKeep => 'Go back';

  @override
  String get staffFileNotYetSynced =>
      'The staff file has not reached this tablet yet. You can already create staff members: the others will appear at the next connection.';

  @override
  String get accueilStaffAttendanceShort => 'Attendance';

  @override
  String get staffAttendanceTabAgent => 'Monthly sheet';

  @override
  String presenceMarkBadgeToMark(int count) {
    return '$count to mark';
  }

  @override
  String get presenceMarkBadgeValidated => 'Validated';

  @override
  String get presenceMarkBadgeToClose => 'To close';

  @override
  String get presenceMarkBadgeClosed => 'Closed';

  @override
  String get staffAttendanceEyebrowToday => 'Daily register';

  @override
  String get staffAttendanceEyebrowPast => 'Register — past day';

  @override
  String get presenceMarkGoToday => 'Today';

  @override
  String get presenceMarkPreviousDay => 'Previous day';

  @override
  String get presenceMarkPickDay => 'Pick a day';

  @override
  String get presenceMarkReviewUnmarked => 'Show in the register';

  @override
  String presenceMarkUnmarkedListTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people not marked yet',
      one: '1 person not marked yet',
    );
    return '$_temp0';
  }

  @override
  String get presenceMarkUnmarkedKeep => 'Leave them unmarked';

  @override
  String get presenceMarkUnmarkedMarkPresent => 'Mark them present';

  @override
  String get presenceMarkUnmarkedChoiceLabel =>
      'What about the unmarked people?';

  @override
  String get presenceMarkUnmarkedChoiceHint =>
      'First choose what happens to the unmarked people.';

  @override
  String get presenceMarkLeaveConfirm => 'Leave without validating';

  @override
  String get presenceMarkLeaveStay => 'Stay';

  @override
  String get presenceMarkLeaveEyebrow => 'Before you leave';

  @override
  String get presenceMarkLeaveValidate => 'Validate and leave';

  @override
  String presenceMarkBulkLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mark the $count unmarked',
      one: 'Mark 1 unmarked',
    );
    return '$_temp0';
  }

  @override
  String get presenceMarkBulkPresent => 'Present on time';

  @override
  String get presenceMarkBulkAbsent => 'Absent';

  @override
  String get presenceMarkBulkEyebrow => 'Bulk marking';

  @override
  String presenceMarkBulkAbsentTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mark $count people absent?',
      one: 'Mark 1 person absent?',
    );
    return '$_temp0';
  }

  @override
  String get presenceMarkBulkAbsentBody =>
      'Only the unmarked people shown are affected; each absence will still need its own justification.';

  @override
  String get presenceMarkBulkAbsentConfirm => 'Mark absent';

  @override
  String staffAttendanceLeaveTitle(String day) {
    return 'The report for $day is not validated';
  }

  @override
  String staffAttendanceLeaveMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Your marks are saved. Until the report is validated, the day stays open to changes. $count staff members are not marked yet.',
      one:
          'Your marks are saved. Until the report is validated, the day stays open to changes. 1 staff member is not marked yet.',
      zero:
          'Your marks are saved. Until the report is validated, the day stays open to changes.',
    );
    return '$_temp0';
  }

  @override
  String classPresenceLeaveTitle(String day, String classroom) {
    return 'The roll call of $day · $classroom is not validated';
  }

  @override
  String classPresenceLeaveMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Your marks are kept on the tablet; the roll call is only sent once validated. $count students are not marked yet.',
      one:
          'Your marks are kept on the tablet; the roll call is only sent once validated. 1 student is not marked yet.',
      zero:
          'Your marks are kept on the tablet; the roll call is only sent once validated.',
    );
    return '$_temp0';
  }

  @override
  String get presenceMarkNextDay => 'Next day';

  @override
  String presenceMarkSettingsPill(String start, int tolerance) {
    return 'Start $start · tolerance $tolerance min';
  }

  @override
  String presenceMarkProgress(int marked, int total) {
    return '$marked / $total';
  }

  @override
  String presenceMarkOnTablet(int count) {
    return '$count on the tablet';
  }

  @override
  String get staffAttendanceValidateReport => 'Validate the report';

  @override
  String get presenceMarkFilterAll => 'All';

  @override
  String get presenceMarkFilterPresent => 'Present';

  @override
  String get presenceMarkFilterLate => 'Late';

  @override
  String get presenceMarkFilterAbsent => 'Absent';

  @override
  String get presenceMarkStatusNone => 'To mark';

  @override
  String get presenceMarkStatusPresent => 'Present';

  @override
  String get presenceMarkStatusLate => 'Late';

  @override
  String get presenceMarkStatusAbsent => 'Absent';

  @override
  String get staffAttendanceSearchLabel => 'Search a staff member';

  @override
  String get staffAttendanceSearchPlaceholder =>
      'Name, middle name, first name, job';

  @override
  String get presenceMarkLegendGrid => 'Tap a card: Present › Late › Absent';

  @override
  String get presenceMarkLegendList =>
      'Tap a status (tap it again to clear it)';

  @override
  String presenceMarkToJustify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incidents to justify',
      one: '1 incident to justify',
    );
    return '$_temp0';
  }

  @override
  String presenceMarkLateDetail(int minutes, String start) {
    return '+$minutes min after $start';
  }

  @override
  String get presenceMarkAbsenceJustified => 'Justified absence';

  @override
  String get presenceMarkAbsenceUnjustified => 'Unjustified absence';

  @override
  String get presenceMarkOnTime => 'On time';

  @override
  String get presenceMarkOnTimeShort => 'On time';

  @override
  String get presenceMarkNotMarked => 'Not marked';

  @override
  String get presenceMarkDeparture => 'Departure';

  @override
  String get presenceMarkArrival => 'Arrival';

  @override
  String get presenceMarkJustify => 'Justify';

  @override
  String get presenceMarkRetry => 'Retry';

  @override
  String get presenceMarkClearTooltip => 'Clear the status (back to mark)';

  @override
  String get presenceMarkClearHint => 'Tap again to clear the status';

  @override
  String get staffAttendanceHourlyBadge => 'HOURLY';

  @override
  String presenceMarkHours(int hours) {
    return '$hours h';
  }

  @override
  String get staffAttendanceHoursLess => 'One hour less';

  @override
  String get staffAttendanceHoursMore => 'One hour more';

  @override
  String get staffAttendanceColAgent => 'Staff member';

  @override
  String get presenceMarkColStatus => 'Status';

  @override
  String get staffAttendanceColTimes => 'Arrival · departure';

  @override
  String get staffAttendanceColHours => 'Hours';

  @override
  String get presenceMarkColLate => 'Lateness · justification';

  @override
  String presenceMarkTimeArrivalTitle(String name) {
    return 'Arrival time — $name';
  }

  @override
  String presenceMarkTimeDepartureTitle(String name) {
    return 'Departure time — $name';
  }

  @override
  String get presenceMarkTimeField => 'Time (HH:MM)';

  @override
  String get presenceMarkTimeInvalid => 'Enter a time between 00:00 and 23:59.';

  @override
  String get presenceMarkTimeNow => 'Now';

  @override
  String get presenceMarkTimeStart => 'Start of classes';

  @override
  String presenceMarkTimePlus(int minutes) {
    return '+$minutes min';
  }

  @override
  String get presenceMarkTimeClear => 'Clear the departure';

  @override
  String presenceMarkPreviewLate(int minutes, String start, int tolerance) {
    return 'Marked late by $minutes min (start $start, tolerance $tolerance min)';
  }

  @override
  String presenceMarkPreviewOnTime(String until) {
    return 'Marked present on time (until $until)';
  }

  @override
  String get presenceMarkCancel => 'Cancel';

  @override
  String get presenceMarkSave => 'Save';

  @override
  String presenceMarkJustifyTitle(String name) {
    return 'Justify — $name';
  }

  @override
  String get presenceMarkReasonLabel => 'Reason';

  @override
  String get staffAttendanceReasonIllness => 'Illness';

  @override
  String get staffAttendanceReasonTransport => 'Transport / traffic';

  @override
  String get staffAttendanceReasonBereavement => 'Bereavement';

  @override
  String get staffAttendanceReasonFamily => 'Family reason';

  @override
  String get staffAttendanceReasonMission => 'Work assignment';

  @override
  String get staffAttendanceReasonTraining => 'Training';

  @override
  String get staffAttendanceReasonOther => 'Other';

  @override
  String get presenceMarkNoteLabel => 'Details';

  @override
  String get presenceMarkNotePlaceholder =>
      'e.g. medical certificate handed in tomorrow';

  @override
  String get presenceMarkRemoveJustification => 'Remove the justification';

  @override
  String get presenceMarkSettingsTitle => 'Attendance settings';

  @override
  String get presenceMarkSettingsStart => 'Start of classes';

  @override
  String get presenceMarkSettingsTolerance => 'Tolerance';

  @override
  String presenceMarkMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String presenceMarkSettingsRule(String until, String start) {
    return 'An arrival after $until is late, counted from $start.';
  }

  @override
  String get presenceMarkSettingsComing => 'Applies to future marks.';

  @override
  String get staffAttendanceReportTitle => 'Validate the daily report';

  @override
  String get presenceMarkReportUnmarkedReminder =>
      'Left unmarked, they will be counted present by default when the month is closed.';

  @override
  String presenceMarkReportUnjustified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count latenesses or absences without justification',
      one: '1 lateness or absence without justification',
    );
    return '$_temp0';
  }

  @override
  String get staffAttendanceReportLock =>
      'Validating locks the day: the report must be reopened to correct a mark.';

  @override
  String get staffAttendanceReportConfirm => 'Validate';

  @override
  String get staffAttendanceValidatedTitle =>
      'Daily report validated — marks locked';

  @override
  String get presenceMarkValidatedBadge => 'Validated';

  @override
  String presenceMarkValidatedBy(String name, String when) {
    return 'By $name · $when';
  }

  @override
  String get presenceMarkReopen => 'Reopen';

  @override
  String get staffAttendanceMonthClosedBanner => 'Month closed — marks locked';

  @override
  String get staffAttendanceAgentPicker => 'Search · First name Last name';

  @override
  String get presenceMarkPreviousMonth => 'Previous month';

  @override
  String get presenceMarkNextMonth => 'Next month';

  @override
  String get presenceMarkCurrentMonth => 'Back to the current month';

  @override
  String get presenceMarkKpiPresences => 'Attendance';

  @override
  String presenceMarkKpiRatio(int value, int days) {
    return '$value / $days';
  }

  @override
  String get presenceMarkKpiLates => 'Late arrivals';

  @override
  String presenceMarkKpiLatesDetail(int minutes, int unjustified) {
    return '$minutes min · $unjustified unjustified';
  }

  @override
  String get presenceMarkKpiAbsences => 'Absences';

  @override
  String presenceMarkKpiAbsencesDetail(int justified, int unjustified) {
    return '$justified E · $unjustified U';
  }

  @override
  String get presenceMarkKpiNotMarked => 'Not marked';

  @override
  String get staffAttendanceKpiHours => 'Hours worked';

  @override
  String get presenceMarkIncidentsTitle =>
      'Late arrivals and absences this month';

  @override
  String get presenceMarkNoIncidents =>
      'No late arrival or absence this month.';

  @override
  String get presenceMarkUnjustified => 'Unjustified';

  @override
  String presenceMarkHolidayTitle(String month) {
    return 'Holidays — $month';
  }

  @override
  String get presenceMarkHolidayMessage => 'No school day this month.';

  @override
  String get staffAttendanceRecapColContract => 'Contract';

  @override
  String get staffAttendanceRecapColHours => 'Hourly';

  @override
  String get staffAttendanceRecapColSync => 'Sync';

  @override
  String get presenceMarkTotalRate => 'Attendance rate';

  @override
  String get staffAttendanceTotalHours => 'Hourly work';

  @override
  String get presenceMarkTotalUnjustified => 'Unjustified absences';

  @override
  String get presenceMarkTotalNotMarked => 'Days not marked';

  @override
  String get staffAttendanceClose => 'Close the month';

  @override
  String staffAttendanceCloseTitle(String month) {
    return 'Close $month?';
  }

  @override
  String staffAttendanceCloseHours(String hours) {
    return '$hours of hourly work, which Payroll reads from the marks';
  }

  @override
  String staffAttendanceCloseAbsences(int count) {
    return '$count unexcused absences, shown on the payslip';
  }

  @override
  String staffAttendanceCloseLates(int minutes) {
    return '$minutes min late, for information';
  }

  @override
  String staffAttendanceCloseNotMarked(int count) {
    return '$count staff-days without marks: an unmarked day of hourly staff pays 0 h';
  }

  @override
  String get presenceMarkCloseIrreversible =>
      'Closing locks the month: it cannot be reopened from the tablet.';

  @override
  String get staffAttendanceCloseConfirm => 'Close';

  @override
  String get staffAttendanceEmptyTitle => 'No staff member to mark';

  @override
  String get staffAttendanceEmptyMessage =>
      'The staff file is empty on this tablet.';

  @override
  String get staffAttendanceOpenStaffFile => 'Open the staff file';

  @override
  String get staffAttendanceEmptyFilterTitle =>
      'No staff member in this filter';

  @override
  String get presenceMarkAllMarked => 'Everyone is marked';

  @override
  String get presenceMarkShowAll => 'Show all';

  @override
  String get staffAttendanceRecapEmptyFilter => 'No staff member found';

  @override
  String staffAttendanceToastRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff members marked present',
      one: '1 staff member marked present',
    );
    return '$_temp0';
  }

  @override
  String staffAttendanceToastRemainingAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff members marked absent',
      one: '1 staff member marked absent',
    );
    return '$_temp0';
  }

  @override
  String staffAttendanceResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff members',
      one: '1 staff member',
    );
    return '$_temp0';
  }

  @override
  String presenceMarkToastCleared(String name) {
    return '$name back to mark';
  }

  @override
  String presenceMarkToastJustified(String name) {
    return 'Justification saved — $name';
  }

  @override
  String presenceMarkToastJustificationRemoved(String name) {
    return 'Justification removed — $name';
  }

  @override
  String get staffAttendanceToastSettings => 'Settings saved';

  @override
  String get staffAttendanceToastValidated => 'Daily report validated';

  @override
  String get staffAttendanceToastReopened =>
      'Report reopened: the day can be edited again';

  @override
  String get staffAttendanceToastDayFrozen =>
      'Daily report validated — reopen it to change a mark';

  @override
  String get staffAttendanceToastMonthFrozen =>
      'Month closed: its marks can no longer change';

  @override
  String staffAttendanceToastClosed(String month) {
    return '$month closed';
  }

  @override
  String get presenceMarkToastWriteFailed =>
      'The mark could not be saved on the tablet.';

  @override
  String get staffAttendanceRefusedDayLocked =>
      'Refused: day already validated';

  @override
  String get staffAttendanceRefusedMonthClosed => 'Refused: month closed';

  @override
  String get staffAttendanceRefused => 'Sending refused';

  @override
  String get staffAttendanceForbidden =>
      'Only the school management and the prefect or deputy head (academic administration account) mark staff attendance.';

  @override
  String get staffAttendanceValidationRefused =>
      'The server refused to validate the report: the day can still be edited. Validate it again once the cause is fixed.';

  @override
  String presenceMarkHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String get presenceMarkReasonRequired => 'Reason *';

  @override
  String get presenceMarkDismiss => 'Close';

  @override
  String presenceMarkStartTooLate(String latest) {
    return 'Classes start at $latest at the latest.';
  }

  @override
  String get subMenuPayroll => 'Payroll';

  @override
  String get payrollTabLedger => 'Payroll ledger';

  @override
  String get payrollArrearsTitle => 'Salary arrears';

  @override
  String get payrollArrearsDebt => 'Salary debt';

  @override
  String get payrollArrearsDeferred => 'Decided deferral';

  @override
  String get payrollArrearsUnpaid => 'Unpaid and part-paid';

  @override
  String get payrollArrearsOldest => 'Oldest';

  @override
  String payrollArrearsAge(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months ago',
      one: '1 month ago',
      zero: 'this month',
    );
    return '$_temp0';
  }

  @override
  String get payrollArrearsColMonths => 'Months owed';

  @override
  String get payrollArrearsColDue => 'Due';

  @override
  String get payrollArrearsColAge => 'Age';

  @override
  String payrollArrearsSince(String month, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$months months ago',
      one: '1 month ago',
      zero: 'this month',
    );
    return '$month · $_temp0';
  }

  @override
  String get payrollArrearsPriority => 'Priority';

  @override
  String get payrollArrearsLate => 'Overdue';

  @override
  String get payrollArrearsOriginDeferred => 'Decided deferral';

  @override
  String get payrollArrearsOriginUnpaid => 'Unpaid';

  @override
  String get payrollArrearsOriginPartial => 'Part-paid';

  @override
  String get payrollArrearsFilterDeferred => 'Decided deferrals';

  @override
  String get payrollArrearsFilterUnpaid => 'Unpaid';

  @override
  String get payrollArrearsFilterPriority => 'Priority';

  @override
  String get payrollArrearsEmpty => 'No salary arrears';

  @override
  String payrollArrearsAgentTitle(String name, String amount) {
    return '$name · $amount owed';
  }

  @override
  String payrollArrearsNetPaid(String net, String paid) {
    return 'Net $net · paid $paid';
  }

  @override
  String payrollArrearsRate(int rate) {
    return 'Paid at $rate %';
  }

  @override
  String payrollArrearsFixed(String amount) {
    return 'Fixed amount $amount';
  }

  @override
  String get payrollArrearsPayAll => 'All';

  @override
  String get payrollArrearsPayOldest => 'The oldest';

  @override
  String payrollArrearsPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get payrollArrearsPrioritize => 'Settle first';

  @override
  String get payrollArrearsUnprioritize => 'Remove priority';

  @override
  String get subMenuPayrollArrears => 'Salary arrears';

  @override
  String payrollArrearsBanner(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salary arrears · $count agents · $amount owed by the school',
      one: 'Salary arrears · 1 agent · $amount owed by the school',
    );
    return '$_temp0';
  }

  @override
  String get payrollArrearsBannerAction => 'Handle the arrears';

  @override
  String get payrollStatementPrint => 'Print the payroll statement';

  @override
  String payrollStatementFileName(String month) {
    return 'payroll-statement-$month';
  }

  @override
  String get payrollPhaseDraft => 'Draft';

  @override
  String get payrollPhaseSubmitting => 'Submission sent';

  @override
  String get payrollPhaseSubmitted => 'Submitted';

  @override
  String get payrollPhaseReturning => 'Return sent';

  @override
  String get payrollPhaseValidating => 'Validation sent';

  @override
  String get payrollPhaseValidated => 'Validated';

  @override
  String get payrollPhaseReopening => 'Reopening sent';

  @override
  String get payrollPhasePaid => 'Paid';

  @override
  String get payrollCircuitPrepared => 'Prepared';

  @override
  String get payrollCircuitSubmitted => 'Submitted';

  @override
  String get payrollCircuitValidated => 'Validated';

  @override
  String get payrollCircuitPaid => 'Paid';

  @override
  String get payrollBarDraftWrite =>
      'Prepare the payroll, then submit it to the head.';

  @override
  String get payrollBarDraftRead => 'The bursar is preparing the payroll.';

  @override
  String get payrollBarSubmittedManage => 'The payroll awaits your validation.';

  @override
  String get payrollBarSubmittedWrite => 'Awaiting validation by the head.';

  @override
  String payrollBarValidated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Payroll locked · $count payments left',
      one: 'Payroll locked · 1 payment left',
      zero: 'Payroll locked',
    );
    return '$_temp0';
  }

  @override
  String get payrollBarPaid => 'Every salary is paid.';

  @override
  String get payrollBarInFlight =>
      'The action leaves at the next sync; the payroll changes state once the server confirms it.';

  @override
  String get payrollActionSubmit => 'Submit to the head';

  @override
  String get payrollActionReturn => 'Send back';

  @override
  String get payrollActionValidate => 'Validate and lock';

  @override
  String get payrollActionReopen => 'Reopen';

  @override
  String get payrollActionDiffuse => 'Send the payslips';

  @override
  String payrollReturnedBanner(String reason) {
    return 'Sent back by the head: “$reason”';
  }

  @override
  String get payrollBlockerPrevious =>
      'The previous month\'s payroll must be validated first.';

  @override
  String payrollBlockerAttendance(String month) {
    return 'Close the $month attendance first.';
  }

  @override
  String get payrollBlockerDisbursed =>
      'A salary has been paid: the payroll can no longer be reopened.';

  @override
  String payrollAttendanceUnverifiable(String month) {
    return 'The $month attendance closing cannot be checked offline: the server will decide.';
  }

  @override
  String get payrollKpiGross => 'Gross payroll';

  @override
  String payrollKpiAgents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff members',
      one: '1 staff member',
    );
    return '$_temp0';
  }

  @override
  String get payrollKpiAdvances => 'Advances deducted';

  @override
  String payrollKpiAdvancesDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments',
      one: '1 instalment',
      zero: 'No instalment',
    );
    return '$_temp0';
  }

  @override
  String payrollKpiNetToPay(String toPay, String deferred) {
    return 'To pay $toPay · $deferred in arrears';
  }

  @override
  String get payrollKpiNet => 'Net to pay';

  @override
  String payrollKpiPaid(int paid, int total) {
    return 'Paid $paid / $total';
  }

  @override
  String payrollAttendanceSignalDeducted(
    String month,
    int absences,
    int lates,
  ) {
    return 'Attendance for $month: $absences unexcused absences and $lates late arrivals — unexcused absences are deducted pro rata to the month\'s working days.';
  }

  @override
  String payrollAttendanceSignal(String month, int absences, int lates) {
    return '$month attendance: $absences unexcused absences and $lates late arrivals — shown for information, never deducted.';
  }

  @override
  String payrollAttendanceSignalOpen(String month) {
    return '$month attendance is not closed yet: absences and hours will count once it is.';
  }

  @override
  String get payrollColAgent => 'Staff member';

  @override
  String get payrollColBase => 'Base';

  @override
  String get payrollColOvertime => 'Overtime';

  @override
  String get payrollColAllowance => 'Allow.';

  @override
  String payrollLineToPay(String amount) {
    return 'pay $amount';
  }

  @override
  String payrollLineToPayFixed(String amount) {
    return 'pay $amount · fixed';
  }

  @override
  String get payrollColDeductions => 'Deductions';

  @override
  String get payrollColAdvance => 'Advance';

  @override
  String get payrollColNet => 'Net';

  @override
  String get payrollColAttendance => 'Attendance';

  @override
  String get payrollColPayout => 'Payment';

  @override
  String payrollHoursOf(String hours, String month) {
    return '$hours h in $month';
  }

  @override
  String get payrollNotApplicable => 'n/a';

  @override
  String payrollCarried(String amount) {
    return 'carried $amount';
  }

  @override
  String payrollSignalAbsences(int count) {
    return '$count abs';
  }

  @override
  String payrollSignalLates(int count) {
    return '$count late';
  }

  @override
  String get payrollSignalNone => 'OK';

  @override
  String get payrollSignalHint => 'Attendance of the month';

  @override
  String get payrollPayAfterValidation => 'After validation';

  @override
  String get payrollPay => 'Pay';

  @override
  String get payrollToPay => 'To pay';

  @override
  String get payrollNothingToPay => 'Nothing to pay';

  @override
  String get payrollTotal => 'Total';

  @override
  String get payrollFilterAll => 'All';

  @override
  String get payrollFilterUnpaid => 'Unpaid';

  @override
  String get payrollFilterPartial => 'Partly paid';

  @override
  String get payrollFilterSettled => 'Settled';

  @override
  String get payrollSearchHint => 'Search a staff member';

  @override
  String payrollZeroHours(String month, String names) {
    return 'Hourly staff at 0 h in $month: $names. Check the attendance before submitting.';
  }

  @override
  String payrollWithoutContract(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count staff members without a contract — add them in the staff file.',
      one: '1 staff member without a contract — add it in the staff file.',
    );
    return '$_temp0';
  }

  @override
  String get payrollOpenStaffFile => 'Open the staff file';

  @override
  String get payrollRegularizeTitle => 'Payments to settle';

  @override
  String get payrollRegularizeHint =>
      'The money left, but the server refused to record it. Nothing is erased: settle each line with the head.';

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
  String get payrollRefusedReopened => 'payroll reopened since';

  @override
  String get payrollRefusedExceeds => 'beyond the balance due';

  @override
  String get payrollRefusedDouble => 'double payment';

  @override
  String payrollRefusedOther(String code) {
    return 'refused ($code)';
  }

  @override
  String get payrollSave => 'Save';

  @override
  String get payrollCancel => 'Cancel';

  @override
  String get payrollConfirm => 'Confirm';

  @override
  String get payrollClose => 'Close';

  @override
  String get payrollReasonLabel => 'Reason *';

  @override
  String payrollPayoutEyebrow(String month) {
    return 'Payout policy · $month';
  }

  @override
  String get payrollPayoutTitle => 'How much of the net to pay this month?';

  @override
  String payrollPayoutRate(int rate) {
    return '$rate %';
  }

  @override
  String get payrollPayoutOther => 'Other rate (0 to 100)';

  @override
  String get payrollPayoutReason => 'Reason';

  @override
  String get payrollPayoutDue => 'Net due';

  @override
  String get payrollPayoutToPay => 'To pay';

  @override
  String get payrollPayoutDeferred => 'In arrears';

  @override
  String get payrollPayoutFixedKept => 'Agents on a fixed amount keep it.';

  @override
  String payrollPayoutApply(int rate) {
    return 'Apply $rate %';
  }

  @override
  String payrollPayoutBarActive(int rate, int reduced) {
    String _temp0 = intl.Intl.pluralLogic(
      reduced,
      locale: localeName,
      other:
          'This month the school pays $rate % of the net · $reduced agents on reduced pay',
      one:
          'This month the school pays $rate % of the net · 1 agent on reduced pay',
      zero: 'This month the school pays $rate % of the net',
    );
    return '$_temp0';
  }

  @override
  String payrollPayoutBarDetail(String toPay, String due, String deferred) {
    return 'To pay $toPay of $due due · $deferred will become arrears at validation';
  }

  @override
  String payrollPayoutBarReason(String reason) {
    return '“$reason”';
  }

  @override
  String get payrollPayoutBarFull => 'Full net payout';

  @override
  String get payrollPayoutBarEdit => 'Change the rate';

  @override
  String get payrollPayoutBarSet => 'Set a payout rate';

  @override
  String get payrollConfirmFixedDeductions =>
      'Deductions (absences, IPR/CNSS, PC/E)';

  @override
  String payrollConfirmToPay(int rate) {
    return 'To pay this month ($rate %)';
  }

  @override
  String get payrollConfirmDeferred => 'Recorded as arrears';

  @override
  String payrollConfirmDeferredWarning(String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agents',
      one: '1 agent',
    );
    return '$amount will be recorded as arrears owed to $_temp0.';
  }

  @override
  String get payrollAdvanceRequestEyebrow => 'New expense request';

  @override
  String get payrollAdvanceRequestNote =>
      'The request goes for approval in Expenses ▸ Approvals; nothing is paid or deducted before approval and payout.';

  @override
  String get payrollAdvanceRequestSubmit => 'File the request';

  @override
  String payrollAdvanceCircuitTitle(int count) {
    return 'In the expense circuit · $count';
  }

  @override
  String get payrollAdvanceCircuitOpen => 'Open approvals';

  @override
  String get payrollAdvanceCircuitVia => 'via Expenses';

  @override
  String get payrollAdvanceCircuitToApprove => 'To approve';

  @override
  String get payrollAdvanceCircuitToPay => 'To pay out';

  @override
  String get payrollPayoutOtherInvalid => 'A rate from 0 to 100.';

  @override
  String get payrollVarsTitle => 'Variable items';

  @override
  String get payrollVarsBase => 'Base';

  @override
  String get payrollVarsOvertime => 'Overtime';

  @override
  String get payrollVarsRate => 'Hourly rate';

  @override
  String payrollVarsRateHint(String rate) {
    return 'Empty: $rate';
  }

  @override
  String get payrollVarsChildren => 'Dependent children';

  @override
  String payrollVarsAllowance(int children, String unit, String amount) {
    return '$children × $unit = $amount';
  }

  @override
  String get payrollVarsAdvances => 'Advances — managed in the Advances tab';

  @override
  String get payrollVarsChildcare => 'Staff children care (PC/E) this month';

  @override
  String get payrollVarsChildcareShort => 'Staff children care (PC/E)';

  @override
  String payrollVarsAbsence(int days) {
    return 'Unexcused absence · $days d';
  }

  @override
  String get payrollVarsLegal => 'IPR & CNSS';

  @override
  String get payrollVarsPayout => 'Payout this month';

  @override
  String payrollVarsPayoutRate(int rate) {
    return 'Month rate · $rate %';
  }

  @override
  String get payrollVarsPayoutFixed => 'Fixed amount for this agent';

  @override
  String get payrollVarsFixedAmount => 'Pay at most';

  @override
  String get payrollVarsFixedReason => 'Reason';

  @override
  String payrollVarsPayoutPreview(String toPay, String deferred) {
    return 'To pay $toPay · In arrears $deferred';
  }

  @override
  String get payrollVarsNoOvertime => 'Temporary staff have no overtime.';

  @override
  String payrollSubmitTitle(String month) {
    return 'Submit the $month payroll?';
  }

  @override
  String payrollValidateTitle(String month) {
    return 'Validate and lock the $month payroll?';
  }

  @override
  String get payrollValidateWarning =>
      'No amount can change afterwards. The server recalculates: if it finds other figures, nothing is validated.';

  @override
  String get payrollSubmitOffline =>
      'Offline, the head will see it after the sync.';

  @override
  String get payrollReturnTitle => 'Send the payroll back to the bursar';

  @override
  String payrollReopenTitle(String month) {
    return 'Reopen the $month payroll';
  }

  @override
  String get payrollReopenHint =>
      'Amounts become editable again; payslips already sealed are replaced on revalidation.';

  @override
  String get payrollStaleTitle => 'The server found other figures';

  @override
  String get payrollStaleBody =>
      'Nothing was recorded. Amounts changed since this screen: another device, a corrected contract, a closed attendance.';

  @override
  String get payrollStaleSeen => 'Seen on this tablet';

  @override
  String get payrollStaleServer => 'Computed by the server';

  @override
  String payrollStaleMembers(String names) {
    return 'Staff members that differ: $names';
  }

  @override
  String get payrollStaleRefresh => 'Sync, then review';

  @override
  String get payrollStaleBanner =>
      'The last submission or validation was refused: the figures changed.';

  @override
  String get payrollStaleOpen => 'Compare';

  @override
  String payrollGestureRefused(String reason) {
    return 'The server refused the action: $reason';
  }

  @override
  String get payrollSettleNet => 'Net pay for the month';

  @override
  String get payrollSettlePaid => 'Already paid';

  @override
  String get payrollSettleRemaining => 'Still to pay';

  @override
  String payrollTrancheRank(int rank) {
    return '#$rank';
  }

  @override
  String payrollPayAmount(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String get payrollPayPlanned => 'This month\'s decided share';

  @override
  String get payrollPayAllRemaining => 'All the rest';

  @override
  String payrollPayShare(int share) {
    return '$share % of the net';
  }

  @override
  String get payrollPaySettles => 'This payment settles the salary.';

  @override
  String payrollPayLeaves(String amount) {
    return 'Instalment: $amount will remain.';
  }

  @override
  String get payrollPayAbovePlan =>
      'Beyond the share decided this month: the head office planned less.';

  @override
  String payrollSettledCount(int count) {
    return 'Settled · $count payments';
  }

  @override
  String payrollPartialLeft(String amount) {
    return 'Partly paid · $amount left';
  }

  @override
  String payrollDeferredLeft(String amount) {
    return 'Deferred · $amount in arrears';
  }

  @override
  String get payrollPayTitle => 'Pay the salary';

  @override
  String get payrollPayNet => 'Net to pay';

  @override
  String get payrollModeCash => 'Cash';

  @override
  String get payrollModeMobile => 'Mobile money';

  @override
  String get payrollModeBank => 'Bank transfer';

  @override
  String get payrollPaySigned => 'The staff member signed the pay sheet';

  @override
  String get payrollPayCashHelp =>
      'Hand over the exact amount, in notes, against signature.';

  @override
  String get payrollOperatorMpesa => 'M-Pesa';

  @override
  String get payrollOperatorOrange => 'Orange Money';

  @override
  String get payrollOperatorAirtel => 'Airtel Money';

  @override
  String get payrollPayPhone => 'Number';

  @override
  String get payrollPayReference => 'Transaction reference';

  @override
  String get payrollPayBankName => 'Bank';

  @override
  String get payrollPayBankAccount => 'Account';

  @override
  String get payrollPayBankReference => 'Transfer reference';

  @override
  String payrollPaidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String get payrollPayCancel => 'Cancel this payment';

  @override
  String get payrollAdvanceTitle => 'Grant an advance';

  @override
  String get payrollAdvanceNew => 'New advance';

  @override
  String get payrollAdvanceAgent => 'Staff member *';

  @override
  String get payrollAdvanceAmount => 'Amount *';

  @override
  String get payrollAdvanceMode => 'Paid in';

  @override
  String get payrollAdvanceReason => 'Reason *';

  @override
  String get payrollAdvanceReasonDetail => 'Detail';

  @override
  String get payrollReasonMedical => 'Medical costs';

  @override
  String get payrollReasonSchooling => 'Children\'s schooling';

  @override
  String get payrollReasonRent => 'Rent';

  @override
  String get payrollReasonBereavement => 'Bereavement';

  @override
  String get payrollReasonTransport => 'Transport';

  @override
  String get payrollReasonOther => 'Other';

  @override
  String get payrollAdvanceInstallments => 'Repayment';

  @override
  String get payrollAdvanceOnce => 'At once';

  @override
  String payrollAdvanceOver(int count) {
    return 'Over $count months';
  }

  @override
  String payrollAdvanceFirstMonth(String month) {
    return 'First instalment: $month';
  }

  @override
  String payrollAdvanceFirstMonthNext(String month) {
    return 'The $month payroll is no longer a draft: the first instalment falls the next month.';
  }

  @override
  String payrollAdvancePreview(int count, String amount, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deductions of $amount from $month',
      one: '1 deduction of $amount in $month',
    );
    return '$_temp0';
  }

  @override
  String get payrollAdvanceCancel => 'Cancel this advance';

  @override
  String get payrollAdvancesOutstanding => 'Outstanding';

  @override
  String get payrollAdvancesThisMonth => 'Deducted this month';

  @override
  String get payrollAdvancesSettled => 'Settled';

  @override
  String get payrollAdvancesFilterOngoing => 'Being repaid';

  @override
  String get payrollAdvancesFilterSettled => 'Settled';

  @override
  String get payrollAdvancesFilterAll => 'All';

  @override
  String get payrollAdvanceColGranted => 'Granted on';

  @override
  String get payrollAdvanceColAmount => 'Amount';

  @override
  String get payrollAdvanceColSchedule => 'Schedule';

  @override
  String get payrollAdvanceColRepayment => 'Repayment';

  @override
  String get payrollAdvanceColStatus => 'Status';

  @override
  String payrollAdvanceSchedule(int count, String amount, String month) {
    return '$count × $amount from $month';
  }

  @override
  String payrollAdvanceDeducted(String amount) {
    return 'Deducted $amount';
  }

  @override
  String payrollAdvanceRemaining(String amount) {
    return 'Left $amount';
  }

  @override
  String payrollAdvanceStatusInstallment(int rank, int count) {
    return 'Instalment $rank/$count';
  }

  @override
  String get payrollAdvanceStatusUpcoming => 'Upcoming';

  @override
  String get payrollAdvanceStatusSettled => 'Settled';

  @override
  String get payrollAdvanceStatusCancelled => 'Cancelled';

  @override
  String get payrollAdvanceStatusRefused => 'Refused';

  @override
  String get payrollAdvancesEmpty => 'No advance granted';

  @override
  String get payrollAdvancesEmptyFilter => 'No advance in this filter';

  @override
  String get payrollProfileTitle => 'Pay profile';

  @override
  String get payrollProfileChildren => 'Dependent children';

  @override
  String get payrollProfileMode => 'Preferred payment mode';

  @override
  String get payrollProfileOperator => 'Operator';

  @override
  String get payrollProfilePhone => 'Payout number';

  @override
  String get payrollSettingsDivisor => 'Hours in a full month';

  @override
  String get payrollSettingsMultiplier => 'Overtime premium (%)';

  @override
  String payrollSettingsCurrency(String currency) {
    return 'In $currency';
  }

  @override
  String get payrollSettingsAllowance => 'Allowance per child';

  @override
  String get payrollSettingsDefaultRate => 'Default overtime rate';

  @override
  String get payrollSettingsStep => 'Round the rate to steps of';

  @override
  String get payrollSettingsAbsenceDeduction => 'Deduct unexcused absences';

  @override
  String get payrollSettingsIpr => 'Flat IPR per paid agent';

  @override
  String get payrollSettingsCnss => 'CNSS (‰ of base pay)';

  @override
  String get payrollSettingsEligible => 'Contracts that open allowances';

  @override
  String get payrollPayslipTitle => 'Payslip';

  @override
  String get payrollPayslipProvisional => 'Provisional — not validated';

  @override
  String get payrollPayslipStaffNumber => 'Staff number';

  @override
  String get payrollPayslipJob => 'Position';

  @override
  String get payrollPayslipContract => 'Contract';

  @override
  String payrollPayslipContractFrom(String kind, String date) {
    return '$kind from $date';
  }

  @override
  String get payrollPayslipGrade => 'Grade';

  @override
  String get payrollPayslipWorkedDays => 'Days worked';

  @override
  String payrollPayslipWorkedDaysValue(int days, int divisor) {
    return '$days d / $divisor';
  }

  @override
  String get payrollPayslipIprCnss => 'IPR & CNSS';

  @override
  String get payrollPayslipAbsence => 'Unexcused absence';

  @override
  String payrollPayslipAbsenceDays(int days) {
    return '$days d';
  }

  @override
  String get payrollPayslipSalaryAdvance => 'Salary advance';

  @override
  String get payrollPayslipLoan => 'Loan repayment';

  @override
  String get payrollPayslipChildcare => 'Staff children care';

  @override
  String get payrollPayslipDeductionsTotal => 'Total deductions (B)';

  @override
  String payrollPayslipAttendanceDeducted(
    String month,
    int absences,
    int justified,
    int lates,
    int minutes,
  ) {
    return 'Attendance for $month: $absences unexcused absences, $justified excused, $lates late arrivals ($minutes min) — unexcused absences are deducted pro rata to the month\'s working days.';
  }

  @override
  String get payrollPayslipGains => 'Earnings';

  @override
  String get payrollPayslipBase => 'Base salary';

  @override
  String payrollPayslipOvertime(String hours, String rate) {
    return 'Overtime $hours h × $rate';
  }

  @override
  String payrollPayslipAllowance(int children, String unit) {
    return 'Family allowances $children × $unit';
  }

  @override
  String get payrollPayslipGross => 'Gross total';

  @override
  String get payrollPayslipDeductions => 'Deductions';

  @override
  String payrollPayslipAdvance(int rank, int count) {
    return 'Advance — instalment $rank/$count';
  }

  @override
  String payrollPayslipCarried(String amount) {
    return '$amount carried over';
  }

  @override
  String get payrollPayslipNet => 'Net to pay';

  @override
  String get payrollPayslipNoLegal => 'Net pay, no statutory deduction';

  @override
  String payrollPayslipAttendance(
    String month,
    int absences,
    int justified,
    int lates,
    int minutes,
  ) {
    return '$month attendance: $absences unexcused absences, $justified excused, $lates late arrivals ($minutes min) — no effect on the amount.';
  }

  @override
  String payrollPayslipPayment(String detail) {
    return 'Payment: $detail';
  }

  @override
  String get payrollPayslipSignAgent => 'Beneficiary';

  @override
  String get payrollPayslipSignBursar => 'Cashier';

  @override
  String get payrollPayslipSignHead => 'Seen and approved by the head';

  @override
  String get payrollPayslipDownload => 'Download the PDF';

  @override
  String get payrollPayslipWhatsapp => 'Send via WhatsApp';

  @override
  String get payrollPayslipAll => 'All payslips (PDF)';

  @override
  String payrollPayslipOpenedWhatsapp(String date) {
    return 'Opened in WhatsApp on $date';
  }

  @override
  String payrollPayslipPosition(int index, int count) {
    return '$index / $count';
  }

  @override
  String get payrollPayslipNoPhone => 'No number for this staff member.';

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
    return 'Hello $name, your payslip for $month ($school): gross $gross; deductions $deductions; total deductions $total; $days; net $net; received $paid; remaining $rest.';
  }

  @override
  String get payrollEmptyStaff => 'No staff member to pay';

  @override
  String get payrollEmptyStaffHint =>
      'The ledger fills with the contracts of the staff file.';

  @override
  String get payrollEmptyMonth => 'No payroll for this month';

  @override
  String get payrollEmptyFilter => 'No staff member in this filter';

  @override
  String get payrollEmptyAllPaid => 'Every salary in this filter is paid';

  @override
  String get payrollShowAll => 'Show all';

  @override
  String get payrollCurrentMonth => 'Current month';

  @override
  String get payrollNotYetSynced =>
      'The payroll has not been downloaded on this tablet yet; what shows may be incomplete.';

  @override
  String payrollToastPayoutPolicy(String rate) {
    return 'Month payout rate: $rate %';
  }

  @override
  String get payrollToastArrearsPrioritized => 'Arrears marked as a priority';

  @override
  String get payrollToastArrearsUnprioritized => 'Priority removed';

  @override
  String payrollToastAdvanceRequested(String amount) {
    return 'Request for $amount filed · awaiting approval';
  }

  @override
  String get payrollAdvanceExpenseTitle => 'Staff advance';

  @override
  String payrollToastVariables(String name) {
    return 'Variable items saved — $name';
  }

  @override
  String get payrollToastSubmitted =>
      'Submission saved — it leaves at the next sync';

  @override
  String get payrollToastValidated =>
      'Validation saved — the payroll locks once the server confirms it';

  @override
  String get payrollToastReturned => 'Payroll sent back to the bursar';

  @override
  String get payrollToastReopened => 'Reopening saved';

  @override
  String payrollToastPaid(String amount, String name) {
    return '$amount paid to $name';
  }

  @override
  String get payrollToastPayCancelled => 'Payment cancelled';

  @override
  String payrollToastAdvance(String amount, String name) {
    return 'Advance of $amount granted to $name';
  }

  @override
  String get payrollToastAdvanceCancelled => 'Advance cancelled';

  @override
  String get payrollToastProfile => 'Pay profile saved';

  @override
  String get payrollToastSettings => 'Pay scale saved';

  @override
  String get payrollToastWriteFailed => 'Saving failed on the tablet.';

  @override
  String get payrollToastShared => 'Payslip opened in WhatsApp';

  @override
  String get payrollToastDownloaded => 'Payslip downloaded';

  @override
  String get payrollToastOffline => 'The sealed payslip downloads online.';

  @override
  String get payrollRuleNotEditable => 'The payroll is no longer a draft.';

  @override
  String get payrollRuleWrongPhase =>
      'This action does not apply to the payroll\'s current state.';

  @override
  String get payrollRuleReasonRequired => 'A reason is required.';

  @override
  String get payrollRuleWorkedDaysOutOfRange =>
      'Days worked go from 0 to the number of days in the month.';

  @override
  String get payrollRuleOvertimeNotAllowed =>
      'Temporary staff have no overtime.';

  @override
  String get payrollRuleInvalidAmount => 'Invalid amount.';

  @override
  String get payrollRuleInvalidInstallments =>
      'An advance is repaid over 1 to 4 months.';

  @override
  String get payrollRuleMonthLocked =>
      'This month\'s payroll is already submitted or validated.';

  @override
  String get payrollRuleNoContract =>
      'This staff member has no contract paying that month.';

  @override
  String get payrollRuleAlreadyDeducted =>
      'An instalment of this advance is already deducted: it can no longer be cancelled.';

  @override
  String get payrollRuleNotValidated =>
      'The payroll must be validated by the server before any payment.';

  @override
  String get payrollRuleNothingToDisburse =>
      'Nothing to pay for this staff member.';

  @override
  String get payrollRuleExceedsBalance =>
      'This payment exceeds what is still owed on this salary.';

  @override
  String get payrollRuleFollowsExpense =>
      'This advance comes from an expense: manage it in Expenses.';

  @override
  String get payrollRuleAdvanceTypeMissing =>
      'The \"Staff advance\" expense type is not available yet.';

  @override
  String get payrollRuleAlreadyDisbursed => 'This salary is already paid.';

  @override
  String get payrollRuleSignatureRequired => 'Have the pay sheet signed.';

  @override
  String get payrollRuleMobileDetails =>
      'Choose the operator and enter a full number.';

  @override
  String get payrollRuleInvalidReference =>
      'The reference has at least 6 characters.';

  @override
  String get payrollRuleBankDetails =>
      'Enter the bank and the transfer reference.';

  @override
  String get payrollDecrease => 'Less';

  @override
  String get payrollIncrease => 'More';

  @override
  String get payrollToastDownloadFailed =>
      'The payslip could not be downloaded.';

  @override
  String get payrollToastRenderBusy =>
      'The server is already rendering a long document: try again in a moment.';

  @override
  String payrollPayslipFileName(String month) {
    return 'payslip-$month';
  }

  @override
  String payrollPayslipsFileName(String month) {
    return 'payslips-$month';
  }

  @override
  String get payrollPayslipSealed => 'Sealed payslip';

  @override
  String get payrollAwaitingFrozen =>
      'Payroll validated: its frozen amounts arrive at the next sync. No payment before that.';

  @override
  String get payrollAdvanceNeedAgent => 'Choose the staff member.';

  @override
  String get payrollAdvanceNeedReason => 'Choose the reason.';

  @override
  String payrollAdvanceAmountIn(String symbol) {
    return 'Amount * ($symbol)';
  }

  @override
  String payrollTotalIn(String currency) {
    return 'Total · $currency';
  }

  @override
  String get payrollRuleLaterLocked =>
      'A later month is already submitted or validated.';

  @override
  String get payrollRuleMonthOutOfRange =>
      'This month is outside the school\'s payroll period.';

  @override
  String get payrollRuleInvalidData => 'Entry refused by the server: check it.';

  @override
  String get payrollRuleAlreadyCancelled => 'Already cancelled.';

  @override
  String get payrollRuleForbidden => 'Your account is not allowed to do this.';

  @override
  String get payrollRuleParentRefused =>
      'The staff record was refused: it will never reach the server.';

  @override
  String get payrollAdvanceStatusCarried => 'Carried over';

  @override
  String get absenceReasonMedicalAppointment => 'Medical appointment';

  @override
  String get absenceReasonTransport => 'Transport problem';

  @override
  String get absenceReasonBereavement => 'Bereavement';

  @override
  String get absenceReasonBadWeather => 'Bad weather';

  @override
  String get classPresencePickClass => 'Choose the class';

  @override
  String get classPresencePickerEyebrow => 'Attendance';

  @override
  String classPresenceClassMeta(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$level · $_temp0';
  }

  @override
  String classPresenceStudentsShort(int count) {
    return '$count st.';
  }

  @override
  String get classPresenceNoClassTitle =>
      'Choose the class you are taking attendance for';

  @override
  String get classPresenceNoClassMessage =>
      'Attendance is taken class by class from the tablet — even offline.';

  @override
  String get classPresenceNoClassesTitle => 'No class on this tablet';

  @override
  String get classPresenceNoClassesMessage =>
      'This year\'s classes arrive with the synchronisation.';

  @override
  String classPresenceEyebrowToday(String classroom) {
    return 'Today\'s call · $classroom';
  }

  @override
  String classPresenceEyebrowPast(String classroom) {
    return 'Call — past day · $classroom';
  }

  @override
  String get classPresenceAllMarked => 'The whole class is marked';

  @override
  String get classPresenceValidate => 'Validate the call';

  @override
  String get classPresenceSearchLabel => 'Search for a student';

  @override
  String get classPresenceSearchPlaceholder =>
      'Last name, middle name, first name';

  @override
  String get classPresenceColStudent => 'Student';

  @override
  String classPresenceSubtitle(String firstName, int number, String classroom) {
    return '$firstName · No. $number · $classroom';
  }

  @override
  String get classPresenceEmptyFilterTitle => 'No student in this filter';

  @override
  String classPresenceReportTitle(String classroom) {
    return 'Validate the call — $classroom';
  }

  @override
  String classPresenceReportUnmarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count unmarked students will be marked present at the start time',
      one: '1 unmarked student will be marked present at the start time',
    );
    return '$_temp0';
  }

  @override
  String get classPresenceReportLock =>
      'Validating locks the day: the call must be reopened to change an attendance. A justification can be added without reopening.';

  @override
  String get classPresenceValidatedTitle =>
      'Call validated — attendance locked';

  @override
  String classPresenceUpdatedBy(String name, String when) {
    return 'By $name · updated on $when';
  }

  @override
  String classPresenceUpdatedAt(String when) {
    return 'Updated on $when';
  }

  @override
  String get classPresenceMonthClosedBanner =>
      'Month closed — attendance locked';

  @override
  String get classPresenceReopenPastHint =>
      'Only the prefect and the head of discipline can reopen a past day\'s call.';

  @override
  String classPresenceRefused(String reason) {
    return 'The call was refused: $reason';
  }

  @override
  String classPresenceToastRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students marked present',
      one: '1 student marked present',
    );
    return '$_temp0';
  }

  @override
  String classPresenceToastRemainingAbsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students marked absent',
      one: '1 student marked absent',
    );
    return '$_temp0';
  }

  @override
  String classPresenceResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String classPresenceToastValidated(String classroom) {
    return 'Call of $classroom validated';
  }

  @override
  String get classPresenceToastReopened =>
      'Call reopened: the day can be edited again';

  @override
  String get classPresenceToastRetried => 'Sending again';

  @override
  String get classPresenceToastDayFrozen =>
      'Call validated — reopen it to change an attendance';

  @override
  String get classPresenceToastDayFrozenNoAmend =>
      'Call validated — only the prefect and the head of discipline can reopen it';

  @override
  String get classPresenceToastMonthFrozen =>
      'Month closed: its attendance can no longer change';

  @override
  String get classPresenceToastForbidden =>
      'Only the homeroom teacher, the prefect and the head of discipline take attendance.';

  @override
  String get classPresenceToastUnsupported =>
      'A reason on this day is unknown to this tablet: update the app before changing the call.';

  @override
  String get classPresenceTabRegister => 'Today\'s register';

  @override
  String classPresenceTabRegisterSubtitle(int marked, int total) {
    return '$marked / $total students';
  }

  @override
  String get classPresenceStudentListTitle => 'Students in the class';

  @override
  String get classPresenceStudentListFilter => 'Filter students';

  @override
  String get classPresenceTabStudent => 'Monthly sheet';

  @override
  String classPresenceTabStudentSubtitle(String month) {
    return 'Per student · $month';
  }

  @override
  String get classPresenceTabRecap => 'Monthly summary';

  @override
  String get classPresenceTabRecapSubtitle => 'Totals → records & report card';

  @override
  String get classPresenceTabRecapSubtitleClosed => 'Sent to the records';

  @override
  String get classPresenceStudentPickerPlaceholder =>
      'Search · First name Last name';

  @override
  String get classPresenceStudentSheetTitle => 'Monthly attendance sheet';

  @override
  String get classPresenceGirl => 'Girl';

  @override
  String get classPresenceBoy => 'Boy';

  @override
  String get classPresenceToWatch => 'To watch';

  @override
  String classPresenceKpiRate(int rate) {
    return '$rate %';
  }

  @override
  String get classPresenceRegisterComplete => 'Register complete';

  @override
  String classPresenceRecapEyebrow(String classroom) {
    return 'Summary · $classroom';
  }

  @override
  String classPresenceRecapDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days school days',
      one: '1 school day',
      zero: 'No school day',
    );
    return '$_temp0';
  }

  @override
  String classPresenceRecapStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get classPresenceTotalLates => 'Late arrivals';

  @override
  String classPresenceLatesValue(int count, int minutes) {
    return '$count · $minutes min';
  }

  @override
  String get classPresenceTotalToWatch => 'Students to watch';

  @override
  String get classPresenceFilterToWatch => 'To watch';

  @override
  String get classPresenceFilterPerfect => 'Perfect attendance';

  @override
  String get classPresenceColRate => 'Rate';

  @override
  String get classPresenceColSync => 'Sync';

  @override
  String get classPresenceRecapLegend =>
      'NJ = unjustified · J = justified · ● to watch: 2 unjustified absences or rate < 85 % · tap a row to open the sheet';

  @override
  String get classPresenceRecapEmptyFilter => 'No student found';

  @override
  String get classPresenceClose => 'Close the month';

  @override
  String classPresenceCloseTitle(String month) {
    return 'Close $month?';
  }

  @override
  String classPresenceCloseFreeze(String classroom) {
    return 'The calls of $classroom are frozen: no attendance of the month can change anymore, justifications included.';
  }

  @override
  String classPresenceCloseAbsences(int unjustified, int justified) {
    return '$unjustified unjustified and $justified justified absences stay in each student\'s attendance record.';
  }

  @override
  String classPresenceCloseToWatch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students to watch, flagged in the summary',
      one: '1 student to watch, flagged in the summary',
      zero: 'No student to watch',
    );
    return '$_temp0';
  }

  @override
  String classPresenceCloseNotMarked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count student-days without a call will count as present',
      one: '1 student-day without a call will count as present',
    );
    return '$_temp0';
  }

  @override
  String get classPresenceCloseConfirm => 'Close';

  @override
  String get classPresenceCloseNotEnded =>
      'The current month can be closed once it is over.';

  @override
  String classPresenceClosedOn(String when) {
    return 'Month closed on $when — attendance locked';
  }

  @override
  String classPresenceCloseRefused(String reason) {
    return 'The closing was refused: $reason';
  }

  @override
  String classPresenceToastClosed(String month, String classroom) {
    return '$month closed · $classroom';
  }

  @override
  String classPresenceCloseOpenDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count days are being taken or were reopened: validate them before closing the month.',
      one:
          '1 day is being taken or was reopened: validate it before closing the month.',
    );
    return '$_temp0';
  }

  @override
  String get classPresenceToastRaced =>
      'This call was just changed elsewhere: the day was reloaded, please redo your change.';

  @override
  String presenceMarkRetryTooltip(String reason) {
    return '$reason — Retry';
  }

  @override
  String classPresenceRecapDaysToDate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days school days to date',
      one: '1 school day to date',
      zero: 'No school day to date',
    );
    return '$_temp0';
  }

  @override
  String get photoEyebrow => 'Student photo';

  @override
  String get photoReviewEyebrow => 'Check & crop';

  @override
  String photoDialogSemantics(String name) {
    return 'Photo of $name';
  }

  @override
  String get photoCaptureTip =>
      'Face in the oval · plain background · good light';

  @override
  String get photoSessionTip => 'Face in the oval · Space to shoot';

  @override
  String get photoCameraStarting => 'Starting the camera…';

  @override
  String get photoCameraAllowHint =>
      'If the browser or tablet asks, allow the camera.';

  @override
  String get photoImport => 'Import';

  @override
  String get photoShutter => 'Take the photo';

  @override
  String get photoSwitchCamera => 'Switch camera';

  @override
  String get photoClose => 'Close';

  @override
  String get photoRetake => 'Retake';

  @override
  String get photoOtherFile => 'Another file';

  @override
  String get photoUse => 'Use this photo';

  @override
  String get photoZoom => 'Zoom';

  @override
  String get photoSaving => 'Saving the photo…';

  @override
  String get photoSaved => 'Photo saved';

  @override
  String get photoSavedMessage =>
      'It now replaces the initials, and will reach the server as soon as the network allows.';

  @override
  String get photoCameraBlockedTitle => 'Camera blocked';

  @override
  String get photoCameraBlockedMessage =>
      'Allow it in the settings, or import a photo.';

  @override
  String get photoCameraBlockedWebMessage =>
      'Allow the camera for this site (icon left of the address), then try again; or import a photo.';

  @override
  String get photoCameraInsecureTitle => 'Insecure connection';

  @override
  String get photoCameraInsecureMessage =>
      'The browser only opens the camera on an https address. Open the app over https, or import a photo.';

  @override
  String get photoNoCameraTitle => 'No camera found';

  @override
  String get photoNoCameraMessage =>
      'Import a photo from a file or the gallery.';

  @override
  String get photoBadFileTitle => 'Unsupported file';

  @override
  String get photoBadFileMessage => 'Choose a JPG or PNG image of up to 8 MB.';

  @override
  String get photoImportAction => 'Import a photo';

  @override
  String get photoSaveFailedTitle => 'Photo not saved';

  @override
  String get photoSaveFailedMessage =>
      'The device could not store it. The photo is kept: try again.';

  @override
  String get photoRetry => 'Try again';

  @override
  String get photoTake => 'Take';

  @override
  String get photoOptional => 'Optional';

  @override
  String get photoCrop => 'Crop';

  @override
  String get photoRemove => 'Remove';

  @override
  String get photoRemoveConfirm => 'Remove the photo?';

  @override
  String get photoRemoveConfirmMessage => 'The initials will be shown instead.';

  @override
  String get photoNo => 'No';

  @override
  String get photoCancel => 'Cancel';

  @override
  String get photoManagedBySecretariat => 'Managed by the office';

  @override
  String get photoDraftPending => 'Saved with this step';

  @override
  String get photoPendingSync => 'Waiting to be sent';

  @override
  String get photoRejected => 'Photo refused by the server';

  @override
  String get photoMenuRetake => 'Retake the photo';

  @override
  String get photoMenuImport => 'Import a file';

  @override
  String get photoMenuRemove => 'Remove the photo';

  @override
  String get photoAddTooltip => 'Add a photo';

  @override
  String get photoRecapMissing => 'Not provided — optional';

  @override
  String get photoRecapAdded => 'Added';

  @override
  String get photoSessionButton => 'Photo session';

  @override
  String get photoSessionChooseClass => 'Choose the class';

  @override
  String photoSessionMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count without photo',
      one: '1 without photo',
    );
    return '$_temp0';
  }

  @override
  String photoSessionStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String photoSessionComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return 'Class complete · $_temp0';
  }

  @override
  String get photoSessionOnlyMissing => 'Only students without a photo';

  @override
  String photoSessionStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return 'Start · $_temp0';
  }

  @override
  String get photoSessionPickClass => 'Choose a class';

  @override
  String get photoSessionAllDoneTitle => 'The whole class has a photo';

  @override
  String get photoSessionAllDoneMessage => 'You can still retake the photos.';

  @override
  String get photoSessionIncludeAll => 'Include the whole class';

  @override
  String photoSessionProgress(int index, int total) {
    return 'STUDENT $index OF $total';
  }

  @override
  String get photoSessionSkip => 'Skip';

  @override
  String get photoSessionAbsent => 'Absent';

  @override
  String get photoSessionImportForStudent => 'Import a file for this student';

  @override
  String get photoSessionImportInstead =>
      'The session goes on: import a photo for each student.';

  @override
  String get photoSessionFlash => 'Photo taken · next student…';

  @override
  String get photoSessionFlashQueued =>
      'Photo queued — sent when the network is back';

  @override
  String get photoSessionFinish => 'Finish';

  @override
  String photoSessionHandled(int done, int total) {
    return '$done / $total';
  }

  @override
  String photoSessionQueueTitle(String className) {
    return 'Queue · $className';
  }

  @override
  String photoSessionQueueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'No photo',
    );
    return '$_temp0';
  }

  @override
  String get photoStatusTodo => 'To photograph';

  @override
  String get photoStatusSending => 'Sending…';

  @override
  String get photoStatusDone => 'Photographed';

  @override
  String get photoStatusQueued => 'Queued';

  @override
  String get photoStatusAbsent => 'Absent';

  @override
  String get photoStatusSkipped => 'Skipped';

  @override
  String photoSessionOfflineBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos queued',
      one: '1 photo queued',
    );
    return 'Offline — $_temp0 on this device. Sent automatically when the network is back; keep going.';
  }

  @override
  String photoSessionDoneTitle(String className) {
    return 'Session finished · $className';
  }

  @override
  String get photoSessionDoneCount => 'Photographed';

  @override
  String get photoSessionAbsentCount => 'Absent';

  @override
  String get photoSessionSkippedCount => 'Skipped';

  @override
  String photoSessionResume(int count) {
    return 'Resume absent & skipped ($count)';
  }

  @override
  String photoSessionPendingWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos waiting to be sent',
      one: '1 photo waiting to be sent',
    );
    return '$_temp0 — do not clear this device\'s cache.';
  }

  @override
  String get photoSessionLoadErrorTitle => 'Classes unavailable';

  @override
  String get photoSessionLoadErrorMessage =>
      'This year\'s classes could not be read on this device.';

  @override
  String get photoCropUnavailable =>
      'The original photo is not on this device: reconnect to crop it.';

  @override
  String get subMenuCourseProgramme => 'My courses';

  @override
  String get programmeBackToCourses => 'My courses';

  @override
  String programmeChapitresCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters',
      one: '1 chapter',
      zero: 'No chapters',
    );
    return '$_temp0';
  }

  @override
  String programmeSeancesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions planned',
      one: '1 session planned',
      zero: 'No sessions planned',
    );
    return '$_temp0';
  }

  @override
  String programmeEvaluationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assessments',
      one: '1 assessment',
      zero: 'No assessments',
    );
    return '$_temp0';
  }

  @override
  String get programmeProgressTitle => 'Programme progress';

  @override
  String programmeProgressDone(int done, int total) {
    return '$done/$total chapters completed';
  }

  @override
  String programmeProgressDetail(int enCours, int aVenir) {
    return '$enCours in progress · $aVenir upcoming';
  }

  @override
  String programmeProgressA11y(int percent) {
    return 'Progress: $percent%';
  }

  @override
  String get programmeChapitresTitle => 'Chapters';

  @override
  String get programmeChapitresSubtitle => 'in teaching order';

  @override
  String get chapitreStatutPlanifie => 'Planned';

  @override
  String get chapitreStatutEnCours => 'In progress';

  @override
  String get chapitreStatutTermine => 'Completed';

  @override
  String chapitreRowSeances(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
      zero: 'No sessions',
    );
    return '$_temp0';
  }

  @override
  String chapitreRowObjectifs(int done, int total) {
    return '$done/$total objectives';
  }

  @override
  String chapitreRowBlocs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count content blocks',
      one: '1 content block',
      zero: 'No content block',
    );
    return '$_temp0';
  }

  @override
  String chapitreRowEvaluations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assessments',
      one: '1 assessment',
      zero: 'No assessments',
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
  String get chapitreActionMoveUp => 'Move up';

  @override
  String get chapitreActionMoveDown => 'Move down';

  @override
  String get chapitreActionEdit => 'Edit';

  @override
  String get chapitreActionDelete => 'Delete';

  @override
  String get chapitreActionMore => 'More actions';

  @override
  String chapitreActionOpen(int numero, String titre) {
    return 'Open chapter $numero: $titre';
  }

  @override
  String get programmeFabNewChapitre => 'New chapter';

  @override
  String get programmeEmptyTitle => 'Empty programme';

  @override
  String get programmeEmptyMessage =>
      'This course has no chapter yet. Split the yearly programme into chapters to track progress and link assessments.';

  @override
  String get programmeEmptyAction => 'Create a chapter';

  @override
  String get programmeEmptyReadOnlyMessage => 'This course has no chapter yet.';

  @override
  String get programmeLoadingA11yLabel => 'Loading the programme';

  @override
  String get programmeErrorTitle => 'Programme unavailable';

  @override
  String get programmeErrorMessage =>
      'The programme could not be read on this device.';

  @override
  String get programmeDeleteTitle => 'Delete the chapter?';

  @override
  String programmeDeleteMessage(String titre) {
    return '“$titre” will be removed from the programme. Assessments linked to it remain, but lose this link.';
  }

  @override
  String get programmeDeleteConfirm => 'Delete';

  @override
  String get programmeChapitreDeleted => 'Chapter deleted';

  @override
  String get programmeWriteFailed => 'Saving failed on this device.';

  @override
  String get syncAggregateChapitre => 'Programme chapter';

  @override
  String get syncAggregateChapitreOrdre => 'Chapter order';

  @override
  String get syncAggregateChapitreNote => 'Session note';

  @override
  String get syncAggregateChapitreRessource => 'Chapter resource';

  @override
  String documentCaptureLimitsWithWord(int maxMegabytes) {
    return 'JPEG, PNG, PDF or Word · $maxMegabytes MB max';
  }

  @override
  String get documentCaptureImportFile => 'Import a file';

  @override
  String get documentCaptureImportFileHint =>
      'A PDF or Word document already on the tablet';

  @override
  String get chapitreFormNewTitle => 'New chapter';

  @override
  String get chapitreFormEditTitle => 'Edit chapter';

  @override
  String chapitreFormEyebrow(String branche, String classe) {
    return '$branche — $classe';
  }

  @override
  String get chapitreFormGroupIdentification => 'Identification';

  @override
  String get chapitreFormGroupPedagogie => 'Teaching';

  @override
  String get chapitreFormGroupPlanification => 'Planning';

  @override
  String get chapitreFormAdd => 'Add';

  @override
  String get chapitreFormTitreLabel => 'Chapter title';

  @override
  String get chapitreFormTitreHint => 'E.g. Fractions and decimals';

  @override
  String get chapitreFormTitreRequired => 'The chapter title is required.';

  @override
  String get chapitreFormTitreTooShort => 'At least 3 characters.';

  @override
  String get chapitreFormResumeLabel => 'Summary';

  @override
  String get chapitreFormResumeHint =>
      'What the chapter covers, in a sentence or two';

  @override
  String get chapitreFormObjectifsLabel => 'Learning objectives';

  @override
  String get chapitreFormObjectifHint => 'E.g. Solve a first-degree equation';

  @override
  String get chapitreFormObjectifRemove => 'Remove this objective';

  @override
  String get chapitreFormStrategiesLabel => 'Teaching strategies';

  @override
  String get chapitreFormStrategyHint => 'Other strategy (e.g. Peer tutoring)';

  @override
  String get chapitreStrategy1 => 'Lecture';

  @override
  String get chapitreStrategy2 => 'Board demonstration';

  @override
  String get chapitreStrategy3 => 'Group work';

  @override
  String get chapitreStrategy4 => 'Problem-based learning';

  @override
  String get chapitreStrategy5 => 'Guided questioning';

  @override
  String get chapitreStrategy6 => 'Graded exercises';

  @override
  String get chapitreStrategy7 => 'Differentiated teaching';

  @override
  String get chapitreStrategy8 => 'Remediation';

  @override
  String get chapitreStrategy9 => 'Role play';

  @override
  String get chapitreStrategy10 => 'Field trip / observation';

  @override
  String get chapitreFormRessourcesLabel => 'Teaching resources';

  @override
  String get ressourceEditorEmpty =>
      'Attach a document, a link or a textbook reference';

  @override
  String get ressourceTypeRadioLabel => 'Resource type';

  @override
  String get ressourceTypeDocument => 'Document';

  @override
  String get ressourceTypeLien => 'Link';

  @override
  String get ressourceTypeManuel => 'Textbook';

  @override
  String get ressourceNomLabel => 'Title';

  @override
  String get ressourceNomHintDocument => 'E.g. Exercise sheet #2';

  @override
  String get ressourceNomHintLien => 'E.g. Video — fractions explained';

  @override
  String get ressourceNomHintManuel => 'E.g. Mathematics Grade 7 — CRP ed.';

  @override
  String get ressourceUrlLabel => 'Address (URL)';

  @override
  String get ressourceUrlInvalid =>
      'Invalid address — it must start with http:// or https://';

  @override
  String get ressourceReferenceLabel => 'Reference (pages, chapter)';

  @override
  String get ressourceReferenceHint => 'E.g. pp. 42–57';

  @override
  String get ressourceChooseFile => 'Choose a file';

  @override
  String get ressourceReplaceFile => 'Replace the file';

  @override
  String ressourceFileHint(int maxMegabytes) {
    return 'PDF, Word, image — $maxMegabytes MB max';
  }

  @override
  String get ressourceCaptureTitle => 'Chapter document';

  @override
  String get ressourceAddConfirm => 'Add the resource';

  @override
  String get ressourceRemove => 'Remove the resource';

  @override
  String ressourceDetail(String type, String detail) {
    return '$type · $detail';
  }

  @override
  String get chapitreFormStatutLabel => 'Progress status';

  @override
  String get chapitreFormSousPeriodeLabel => 'Term';

  @override
  String get chapitreFormSousPeriodeNone => 'No term';

  @override
  String get chapitreFormSeancesLabel => 'Planned sessions';

  @override
  String get chapitreFormSeancesInvalid => 'Invalid number.';

  @override
  String get chapitreFormRequiredLegend =>
      'Required field — the rest can be completed later.';

  @override
  String get chapitreFormCreate => 'Create the chapter';

  @override
  String get chapitreFormSave => 'Save';

  @override
  String programmeChapitreCreated(String titre) {
    return 'Chapter “$titre” created';
  }

  @override
  String programmeChapitreUpdated(String titre) {
    return 'Chapter “$titre” updated';
  }

  @override
  String get ressourceKeepFailed =>
      'A resource could not be kept on this device.';

  @override
  String get chapitreDetailEyebrow => 'Chapter';

  @override
  String chapitreChipObjectifs(int done, int total) {
    return '$done/$total objectives met';
  }

  @override
  String chapitreQuickStatut(String label) {
    return 'Mark “$label”';
  }

  @override
  String get chapitreSectionObjectifs => 'Objectives';

  @override
  String get chapitreSectionStrategies => 'Teaching strategies';

  @override
  String get chapitreSectionNotes => 'Session notes';

  @override
  String get chapitreSectionRessources => 'Resources';

  @override
  String get chapitreSectionEvaluations => 'Linked assessments';

  @override
  String get chapitreObjectifsEmpty =>
      'No objective yet — add some through “Edit”.';

  @override
  String get chapitreStrategiesEmpty =>
      'No strategy yet — say how this chapter will be taught.';

  @override
  String get chapitreNotesEmpty =>
      'No note for this chapter. Record here what happened in class.';

  @override
  String get chapitreRessourcesEmpty => 'No resource attached.';

  @override
  String get chapitreEvaluationsEmpty => 'No assessment covers this chapter.';

  @override
  String get chapitreNoteAdd => 'Add a note';

  @override
  String get chapitreNoteHint =>
      'Class observation, reminder, point to revisit…';

  @override
  String chapitreNoteDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get chapitreNoteDelete => 'Delete the note';

  @override
  String get chapitreNoteAdded => 'Session note added';

  @override
  String get chapitreNoteDeleted => 'Note deleted';

  @override
  String get chapitreNoteUndo => 'Undo';

  @override
  String chapitreRessourceOpen(String nom) {
    return 'Open $nom';
  }

  @override
  String get chapitreRessourceNotPreviewable =>
      'This file type cannot be opened on this device.';

  @override
  String get chapitreRessourceUnavailable =>
      'The file could not be opened. Check the connection, then try again.';

  @override
  String chapitreEvaluationLine(DateTime date, String max) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString · /$max pts';
  }

  @override
  String get chapitreBlankTitle => 'Chapter not filled in';

  @override
  String get chapitreBlankMessage =>
      'This chapter has no objective, note or resource. Complete it to keep a record from one year to the next.';

  @override
  String get chapitreBlankAction => 'Complete the chapter';

  @override
  String get chapitreErrorTitle => 'Chapter unavailable';

  @override
  String get chapitreErrorMessage =>
      'This chapter could not be read on this device. It may have been deleted.';

  @override
  String get chapitreLoadingA11yLabel => 'Loading the chapter';

  @override
  String get chapitreAwaitingDownloadHint =>
      'This chapter is downloading; it can be edited once synced.';

  @override
  String get chapitreContenuSaved => 'Content saved';

  @override
  String get chapitreSectionContenu => 'Course content';

  @override
  String get contenuWrite => 'Write';

  @override
  String get contenuDone => 'Done';

  @override
  String get contenuEmpty =>
      'Write the chapter content: sections, key notions, takeaways, examples.';

  @override
  String get contenuStart => 'Write the content';

  @override
  String get contenuAddBloc => 'Add a block';

  @override
  String get blocTypeTitre => 'Heading';

  @override
  String get blocTypeParagraphe => 'Paragraph';

  @override
  String get blocTypeListe => 'List';

  @override
  String get blocTypeEncadre => 'Key point';

  @override
  String get blocTypeExemple => 'Example';

  @override
  String get blocLabelTitre => 'Section heading';

  @override
  String get blocLabelListe => 'Bulleted list';

  @override
  String get blocLabelExemple => 'Example / exercise';

  @override
  String get blocHintTitre => 'Section heading';

  @override
  String get blocHintParagraphe => 'Write the paragraph';

  @override
  String get blocHintListe => 'One item per line';

  @override
  String get blocHintEncadre => 'What the student must remember.';

  @override
  String get blocHintExemple => 'Describe the example or exercise.';

  @override
  String get blocMoveUp => 'Move the block up';

  @override
  String get blocMoveDown => 'Move the block down';

  @override
  String get blocDelete => 'Delete the block';

  @override
  String contenuTooManyBlocs(int max) {
    return 'Content is limited to $max blocks.';
  }

  @override
  String get contenuTooHeavy =>
      'The content is too long to be saved: shorten it.';

  @override
  String get ressourceUrlHint => 'https://…';

  @override
  String chapitreFormObjectifLabel(int numero) {
    return 'Objective $numero';
  }

  @override
  String get suspensionBadge => 'Deactivated';

  @override
  String get suspensionToggleLabel => 'Show deactivated';

  @override
  String get suspensionStartSelection => 'Deactivate students';

  @override
  String get suspensionCancel => 'Cancel';

  @override
  String suspensionSelectStudent(String name) {
    return 'Select $name';
  }

  @override
  String get suspensionDialogEyebrow => 'Temporary suspension';

  @override
  String suspensionDialogTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deactivate $count students',
      one: 'Deactivate the student',
    );
    return '$_temp0';
  }

  @override
  String suspensionDialogInfoLead(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Effective today, $dateString.';
  }

  @override
  String get suspensionDialogInfoBody =>
      'The student leaves the roll calls, grade entry and future billing. The file, grades and payments already recorded are kept — reactivation is possible at any time.';

  @override
  String get suspensionReasonLabel => 'Reason (optional)';

  @override
  String get suspensionReasonNone => 'No reason';

  @override
  String get suspensionReasonMedical => 'Medical reason';

  @override
  String get suspensionReasonFamily => 'Family reason';

  @override
  String get suspensionReasonDisciplinary => 'Disciplinary measure';

  @override
  String get suspensionReasonProlongedAbsence => 'Prolonged absence';

  @override
  String get suspensionReasonOther => 'Other';

  @override
  String get suspensionPrecisionLabel => 'Details (optional)';

  @override
  String get suspensionPrecisionHint => 'e.g. back after the holidays';

  @override
  String suspensionConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deactivate $count students',
      one: 'Deactivate',
    );
    return '$_temp0';
  }

  @override
  String get suspensionBusy => 'Deactivating…';

  @override
  String suspensionDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students deactivated',
      one: 'Student deactivated',
    );
    return '$_temp0';
  }

  @override
  String get suspensionWriteFailed =>
      'Nothing was changed: the tablet could not save the action. Your input is kept.';

  @override
  String suspensionStudentsSummary(int count, String names) {
    return '$count students · $names';
  }

  @override
  String suspensionClassLabel(String name) {
    return 'Class $name';
  }

  @override
  String suspensionSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'since $dateString';
  }

  @override
  String reactivationDialogTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reactivate $count students',
      one: 'Reactivate the student',
    );
    return '$_temp0';
  }

  @override
  String get reactivationSinceLabel => 'Deactivated on';

  @override
  String get reactivationReasonLabel => 'Reason';

  @override
  String get reactivationInfo =>
      'The student reappears right away in their class, the roll calls, grade entry and billing.';

  @override
  String get reactivationConfirm => 'Reactivate';

  @override
  String get reactivationBusy => 'Reactivating…';

  @override
  String reactivationDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students reactivated',
      one: 'Student reactivated',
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
    return 'Student deactivated since $dateString$_temp0$_temp1.';
  }

  @override
  String get suspensionBannerEffects =>
      'Hidden from roll calls, grade entry and future billing.';

  @override
  String get suspensionBannerRefused =>
      'The server refused the reactivation: the student stays deactivated. Try again, or contact the administrator.';

  @override
  String suspensionMemberAction(String name) {
    return 'Deactivate $name';
  }

  @override
  String suspensionDoneClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students deactivated · removed from the headcount',
      one: 'Student deactivated · removed from the headcount',
    );
    return '$_temp0';
  }

  @override
  String get suspensionNoEnrollment =>
      'This student\'s enrollment file is not on the tablet: sync before deactivating them.';

  @override
  String suspendedSectionTitle(int count) {
    return 'Deactivated students · $count';
  }

  @override
  String get suspendedSectionSubtitle =>
      'Out of the class headcount until they are reactivated.';

  @override
  String suspendedMemberLine(
    String firstName,
    String classroom,
    DateTime date,
  ) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$firstName · $classroom · since $dateString';
  }

  @override
  String get editiqueViewerSheetTitle => 'Enrollment form';

  @override
  String get documentsHintSheet =>
      'The signed enrollment file: identity, schooling, guardians and fees. One form in force; correcting the file seals a new one.';

  @override
  String get enrollmentSheetAction => 'Enrollment form';

  @override
  String get enrollmentSheetOfflineNone =>
      'Offline: no enrollment form is kept on the tablet for this student.';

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
    return '${_temp0}since $dateString';
  }

  @override
  String get resultatsErrorSuspendedTitle => 'Deactivated student';

  @override
  String get resultatsErrorSuspendedMessage =>
      'Their results are not computed while they are deactivated. Reactivate them from their enrollment file to see them again.';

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
  String get journalTodayMarker => '● today';

  @override
  String get journalPreviousDay => 'Previous day';

  @override
  String get journalNextDay => 'Next day';

  @override
  String get journalToday => 'Today';

  @override
  String journalCounterValue(int filled, int total) {
    return '$filled/$total';
  }

  @override
  String journalCounterLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sessions filled in',
      one: 'session filled in',
    );
    return '$_temp0';
  }

  @override
  String journalPageNumber(int number) {
    return 'No. $number';
  }

  @override
  String get journalColumnHour => 'Period';

  @override
  String get journalColumnBranch => 'Subject';

  @override
  String get journalColumnCb => 'C.B';

  @override
  String get journalColumnCbTooltip => 'Core competency';

  @override
  String get journalColumnObjectif => 'Learning objective';

  @override
  String get journalColumnContenu => 'Content';

  @override
  String get journalColumnContenuSub => 'Topic';

  @override
  String get journalColumnStrategie => 'Teaching strategy';

  @override
  String get journalColumnRessources => 'Resources';

  @override
  String get journalColumnEvaluation => 'Assessment';

  @override
  String get journalColumnObservation => 'Observation';

  @override
  String journalRank(int rank) {
    return 'P$rank';
  }

  @override
  String journalSlotRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String journalBreak(String start, String end) {
    return '$start – $end · Break';
  }

  @override
  String get journalStatusFilled => 'Filled in';

  @override
  String get journalStatusToPrepare => 'To prepare';

  @override
  String get journalStatusMissing => 'Not filled in';

  @override
  String get journalStatusRejected => 'To correct';

  @override
  String journalChapterTag(int number, int seance) {
    return 'Ch. $number · session $seance';
  }

  @override
  String journalChapterTagShort(int number) {
    return 'Ch. $number';
  }

  @override
  String get journalOffTimetable => 'No longer on the timetable';

  @override
  String journalLineSemantics(
    String rank,
    String subject,
    String classroom,
    String status,
  ) {
    return '$rank, $subject $classroom, $status';
  }

  @override
  String journalCourseTitle(String subject, String classroom) {
    return '$subject · $classroom';
  }

  @override
  String get journalEmptyCell => '—';

  @override
  String get journalEmptyTitle => 'No classes this day';

  @override
  String journalEmptyMessage(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'No session is scheduled on $dateString. The journal fills in from the day\'s sessions.';
  }

  @override
  String journalEmptyNext(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Go to $dateString';
  }

  @override
  String get journalLoading => 'Loading the journal';

  @override
  String get journalHelp =>
      'Tap a session to fill it in. Link it to a chapter of the syllabus to reuse its content.';

  @override
  String get journalErrorTitle => 'Journal unreadable';

  @override
  String get journalErrorMessage =>
      'The journal could not be read on this tablet. Try again.';

  @override
  String journalEntryEyebrow(String rank, String slot, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$rank · $slot · $dateString';
  }

  @override
  String journalEntryTitle(String subject, String classroom) {
    return '$subject — $classroom';
  }

  @override
  String get journalChapterLabel => 'Syllabus chapter';

  @override
  String get journalChapterNone => '— Off syllabus / free session';

  @override
  String journalChapterOption(int number, String title, String statut) {
    return '$number. $title ($statut)';
  }

  @override
  String get journalChapterHelpLinked =>
      'Objective, content, strategies and resources come from the chapter; adjust them freely.';

  @override
  String get journalChapterHelpFree =>
      'Off-syllabus session: it does not count towards the syllabus progress.';

  @override
  String get journalChapterHelpEmpty =>
      'This course has no chapter yet: create one in Courses ▸ My courses.';

  @override
  String get journalChapterApply => 'Reuse the chapter';

  @override
  String get journalFieldCbLabel => 'C.B — Core competency';

  @override
  String get journalFieldContenuLabel => 'Content — topic';

  @override
  String get journalPlaceholderObjectif => 'Be able to…';

  @override
  String get journalPlaceholderRessources => 'Textbook p. 42, board…';

  @override
  String get journalPlaceholderObservation => 'To complete after the session…';

  @override
  String get journalRequiredObjectif => 'Enter the session\'s objective.';

  @override
  String get journalRequiredContenu => 'Enter the session\'s content.';

  @override
  String get journalClear => 'Clear the session';

  @override
  String get journalSave => 'Save';

  @override
  String journalSaved(String rank) {
    return '$rank session saved';
  }

  @override
  String get journalCleared => 'Session cleared';

  @override
  String get journalSaveFailed =>
      'The session could not be saved on this tablet. Try again.';

  @override
  String journalRejectedNotice(String code) {
    return 'The server refused this entry ($code). Correct it, then save again.';
  }

  @override
  String get subMenuClassJournal => 'Class journal';

  @override
  String get journalTeachersTitle => 'Teachers';

  @override
  String get journalTeacherFilter => 'Filter teachers';

  @override
  String get journalTeacherLabel => 'Teacher';

  @override
  String get journalTeacherPlaceholder => 'Choose a teacher';

  @override
  String get journalPickTeacherTitle => 'Choose a teacher';

  @override
  String get journalPickTeacherMessage =>
      'Their class journal shows here, day by day, read only.';

  @override
  String get journalEntryNotFilled => 'Session not filled in yet.';

  @override
  String get journalClose => 'Close';

  @override
  String get journalNoTeacherTitle => 'No teacher';

  @override
  String get journalNoTeacherMessage =>
      'The school has no teacher recorded yet: there is no journal to read.';

  @override
  String journalEntryEyebrowNoSlot(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Removed period · $dateString';
  }

  @override
  String get journalSavedNoSlot => 'Session saved';

  @override
  String journalLineSemanticsNoSlot(
    String subject,
    String classroom,
    String status,
  ) {
    return 'Removed period, $subject $classroom, $status';
  }

  @override
  String journalFieldSemantics(String label, String value) {
    return '$label: $value';
  }

  @override
  String get journalRejectedNoticeNoCode =>
      'The server refused this entry. Correct it, then save again.';

  @override
  String get journalChapterUnavailable =>
      'Chapter not available on this tablet';

  @override
  String get menuCommunication => 'Communication';

  @override
  String get subMenuAnnouncements => 'Announcements';

  @override
  String get accueilModuleCommunicationDescription =>
      'Inform parents on WhatsApp: meetings, closures, payment reminders.';

  @override
  String get communicationListSubtitle =>
      'Write announcements to parents and send them now or at a chosen time.';

  @override
  String get communicationCategoryInfo => 'Information';

  @override
  String get communicationCategoryUrgent => 'Urgent';

  @override
  String get communicationCategoryEvent => 'Event';

  @override
  String get communicationCategoryAdministrative => 'Administrative';

  @override
  String get communicationStatusDraft => 'Draft';

  @override
  String get communicationStatusScheduled => 'Scheduled';

  @override
  String get communicationStatusSent => 'Sent';

  @override
  String get communicationStatusFailed => 'Sending failed';

  @override
  String get communicationStatusCancelled => 'Cancelled';

  @override
  String get communicationGroupDrafts => 'Drafts';

  @override
  String get communicationGroupScheduled => 'Scheduled';

  @override
  String get communicationGroupSent => 'Sent';

  @override
  String get communicationGroupFailed => 'Failed';

  @override
  String communicationGroupHeader(String label, int count) {
    return '$label · $count';
  }

  @override
  String get communicationChannelWhatsapp => 'WhatsApp';

  @override
  String get communicationVariableStudent => 'Student name';

  @override
  String get communicationVariableClassroom => 'Class';

  @override
  String get communicationVariableAmount => 'Amount due';

  @override
  String get communicationAudienceSchool => 'Whole school';

  @override
  String communicationAudienceLevelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count levels',
      one: '1 level',
    );
    return '$_temp0';
  }

  @override
  String communicationAudienceClassroomsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return '$_temp0';
  }

  @override
  String communicationAudienceStudentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get communicationAudienceRecovery => 'Recovery list';

  @override
  String communicationRecoveryFees(String fees) {
    return 'Fees: $fees';
  }

  @override
  String communicationRecoveryTab(String tab) {
    return '“$tab” list';
  }

  @override
  String communicationRecoveryRule(String rule) {
    return 'In good standing: a student who $rule';
  }

  @override
  String get communicationRecoveryHint =>
      'The list comes from the recovery dashboard. It is worked out again when sent: a family that has paid in the meantime receives nothing.';

  @override
  String get communicationDeliveriesTitle => 'Announcements received';

  @override
  String get communicationDeliveriesEmpty =>
      'No announcement sent for this student.';

  @override
  String get communicationDeliveriesMore => 'Show more';

  @override
  String get communicationDeliveriesReminder => 'Reminder';

  @override
  String get communicationDeliveriesParent => 'Parent';

  @override
  String get communicationDeliveriesWhatsappPending => 'WhatsApp pending';

  @override
  String get communicationDeliveriesWhatsappAccepted => 'WhatsApp delivered';

  @override
  String get communicationDeliveriesWhatsappFailed => 'WhatsApp failed';

  @override
  String get communicationDeliveriesPortal => 'Portal';

  @override
  String get communicationAudienceOverdue => 'Overdue payments';

  @override
  String communicationReachSentShort(int reached, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$reached of $total messages',
      one: '$reached of 1 message',
    );
    return '$_temp0';
  }

  @override
  String get communicationToday => 'today';

  @override
  String get communicationTomorrow => 'tomorrow';

  @override
  String get communicationYesterday => 'yesterday';

  @override
  String communicationDayAtTime(String day, String time) {
    return '$day · $time';
  }

  @override
  String communicationDatePlanned(String when) {
    return 'Planned $when';
  }

  @override
  String communicationDateEdited(String when) {
    return 'Edited $when';
  }

  @override
  String get communicationSearchLabel => 'Search';

  @override
  String get communicationSearchPlaceholder => 'Search titles and messages';

  @override
  String get communicationFilterStatus => 'Status';

  @override
  String get communicationFilterCategory => 'Category';

  @override
  String communicationFilterShown(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String communicationFilterClear(int count) {
    return 'Clear ($count)';
  }

  @override
  String get communicationFilterClearAll => 'Clear filters';

  @override
  String get communicationUntitled => 'Untitled';

  @override
  String get communicationLoading => 'Loading announcements';

  @override
  String get communicationErrorNetworkTitle => 'No connection';

  @override
  String get communicationErrorNetwork =>
      'Announcements are read online. Check the tablet connection, then try again.';

  @override
  String get communicationErrorUnauthorizedTitle => 'Session expired';

  @override
  String get communicationErrorUnauthorized => 'Sign in again to continue.';

  @override
  String get communicationErrorForbiddenTitle => 'Access denied';

  @override
  String get communicationErrorForbidden =>
      'Your account cannot access announcements. If this is a mistake, contact the administrator.';

  @override
  String get communicationErrorServerTitle => 'The server did not respond';

  @override
  String get communicationErrorServer =>
      'A server error occurred. Try again in a moment.';

  @override
  String get communicationErrorContactAdmin => 'Contact the administrator';

  @override
  String get communicationErrorReconnect => 'Sign in again';

  @override
  String get communicationRetry => 'Try again';

  @override
  String communicationErrorIncident(String code) {
    return 'Incident code: $code';
  }

  @override
  String get communicationEmptyTitle => 'No announcements yet';

  @override
  String get communicationEmptyMessage =>
      'Write a first announcement to inform parents: meeting, closure, payment reminder…';

  @override
  String get communicationEmptyFilteredTitle => 'No matching announcement';

  @override
  String get communicationEmptyFilteredMessage =>
      'Change the search or remove filters.';

  @override
  String get communicationNew => 'New announcement';

  @override
  String get communicationFromTemplate => 'Start from a template';

  @override
  String get communicationTemplateButton => 'Template';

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
    return 'Sent $when';
  }

  @override
  String get communicationBackToList => 'Announcements';

  @override
  String get communicationEditTitle => 'Edit announcement';

  @override
  String get communicationSectionContent => 'Content';

  @override
  String get communicationSectionContentHint => 'What parents will read';

  @override
  String get communicationSectionDiffusion => 'Delivery';

  @override
  String get communicationSectionDiffusionHint => 'How, and when';

  @override
  String get communicationCategoryLabel => 'Announcement category';

  @override
  String get communicationTitleLabel => 'Title';

  @override
  String get communicationTitlePlaceholder =>
      'E.g. Second-term parents meeting';

  @override
  String get communicationTitleRequired => 'Give the announcement a title.';

  @override
  String get communicationBodyLabel => 'Message';

  @override
  String get communicationBodyPlaceholder => 'Dear parents, …';

  @override
  String get communicationBodyHint =>
      'Inserted fields are replaced for each student when sending.';

  @override
  String get communicationBodyRequired => 'Write the message.';

  @override
  String get communicationBodyRefused =>
      'The server refused this message. Check it, then try again.';

  @override
  String communicationUnknownVariable(String tokens, String allowed) {
    return 'Unknown field: $tokens. Only $allowed are replaced.';
  }

  @override
  String get communicationInsert => 'Insert';

  @override
  String get communicationAmountOnlyOverdue =>
      'The amount due only exists in a reminder: overdue payments, or the recovery list.';

  @override
  String get communicationAmountMisplaced =>
      'The amount due is only known in a reminder (overdue payments, recovery list): remove it, or choose overdue payments.';

  @override
  String get communicationAmountInTitle =>
      'Put the amount due in the message, not the title: the title is shown as is in the WhatsApp message.';

  @override
  String get communicationChannelsLabel => 'Channels';

  @override
  String get communicationNoChannel => 'Turn on at least one channel.';

  @override
  String get communicationSendLabel => 'Sending';

  @override
  String get communicationSendNow => 'Now';

  @override
  String get communicationSendLater => 'Schedule';

  @override
  String get communicationScheduleDate => 'Date';

  @override
  String get communicationScheduleTime => 'Time';

  @override
  String get communicationScheduleNotFuture => 'Choose a time in the future.';

  @override
  String communicationScheduleHint(String when) {
    return 'Sent automatically $when (Kinshasa time).';
  }

  @override
  String communicationScheduledBanner(String when) {
    return 'Scheduled $when. Editable until it is sent.';
  }

  @override
  String communicationFailedBanner(String reason) {
    return 'The scheduled sending failed: $reason. Fix it if needed, then send or reschedule.';
  }

  @override
  String get communicationFailedNoReason => 'no reason given';

  @override
  String get communicationNoticeReloaded =>
      'This announcement changed in the meantime: its latest version was reloaded and your input kept. Check, then try again.';

  @override
  String get communicationNoticeLocked =>
      'This announcement has already been sent or cancelled: it can no longer be edited.';

  @override
  String get communicationSaveAsTemplate => 'Save as template';

  @override
  String get communicationDelete => 'Delete';

  @override
  String get communicationCancelSending => 'Cancel sending';

  @override
  String get communicationSaveDraft => 'Draft';

  @override
  String get communicationSend => 'Send';

  @override
  String get communicationSchedule => 'Schedule';

  @override
  String get communicationSending => 'Sending…';

  @override
  String get communicationKeep => 'Keep';

  @override
  String get communicationDeleteTitle => 'Delete this draft?';

  @override
  String get communicationDeleteMessage =>
      'It will disappear from the list. No parent was notified.';

  @override
  String get communicationCancelSendingTitle => 'Cancel sending?';

  @override
  String get communicationCancelSendingMessage =>
      'The announcement will not be sent and will disappear from the list.';

  @override
  String get communicationFailureSaveTitle => 'Saving failed';

  @override
  String get communicationFailureSendTitle => 'Sending failed';

  @override
  String get communicationFailureScheduleTitle => 'Scheduling failed';

  @override
  String get communicationFailureCancelTitle => 'Cancelling failed';

  @override
  String get communicationFailureNetwork =>
      'The tablet could not reach the server. Your input is kept, and retrying will never notify families twice.';

  @override
  String get communicationFailureForbidden =>
      'Your account is not allowed to send announcements.';

  @override
  String get communicationFailureServer =>
      'The server could not process the request. No parent was notified.';

  @override
  String get communicationRefusalChannelDisabled =>
      'WhatsApp is not yet enabled for your school. The draft stays saved; sending will be possible once enabled.';

  @override
  String get communicationRefusalNoRecipient =>
      'No message can be sent: none of these students\' guardians has a valid number.';

  @override
  String get communicationRefusalIncomplete =>
      'The announcement is incomplete. Check each section.';

  @override
  String get communicationToastDraft => 'Draft saved';

  @override
  String communicationToastScheduled(String when) {
    return 'Announcement scheduled · $when';
  }

  @override
  String get communicationToastScheduledNoDate => 'Announcement scheduled';

  @override
  String communicationToastSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Announcement sent: $count messages',
      one: 'Announcement sent: 1 message',
    );
    return '$_temp0';
  }

  @override
  String get communicationToastSentNoCount => 'Announcement sent';

  @override
  String get communicationToastCancelled =>
      'Announcement removed from the list';

  @override
  String get communicationSectionAudience => 'Recipients';

  @override
  String get communicationSectionAudienceHint =>
      'Each targeted student\'s guardians receive one message per student';

  @override
  String get communicationAudienceModeLabel => 'Targeting mode';

  @override
  String get communicationAudienceModeLevels => 'Levels';

  @override
  String get communicationAudienceModeClassrooms => 'Classes';

  @override
  String get communicationAudienceModeStudents => 'Students';

  @override
  String get communicationAudienceSchoolHint =>
      'All students enrolled this year, deactivated students excluded.';

  @override
  String get communicationAudienceNeedLevel => 'Choose at least one level.';

  @override
  String get communicationAudienceNeedClassroom => 'Choose at least one class.';

  @override
  String get communicationAudienceNeedStudent => 'Choose at least one student.';

  @override
  String get communicationNoClassroom =>
      'No class on this tablet for the current year.';

  @override
  String get communicationStudentSearchLabel => 'Search for a student';

  @override
  String get communicationStudentSearchPlaceholder =>
      'Last name, middle name, first name or class (at least 2 letters)';

  @override
  String get communicationStudentSearching => 'Searching…';

  @override
  String communicationStudentSearchFailed(String reason) {
    return 'The search failed. $reason';
  }

  @override
  String communicationStudentNoMatch(String query) {
    return 'No student matches “$query”.';
  }

  @override
  String get communicationStudentRemove => 'Remove';

  @override
  String get communicationStudentUnnamed => 'Selected student';

  @override
  String get communicationOverdueFee => 'Fee';

  @override
  String get communicationOverdueAllFees => 'All fees';

  @override
  String get communicationOverdueTranche => 'Instalment';

  @override
  String get communicationOverdueAllTranches => 'All instalments';

  @override
  String get communicationOverdueSince => 'Overdue for';

  @override
  String get communicationOverdueAnyAge => 'Any time';

  @override
  String communicationOverdueMoreThan(int days) {
    return 'Over $days days';
  }

  @override
  String get communicationOverdueRecomputed =>
      'The list is recomputed when sending: a family that has paid in the meantime receives nothing.';

  @override
  String get communicationReachInvalid => 'Choose at least one recipient.';

  @override
  String get communicationReachLoading => 'Computing reach';

  @override
  String get communicationReachFailed => 'Reach unavailable for now.';

  @override
  String communicationReachHeadline(int reachable, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$reachable of $total messages reachable',
      one: '$reachable of 1 message reachable',
    );
    return '$_temp0';
  }

  @override
  String communicationReachDetail(int students, int guardians) {
    String _temp0 = intl.Intl.pluralLogic(
      students,
      locale: localeName,
      other: '$students students',
      one: '1 student',
    );
    String _temp1 = intl.Intl.pluralLogic(
      guardians,
      locale: localeName,
      other: '$guardians guardians',
      one: '1 guardian',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String communicationReachUnreachable(int messages, int guardians) {
    String _temp0 = intl.Intl.pluralLogic(
      messages,
      locale: localeName,
      other: '$messages messages will not be sent',
      one: '1 message will not be sent',
    );
    String _temp1 = intl.Intl.pluralLogic(
      guardians,
      locale: localeName,
      other: '$guardians guardians have',
      one: '1 guardian has',
    );
    return '$_temp0: $_temp1 no valid number.';
  }

  @override
  String get communicationReachNoOverdue =>
      'No student is overdue on these fees. If your tariffs have no due date, no charge is ever overdue.';

  @override
  String get communicationPreviewTitle => 'Parent preview';

  @override
  String get communicationTabWrite => 'Write';

  @override
  String get communicationPreviewReadingPage => 'Reading page';

  @override
  String get communicationPreviewSampleNote =>
      'Example for one family: inserted fields are replaced for each student.';

  @override
  String get communicationPreviewChannelOff => 'Channel off';

  @override
  String get communicationPreviewEmptyBody => 'The message will appear here.';

  @override
  String communicationPreviewSignature(String school) {
    return 'The management · $school';
  }

  @override
  String get communicationSampleGuardian => 'Mrs Kabongo';

  @override
  String get communicationSampleSchool => 'Your school';

  @override
  String get communicationSampleStudent => 'Grâce KABONGO';

  @override
  String get communicationSampleClassroom => '6e A';

  @override
  String get communicationSampleAmount => '85 USD + 20,000 CDF';

  @override
  String communicationWhatsappTemplate(
    String guardian,
    String school,
    String student,
    String title,
  ) {
    return 'Hello $guardian, $school has sent you an announcement about $student: “$title”. Tap the button below to read it in full.';
  }

  @override
  String get communicationWhatsappFooter => 'Sent via ETEELO CONNECT';

  @override
  String get communicationWhatsappButton => 'Read the announcement';

  @override
  String get communicationWhatsappBusiness => 'Business account';

  @override
  String get communicationConfirmEyebrow => 'Check before sending';

  @override
  String communicationConfirmSendTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send $count messages?',
      one: 'Send 1 message?',
    );
    return '$_temp0';
  }

  @override
  String communicationConfirmScheduleTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Schedule $count messages?',
      one: 'Schedule 1 message?',
    );
    return '$_temp0';
  }

  @override
  String get communicationConfirmSendTitleUnknown => 'Send this announcement?';

  @override
  String get communicationConfirmScheduleTitleUnknown =>
      'Schedule this announcement?';

  @override
  String get communicationConfirmRecipients => 'Recipients';

  @override
  String communicationConfirmRecipientsValue(String audience, int students) {
    String _temp0 = intl.Intl.pluralLogic(
      students,
      locale: localeName,
      other: '$students students',
      one: '1 student',
    );
    return '$audience · $_temp0';
  }

  @override
  String get communicationConfirmImmediate => 'Immediately';

  @override
  String get communicationConfirmIrreversible =>
      'A sent announcement can no longer be edited or withdrawn.';

  @override
  String get communicationConfirmEdit => 'Edit';

  @override
  String get communicationConfirmSendNow => 'Send now';

  @override
  String get communicationDuplicate => 'Duplicate';

  @override
  String get communicationDetailMessages => 'Messages sent';

  @override
  String get communicationDetailPersonalised =>
      'Fields in braces were personalised for each student.';

  @override
  String get subMenuAnnouncementTemplates => 'Templates';

  @override
  String get communicationTemplatesSubtitle =>
      'Ready-to-reuse texts: category, title and message, with their inserted fields.';

  @override
  String get communicationTemplatePickTitle => 'Start from a template';

  @override
  String get communicationTemplatePickSubtitle =>
      'The draft takes the category, title and message; audience and channels remain to be chosen.';

  @override
  String get communicationTemplatesLoading => 'Loading templates';

  @override
  String get communicationTemplatesEmptyTitle => 'No templates yet';

  @override
  String get communicationTemplatesEmptyMessage =>
      'Save the announcements you send often: payment reminder, meeting, closure…';

  @override
  String get communicationTemplateCreate => 'Create a template';

  @override
  String get communicationTemplateEditTitle => 'Edit the template';

  @override
  String get communicationTemplateUse => 'Use';

  @override
  String get communicationTemplateEdit => 'Edit';

  @override
  String get communicationTemplateSave => 'Save';

  @override
  String get communicationTemplateHint =>
      'Tip: leave markers to fill in, such as [date] or [place].';

  @override
  String get communicationTemplateSaved => 'Template saved';

  @override
  String communicationTemplateSaveFailed(String reason) {
    return 'The template could not be saved. $reason';
  }

  @override
  String get communicationTemplateNeedsText =>
      'A template needs a title and a message.';

  @override
  String get communicationTemplateDeleteTitle => 'Delete this template?';

  @override
  String get communicationTemplateDeleteMessage =>
      'Announcements already sent are not affected.';

  @override
  String get communicationTemplateDeleted => 'Template deleted';

  @override
  String communicationTemplateDeleteFailed(String reason) {
    return 'The template could not be deleted. $reason';
  }

  @override
  String get communicationCancel => 'Cancel';

  @override
  String get communicationReasonNetwork =>
      'Check the connection, then try again.';

  @override
  String get communicationReasonForbidden =>
      'Your account does not have this permission.';

  @override
  String get communicationReasonServer =>
      'The server could not process the request. Try again in a moment.';

  @override
  String communicationReachFailedBecause(String reason) {
    return 'Reach unavailable. $reason';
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
  String get shortcutsHelpTitle => 'Keyboard shortcuts';

  @override
  String get shortcutsHelpSearch => 'Go to the search';

  @override
  String get shortcutsHelpSidebar => 'Collapse or expand the menu';

  @override
  String get shortcutsHelpCreate => 'New (enrollment, expense, announcement)';

  @override
  String get shortcutsHelpRefresh => 'Refresh the screen';

  @override
  String get shortcutsHelpPrint => 'Print the document shown';

  @override
  String get shortcutsHelpRows => 'Move from one row to the next';

  @override
  String get shortcutsHelpStep => 'Previous or next day or period';

  @override
  String get shortcutsHelpOpen => 'Open the row';

  @override
  String get shortcutsHelpSubmit => 'Submit a form';

  @override
  String get shortcutsHelpClose => 'Close a window';

  @override
  String get shortcutsHelpNewTab => 'Open a menu screen in a new tab (web)';

  @override
  String get shortcutsHelpThis => 'Show this help';

  @override
  String get shortcutsKeyEnter => 'Enter';

  @override
  String get shortcutsKeyEscape => 'Esc';

  @override
  String get shortcutsKeyClick => 'click';

  @override
  String get appUpdateAvailable =>
      'A new version of the application is available.';

  @override
  String get appUpdateReload => 'Reload';

  @override
  String get classesListDownloadCsv => 'Download as CSV';

  @override
  String get classesListExportDownloaded => 'Export downloaded.';

  @override
  String get classesListExportFileName => 'classes-export.csv';

  @override
  String get facturationDownloadStatementLabel => 'Download statement';

  @override
  String get facturationChargeStatementDownloaded => 'Statement downloaded';

  @override
  String get facturationChargeStatementFileName => 'fee-statement.csv';

  @override
  String get localDataRecoveryTitle => 'Local data unreadable';

  @override
  String get localDataRecoveryMessage =>
      'The data stored on this device can no longer be decrypted: its key is gone from the system keyring. If the keyring is only locked, unlock it and try again. Otherwise, erase the local data: the app will start from scratch and resync everything from the server.';

  @override
  String get localDataRecoveryRetry => 'Try again';

  @override
  String get localDataRecoveryReset => 'Erase local data';

  @override
  String get localDataRecoveryConfirmTitle => 'Erase local data?';

  @override
  String get localDataRecoveryConfirmMessage =>
      'Operations entered on this device and not yet sent to the server will be lost. You will need to sign in again.';

  @override
  String get localDataRecoveryConfirmCancel => 'Cancel';

  @override
  String get localDataRecoveryConfirmErase => 'Erase';

  @override
  String get localDataRecoveryResetFailed =>
      'Erasing failed. Close the app and try again.';

  @override
  String get environmentBadgeDev => 'DEV';

  @override
  String get environmentBadgeStaging => 'STG';

  @override
  String get environmentBadgeProd => 'PROD';

  @override
  String get subMenuAttendanceJustifications => 'Justifications';

  @override
  String get justificationTabOpen => 'To review';

  @override
  String get justificationTabOpenSubtitle => 'Submitted by parents';

  @override
  String justificationTabOpenBadge(int count) {
    return '$count pending';
  }

  @override
  String get justificationTabDecided => 'Reviewed';

  @override
  String get justificationTabDecidedSubtitle => 'Accepted and rejected';

  @override
  String get justificationEmptyOpenTitle => 'No justification to review';

  @override
  String get justificationEmptyDecidedTitle => 'No justification reviewed yet';

  @override
  String get justificationEmptyDescription =>
      'Absence justifications submitted by parents from the portal appear here.';

  @override
  String get justificationStatusPending => 'Pending';

  @override
  String get justificationStatusSending => 'Decision being sent';

  @override
  String get justificationStatusAccepted => 'Accepted';

  @override
  String get justificationStatusRejected => 'Rejected';

  @override
  String get justificationUnknownStudent => 'Student not found in the class';

  @override
  String get justificationParentNote => 'Parent\'s note';

  @override
  String get justificationSchoolNote => 'School\'s note';

  @override
  String justificationSubmittedOn(String date) {
    return 'Submitted on $date';
  }

  @override
  String justificationDecidedOn(String date) {
    return 'Decided on $date';
  }

  @override
  String get justificationBlockedNotAnAbsence =>
      'The register was corrected: the student is no longer absent that day. The request can only be rejected.';

  @override
  String get justificationBlockedMonthClosed =>
      'The month of the absence is closed. The request can only be rejected.';

  @override
  String get justificationAccept => 'Accept';

  @override
  String get justificationReject => 'Reject';

  @override
  String get justificationCancel => 'Cancel';

  @override
  String get justificationAcceptTitle => 'Accept the justification';

  @override
  String get justificationRejectTitle => 'Reject the justification';

  @override
  String justificationDecisionHint(String student, String day) {
    return 'Absence of $student, $day.';
  }

  @override
  String get justificationNoteLabel => 'School\'s note to the parent';

  @override
  String get justificationNoteRequired =>
      'Tell the parent why the request is rejected.';

  @override
  String get justificationNoteHelper => 'Visible to the parent on the portal.';

  @override
  String get justificationDecisionSaved =>
      'Decision saved: it is being sent to the server.';

  @override
  String get justificationDecisionConflict =>
      'This request has already been decided.';

  @override
  String get justificationDecisionFailed => 'The decision could not be saved.';

  @override
  String justificationDecidedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count justifications were already decided on another device: those decisions were kept.',
      one:
          'A justification was already decided on another device: that decision was kept.',
    );
    return '$_temp0';
  }

  @override
  String get justificationAttachmentOpen => 'View attachment';

  @override
  String get justificationAttachmentOffline => 'Attachment available online';

  @override
  String get justificationAttachmentUnavailable =>
      'The attachment could not be opened.';

  @override
  String get justificationAttachmentNotViewable =>
      'This type of attachment cannot be displayed.';

  @override
  String justificationAttachmentTitle(String student) {
    return 'Attachment · $student';
  }

  @override
  String get remiseSectionLabel => 'Submission';

  @override
  String get remiseModeEnClasse => 'In class';

  @override
  String get remiseModeEnLigne => 'Online';

  @override
  String get remiseHeureLimiteLabel => 'Deadline time';

  @override
  String get remiseHeureLimiteHint => 'End of the day';

  @override
  String get remiseHeureLimiteClear => 'Remove the deadline time';

  @override
  String get remiseDepotTardifLabel => 'Accept late submissions';

  @override
  String get remiseEnLigneHelp =>
      'The parent uploads the copy from the portal, on the homework date at the latest.';

  @override
  String get remiseEnClasseHelp =>
      'The copy is handed in class; nothing is uploaded on the portal.';

  @override
  String remiseAvant(String heure) {
    return 'before $heure';
  }

  @override
  String get remiseFinDuJour => 'end of day';

  @override
  String get remiseRetardAccepte => 'late accepted';

  @override
  String get remiseRejectedNotHomework =>
      'Submission settings only apply to homework: the server rejected them on this evaluation.';

  @override
  String get justificationStatusUnknown => 'Unknown status';

  @override
  String get justificationRefusalNoAuthor =>
      'Decision not sent: it was taken without a known user. Sign in again, then decide again.';

  @override
  String get justificationRefusalForbidden =>
      'Decision not sent: you are missing the right to amend the register.';

  @override
  String get justificationRefusalRejected =>
      'Decision rejected by the server. Decide again.';

  @override
  String get justificationRefusalNotSent =>
      'Decision not sent after several attempts. Decide again.';

  @override
  String get depotsSectionTitle => 'Uploaded copies';

  @override
  String depotsCompteur(int rendues, int total) {
    return '$rendues / $total handed in';
  }

  @override
  String get depotEtatRendu => 'Handed in';

  @override
  String get depotEtatRenduEnRetard => 'Handed in late';

  @override
  String get depotEtatPasRendu => 'Not handed in yet';

  @override
  String depotDeposeLe(String date) {
    return 'Uploaded on $date';
  }

  @override
  String get depotOuvrir => 'Open the copy';

  @override
  String get depotEnLigneSeulement => 'Copy available online';

  @override
  String get depotIndisponible => 'The copy could not be opened.';

  @override
  String get depotIllisible => 'This copy cannot be displayed.';

  @override
  String depotViewerTitle(String student) {
    return 'Copy · $student';
  }

  @override
  String get noteCommentaireAdd => 'Add a comment';

  @override
  String get noteCommentaireEdit => 'Edit the comment';

  @override
  String get noteCommentaireNeedsNote =>
      'Enter the grade first: the comment goes with it.';

  @override
  String noteCommentaireTitle(String student) {
    return 'Comment for $student';
  }

  @override
  String get noteCommentaireLabel => 'Comment';

  @override
  String get noteCommentaireHelper =>
      'Visible to parents once published. Clear the field to remove the comment.';

  @override
  String get noteCommentaireSave => 'Save';

  @override
  String get noteCommentaireCancel => 'Cancel';

  @override
  String get depotIncomplete => 'Incomplete copy';

  @override
  String get depotsEmptyTitle => 'No student in the class';

  @override
  String get depotsEmptyDescription =>
      'Copies uploaded by parents will show here, student by student.';

  @override
  String get publicationConfirmNotesPortal =>
      'Also visible on the parent portal, with each grade\'s comment and the class average (from 3 grades)';

  @override
  String get disciplinaryCaseVisibleToParents =>
      'Visible to parents on the portal: the incident, its severity and its sanction. A summons shows as a meeting request.';

  @override
  String get disciplinaryCommentsInternal =>
      'Internal to the school: comments are never shown to parents.';

  @override
  String get configurationSchoolPhoneOnPortal =>
      'The school phone is shown to parents on the portal as the contact, with the logo.';

  @override
  String get menuHrPersonnel => 'HR · Staff';

  @override
  String get subMenuHrPersonnelFile => 'Staff file';

  @override
  String get accueilModuleHrPersonnelDescription =>
      'How many staff, who they are, and each one\'s record.';

  @override
  String get hrPersonnelEyebrow => 'HR · Staff';

  @override
  String hrFileIntro(String agents) {
    return '$agents · teachers, administrative and support staff, entered on the tablet and synced as soon as the network returns.';
  }

  @override
  String get hrFileIntroUnknown =>
      'Teachers, administrative and support staff, entered on the tablet and synced as soon as the network returns.';

  @override
  String get hrFileOnline => 'Online';

  @override
  String get hrFileOffline => 'Offline';

  @override
  String hrFilePending(int count) {
    return '$count pending';
  }

  @override
  String get hrFilePendingShow => 'Show staff waiting to be sent';

  @override
  String get hrFilePendingChip => 'Waiting to be sent';

  @override
  String get hrFileTileTeachers => 'Teachers';

  @override
  String get hrFileTileAdministrative => 'Administrative';

  @override
  String get hrFileTileAdministrativeShort => 'Admin.';

  @override
  String get hrFileTileSupport => 'Support staff';

  @override
  String get hrFileTileSupportShort => 'Support';

  @override
  String hrFileCountPermanent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count permanent',
      one: '1 permanent',
    );
    return '$_temp0';
  }

  @override
  String hrFileCountVacataire(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hourly',
      one: '1 hourly',
    );
    return '$_temp0';
  }

  @override
  String hrFileCountConventionne(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count state-paid',
      one: '1 state-paid',
    );
    return '$_temp0';
  }

  @override
  String hrFileCountNoContract(int count) {
    return '$count without contract';
  }

  @override
  String get hrFileContractFilter => 'Filter by contract';

  @override
  String get hrFilePermanents => 'Permanent';

  @override
  String get hrFileVacataires => 'Hourly';

  @override
  String get hrFileConventionnes => 'State-paid';

  @override
  String get hrFileNoContract => 'No contract yet';

  @override
  String get hrFileCategoryAll => 'All';

  @override
  String get hrFileSyncShort => 'Synced';

  @override
  String get hrFileSending => 'Sending…';

  @override
  String get hrFileLegendSending => 'sending';

  @override
  String hrFileResendA11y(String name) {
    return 'Retry sending $name';
  }

  @override
  String get hrFileResendNothing =>
      'Nothing to resend: open the record to fix what the server refused.';

  @override
  String get hrFileResendFailed =>
      'The tablet could not restart the sending. Try again.';

  @override
  String get hrFileLoading => 'Loading the staff file';

  @override
  String hrFileNoMatchText(String text) {
    return 'No one matches “$text” with these filters. Check the spelling or widen the filters.';
  }

  @override
  String get hrFileNoMatch => 'No staff member matches these filters.';

  @override
  String get hrFileEmptyMessage =>
      'Record the first staff member: identity, contract, then administrative documents. Everything works offline.';

  @override
  String get hrFileErrorNever =>
      'The staff file has never been downloaded to this tablet. Connect it once to fetch the records.';

  @override
  String get hrFileErrorSession =>
      'Your session has expired. Offline entries stay on the tablet; sign in again to send them.';

  @override
  String get hrFileErrorForbidden =>
      'Your profile does not allow viewing staff records. Ask your school administrator for access.';

  @override
  String get hrFileErrorServerTitle => 'Server error';

  @override
  String get hrFileErrorServer =>
      'The server could not return the staff file. Try again in a moment; if it persists, give the code to support.';

  @override
  String hrFileAdded(String name) {
    return '$name added to the file';
  }

  @override
  String get hrFileUpdated => 'Record updated';

  @override
  String hrFileDocumentAdded(String label) {
    return 'Document added to the record: $label';
  }

  @override
  String get hrFileSavedOnline =>
      'Saved on the tablet · being sent to the server';

  @override
  String get hrFileSavedOffline =>
      'Saved on the tablet · will be sent when the network returns';

  @override
  String hrFileSavedProvisional(String number) {
    return 'Saved on the tablet · provisional number $number — will be sent when the network returns';
  }

  @override
  String get hrFileDocumentSending => 'Being sent to the server';

  @override
  String get hrFileDocumentStored => 'Stored on the tablet';

  @override
  String hrDashboardSubtitle(String agents, String year) {
    return 'Who works at the school · $agents · year $year';
  }

  @override
  String hrDashboardSubtitleNoYear(String agents) {
    return 'Who works at the school · $agents';
  }

  @override
  String get hrDashboardActionList => 'Staff list';

  @override
  String get hrDashboardActionOpenFile => 'Open the file';

  @override
  String hrAgentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff',
      one: '1 staff member',
      zero: '0 staff',
    );
    return '$_temp0';
  }

  @override
  String hrCountWomen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count women',
      one: '1 woman',
      zero: '0 women',
    );
    return '$_temp0';
  }

  @override
  String hrCountMen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count men',
      one: '1 man',
      zero: '0 men',
    );
    return '$_temp0';
  }

  @override
  String hrCountSexUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count not stated',
      one: '1 not stated',
    );
    return '$_temp0';
  }

  @override
  String hrJoin(String first, String second) {
    return '$first · $second';
  }

  @override
  String get hrKpiHeadcount => 'Headcount';

  @override
  String get hrKpiTeachers => 'Teachers';

  @override
  String hrKpiTeachersSubline(int percent, int others) {
    return '$percent% · $others outside teaching';
  }

  @override
  String get hrKpiSeniority => 'Average length of service';

  @override
  String hrKpiSeniorityValue(String value) {
    return '$value yrs';
  }

  @override
  String hrKpiSeniorityDean(String name, String seniority) {
    return 'longest-serving: $name · $seniority';
  }

  @override
  String get hrKpiSeniorityNone => 'no entry date';

  @override
  String hrKpiSeniorityExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count without entry date, not averaged',
      one: '1 without entry date, not averaged',
    );
    return '$_temp0';
  }

  @override
  String hrSeniorityYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yrs',
      one: '1 yr',
      zero: 'under 1 yr',
    );
    return '$_temp0';
  }

  @override
  String get hrSeniorityUnknown => 'entry date not stated';

  @override
  String hrSyncPendingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes still on the tablet',
      one: '1 change still on the tablet',
    );
    return '$_temp0';
  }

  @override
  String get hrSyncPendingBody =>
      'Records or documents entered offline: they will reach the server when the network is back. They are not counted here yet — figures, list and PDF are the server\'s.';

  @override
  String get hrByCategoryTitle => 'By category';

  @override
  String get hrByCategoryHint => 'Tap a row to see these staff';

  @override
  String get hrFilterActive => 'active filter';

  @override
  String get hrCategoryUnknown => 'Not stated';

  @override
  String get hrParityTitle => 'Gender balance';

  @override
  String get hrParityHint => 'Women and men, by category';

  @override
  String get hrParityAll => 'All staff';

  @override
  String hrParityCounts(int women, int men) {
    return '$women W · $men M';
  }

  @override
  String hrParityCountsUnknown(int women, int men, int unknown) {
    return '$women W · $men M · $unknown n.s.';
  }

  @override
  String get hrParityWomen => 'Women';

  @override
  String get hrParityMen => 'Men';

  @override
  String get hrParityUnknown => 'Not stated';

  @override
  String get hrRosterTitle => 'Who they are';

  @override
  String get hrRosterScopeAll => 'all staff';

  @override
  String get hrRosterScopeSearch => 'search';

  @override
  String get hrRosterSearchLabel => 'Search staff';

  @override
  String get hrRosterSearchPlaceholder => 'Name, role, subject, staff number…';

  @override
  String get hrCategoryFilterLabel => 'Category';

  @override
  String hrCategoryAllCount(int count) {
    return 'All · $count';
  }

  @override
  String hrCategoryOptionCount(String label, int count) {
    return '$label · $count';
  }

  @override
  String get hrRosterPdf => 'PDF';

  @override
  String get hrRosterPdfTooltip => 'Download the list as shown, as a PDF';

  @override
  String hrRosterSince(String date) {
    return 'since $date';
  }

  @override
  String hrRosterDossierTooltip(int done, int total) {
    return '$done of $total documents on file';
  }

  @override
  String get hrRosterEmptyTitle => 'No staff match';

  @override
  String hrRosterEmptyMessage(String scope) {
    return 'Change the search or remove the “$scope” filter.';
  }

  @override
  String get hrRosterShowAll => 'Show all';

  @override
  String get hrRosterFooter => 'Tap a staff member to open their record';

  @override
  String get hrDashboardFootnote =>
      'Attendance and payroll have their own modules: HR · Attendance and HR · Payroll.';

  @override
  String get hrDashboardEmptyTitle => 'No staff on file';

  @override
  String get hrDashboardEmptyMessage =>
      'The staff file is empty. Record the first staff member: their record, their contract and their documents.';

  @override
  String get hrDashboardEmptyAction => 'Add a staff member';

  @override
  String hrFileFooterAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff on file',
      one: '1 staff member on file',
      zero: 'No staff on file',
    );
    return '$_temp0';
  }

  @override
  String hrFileFooterFiltered(String shown, int total) {
    return '$shown of $total';
  }

  @override
  String hrDecimal(int whole, int tenth) {
    return '$whole.$tenth';
  }

  @override
  String get hrKpiSeniorityEmpty => '—';

  @override
  String get staffTableSortAscending => 'Sorted A to Z; tap to reverse';

  @override
  String get staffTableSortDescending => 'Sorted Z to A; tap to reverse';

  @override
  String get hrAgentNotFoundTitle => 'Staff member not found';

  @override
  String get hrAgentNotFoundMessage =>
      'This record is not in the tablet\'s staff file: the staff member may have been removed, or the link comes from another school.';

  @override
  String get hrAgentNotFoundAction => 'Back to staff';

  @override
  String get hrDashboardSubtitleBare => 'Who works at the school';

  @override
  String get hrRosterLoading => 'Loading the staff list';

  @override
  String get hrRosterColumnAgent => 'Staff member';

  @override
  String get hrRosterColumnCategory => 'Category';

  @override
  String get hrRosterColumnContract => 'Contract';

  @override
  String get hrRosterColumnSeniority => 'Seniority';

  @override
  String get hrRosterColumnDossier => 'File';

  @override
  String get hrRosterOpen => 'Open the record';

  @override
  String get hrRosterUnit => 'staff members';

  @override
  String get hrStaffReportPreparing => 'Preparing…';

  @override
  String get hrStaffReportWaiting => 'Please wait…';

  @override
  String get hrStaffReportTitle => 'Staff list';

  @override
  String hrStaffReportBusy(int seconds) {
    return 'A document is already being prepared. Try again in $seconds s.';
  }

  @override
  String get hrStaffReportForbidden =>
      'You do not have access to the staff list.';

  @override
  String hrStaffReportTooLarge(int lines, int cap) {
    return '$lines staff members, beyond the document\'s $cap: add a search or a category.';
  }

  @override
  String get hrStaffReportFailed => 'The staff list could not be prepared.';

  @override
  String get hrDashboardErrorServerTitle => 'The server did not answer';

  @override
  String get hrDashboardErrorServer =>
      'The staff figures could not be read from the server. Try again in a moment; if the problem persists, contact support.';

  @override
  String get hrDashboardPendingOnlyTitle => 'Nothing on the server yet';

  @override
  String get hrDashboardPendingOnlyMessage =>
      'The staff entered on this tablet have not reached the server yet: they will appear here once sent.';

  @override
  String get hrStaffReportNoYear =>
      'No current school year: the list cannot be numbered.';

  @override
  String get hrStaffReportSessionExpired =>
      'Session expired: sign in again to print the list.';

  @override
  String get presenceProfileNotEvaluated => 'Not evaluated';

  @override
  String get presenceProfileAbsentee => 'Often absent';

  @override
  String get presenceProfileLate => 'Often late';

  @override
  String get presenceProfileExemplary => 'Exemplary';

  @override
  String get presenceProfileRegular => 'Regular';

  @override
  String get presenceProfileRuleNotEvaluated =>
      'No day marked over the period.';

  @override
  String get presenceProfileRuleAbsentee =>
      'Absent on at least 10% of the marked days, or at least 3 unjustified absences.';

  @override
  String get presenceProfileRuleLate =>
      'Late on more than 15% of the marked days.';

  @override
  String get presenceProfileRuleExemplary =>
      'Present on at least 97% of the marked days, late on 5% at most.';

  @override
  String get presenceProfileRuleRegular =>
      'Neither often absent, often late nor exemplary.';

  @override
  String get menuHrPresence => 'HR · Attendance';

  @override
  String get subMenuHrPresenceRegister => 'Daily register';

  @override
  String get accueilModuleHrPresenceDescription =>
      'Who came in, at what time, and the month\'s totals.';

  @override
  String get hrPresenceEyebrow => 'HR · Attendance';

  @override
  String get hrPresenceRegisterSubtitle =>
      'The prefect or the deputy head marks attendance from the tablet, in class or at the front desk — even offline.';

  @override
  String get hrPresenceActionMark => 'Mark attendance';

  @override
  String get hrPresenceRefresh => 'Refresh';

  @override
  String get hrPresenceDashboardSubtitleBare => 'Staff attendance';

  @override
  String hrPresenceDashboardSubtitle(String period) {
    return 'Staff attendance · $period';
  }

  @override
  String hrPresenceWindowRange(String from, String to) {
    return 'from $from to $to';
  }

  @override
  String hrPresenceWindowYear(String year, String to) {
    return 'school year $year · up to $to';
  }

  @override
  String hrPresenceWeekdayDay(String weekday, int day) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      'other': 'Sun',
    });
    return '$_temp0 $day';
  }

  @override
  String hrPresenceMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      'other': 'Dec',
    });
    return '$_temp0';
  }

  @override
  String get hrPresenceNoValue => '—';

  @override
  String get hrPresenceKpisA11y => 'Staff attendance over the period';

  @override
  String get hrPresenceKpiRate => 'Attendance rate';

  @override
  String hrPresenceKpiRateSubline(int presences, int scored) {
    String _temp0 = intl.Intl.pluralLogic(
      presences,
      locale: localeName,
      other: '$presences present',
      one: '1 present',
      zero: '0 present',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scored,
      locale: localeName,
      other: '$scored marks',
      one: '1 mark',
      zero: '0 marks',
    );
    return '$_temp0 out of $_temp1';
  }

  @override
  String get hrPresenceKpiLate => 'Late arrivals';

  @override
  String hrPresenceMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String hrPresenceKpiLateSubline(int minutes, int punctuality) {
    return '$minutes min · punctuality $punctuality %';
  }

  @override
  String get hrPresenceKpiUnjustified => 'Unexcused absences';

  @override
  String get hrPresenceKpiUnjustifiedSubline => 'shown on the payslip';

  @override
  String get hrPresenceKpiJustified => 'Excused absences';

  @override
  String get hrPresenceKpiJustifiedSubline => 'with a reason';

  @override
  String hrPresenceUnscoredTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff-days not marked',
      one: '1 staff-day not marked',
    );
    return '$_temp0';
  }

  @override
  String get hrPresenceUnscoredBody =>
      'They count neither as present nor as absent: the rate only uses the marked days.';

  @override
  String get hrPresenceUnscoredAction => 'Complete the register';

  @override
  String hrPresenceUnsyncedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count marks still on this tablet',
      one: '1 mark still on this tablet',
    );
    return '$_temp0';
  }

  @override
  String get hrPresenceUnsyncedBody =>
      'These figures come from the server and do not count them yet. They are sent automatically as soon as the network is back.';

  @override
  String get hrPresenceChartTitleDay => 'Attendance day by day';

  @override
  String get hrPresenceChartTitleMonth => 'Attendance month by month';

  @override
  String get hrPresenceChartSubtitle =>
      'Share of marked staff present (green) and absent (red)';

  @override
  String get hrPresenceChartLegendPresent => 'Present (on time or late)';

  @override
  String get hrPresenceChartLegendAbsent => 'Absent';

  @override
  String get hrPresenceChartLegendEmpty => 'Not marked';

  @override
  String get hrPresenceChartLegendNarrow =>
      'Attendance rate in % above each bar';

  @override
  String hrPresenceBarDescription(
    String when,
    int presentPct,
    int presences,
    int scored,
    int absentPct,
  ) {
    return '$when · present $presentPct % ($presences/$scored) · absent $absentPct %';
  }

  @override
  String hrPresenceBarEmpty(String when) {
    return '$when · nothing marked';
  }

  @override
  String get hrPresenceStaffTitle => 'Attendance by staff member';

  @override
  String hrPresenceStaffSubtitle(String period) {
    return '$period · least to most regular';
  }

  @override
  String hrPresenceStaffSubtitleTap(String period) {
    return '$period · least to most regular · open a staff member for details';
  }

  @override
  String get hrPresenceStaffSearchLabel => 'Search';

  @override
  String get hrPresenceStaffSearchPlaceholder => 'Find a staff member…';

  @override
  String get hrPresenceStaffOpen => 'See details';

  @override
  String get hrPresenceColAgent => 'Staff member';

  @override
  String get hrPresenceColJob => 'Job title';

  @override
  String get hrPresenceColRate => 'Attendance';

  @override
  String get hrPresenceColLate => 'Late';

  @override
  String get hrPresenceColJustified => 'Excused';

  @override
  String get hrPresenceColUnjustified => 'Unexcused';

  @override
  String hrPresenceLateCell(int count, int minutes) {
    return '$count · $minutes min';
  }

  @override
  String get hrPresenceStaffEmptyTitle => 'No staff member matches';

  @override
  String hrPresenceStaffEmptyMessage(String text) {
    return 'Nothing for “$text”.';
  }

  @override
  String get hrPresenceStaffShowAll => 'Show all';

  @override
  String get hrPresenceNoClassDaysTitle => 'No school days in this period';

  @override
  String get hrPresenceNoClassDaysMessage =>
      'Weekend or holidays: nothing was to be marked. Pick another period.';

  @override
  String get hrPresenceNoStaffTitle => 'No staff expected';

  @override
  String get hrPresenceNoStaffMessage =>
      'No contract covers this period: there was nobody to mark.';

  @override
  String get hrPresenceErrorServerTitle => 'The server did not respond';

  @override
  String get hrPresenceErrorServer =>
      'Staff attendance could not be read from the server. Try again in a moment; if the problem persists, contact support.';

  @override
  String get hrPresenceReportTitle => 'Staff attendance';

  @override
  String get hrPresenceReportTooltip =>
      'Download this table as a PDF, as shown';

  @override
  String get hrPresenceReportForbidden =>
      'You do not have access to staff attendance.';

  @override
  String get hrPresenceReportNoYear =>
      'No current school year: the document cannot be numbered.';

  @override
  String hrPresenceReportTooLarge(int lines, int cap) {
    return '$lines staff members, over the document\'s $cap: add a search.';
  }

  @override
  String get hrPresenceReportFailed =>
      'The staff attendance document could not be prepared.';

  @override
  String get hrPresenceAgentTitle => 'Staff member attendance';

  @override
  String get hrPresenceAllAgents => 'All staff';

  @override
  String get hrPresenceAgentOpenPayroll => 'Open payroll';

  @override
  String get hrPresenceAgentMonthRate => 'Attendance this month';

  @override
  String hrPresenceAgentClassDays(int classDays, int unscored) {
    String _temp0 = intl.Intl.pluralLogic(
      classDays,
      locale: localeName,
      other: '$classDays school days',
      one: '1 school day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unscored,
      locale: localeName,
      other: '$unscored not marked',
      one: '1 not marked',
      zero: 'all marked',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get hrPresenceAgentTrendTitle => 'Six-month trend';

  @override
  String hrPresenceTrendDescription(String when, int pct) {
    return '$when · attendance $pct %';
  }

  @override
  String get subMenuHrPresenceFiche => 'Individual record';

  @override
  String get hrPresenceFicheSubtitle =>
      'Pick a staff member: their attendance profile, by month or for the year.';

  @override
  String get hrPresenceFicheListTitle => 'Staff';

  @override
  String get hrPresenceFicheSearchPlaceholder =>
      'Name, job title or staff number…';

  @override
  String get hrPresenceFicheEmptyMessage =>
      'No staff member for these criteria.';

  @override
  String get hrPresenceProfilesLoading => 'Loading attendance profiles';

  @override
  String get hrPresenceScopeA11y => 'Record scope';

  @override
  String get hrPresenceScopeMonthly => 'Monthly';

  @override
  String get hrPresenceScopeYearly => 'Yearly';

  @override
  String hrPresenceYearScope(String year, String to) {
    return 'School year $year · up to $to';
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
    return 'Attendance $presence, late $late, absent $absent';
  }

  @override
  String get hrPresenceLegendOnTime => 'On time';

  @override
  String get hrPresenceLegendLate => 'Late';

  @override
  String get hrPresenceLegendAbsent => 'Absent';

  @override
  String get hrPresenceLegendShare =>
      '(% of marked days) · hold or hover a profile for its rule';

  @override
  String get hrPresenceStaffList => 'Staff list';

  @override
  String get hrPresenceAgentOpenFiche => 'Open their individual record';

  @override
  String hrPresenceProfileOf(String scope) {
    return 'Profile · $scope';
  }

  @override
  String hrPresenceScopeYearLabel(String year) {
    return 'year $year';
  }

  @override
  String hrPresenceFicheRateDetail(int presences, int scored) {
    String _temp0 = intl.Intl.pluralLogic(
      presences,
      locale: localeName,
      other: '$presences days',
      one: '1 day',
      zero: '0 days',
    );
    String _temp1 = intl.Intl.pluralLogic(
      scored,
      locale: localeName,
      other: '$scored marked',
      one: '1 marked',
    );
    return '$_temp0 out of $_temp1';
  }

  @override
  String get hrPresenceFicheLateRate => 'Late rate';

  @override
  String hrPresenceFicheLateDetail(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late arrivals',
      one: '1 late arrival',
      zero: 'no late arrival',
    );
    return '$_temp0 · $minutes min in all';
  }

  @override
  String get hrPresenceFicheAbsenceRate => 'Absence rate';

  @override
  String get hrPresenceYearTitle => 'Month by month';

  @override
  String get hrPresenceMonthHoliday => 'School holidays';

  @override
  String get hrPresenceMonthFuture => 'Upcoming';

  @override
  String hrPresenceMonthScored(int scored, int classDays) {
    return '$scored/$classDays days marked';
  }

  @override
  String get subMenuHrPresenceRecap => 'Monthly summary';

  @override
  String get hrPresenceRecapSubtitle =>
      'Each staff member\'s attendance totals for the month, then its closing: the month\'s pay is computed from these figures.';

  @override
  String hrPresenceRecapClassDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count school days',
      one: '1 school day',
    );
    return '$_temp0';
  }

  @override
  String hrPresenceRecapClassDaysToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count school days so far',
      one: '1 school day so far',
    );
    return '$_temp0';
  }

  @override
  String get hrPresenceRecapUnsynced => 'Still on this tablet';

  @override
  String get hrPresenceRecapCurrentMonth => 'Current month';

  @override
  String get hrPresenceRecapNotClosed => 'Month not closed';

  @override
  String get hrPresenceRecapCloseExplain =>
      'Closing freezes the month\'s marks: that month\'s pay can then be computed from them.';

  @override
  String hrPresenceRecapCloseFrom(String day) {
    return 'Can be closed from $day';
  }

  @override
  String get hrPresenceRecapClosedOnTablet =>
      'Closing saved on this tablet, waiting to be sent';

  @override
  String hrPresenceRecapClosedBy(String when, String by) {
    return 'on $when by $by';
  }

  @override
  String hrPresenceRecapDaysWorked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days worked',
      one: '1 day worked',
      zero: 'no day worked',
    );
    return '$_temp0';
  }

  @override
  String get hrPresenceRecapLegend =>
      'U = unexcused · E = excused · a row opens the individual record';

  @override
  String get staffAttendanceCloseIrreversible =>
      'Only the management can reopen a closed month, as long as its pay is not validated.';

  @override
  String get hrPresenceNoYearTitle => 'No current school year';

  @override
  String get hrPresenceNoYearMessage =>
      'The school is between two years: the yearly view returns when the next one opens.';

  @override
  String get hrPresenceRecapCloseRefused =>
      'The server refused the last action on this month (closing or reopening): check the month, then try again.';

  @override
  String get hrPresenceRecapRefusedForbidden =>
      'Reopening refused by the server: this account may not reopen a month.';

  @override
  String get hrPresenceRecapRefusedPayroll =>
      'Reopening refused by the server: this month\'s payroll is validated, it can no longer be reopened.';

  @override
  String get hrPresenceRecapRefusedOutOfYear =>
      'Reopening refused by the server: this month is outside the current school year.';

  @override
  String get hrPresenceAgentNotFoundMessage =>
      'The server does not know this staff member in this school: they may have been removed, or the link comes from another school.';

  @override
  String get hrPresenceErrorForbidden =>
      'Your profile does not allow you to view staff attendance.';

  @override
  String hrPresenceYearRowA11y(
    String month,
    String presence,
    String late,
    String absent,
  ) {
    return '$month: attendance $presence, late $late, absent $absent';
  }

  @override
  String get hrPresenceYearOpen => 'See this month';

  @override
  String get hrPresenceChartScrollHint =>
      'Swipe the chart to see the start of the period';

  @override
  String get menuHrPayroll => 'HR · Payroll';

  @override
  String get accueilModuleHrPayrollDescription =>
      'The month\'s ledger, advances and loans, arrears and the pay scale.';

  @override
  String get subMenuPayrollAdvances => 'Advances & loans';

  @override
  String get subMenuPayrollSettings => 'Settings';

  @override
  String payrollSettingsErrorRange(int min, int max) {
    return 'Between $min and $max';
  }

  @override
  String get payrollSettingsErrorAmount => 'Invalid amount';

  @override
  String get payrollSettingsErrorStep => 'At least one cent';

  @override
  String payrollSettingsInCurrency(String label, String currency) {
    return '$label · $currency';
  }

  @override
  String get payrollSettingsMonthTitle => 'Pay month';

  @override
  String get payrollSettingsMonthSubtitle =>
      'Hours in a full month; an unexcused absence = base ÷ the month\'s working days.';

  @override
  String get payrollSettingsLegalTitle => 'Statutory deductions';

  @override
  String get payrollSettingsLegalSubtitle =>
      'Flat IPR per paid employee, CNSS in ‰ of base pay.';

  @override
  String get payrollSettingsOvertimeTitle => 'Overtime';

  @override
  String get payrollSettingsOvertimeSubtitle =>
      'Premium, default rate and rate rounding step.';

  @override
  String get payrollSettingsAllowanceTitle => 'Family allowances';

  @override
  String get payrollSettingsAllowanceSubtitle =>
      'Amount per child and the statuses entitled to it.';

  @override
  String get payrollSettingsStateErrors =>
      'Fix the fields in red before saving.';

  @override
  String payrollSettingsStateDirty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unsaved changes · will apply to $count open payrolls',
      one: 'Unsaved changes · will apply to 1 open payroll',
    );
    return '$_temp0';
  }

  @override
  String get payrollSettingsStateClean => 'Pay scale up to date';

  @override
  String get payrollSettingsReset => 'Restore default values';

  @override
  String get payrollSettingsSave => 'Save the pay scale';

  @override
  String get payrollSettingsDiscardMessage =>
      'Unsaved changes to the pay scale will be lost.';

  @override
  String get payrollSettingsNotYetSynced =>
      'The pay scale has not been downloaded to this tablet yet: default values are shown.';

  @override
  String get payrollSettingsReadOnly =>
      'Read only — only the management can change the pay scale.';

  @override
  String get payrollAdvanceApprove => 'Approve';

  @override
  String get payrollAdvanceRefuse => 'Refuse';

  @override
  String get payrollAdvanceDisburse => 'Disburse';

  @override
  String get payrollAdvanceWaitsDirection => 'Awaiting management';

  @override
  String get payrollAdvanceWaitsCash => 'Awaiting the cashier';

  @override
  String payrollAdvanceApprovedOn(String date, String name) {
    return 'approved on $date by $name';
  }

  @override
  String get payrollAdvanceRefuseTitle => 'Refuse the advance request';

  @override
  String get payrollAdvanceRefuseConfirm => 'Refuse the request';

  @override
  String get payrollAdvanceRefuseHint =>
      'The reason is passed on to the bursar; a new request remains possible.';

  @override
  String payrollToastAdvanceApproved(String amount, String name) {
    return 'Request for $amount approved · $name';
  }

  @override
  String payrollToastAdvanceRefused(String name) {
    return 'Request refused · $name — reason passed on to the bursar';
  }

  @override
  String payrollToastAdvanceDisbursed(String amount, String name) {
    return 'Advance of $amount disbursed to $name';
  }

  @override
  String get payrollAdvancesToApprove => 'Requests to approve';

  @override
  String get payrollAdvancesFilterRefused => 'Refused';

  @override
  String get payrollAdvancesRefusedEmpty => 'No refused request';

  @override
  String get payrollAdvanceColDecided => 'Decided on';

  @override
  String get payrollAdvanceColReason => 'Reason';

  @override
  String get payrollDashNet => 'Net to pay';

  @override
  String get payrollDashAbsence => 'Unexcused absences';

  @override
  String get payrollDashAdvances => 'Loans & advances';

  @override
  String get payrollDashLegal => 'IPR & CNSS';

  @override
  String get payrollDashChildcare => 'Children\'s fees';

  @override
  String get payrollDashForecastTitle => 'Planned and actual this month';

  @override
  String payrollDashValidatedOn(String date) {
    return 'Payroll validated on $date';
  }

  @override
  String get payrollDashDraftSubtitle =>
      'The actual still moves with attendance and the variables';

  @override
  String get payrollDashPlanned => 'Planned cost';

  @override
  String payrollDashLessThanPlanned(String amount, int percent) {
    return '$amount less than planned (− $percent %)';
  }

  @override
  String payrollDashArrearsCarried(String arrears, String total) {
    return '+ $arrears of prioritised arrears this month: $total to pay in total';
  }

  @override
  String get payrollDashPaid => 'Paid';

  @override
  String get payrollDashDeferred => 'Deferred';

  @override
  String get payrollDashUnpaid => 'Unpaid';

  @override
  String get payrollDashNotYet => 'Not yet paid';

  @override
  String get payrollDashPaidTitle => 'Net to pay: paid and unpaid';

  @override
  String payrollDashUnpaidSummary(int partial, int unpaid) {
    return 'Partial: $partial · Nothing paid: $unpaid';
  }

  @override
  String get payrollDashNothingBeforeValidation =>
      'Nothing is paid before validation.';

  @override
  String get payrollDashPrepare => 'Prepare the payroll';

  @override
  String get payrollDashByMonth => 'Month by month';

  @override
  String get payrollDashAdvancesTitle => 'Loans & advances';

  @override
  String payrollDashAdvancesSubtitle(int count, String due) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count employees repaying',
      one: '1 employee repaying',
    );
    return '$_temp0 · $due still owed to the school';
  }

  @override
  String get payrollDashManage => 'Manage';

  @override
  String get payrollDashFilterOngoing => 'Ongoing';

  @override
  String get payrollDashFilterSettled => 'Settled';

  @override
  String get payrollDashAdvancesEmpty => 'No loan or advance ongoing';

  @override
  String payrollDashLeftOf(String amount) {
    return 'left of $amount';
  }

  @override
  String get payrollDashNothingThisMonth => 'nothing this month';

  @override
  String payrollDashGrantedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'on $dateString';
  }

  @override
  String payrollDashArrearsSubtitle(String due, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count employees',
      one: '1 employee',
    );
    return '$due owed to $_temp0 on validated payrolls';
  }

  @override
  String payrollDashTakenThisMonth(String amount) {
    return '− $amount this month';
  }

  @override
  String payrollDashRepaidA11y(int percent) {
    return '$percent % repaid';
  }

  @override
  String get payrollDashArrearsTitle => 'Arrears by employee';

  @override
  String get payrollDashSettle => 'Settle in the payroll';

  @override
  String get payrollDashArrearsEmpty =>
      'All salaries of validated payrolls are paid';

  @override
  String get payrollDashPriority => 'priority';

  @override
  String get payrollDashColPlanned => 'Planned';

  @override
  String get payrollDashColDeductions => 'Deductions';

  @override
  String get payrollDashColNet => 'Month\'s net';

  @override
  String get payrollDashColArrears => '+ Arrears';

  @override
  String get payrollDashColReceived => 'Received';

  @override
  String get payrollDashColRemaining => 'Remaining';

  @override
  String payrollDashTotal(String currency) {
    return 'Total $currency';
  }

  @override
  String get payrollDashStatusToDisburse => 'To pay out';

  @override
  String get payrollDashStatusSettled => 'Settled';

  @override
  String get payrollDashStatusPartial => 'Partial';

  @override
  String get payrollDashStatusDue => 'Due';

  @override
  String get payrollDashStaffTitle => 'What each employee receives';

  @override
  String payrollDashPdfFileName(String month) {
    return 'payroll-situation-$month';
  }

  @override
  String get payrollDashProvisional =>
      'Provisional amounts: the payroll is not validated yet';

  @override
  String get payrollDashPdf => 'PDF';

  @override
  String get payrollDashSearchHint => 'Search an employee or a job';

  @override
  String get payrollDashFilterOutstanding => 'Remaining to pay';

  @override
  String get payrollDashStaffEmpty => 'No employee matches';

  @override
  String get payrollDashShowAll => 'Show all';

  @override
  String get payrollDashOpenPayroll => 'Open the payroll';

  @override
  String get payrollDashNoPayroll => 'No payroll for this month';

  @override
  String get payrollDashCurrentMonth => 'Current month';

  @override
  String get payrollDashNotTracked =>
      'Payroll validated before v2: its payments were not recorded, nothing can be tracked.';

  @override
  String payrollDashMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count more — see Advances & loans',
      one: '+ 1 more — see Advances & loans',
    );
    return '$_temp0';
  }

  @override
  String get payrollAdvanceRetractedNote => 'Withdrawn by the requester';

  @override
  String payrollSettingsErrorLabel(int max) {
    return 'At most $max characters';
  }

  @override
  String get payrollSettingsAdvancesTitle =>
      'Advances, loans and children\'s fees';

  @override
  String get payrollSettingsAdvancesSubtitle =>
      'Cap of one instalment (a warning on request) and length of a loan.';

  @override
  String get payrollSettingsAdvanceMax =>
      'Cap of one instalment (% of base pay)';

  @override
  String get payrollSettingsLoanMax => 'Longest loan (months)';

  @override
  String get payrollSettingsChildcare => 'Deduct children\'s school fees';

  @override
  String get payrollSettingsEmployerTitle => 'Employer charges';

  @override
  String get payrollSettingsEmployerSubtitle =>
      'The employer cost on the dashboard; nothing is deducted on the payslip.';

  @override
  String get payrollSettingsCnssEmployer => 'Employer CNSS (‰ of gross)';

  @override
  String get payrollSettingsInpp => 'INPP (‰ of gross)';

  @override
  String get payrollSettingsOnem => 'ONEM (‰ of gross)';

  @override
  String get payrollSettingsPayslipTitle => 'Payslip';

  @override
  String get payrollSettingsPayslipSubtitle =>
      'The three signature captions; clearing one restores the paper model\'s.';

  @override
  String get payrollSettingsSignBeneficiary => 'First signature';

  @override
  String get payrollSettingsSignDirector => 'Second signature';

  @override
  String get payrollSettingsSignCashier => 'Third signature';

  @override
  String payrollAdvanceOverCap(int percent) {
    return 'The instalment exceeds $percent% of the monthly salary: consider spreading it.';
  }

  @override
  String payrollDashEmployerCost(String amount) {
    return '+ $amount of employer charges';
  }

  @override
  String payrollDashEmployerCostCurrent(String amount) {
    return '+ $amount of employer charges, at current rates';
  }

  @override
  String get payrollPayslipDownloadProvisional => 'Provisional payslip (PDF)';

  @override
  String get payrollPayslipOnlineOnly =>
      'Available online only: the server renders the provisional payslip.';

  @override
  String payrollPayslipPreviewFileName(String month) {
    return 'provisional-payslip-$month';
  }

  @override
  String get payrollToastValidatedMeanwhile =>
      'The payroll has just been validated: request the sealed payslip instead.';

  @override
  String get payrollToastPreviewUnsynced =>
      'Some of this month\'s entries are still waiting to be sent: the provisional payslip does not show them.';

  @override
  String payrollMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      'other': 'Dec',
    });
    return '$_temp0';
  }

  @override
  String get payrollMonthStripA11y => 'Payroll months';

  @override
  String payrollMonthPillA11y(String month, String status) {
    return '$month · $status';
  }

  @override
  String get payrollMonthNoPayroll => 'No payroll';

  @override
  String payrollNoticesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more points',
      one: '1 more point',
    );
    return '$_temp0';
  }

  @override
  String get payrollNoticesLess => 'Hide';

  @override
  String get payrollDashErrorServerTitle => 'The server did not answer';

  @override
  String get payrollDashErrorServer =>
      'The payroll dashboard could not be read from the server. Try again in a moment; if the problem persists, contact support.';

  @override
  String get payrollDashErrorForbidden =>
      'Your account cannot read the payroll. Ask the school administrator for this right.';

  @override
  String get payrollDashRefresh => 'Refresh';

  @override
  String payrollDashSituationAt(String date) {
    return 'Situation as of $date';
  }

  @override
  String get payrollDashKpiPaid => 'Paid';

  @override
  String payrollDashKpiPaidSubline(int percent, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff members settled',
      one: '1 staff member settled',
      zero: 'no staff member settled',
    );
    return '$percent% of net · $_temp0 for the month';
  }

  @override
  String get payrollDashKpiRemaining => 'Still due';

  @override
  String payrollDashKpiRemainingSubline(String arrears) {
    return 'including $arrears of arrears from validated months';
  }

  @override
  String get payrollDashKpiRemainingDraft => 'To pay once validated';

  @override
  String payrollDashByMonthSubtitle(String currency) {
    return 'Net of each payroll month, in $currency — tap a month to open it';
  }

  @override
  String get payrollDashKpisA11y => 'Key payroll figures for the month';

  @override
  String get payrollDashSplitTitle => 'From gross to net';

  @override
  String get payrollNoValue => '—';

  @override
  String get payrollDashRefreshOffline =>
      'Offline: the dashboard was not reread; the figures shown are the previous ones.';

  @override
  String get payrollDashRefreshFailed =>
      'The dashboard could not be reread; the figures shown are the previous ones.';

  @override
  String get payrollDashNotTrackedKpi => 'Not tracked before v2';

  @override
  String get presenceMarkPickMonth => 'Pick a month';

  @override
  String presenceMonthShort(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Jan',
      '2': 'Feb',
      '3': 'Mar',
      '4': 'Apr',
      '5': 'May',
      '6': 'Jun',
      '7': 'Jul',
      '8': 'Aug',
      '9': 'Sep',
      '10': 'Oct',
      '11': 'Nov',
      'other': 'Dec',
    });
    return '$_temp0';
  }

  @override
  String get hrPresenceYearColMonth => 'Month';

  @override
  String get hrPresenceYearColShare => 'Breakdown';

  @override
  String get hrPresenceYearColPresence => 'Attendance';

  @override
  String get hrPresenceYearColScored => 'Days marked';

  @override
  String get hrPresenceYearColProfile => 'Profile';

  @override
  String get hrPresenceYearTotal => 'Year';

  @override
  String hrPresenceCalendarLate(int minutes) {
    return '+$minutes min';
  }

  @override
  String get hrPresenceCalendarUnjustified => 'Unjustified';

  @override
  String hrPresenceEvidenceUnjustified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unjustified absences',
      one: '1 unjustified absence',
    );
    return '$_temp0 (threshold: 3)';
  }

  @override
  String hrPresenceEvidenceAbsences(int count, int scored, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count absences',
      one: '1 absence',
    );
    return '$_temp0 over $scored marked days, i.e. $pct% (threshold: 10%)';
  }

  @override
  String hrPresenceEvidenceLates(int count, int scored, int pct) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late arrivals',
      one: '1 late arrival',
    );
    return '$_temp0 over $scored marked days, i.e. $pct% (threshold: over 15%)';
  }

  @override
  String hrPresenceEvidenceRates(int presence, int late) {
    return 'Attendance $presence%, late $late% of marked days';
  }

  @override
  String hrPresenceEvidenceCoverage(int scored, int classDays) {
    return '$scored marked days out of $classDays class days';
  }

  @override
  String get presenceCalendarPending => 'to send';

  @override
  String hrPresenceDaySheetTitle(String day) {
    return 'Attendance on $day';
  }

  @override
  String get hrPresenceDaySheetSaved =>
      'Each change is saved on the tablet and sent to the server as soon as possible; the sheet\'s rates will follow.';

  @override
  String get hrPresenceDayReadOnlyRight =>
      'Your account can view this record but not change it.';

  @override
  String get hrPresenceDayMonthClosed =>
      'The month is closed: this day can no longer be changed.';

  @override
  String get hrPresenceDayValidated =>
      'This day\'s report is validated: reopen it in the register to correct it.';

  @override
  String get hrPresenceDayMissing =>
      'The tablet has not yet received this day as the server knows it. It is reading it again; you can also correct it in the register.';

  @override
  String get hrPresenceDayDivergent =>
      'The tablet and the server disagree about this day. Correct it in the register, which shows the tablet\'s version.';

  @override
  String get hrPresenceDayOpenRegister => 'Open in the register';

  @override
  String get hrPresenceDayLoading => 'Reading the day on the tablet';

  @override
  String hrPresenceDayArrival(String time) {
    return 'Arrived $time';
  }

  @override
  String hrPresenceDayDeparture(String time) {
    return 'Left $time';
  }

  @override
  String hrPresenceDayPendingNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days corrected on the tablet',
      one: '1 day corrected on the tablet',
    );
    return '$_temp0: rates and profile will be recomputed once the server has received it.';
  }

  @override
  String get hrPresenceProfilesReportTitle => 'Staff individual sheet';

  @override
  String get hrPresenceProfilesReportTooltip =>
      'Download the list shown as a PDF, with its filters';

  @override
  String get hrPresenceProfilesReportFailed =>
      'The individual sheet list could not be prepared.';

  @override
  String get hrPresenceSheetTitle => 'Attendance sheet';

  @override
  String get hrPresenceSheetTooltip => 'Download the attendance sheet as a PDF';

  @override
  String get hrPresenceSheetTooltipSealed =>
      'Download the closed month\'s attendance sheet: sealed document';

  @override
  String get hrPresenceSheetTooltipDraft =>
      'Download the attendance sheet: provisional, the period is not closed';

  @override
  String get hrPresenceSheetForbidden =>
      'A closed month\'s sheet is a sealed document: issuing documents is also required.';

  @override
  String get hrPresenceSheetNotFound =>
      'This staff member, or the month\'s school year, cannot be found on the server.';

  @override
  String get hrPresenceSheetFailed =>
      'The attendance sheet could not be prepared.';

  @override
  String get hrPresenceSheetUnsentTitle => 'Records waiting to be sent';

  @override
  String hrPresenceSheetUnsentMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records of this staff member have not been sent',
      one: '1 record of this staff member has not been sent',
    );
    return '$_temp0 to the server yet: the sheet will not count them.';
  }

  @override
  String get hrPresenceSheetUnsentConfirm => 'Download anyway';

  @override
  String get payrollAgentTitle => 'Agent sheet';

  @override
  String get payrollAgentEyebrow => 'Pay situation';

  @override
  String get payrollAgentPrevious => 'Previous agent';

  @override
  String get payrollAgentNext => 'Next agent';

  @override
  String payrollAgentUsualPayout(String detail) {
    return 'Usual payout · $detail';
  }

  @override
  String get payrollAgentPayoutCash => 'Cash · till';

  @override
  String get payrollAgentEditProfile => 'Edit the pay profile';

  @override
  String get payrollAgentOwed => 'Still owed by the school';

  @override
  String payrollAgentOwedMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months not settled',
      one: '1 month not settled',
    );
    return '$_temp0';
  }

  @override
  String get payrollAgentOwedNone => 'No arrears';

  @override
  String get payrollAgentLoans => 'Loans & advances outstanding';

  @override
  String get payrollAgentLoansHint => 'To be withheld from coming pay';

  @override
  String get payrollAgentLoansNone => 'Nothing outstanding';

  @override
  String payrollAgentPaidYear(String year) {
    return 'Received in $year';
  }

  @override
  String payrollAgentPaidYearOf(int count, String due) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'of $due due · $count validated months',
      one: 'of $due due · 1 validated month',
    );
    return '$_temp0';
  }

  @override
  String get payrollAgentPaidYearNone => 'No validated month';

  @override
  String payrollAgentUpcoming(String month) {
    return 'Expected net · $month';
  }

  @override
  String payrollAgentMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Payslips · $count months',
      one: 'Payslips · 1 month',
    );
    return '$_temp0';
  }

  @override
  String payrollAgentMonthPaid(String amount) {
    return 'received $amount';
  }

  @override
  String get payrollSettlementUnpaid => 'Unpaid';

  @override
  String get payrollSettlementPartial => 'Partial';

  @override
  String get payrollSettlementDeferred => 'Deferred';

  @override
  String get payrollSettlementSettled => 'Settled';

  @override
  String get payrollSettlementNothing => 'Nothing to pay';

  @override
  String get payrollAgentEmpty => 'No payslip';

  @override
  String get payrollAgentEmptyHint =>
      'The agent will appear in the month\'s payroll once their contract is recorded in the staff file.';

  @override
  String get payrollLedgerOpenAgent => 'Open the agent sheet';

  @override
  String get payrollAgentPanelEyebrow => 'Payslip';

  @override
  String get payrollAgentSegmentCalc => 'Calculation';

  @override
  String get payrollAgentSegmentPayslip => 'Payslip';

  @override
  String payrollAgentPayRemaining(String amount) {
    return 'Pay · $amount left';
  }

  @override
  String get payrollAgentPayments => 'Payments';

  @override
  String get payrollAgentWhatsappAgain => 'Send again by WhatsApp';

  @override
  String payrollAgentScaleFrozen(int days, String absences) {
    return 'Scale frozen at validation: $days reference days · absences $absences.';
  }

  @override
  String payrollAgentScaleCurrent(int days, String absences) {
    return 'Scale in force: $days working days in the month · absences $absences.';
  }

  @override
  String get payrollAgentAbsencesDeducted => 'deducted';

  @override
  String get payrollAgentAbsencesIndicative => 'indicative only';

  @override
  String get payrollCalcGains => 'Earnings';

  @override
  String get payrollCalcDeductions => 'Deductions';

  @override
  String get payrollCalcNet => 'Net';

  @override
  String get payrollCalcPayout => 'Payout';

  @override
  String get payrollCalcGross => 'Gross salary (A)';

  @override
  String get payrollCalcDeductionsTotal => 'Total deductions (B)';

  @override
  String get payrollCalcNetToPay => 'Net to pay for the month · (A) − (B)';

  @override
  String payrollCalcAbsenceFormula(int days, String base, int divisor) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days absent',
      one: '1 day absent',
    );
    return '$_temp0 · base $base ÷ $divisor days';
  }

  @override
  String payrollCalcAbsenceIndicative(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days absent',
      one: '1 day absent',
    );
    return '$_temp0 · not deducted (school scale)';
  }

  @override
  String get payrollCalcAbsenceHourly => 'Paid by the hour — not applicable';

  @override
  String payrollCalcRate(int percent) {
    return 'Payout rate for the month · $percent %';
  }

  @override
  String get payrollCalcRateFull =>
      'Payout rate for the month · 100 % — full net paid';

  @override
  String get payrollCalcFixed => 'Fixed amount';

  @override
  String get payrollCalcDeferred => 'Unpaid share → arrears';

  @override
  String get payrollCalcAfterValidation =>
      'Payments will be possible after validation.';

  @override
  String get payrollKpiSchoolDeductions => 'School deductions';

  @override
  String get payrollKpiSchoolDeductionsDetail =>
      'Absences · IPR/CNSS · childcare';

  @override
  String get payrollKpiLoans => 'Advances & loans';

  @override
  String get payrollAgentLoansTitle => 'Loans & advances';

  @override
  String get payrollAgentAdvanceSingle => 'Salary advance';

  @override
  String payrollAgentAdvanceLoan(int count) {
    return 'Loan · $count months';
  }

  @override
  String payrollAgentNextInstallment(String amount, String month) {
    return 'Next instalment: $amount on the $month payroll';
  }

  @override
  String get payrollAgentLoansEmpty =>
      'No advance or loan. Requests are made in HR · Payroll ▸ Advances & loans.';

  @override
  String get payrollAgentArrearsTitle => 'Salary arrears';

  @override
  String payrollAgentArrearPaid(String paid, String net) {
    return 'received $paid / $net';
  }

  @override
  String get payrollAgentArrearPriority => 'to settle first';

  @override
  String get payrollAgentArrearsEmpty =>
      'No arrears: no past month is overdue.';

  @override
  String get payrollAgentArrearsSettle => 'Settle the arrears';

  @override
  String payrollAgentTotalsTitle(String year) {
    return 'Totals · $year';
  }

  @override
  String get payrollAgentTotalsGross => 'Gross salary';

  @override
  String get payrollAgentTotalsIprCnss => 'IPR & CNSS';

  @override
  String get payrollAgentTotalsAbsence => 'Absences deducted';

  @override
  String get payrollAgentTotalsChildcare => 'Childcare';

  @override
  String get payrollAgentTotalsAdvances => 'Advances & loans repaid';

  @override
  String get payrollAgentTotalsPaid => 'Net received';

  @override
  String payrollAgentTotalsMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Over $count validated months.',
      one: 'Over 1 validated month.',
    );
    return '$_temp0';
  }

  @override
  String get payrollAgentTotalsNet => 'Net due';

  @override
  String payrollAgentNextInstallmentCarried(
    String amount,
    String month,
    String carried,
  ) {
    return 'Next instalment: $amount on the $month payroll · $carried carried over';
  }

  @override
  String get payrollAgentArrearsDetail => 'See the detail';

  @override
  String get payrollBarDraftWriteDetail =>
      'Tap a staff member to open their sheet; the pencil on their row opens this month\'s variable items directly.';

  @override
  String get payrollBarSubmittedManageDetail =>
      'Check the ledger, then validate it, or send it back to the bursar with a reason.';

  @override
  String get payrollBarValidatedDetail =>
      'Amounts are frozen: pay each staff member from their row, then send out the payslips.';

  @override
  String get payrollPayoutBarFullDetail =>
      'If cash does not cover everything, set a rate for the month, or a fixed amount in a staff member\'s pay profile.';

  @override
  String payrollArrearsBannerDetail(String months) {
    return 'Still to pay for $months. An arrear is settled on its original month, from the arrears register.';
  }

  @override
  String get payrollPayslipProvisionalBanner =>
      'Provisional — payroll not yet approved by the head';

  @override
  String get payrollPayslipName => 'Full name';

  @override
  String get payrollPayslipGrossA => 'Gross salary (A)';

  @override
  String get payrollPayslipAmount => 'Amount';

  @override
  String get payrollPayslipNetDue => 'Pay due (net pay) · (A) − (B)';

  @override
  String get payrollPayslipBalancePaid => 'Already received';

  @override
  String get payrollPayslipBalanceRest => 'Still to receive';

  @override
  String payrollPayslipBalanceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
      zero: 'no payment',
    );
    return '$_temp0';
  }

  @override
  String get payrollPayslipBalanceDebt => 'owed by the school';

  @override
  String payrollPayslipBalanceRatio(int percent) {
    return '$percent% settled';
  }

  @override
  String get hrPresenceRecapEyebrow => 'Payroll summary';

  @override
  String get hrPresenceRecapRateDetail => 'excluding hourly staff';

  @override
  String get hrPresenceRecapColAbsences => 'Absences and lates';

  @override
  String hrPresenceRecapUnjustified(int count) {
    return '$count U';
  }

  @override
  String hrPresenceRecapJustified(int count) {
    return '$count E';
  }

  @override
  String get hrPresenceRecapNoAbsence => 'None';

  @override
  String hrPresenceRecapLates(int count, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lates · $minutes min',
      one: '1 late · $minutes min',
    );
    return '$_temp0';
  }

  @override
  String hrPresenceRecapTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Total · $count staff',
      one: 'Total · 1 staff member',
    );
    return '$_temp0';
  }

  @override
  String staffAttendanceToastMonthReopened(String month) {
    return '$month reopened';
  }

  @override
  String get hrPresenceRecapReopen => 'Reopen the month';

  @override
  String hrPresenceRecapReopenTitle(String month) {
    return 'Reopen $month?';
  }

  @override
  String get hrPresenceRecapReopenCancel => 'Cancel';

  @override
  String get hrPresenceRecapReopenReason => 'Reason for reopening';

  @override
  String get hrPresenceRecapReopenReasonRequired => 'A reason is required.';

  @override
  String get hrPresenceRecapReopenHelper =>
      'Recorded with the action. Validated days stay validated: reopen the day to fix, then close again. The month\'s attendance sheet is cancelled.';

  @override
  String get hrPresenceRecapReopenedOnTablet =>
      'Reopening saved on this tablet, waiting to be sent';

  @override
  String get payrollPayslipUnjustifiedLabel => 'Unexcused absences';

  @override
  String payrollPayslipAbsenceDaysValue(int absences, int days) {
    return '$absences unexcused d of $days working days';
  }

  @override
  String hrPresenceRecapCost(String month) {
    return 'Pay cost for $month';
  }

  @override
  String hrPresenceRecapCostPlanned(String next) {
    return 'Planned · paid early $next · before employer charges';
  }

  @override
  String get hrPresenceRecapCostFrozen => 'Pay validated: figures frozen';

  @override
  String get hrPresenceRecapDeduction => 'Absence deduction';

  @override
  String hrPresenceRecapDeductionDetail(int days) {
    return '÷ $days working days';
  }

  @override
  String get hrPresenceRecapColGross => 'Planned gross';

  @override
  String get hrPresenceRecapColDeduction => 'Deduction';

  @override
  String get hrPresenceRecapColGrossAfter => 'Gross after absences';

  @override
  String hrPresenceRecapHourlyRate(String hours, String rate) {
    return '$hours × $rate';
  }

  @override
  String get hrPresenceRecapPaidHourly => 'paid by the hour';

  @override
  String hrPresenceRecapDeductionDays(int days, String rate) {
    return '$days d × $rate';
  }

  @override
  String get hrPresenceRecapWithDeduction => 'With deduction';

  @override
  String hrPresenceRecapLegendPay(int days) {
    return 'Deduction = base salary ÷ $days working days of the month × unexcused days · gross before income tax, social security and advances, excluding employer charges';
  }

  @override
  String hrPresenceRecapTotalCurrency(String currency) {
    return 'Total · $currency';
  }

  @override
  String get hrPresenceRecapStatusPlanned => 'Planned';

  @override
  String get hrPresenceRecapStatusFrozen => 'Frozen';

  @override
  String get payrollRuleDeductionTypeInUse =>
      'This deduction has already been used: archive it instead.';

  @override
  String get payrollRuleDeductionTypeLabelTaken =>
      'An active deduction in this currency already has this label.';

  @override
  String get payrollRuleDeductionTypeLimit =>
      'Six active deductions at most per currency: archive one to continue.';

  @override
  String get payrollRuleDeductionTypeCodeTaken =>
      'This code is already used by another deduction, even an archived one.';

  @override
  String get payrollRuleDeductionTypeFieldLocked =>
      'This deduction has been used: its code and currency can no longer change.';

  @override
  String get payrollRuleDeductionTypeCurrencyUnknown =>
      'This currency is not set up for the school.';

  @override
  String get payrollRuleDeductionTypeArchived =>
      'This deduction is archived: it can only be set to 0.';

  @override
  String get payrollRuleDeductionCurrency =>
      'This deduction was entered in another currency than the month\'s payroll.';

  @override
  String get payrollRuleDeductionTypeGone =>
      'This deduction was deleted or refused.';

  @override
  String get payrollDeductionsTitle => 'School deductions';

  @override
  String get payrollDeductionsSubtitle =>
      'Your own deductions, next to the five standard ones. The default amount applies to every agent paid in its currency; the ledger\'s pencil replaces it for one agent.';

  @override
  String get payrollDeductionsEmpty => 'No deduction yet.';

  @override
  String get payrollDeductionsAdd => 'Add a deduction';

  @override
  String get payrollDeductionsArchivedTitle => 'Archived';

  @override
  String get payrollDeductionsLabel => 'Label';

  @override
  String get payrollDeductionsNewTitle => 'New deduction';

  @override
  String get payrollDeductionsEditTitle => 'Edit the deduction';

  @override
  String get payrollDeductionsEdit => 'Edit';

  @override
  String get payrollDeductionsCode => 'Code';

  @override
  String get payrollDeductionsCodeInvalid =>
      '2 to 12 characters: letters, digits, - or _.';

  @override
  String get payrollDeductionsDescription => 'Description';

  @override
  String get payrollDeductionsDescriptionTooLong => '200 characters at most.';

  @override
  String get payrollDeductionsCurrency => 'Currency';

  @override
  String get payrollDeductionsDefaultAmount => 'Default amount';

  @override
  String get payrollDeductionsDefaultHint =>
      'Withheld every month from every agent paid in this currency, unless an amount is entered for that agent. At 0, nothing is withheld.';

  @override
  String get payrollDeductionsLockedHint =>
      'This deduction has been used: its code and currency can no longer change.';

  @override
  String get payrollDeductionsColDefault => 'Default';

  @override
  String get payrollRuleAdvanceKindDisabled =>
      'The school no longer grants this type of advance: see the payroll configuration.';

  @override
  String get payrollSettingsModelTitle => 'Standard deductions';

  @override
  String get payrollSettingsModelSubtitle =>
      'Turn off what your school doesn\'t apply: these deductions disappear from data entry and from the payslip.';

  @override
  String get payrollSettingsLegalToggle => 'Withhold IPR and CNSS';

  @override
  String get payrollSettingsAdvancesToggle => 'Grant salary advances';

  @override
  String get payrollSettingsLoansToggle => 'Grant staff loans';

  @override
  String get payrollVarsSectionEarnings => 'Earnings';

  @override
  String get payrollVarsSectionDeductions => 'Standard deductions';

  @override
  String payrollVarsCustomDefault(String amount) {
    return 'Default: $amount';
  }

  @override
  String get payrollVarsCustomFromDefault => 'Default amount';

  @override
  String payrollVarsCustomOtherCurrency(String label, String currency) {
    return '$label ($currency)';
  }

  @override
  String get payrollRuleDeductionTypeRefused =>
      'An edited deduction was refused: fix it in the configuration, then sync.';

  @override
  String get payrollDeductionsArchive => 'Archive';

  @override
  String get payrollDeductionsRestore => 'Restore';

  @override
  String get payrollDeductionsDelete => 'Delete';

  @override
  String get payrollDeductionsDeleteOffline => 'Delete (online only)';

  @override
  String get payrollDeductionsMoveUp => 'Move up';

  @override
  String get payrollDeductionsMoveDown => 'Move down';

  @override
  String get payrollDeductionsActions => 'Deduction actions';

  @override
  String get payrollDeductionsLabelRequired => 'The label is required.';

  @override
  String get payrollDeductionsLabelTooLong => '40 characters at most.';

  @override
  String get payrollDeductionsPending => 'Waiting to be sent';

  @override
  String get payrollDeductionsDeleteBody =>
      'This deduction will be permanently removed.';

  @override
  String get payrollToastDeductionTypeSaved => 'Deduction saved.';

  @override
  String get payrollToastDeductionTypeRemoved => 'Deduction deleted.';

  @override
  String get payrollVarsCustomTitle => 'School deductions';

  @override
  String payrollDeductionsDeleteTitle(String label) {
    return 'Delete “$label”?';
  }

  @override
  String payrollVarsCustomArchived(String label) {
    return '$label (archived)';
  }

  @override
  String payrollVarsCustomTrimmed(String requested, String taken) {
    return 'Entered $requested, withheld $taken';
  }

  @override
  String get payrollVarsCustomClear => 'Set to 0';

  @override
  String get payrollRuleDeductionTypeUnknown =>
      'A deduction refers to a type this tablet does not know yet: synchronise.';

  @override
  String get payrollDeductionRefusedDismiss => 'Got it';

  @override
  String get payrollDeductionTrimmedShort => 'Deduction cut short';

  @override
  String get payrollAgentTotalsCustom => 'School deductions';

  @override
  String get payrollKpiSchoolDeductionsDetailCustom =>
      'Absences · IPR/CNSS · childcare · school';

  @override
  String get payrollConfirmFixedDeductionsCustom =>
      'Deductions (absences, IPR/CNSS, PC/E, school)';

  @override
  String payrollDeductionForeignNotice(String list) {
    return 'Deductions entered in another currency than the payroll: $list. Enter the amount again or set it to 0.';
  }

  @override
  String payrollDeductionForeignNoticeSubmitted(String list) {
    return 'Deductions entered in another currency than the payroll: $list. Management returns the payroll first, then the bursar corrects them.';
  }

  @override
  String payrollDeductionRefusedNotice(String list) {
    return 'Deductions taken out of the calculation: $list.';
  }

  @override
  String payrollConfirmTrimmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deductions will be cut short',
      one: 'One deduction will be cut short',
    );
    return '$_temp0: the gross was not enough.';
  }

  @override
  String get payrollDashCustom => 'School deductions';

  @override
  String payrollVarsCustomRefused(String amount, String reason) {
    return 'Refused amount: $amount. $reason';
  }

  @override
  String payrollVarsCustomForeign(String amount) {
    return '$amount entered in another currency than the month\'s payroll.';
  }

  @override
  String payrollDeductionNamed(String name, String label) {
    return '$name ($label)';
  }

  @override
  String payrollDeductionRefusedItem(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get subMenuResultatsSaisie => 'Grade entry';

  @override
  String get coteSaisieEyebrow => 'Results · Grade entry';

  @override
  String get coteSelectionChange => 'Change';

  @override
  String get coteSelectionChangeHint => 'Change the class or the scope';

  @override
  String get coteSelectionCollapse => 'Collapse';

  @override
  String get coteSaisieTitle => 'Enter a class\'s grades';

  @override
  String get coteSaisieOpen => 'Open grade entry';

  @override
  String get coteDecoupageTrimestres => 'Terms';

  @override
  String get coteDecoupageSemestres => 'Semesters';

  @override
  String get cotePorteeUnSemestre => 'One semester';

  @override
  String get cotePorteeUnTrimestre => 'One term';

  @override
  String get coteDecoupageEtapes => 'Steps';

  @override
  String get cotePorteeUneEtape => 'One step';

  @override
  String get cotePorteeLesEtapes => 'All steps';

  @override
  String coteEtapeLong(int numero) {
    return 'Step $numero';
  }

  @override
  String get cotePorteeLesSemestres => 'All semesters';

  @override
  String get cotePorteeLesTrimestres => 'All terms';

  @override
  String coteColumnPeriod(int numero) {
    return 'P$numero';
  }

  @override
  String coteColumnPeriodLong(int numero) {
    return 'Period $numero';
  }

  @override
  String coteColumnEtape(String name) {
    return '$name :2';
  }

  @override
  String coteColumnEtapeLong(String name) {
    return '$name: average of both marks';
  }

  @override
  String coteColumnStepShort(int numero) {
    return 'S$numero';
  }

  @override
  String coteColumnTe(int numero) {
    return 'TT$numero';
  }

  @override
  String coteColumnTeLong(String name) {
    return 'Tests total · $name';
  }

  @override
  String coteColumnEvalEtape(int numero) {
    return 'SA$numero';
  }

  @override
  String coteColumnEvalEtapeLong(int numero) {
    return 'Step assessment $numero';
  }

  @override
  String get coteCellEtapePartielle =>
      'Partial step: the missing mark counts as 0';

  @override
  String get coteLegendEtape => 'Step average (:2)';

  @override
  String get coteLegendPartielle => 'Partial step';

  @override
  String get palmaresTitle => 'Ranking';

  @override
  String get palmaresMenu => 'Ranking';

  @override
  String get palmaresColStudent => 'Student';

  @override
  String get palmaresColTotal => 'Total';

  @override
  String get palmaresColPercent => '%';

  @override
  String palmaresPlaceTied(int place) {
    return '$place tied';
  }

  @override
  String get palmaresNotRanked => 'Not ranked';

  @override
  String palmaresPercentValue(String value) {
    return '$value %';
  }

  @override
  String get coteViewLabel => 'Entry mode';

  @override
  String get coteCourseColStudent => 'Student';

  @override
  String get coteCourseColTe => 'Tests total';

  @override
  String get coteCourseColEval => 'Step evaluation';

  @override
  String get coteCourseColResult => 'Step average';

  @override
  String get coteCourseColStatus => 'Status';

  @override
  String get coteRowPartial => 'Partial';

  @override
  String get coteRowEmpty => 'To enter';

  @override
  String get coteCourseNoUnit => 'No step to enter in this grid.';

  @override
  String coteCourseUnitExam(String exam, String group) {
    return '$exam $group';
  }

  @override
  String palmaresOrdinal(int place) {
    String _temp0 = intl.Intl.pluralLogic(
      place,
      locale: localeName,
      other: 'No. $place',
    );
    return '$_temp0';
  }

  @override
  String get palmaresGridModeNotes => 'Marks';

  @override
  String get palmaresGridModePercents => 'Percentages';

  @override
  String get palmaresGridModeBoth => 'Both';

  @override
  String palmaresGridSortAction(String branche) {
    return 'Rank by $branche';
  }

  @override
  String get palmaresGridPlace => 'Rank';

  @override
  String palmaresGridMax(String max) {
    return '/$max';
  }

  @override
  String get palmaresGridNotRankedShort => 'NR';

  @override
  String get coteFicheShort => 'Sheet';

  @override
  String get resultsScopeChange => 'Change';

  @override
  String get coteRejectedStatutWithValue =>
      'Refused: an absent or exempt student has no grade.';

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
    return '$count to check';
  }

  @override
  String get coteCourseCompleteShort => 'Complete';

  @override
  String coteCourseCompleteOf(int total) {
    return '/ $total complete';
  }

  @override
  String coteBarEntered(int total, int max) {
    return '/ $total entered · out of $max';
  }

  @override
  String coteBarEnteredExam(int total, int max) {
    return '/ $total entered · out of $max (exam)';
  }

  @override
  String get coteKeyNextStudent => 'next student';

  @override
  String get coteKeyMove => 'move';

  @override
  String get coteKeyAbsent => 'absent';

  @override
  String get coteKeyExempt => 'exempt';

  @override
  String get coteKeyEscape => 'Esc';

  @override
  String get coteKeyCancel => 'cancel';

  @override
  String get coteKeyDecimal => 'decimal';

  @override
  String coteCourseColReminder(String step) {
    return 'Previous $step';
  }

  @override
  String get coteCourseColStatuts => 'Absent · Exempt';

  @override
  String coteReminder(String step, String note) {
    return '$step: $note';
  }

  @override
  String coteReminderAverageOf(String first, String last) {
    return 'Avg. $first-$last';
  }

  @override
  String get coteButtonAbsent => 'Abs';

  @override
  String get coteButtonExempt => 'Exe';

  @override
  String get coteRowAbsent => 'Absent';

  @override
  String get coteRowExempt => 'Exempt';

  @override
  String get coteRowLocked => 'Locked';

  @override
  String get coteRowCheck => 'To check';

  @override
  String get coteRowRejected => 'Refused';

  @override
  String coteRowRange(int max) {
    return 'From 0 to $max';
  }

  @override
  String get coteAlertZero => 'Zero: absent instead?';

  @override
  String coteAlertGap(String step, String note) {
    return 'Far from $step ($note)';
  }

  @override
  String get coteAlertConfirm => 'It is right';

  @override
  String coteReplacedTitle(String name) {
    return 'Grade of $name changed';
  }

  @override
  String coteReplacedDetail(String branche, String before, String after) {
    return '$branche · $before → $after';
  }

  @override
  String get coteReplacedUndo => 'Undo';

  @override
  String get coteOneMode => 'One student at a time';

  @override
  String get coteOneList => 'Whole list';

  @override
  String coteOnePosition(int index, int total) {
    return 'student $index / $total';
  }

  @override
  String coteOneNext(String name) {
    return 'Next · $name';
  }

  @override
  String get coteOneLast => 'Last student';

  @override
  String get coteOnePrevious => 'Previous student';

  @override
  String coteOneHint(int total) {
    return '/ $total entered · swipe to change student';
  }

  @override
  String get coteFicheAction => 'Summary sheet';

  @override
  String get coteFicheBlankShort => 'Blank';

  @override
  String get coteFicheFilledShort => 'Filled';

  @override
  String get coteFichesClassBlank => 'All blank sheets of the class';

  @override
  String get coteFichesClassFilled => 'All filled sheets of the class';

  @override
  String get resultatsDocumentBusy =>
      'Another print is being prepared on the server. Try again in a moment.';

  @override
  String get resultatsDocumentForbidden =>
      'Your account is not allowed to get this document.';

  @override
  String get coteFichesUnsent =>
      'Some marks are not sent yet: a filled sheet will not include them.';

  @override
  String get coteFicheNoCourse =>
      'No sheet to print: no course is graded on this grid.';

  @override
  String coteFicheStage(String etape) {
    return 'Whole class · $etape';
  }

  @override
  String coteFicheNoExam(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'No sheet to print: no course of the class has an exam in this stage.',
      'other':
          'No sheet to print: no course of the class has an exam in this period.',
    });
    return '$_temp0';
  }

  @override
  String get coteFicheNoStudent =>
      'No sheet to print: this class has no active student.';

  @override
  String get coteFicheNoGrid =>
      'No sheet to print: this class has no grading scale yet.';

  @override
  String get coteFicheFailed =>
      'The summary sheet could not be retrieved. Try again.';

  @override
  String get coteColumnExam => 'Exam';

  @override
  String coteColumnExamOf(String group) {
    return 'Exam $group';
  }

  @override
  String coteColumnExamLong(String group) {
    return 'Exam · $group';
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
  String get coteColumnCours => 'Course';

  @override
  String coteColumnTotalScope(String group) {
    return 'Total $group · %';
  }

  @override
  String get coteColumnAnnual => 'Year · %';

  @override
  String get coteSaving => 'Saving…';

  @override
  String coteSavedAt(String time) {
    return 'Saved at $time';
  }

  @override
  String coteSaveOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grades waiting',
      one: '1 grade waiting',
    );
    return 'Offline · $_temp0';
  }

  @override
  String get coteSaveFailed => 'Could not save';

  @override
  String get coteSaveRetry => 'Retry';

  @override
  String get coteSaveSessionExpired =>
      'Session expired · sign in to send the grades';

  @override
  String get coteFromCacheBanner =>
      'Device copy: the server did not answer. Your entries stay saved here.';

  @override
  String get coteStorageFailed =>
      'This grade could not be saved on the device.';

  @override
  String coteChangedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grades updated',
      one: '1 grade updated',
    );
    return '$_temp0';
  }

  @override
  String get coteListSearchHint => 'Search for a student';

  @override
  String get coteListFilterAll => 'All';

  @override
  String get coteListFilterTodo => 'To complete';

  @override
  String get coteListFilterDone => 'Complete';

  @override
  String get coteListFilterSemantics => 'Filter students';

  @override
  String get coteListComplete => 'Entry complete';

  @override
  String coteListMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grades missing',
      one: '1 grade missing',
    );
    return '$_temp0';
  }

  @override
  String coteListToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grades to fix',
      one: '1 grade to fix',
    );
    return '$_temp0';
  }

  @override
  String coteListEmptySearch(String query) {
    return 'No student matches “$query”.';
  }

  @override
  String get coteListEmptyDone => 'No student is complete yet.';

  @override
  String get coteListEmptyTodo => 'All students are complete.';

  @override
  String get coteListShowAll => 'Show all students';

  @override
  String coteRank(int rank) {
    return '#$rank';
  }

  @override
  String get coteRankNone => 'NR';

  @override
  String get coteRankNoneLong => 'Not ranked';

  @override
  String get cotePickerSemantics => 'Choose a student';

  @override
  String cotePickerItem(String number, String name, int filled, int cells) {
    return '$number · $name — $filled/$cells';
  }

  @override
  String coteHeaderSubtitle(String classe, String scope, int index, int total) {
    return 'Class $classe · $scope · student $index/$total';
  }

  @override
  String get coteKpiPercent => 'Percentage';

  @override
  String get coteKpiProvisional => 'Provisional';

  @override
  String coteKpiRankOf(int count) {
    return 'of $count';
  }

  @override
  String get coteKpiFilled => 'Grades entered';

  @override
  String get coteStudentPrevious => 'Previous student';

  @override
  String get coteStudentNext => 'Next student';

  @override
  String get coteLegendEmpty => 'To enter';

  @override
  String coteLegendPeriod(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Stage grade',
      'other': 'Period grade',
    });
    return '$_temp0';
  }

  @override
  String get coteLegendExam => 'Exam';

  @override
  String get coteLegendCalculated => 'Calculated average';

  @override
  String get coteLegendTotal => 'Calculated total';

  @override
  String get coteLegendChanged => 'Changed elsewhere';

  @override
  String get coteRubriqueExpand => 'Expand';

  @override
  String get coteRubriqueCollapse => 'Collapse';

  @override
  String get coteRubriqueAlert => 'Grades to fix are folded here';

  @override
  String get coteLegendEnterKey => 'Enter';

  @override
  String get coteLegendEnterDown => 'next course';

  @override
  String get coteLegendEnterRight => 'next column';

  @override
  String get coteLegendRubriqueKeys =>
      'Alt+↑ folds the section · Alt+↓ unfolds all';

  @override
  String get coteLegendEnterToggle => 'Change what the Enter key does';

  @override
  String get coteMaxima => 'Maximum';

  @override
  String get coteTotalObtained => 'Total obtained';

  @override
  String get cotePercentRow => 'Percentage';

  @override
  String coteCourseScale(String max) {
    return 'out of $max';
  }

  @override
  String coteCourseScaleExam(String max, String exam) {
    return 'out of $max · ex. $exam';
  }

  @override
  String coteLegendExamDouble(String label) {
    return '$label (max × 2)';
  }

  @override
  String get coteFooterTotalTrimester => 'Trimester total';

  @override
  String get coteFooterTotalSemester => 'Semester total';

  @override
  String get coteFooterTotalStage => 'Stage total';

  @override
  String coteFooterGroupRule(int count, String unit) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stages',
      one: '1 stage',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count periods',
      one: '1 period',
    );
    String _temp2 = intl.Intl.selectLogic(unit, {
      'etape': '= $_temp0 + exam.',
      'other': '= $_temp1 + exam.',
    });
    return '$_temp2';
  }

  @override
  String coteFooterRule(String group, String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Total $group = stages + exam. Percentage = total obtained ÷ maximum × 100.',
      'other':
          'Total $group = periods + exam. Percentage = total obtained ÷ maximum × 100.',
    });
    return '$_temp0';
  }

  @override
  String coteFooterProvisional(int filled, int cells) {
    return 'Provisional: based on $filled grades entered out of $cells.';
  }

  @override
  String coteFooterInvalid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grades out of range, not counted until corrected.',
      one: '1 grade out of range, not counted until corrected.',
    );
    return '$_temp0';
  }

  @override
  String coteCellInvalid(String max) {
    return 'Invalid grade: 0 to $max';
  }

  @override
  String get coteCellCalculated => 'Average of the assessments';

  @override
  String coteCellReplaces(String value) {
    return 'Average of the assessments: $value';
  }

  @override
  String get coteCellLocked => 'Column closed';

  @override
  String get coteStatutAbsent => 'Abs.';

  @override
  String get coteStatutDispense => 'Exempt';

  @override
  String get coteCellAbsent => 'Absent (excused): not counted';

  @override
  String get coteCellAbsentCalculated =>
      'Absent (excused) from every assessment: not counted';

  @override
  String get coteCellDispense => 'Exempt: not counted';

  @override
  String get coteCellNoExam => 'This course has no exam';

  @override
  String get coteRejectedClosed =>
      'Refused: the column was closed in the meantime. The server did not keep it.';

  @override
  String get coteRejectedRange => 'Refused: value out of range.';

  @override
  String get coteRejectedNoExam => 'Refused: this course has no exam.';

  @override
  String get coteRejectedStudent =>
      'Refused: this student is no longer in the class.';

  @override
  String get coteRejectedColumn =>
      'Refused: this column no longer exists for the class.';

  @override
  String get coteRejectedOther => 'Refused by the server.';

  @override
  String get coteRejectedDiscard => 'Discard';

  @override
  String coteRejectedOfficial(String value) {
    return 'Report card value: $value';
  }

  @override
  String coteCellSemantics(String course, String column, String max) {
    return '$course · $column, out of $max';
  }

  @override
  String coteHintBandSubject(String course, String column) {
    return '$course · $column: ';
  }

  @override
  String coteTotalSemantics(String column, String course) {
    return 'Total $column, $course';
  }

  @override
  String coteStudentAnnounce(String name, int index, int total, int percent) {
    return '$name, student $index of $total, $percent percent';
  }

  @override
  String coteStudentAnnounceProvisional(
    String name,
    int index,
    int total,
    int percent,
  ) {
    return '$name, student $index of $total, $percent percent provisional';
  }

  @override
  String coteStudentAnnounceNoGrade(String name, int index, int total) {
    return '$name, student $index of $total, no grade';
  }

  @override
  String get coteIdleTitle => 'Choose a class';

  @override
  String get coteIdleDescription =>
      'Its grades and exams open by course or one student at a time.';

  @override
  String get coteEmptyStudentsTitle => 'No student enrolled in this class';

  @override
  String get coteEmptyStudentsDescription =>
      'Check the chosen class or the class lists.';

  @override
  String get coteEmptyCoursesTitle => 'No course set up for this level';

  @override
  String get coteEmptyCoursesDescription =>
      'This class has no grading scale yet.';

  @override
  String get coteEmptyChangeClass => 'Change class';

  @override
  String cotePercent(int percent) {
    return '$percent%';
  }

  @override
  String get coteColumnTotal => 'Total';

  @override
  String get syncAggregateCotesBatch => 'Grade entry';

  @override
  String get levelCorrectionRefusedEnrollmentNotConfirmed =>
      'Correction refused: the enrollment is not confirmed (pre-registration or cancelled enrollment).';

  @override
  String get levelCorrectionRefusedStaleLevel =>
      'Correction refused: the student\'s level was already changed from another tablet. Reopen the record and try again.';

  @override
  String get levelCorrectionRefusedInvalidTargetLevel =>
      'Correction refused: the chosen level is not valid for this school or this year.';

  @override
  String get levelCorrectionRefusedNoTariff =>
      'Correction refused: the chosen level has no fees in the fee schedule.';

  @override
  String get levelCorrectionRefusedHasPayments =>
      'Correction refused: the student already has a payment this year. Contact the administration.';

  @override
  String get levelCorrectionRefusedOverpaid =>
      'Correction refused: for one of the fees, the student has already paid more than the new level requires. Contact the administration.';

  @override
  String get levelCorrectionRefusedFeeCodeAbsent =>
      'Correction refused: a fee already paid does not exist at the new level. Contact the administration.';

  @override
  String get levelCorrectionRefusedCurrencyChanged =>
      'Correction refused: a fee already paid changes currency at the new level. Contact the administration.';

  @override
  String get levelCorrectionRefusedHasGrades =>
      'Correction refused: the student already has grades this year.';

  @override
  String get levelCorrectionRefusedTargetClassroomRequired =>
      'Correction refused: choose a class of the new level.';

  @override
  String get levelCorrectionRefusedLevelMismatch =>
      'Correction refused: the chosen class is not of the new level.';

  @override
  String get levelCorrectionRefusedGeneric =>
      'Level correction refused by the server.';

  @override
  String get syncAggregateEnrollmentLevelCorrection => 'Level correction';

  @override
  String get levelCorrectionCollectionHeld =>
      'Collection on hold: this student\'s level correction is waiting to sync. It will resume as soon as the new amount due is received.';

  @override
  String get counterRefusalTenderSumMismatch =>
      'This payment does not add up: the amount received, converted at today\'s rate, minus the change given, does not exactly settle the selected fees. Nothing was collected.';

  @override
  String get counterRefusalRoundingOutOfRange =>
      'The rounding of this payment exceeds 250 FC, or applies to a payment without a conversion into francs. Nothing was collected.';

  @override
  String get counterRefusalChangeGivenNotAllowed =>
      'Change is only given in francs, for franc fees paid in dollars. Nothing was collected.';

  @override
  String get counterRefusalMobileMoneyConversion =>
      'A mobile money payment is made in the currency of the fees, with no conversion, rounding or change. Nothing was collected.';

  @override
  String get counterRefusalMobileMoneyReference =>
      'Enter the mobile money transaction reference before collecting.';

  @override
  String get counterRefusalUnknownTenderPivot =>
      'An amount received matches none of the selected fees. Nothing was collected.';

  @override
  String get counterRefusalInvalidRate =>
      'Today\'s rate on this payment is not valid. Nothing was collected.';

  @override
  String cashRegisterClosedHeld(String currency) {
    return 'The $currency register is closed for today: no more cash collection in this currency until tomorrow, unless the promoter reopens it.';
  }

  @override
  String get levelCorrectionAction => 'Correct the level';

  @override
  String get levelCorrectionDialogEyebrow => 'Enrollment';

  @override
  String get levelCorrectionDialogTitle => 'Correct the student\'s level';

  @override
  String levelCorrectionCurrentLevel(String level) {
    return 'Current level: $level';
  }

  @override
  String get levelCorrectionNoticeBody =>
      'The student\'s fees are replaced by those of the new level\'s fee schedule, and the student changes class. Documents already issued remain valid as they are. Collection is on hold until sync.';

  @override
  String get levelCorrectionTargetLevelLabel => 'New level';

  @override
  String get levelCorrectionTargetLevelPlaceholder => 'Choose a level';

  @override
  String levelCorrectionLevelOption(String group, String level) {
    return '$group · $level';
  }

  @override
  String get levelCorrectionTargetClassroomLabel => 'New class';

  @override
  String get levelCorrectionTargetClassroomPlaceholder => 'Choose a class';

  @override
  String get levelCorrectionNoClassroomNotice =>
      'The new level has no class: the student will have no class.';

  @override
  String get levelCorrectionReasonLabel => 'Reason';

  @override
  String get levelCorrectionReasonHint => 'E.g. wrong level at enrollment';

  @override
  String get levelCorrectionCancel => 'Cancel';

  @override
  String get levelCorrectionConfirm => 'Correct the level';

  @override
  String get levelCorrectionBusy => 'Saving…';

  @override
  String get levelCorrectionAlreadyPending =>
      'A level correction for this student is already waiting to sync.';

  @override
  String get levelCorrectionWriteFailed =>
      'The correction could not be saved on the tablet. Try again.';

  @override
  String get levelCorrectionDone =>
      'Level correction saved · it will go out at the next sync';

  @override
  String levelCorrectionBannerPendingLead(String from, String to) {
    return 'Level correction pending: $from → $to';
  }

  @override
  String get levelCorrectionBannerPendingBody =>
      'Collection for this student is on hold until the new amount due is received.';

  @override
  String levelCorrectionBannerRefused(String from, String to, String message) {
    return 'Level correction refused ($from → $to). $message';
  }

  @override
  String levelCorrectionBannerAppliedLead(String from, String to) {
    return 'Level correction accepted: $from → $to';
  }

  @override
  String get levelCorrectionBannerAppliedBody =>
      'The record is updating. Collection will resume once the new amount due has reached this tablet.';

  @override
  String levelCorrectionBannerStalled(String from, String to) {
    return 'The level correction ($from → $to) could not be sent. Retry it from the sync status, or make a new correction.';
  }

  @override
  String get facturationCollectHeldTitle => 'Collection on hold';

  @override
  String get documentsReissueAction => 'Reissue corrected';

  @override
  String documentsReissueTitle(String document) {
    return 'Reissue corrected: $document?';
  }

  @override
  String get documentsReissueHelper =>
      'The document in force will be cancelled and replaced under the same number, in the next edition, with today\'s state (level, class, fees). The reason is kept with the cancellation.';

  @override
  String get documentsReissueReasonLabel => 'Reason for reissuing';

  @override
  String get documentsReissueReasonHint => 'E.g. level corrected (M2 → P2)';

  @override
  String get documentsReissueReasonRequired =>
      'Give the reason: it is kept with the cancellation.';

  @override
  String get documentsReissueConfirm => 'Reissue';

  @override
  String documentsCurrentEdition(int edition) {
    return 'edition $edition';
  }

  @override
  String get documentsReissuePriorTitle => 'Document already reissued';

  @override
  String documentsReissuePriorMessage(String date) {
    return 'This document had already been reissued on $date, possibly before the correction: the server returned it as it was, without recomposing it. Reissue it again with today\'s state?';
  }

  @override
  String get documentsReissuePriorConfirm => 'Reissue again';

  @override
  String get documentsReissuePriorShow => 'View the returned document';

  @override
  String get documentsReissuePriorTodayMessage =>
      'This document had already been reissued today, from this device or another: the server returned it as it was, without recomposing it. Reissue it again with today\'s state?';

  @override
  String get menuTreasury => 'Treasury';

  @override
  String get subMenuTreasuryConfig => 'Configuration';

  @override
  String get accueilModuleTreasuryDescription =>
      'The school\'s cash registers, one per currency: what they hold and their evening closing.';

  @override
  String finDashOvertitle(String year) {
    return 'Finances · school year $year';
  }

  @override
  String get finDashTitle => 'Money collected';

  @override
  String get finDashRatePrefix => 'Today\'s rate';

  @override
  String finDashRateValue(String rate) {
    return '\$1 = $rate FC';
  }

  @override
  String get finDashRateMissing => 'Today\'s rate not entered';

  @override
  String get finDashPeriodToday => 'Today';

  @override
  String get finDashPeriodWeek => 'This week';

  @override
  String get finDashPeriodMonth => 'This month';

  @override
  String get finDashPeriodSchoolYear => 'School year';

  @override
  String get finDashPeriodCustom => 'Period';

  @override
  String get finDashPeriodA11y => 'Period counted';

  @override
  String finDashWindowWeek(String from, String to) {
    return 'from $from to $to';
  }

  @override
  String finDashWindowSchoolYear(String day) {
    return 'since the till opened, on $day';
  }

  @override
  String finDashWindowCustom(String from, String to) {
    return 'from $from to $to';
  }

  @override
  String finDashComparedTo(String what) {
    return 'compared with $what';
  }

  @override
  String get finDashNothingToCompare => 'nothing to compare';

  @override
  String finDashLastWeekday(String day) {
    return 'last $day';
  }

  @override
  String get finDashPreviousWeek => 'last week';

  @override
  String finDashPreviousMonthSpan(String month, int day) {
    return '$month, 1st → $day';
  }

  @override
  String finDashSameDateYear(String year) {
    return '$year on the same date';
  }

  @override
  String finDashSpan(String from, String to) {
    return 'from $from to $to';
  }

  @override
  String finDashWeekday(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Monday',
      '2': 'Tuesday',
      '3': 'Wednesday',
      '4': 'Thursday',
      '5': 'Friday',
      '6': 'Saturday',
      'other': 'Sunday',
    });
    return '$_temp0';
  }

  @override
  String finDashWeekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      'other': 'Sun',
    });
    return '$_temp0';
  }

  @override
  String finDashMonthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      'other': 'December',
    });
    return '$_temp0';
  }

  @override
  String finDashTrendPercent(String value) {
    return '$value%';
  }

  @override
  String finDashPercent(String value) {
    return '$value%';
  }

  @override
  String get finDashTillUsd => 'Dollar till';

  @override
  String get finDashTillCdf => 'Franc till';

  @override
  String finDashTillOther(String currency) {
    return '$currency till';
  }

  @override
  String get finDashCurrencyUsd => 'dollars';

  @override
  String get finDashCurrencyCdf => 'francs';

  @override
  String finDashAmountsAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String finDashCashReceipts(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n cash receipts',
      one: '1 cash receipt',
      zero: 'no cash receipt',
    );
    return '$_temp0';
  }

  @override
  String get finDashMobileMoney => 'Mobile money';

  @override
  String get finDashSeparateAccount => 'separate account';

  @override
  String finDashConfirmedPayments(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n confirmed payments',
      one: '1 confirmed payment',
      zero: 'no confirmed payment',
    );
    return '$_temp0';
  }

  @override
  String get finDashEquivalent => 'Total equivalent';

  @override
  String get finDashIndicative => 'indicative';

  @override
  String get finDashEquivalentDetail =>
      'tills + mobile money, at today\'s rate';

  @override
  String get finDashEquivalentNoRate => 'no rate for today, nothing to convert';

  @override
  String finDashTileA11y(String label, String value, String detail) {
    return '$label: $value. $detail';
  }

  @override
  String get finDashViewOverview => 'Overview';

  @override
  String get finDashViewOverviewShort => 'Overview';

  @override
  String get finDashViewJournal => 'Cash journal';

  @override
  String get finDashViewJournalShort => 'Journal';

  @override
  String get finDashViewsA11y => 'Finance dashboard views';

  @override
  String get finDashToProcessTitle => 'To review';

  @override
  String get finDashToProcessSubtitle =>
      'Cancellations to check and refunds to make.';

  @override
  String finDashNoReasonTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n receipts cancelled without a reason',
      one: '1 receipt cancelled without a reason',
    );
    return '$_temp0';
  }

  @override
  String finDashNoReasonBody(String names) {
    return 'A cancellation must be justified: ask $names for the reason.';
  }

  @override
  String get finDashNoReasonBodyAnon =>
      'A cancellation must be justified: ask the till for the reason.';

  @override
  String finDashCancelledTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n receipts cancelled in the period',
      one: '1 receipt cancelled in the period',
    );
    return '$_temp0';
  }

  @override
  String finDashCancelledBody(String amounts) {
    return 'Taken out of the till: $amounts. These amounts are no longer counted.';
  }

  @override
  String finDashLateTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n late cancellations',
      one: '1 late cancellation',
    );
    return '$_temp0';
  }

  @override
  String get finDashLateBody =>
      'Made more than a day after the money was collected: to be checked.';

  @override
  String finDashRefundsTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n refunds to make',
      one: '1 refund to make',
    );
    return '$_temp0';
  }

  @override
  String finDashRefundsBody(String amounts) {
    return 'To give back to parents: $amounts.';
  }

  @override
  String get finDashSee => 'See';

  @override
  String get finDashSeeDetail => 'See details';

  @override
  String get finDashNothingToProcess =>
      'No cancelled receipt and no refund to make in the period.';

  @override
  String get finDashRhythmTitle => 'Collection pace';

  @override
  String finDashRhythmSubtitleDay(String window) {
    return '$window · one bar per day · in red below the axis: cancellations';
  }

  @override
  String finDashRhythmSubtitleWeek(String window) {
    return '$window · one bar per week · in red below the axis: cancellations';
  }

  @override
  String get finDashRhythmHint => 'Click to see the receipts';

  @override
  String finDashVersus(String against, String amount) {
    return 'vs $against: $amount';
  }

  @override
  String finDashRhythmBarA11y(String day, String amount, String cancelled) {
    return '$day: $amount collected, $cancelled cancelled';
  }

  @override
  String get finDashRhythmEmpty =>
      'No money collected in this till in the period.';

  @override
  String finDashByFeeItemTitle(String currency) {
    return 'By fee · $currency till';
  }

  @override
  String finDashByFeeItemSubtitle(String currency) {
    return 'What came in in $currency, split across the fees paid';
  }

  @override
  String finDashFeeItemCaption(
    String percent,
    String receipts,
    String students,
  ) {
    return '$percent% · $receipts receipts · $students students';
  }

  @override
  String get finDashFeeItemUnnamed => 'Unnamed fee';

  @override
  String get finDashFeeItemUnallocated => 'Not allocated';

  @override
  String get finDashNoValue => '—';

  @override
  String get finDashFeeItemEmpty =>
      'Nothing came into this till in the period.';

  @override
  String get finDashSettledTitle => 'Fees paid';

  @override
  String get finDashSettledSubtitle =>
      'A parent can pay in francs a fee set in dollars, and the other way round. Here is what each till actually settled.';

  @override
  String finDashSettledFixedIn(String currency) {
    return 'Fees set in $currency';
  }

  @override
  String finDashSettledCollected(String currency) {
    return 'Collected in $currency';
  }

  @override
  String finDashSettledLeft(String currency) {
    return 'went to pay fees in $currency';
  }

  @override
  String finDashSettledWith(String currency) {
    return 'paid with $currency';
  }

  @override
  String finDashSettledTotal(String currency) {
    return '$currency fees paid';
  }

  @override
  String get finDashHighlightsTitle => 'Landmarks';

  @override
  String get finDashHighlightsSubtitle => 'To size up the period at a glance';

  @override
  String finDashBestDay(String currency) {
    return 'Best day in $currency';
  }

  @override
  String get finDashAverageReceipt => 'Average receipt';

  @override
  String get finDashUsdShare => 'Dollar share';

  @override
  String get finDashCdfShare => 'Franc share';

  @override
  String get finDashShareNote => 'in dollar equivalent, at today\'s rate';

  @override
  String get finDashCash => 'Cash';

  @override
  String finDashMobileMoneyCount(num count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mobile money · $n payments',
      one: 'Mobile money · 1 payment',
    );
    return '$_temp0';
  }

  @override
  String get finDashLatestTitle => 'Latest collections';

  @override
  String get finDashLatestSubtitle =>
      'The 5 most recent; every detail is in the cash journal.';

  @override
  String get finDashOpenJournal => 'Open the journal';

  @override
  String finDashDayAt(String day, String time) {
    return '$day at $time';
  }

  @override
  String finDashFeePaid(String name) {
    return '$name · paid';
  }

  @override
  String finDashFeePartial(String name) {
    return '$name · part payment';
  }

  @override
  String get finDashNoReceiptNumber => 'no number';

  @override
  String finDashOpenReceipt(String number) {
    return 'See receipt $number';
  }

  @override
  String finDashEmptyTitle(String period) {
    return 'No collection · $period';
  }

  @override
  String get finDashEmptyBody =>
      'No receipt was issued in this period, neither in dollars nor in francs.';

  @override
  String get finDashSeeSchoolYear => 'See the school year';

  @override
  String get finDashErrorNetworkTitle => 'No connection';

  @override
  String get finDashErrorNetworkMessage =>
      'Finances are read from the server. Check the connection and try again.';

  @override
  String get finDashErrorSessionTitle => 'Session expired';

  @override
  String get finDashErrorSessionMessage =>
      'Your session has expired. Sign in again to see the finances.';

  @override
  String get finDashErrorForbiddenTitle => 'Access denied';

  @override
  String get finDashErrorForbiddenMessage =>
      'Your account is not allowed to view the finances. Ask your school administrator for access.';

  @override
  String get finDashErrorServerTitle => 'Server error';

  @override
  String get finDashErrorServerMessage =>
      'The server could not answer. Try again in a moment.';

  @override
  String get finDashErrorRetry => 'Try again';

  @override
  String get finDashErrorReconnect => 'Sign in again';

  @override
  String get finDashErrorContactAdmin => 'Contact the administrator';

  @override
  String finDashErrorIncident(String code) {
    return 'Incident code: $code';
  }

  @override
  String finDashOfflineNote(String at) {
    return 'Offline · figures read on $at';
  }

  @override
  String get finDashRefreshFailed =>
      'Could not refresh: the figures shown are the previous ones.';

  @override
  String get finDashStatusAll => 'All';

  @override
  String get finDashStatusValid => 'Valid';

  @override
  String get finDashStatusCancelled => 'Cancelled';

  @override
  String get finDashStatusNoReason => 'No reason';

  @override
  String get finDashStatusA11y => 'Receipt status';

  @override
  String get finDashJournalNote =>
      'Each receipt counts on the day the money is collected, even if the receipt is issued later.';

  @override
  String get finDashJournalCancelledNote =>
      'Cancellations made during the period, whatever the day the money had been collected.';

  @override
  String get finDashMethodFilterMm => 'Mobile money only';

  @override
  String get finDashSearchLabel => 'Search';

  @override
  String get finDashSearchHint => 'Student or receipt no.';

  @override
  String get finDashFilterCurrency => 'Currency';

  @override
  String get finDashFilterClassroom => 'Class';

  @override
  String get finDashFilterFeeItem => 'Fee';

  @override
  String get finDashFilterAll => 'All';

  @override
  String get finDashUnassigned => 'Not assigned';

  @override
  String get finDashUnknownValue => 'Value from the address';

  @override
  String get finDashClearFilters => 'Clear filters';

  @override
  String finDashDayFilter(String day) {
    return 'Day: $day';
  }

  @override
  String get finDashColStudent => 'Student';

  @override
  String get finDashColPaidAt => 'Collected on';

  @override
  String get finDashColReceipt => 'Receipt';

  @override
  String get finDashColSettled => 'Paid';

  @override
  String get finDashColAmount => 'Collected';

  @override
  String finDashCollectedBy(String name) {
    return 'collected by $name';
  }

  @override
  String finDashCollectedByShort(String name) {
    return 'by $name';
  }

  @override
  String finDashCardPaidAt(String day, String time) {
    return 'paid $day $time';
  }

  @override
  String get finDashExportPdfBusy => 'PDF…';

  @override
  String get finDashExportPdfDone => 'PDF ready';

  @override
  String get finDashExportExcelBusy => 'Excel…';

  @override
  String get finDashExportExcelDone => 'Excel ready';

  @override
  String get finDashJournalEmpty =>
      'No receipt matches these filters in the period.';

  @override
  String get finDashJournalEmptyCancelled =>
      'No cancellation in the period: all receipts are valid.';

  @override
  String get finDashJournalEmptyAll => 'No receipt in the period.';

  @override
  String get finDashJournalLoading => 'Loading the cash journal';

  @override
  String finDashJournalOffline(String at) {
    return 'Offline · page read on $at';
  }

  @override
  String get finDashCancelledTag => 'Cancelled';

  @override
  String get finDashExportPdf => 'PDF';

  @override
  String get finDashExportExcel => 'Excel';

  @override
  String get finDashExportTitle => 'Cash journal';

  @override
  String get finDashExportReference => 'Collections report';

  @override
  String finDashExportReferenceNumber(String number) {
    return 'Collections report no. $number';
  }

  @override
  String get finDashExportFailed => 'Export failed';

  @override
  String finDashExportTooLarge(int lines, int cap) {
    return '$lines lines: the PDF stops at $cap. Narrow the period or the filters, or take the Excel file, which has no cap.';
  }

  @override
  String finDashExportBusy(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other:
          'A report is already being prepared. Try again in $seconds seconds.',
      one: 'A report is already being prepared. Try again in 1 second.',
      zero: 'A report is already being prepared. Try again in a moment.',
    );
    return '$_temp0';
  }

  @override
  String finDashReceiptTitle(String currency) {
    return 'Payment details · $currency till';
  }

  @override
  String get finDashReceiptTitleMm => 'Payment details · mobile money account';

  @override
  String get finDashReceiptValid => 'Valid';

  @override
  String get finDashReceiptCancelled => 'Cancelled';

  @override
  String finDashReceiptNumber(String number) {
    return 'Receipt $number';
  }

  @override
  String finDashPaidBy(String name) {
    return 'Paid by $name';
  }

  @override
  String get finDashNoPayer => 'No payer named';

  @override
  String get finDashStudentAccount => 'Student account';

  @override
  String get finDashAmountPaid => 'Amount paid';

  @override
  String get finDashPaidAt => 'Collected on';

  @override
  String get finDashMethod => 'Payment method';

  @override
  String get finDashMethodCash => 'Cash';

  @override
  String get finDashMethodMm => 'Mobile money';

  @override
  String get finDashMethodOther => 'Other method';

  @override
  String get finDashCollectedByLabel => 'Collected by';

  @override
  String get finDashOperator => 'Channel · operator';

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
  String get finDashReference => 'Reference';

  @override
  String get finDashPayerPhone => 'Payer\'s number';

  @override
  String get finDashConversion => 'Conversion';

  @override
  String finDashConversionValue(String currency, String rate) {
    return 'fees in $currency, at \$1 = $rate FC';
  }

  @override
  String get finDashAllocations => 'Split by fee';

  @override
  String finDashAllocationsIn(String currency) {
    return 'Split by fee · $currency';
  }

  @override
  String get finDashChangeGiven => 'Change given';

  @override
  String finDashPartialOn(String total) {
    return 'part payment · of $total';
  }

  @override
  String get finDashSettled => 'paid';

  @override
  String get finDashPartial => 'part payment';

  @override
  String get finDashErrorQuestion => 'A mistake in this payment?';

  @override
  String get finDashErrorExplain =>
      'A payment is never edited or deleted: it is cancelled, and a new one takes its place. Works offline.';

  @override
  String get finDashCancelPayment => 'Cancel the payment';

  @override
  String get finDashCorrect => 'Correct';

  @override
  String get finDashSyncToCorrect => 'Sync the tablet to correct this receipt.';

  @override
  String get finDashPrintA4 => 'A4 receipt';

  @override
  String get finDashPrintTicket => 'Print the ticket';

  @override
  String get finDashTicketCancelled => 'Ticket (cancelled)';

  @override
  String get finDashWhyCancel => 'Why cancel this payment?';

  @override
  String get finDashWhatIsWrong => 'What is wrong?';

  @override
  String get finDashReasonDetail => 'Give the reason';

  @override
  String get finDashReasonDetailHint =>
      'E.g. the parent paid for another child';

  @override
  String get finDashReasonDetailRequired => 'Give the reason to continue.';

  @override
  String get finDashCancelEffect =>
      'The student\'s account is credited back. The cancellation shows on the dashboard (Cancelled receipts).';

  @override
  String get finDashRefundQuestion => 'Is the money given back to the parent?';

  @override
  String get finDashRefundYes => 'Yes, the money is given back';

  @override
  String get finDashRefundNo => 'No, nothing is given back';

  @override
  String get finDashRefundYesEffect => 'The amount leaves the till today.';

  @override
  String get finDashRefundNoEffect =>
      'No money leaves the drawer. The payment is taken out of the till, unless its day is already closed.';

  @override
  String get finDashCancelEffectMm =>
      'The student\'s account is credited back; the till is not touched, the money is on the mobile money account.';

  @override
  String get finDashCorrectEffect =>
      'The collection screen opens on this payment. It is cancelled and replaced once you confirm the right one.';

  @override
  String get finDashBack => 'Back';

  @override
  String get finDashCancelAndRetype => 'Cancel and re-enter';

  @override
  String get finDashSaving => 'Saving…';

  @override
  String get finDashCancelledDone => 'Payment cancelled';

  @override
  String finDashCancelledOn(String date, String time) {
    return 'Payment cancelled on $date at $time';
  }

  @override
  String finDashCancelledBy(String name) {
    return 'By $name';
  }

  @override
  String finDashCancelledReason(String reason) {
    return 'reason: \"$reason\"';
  }

  @override
  String get finDashCancelledWithoutReason => 'no reason';

  @override
  String get finDashNoLongerCounted =>
      'It is no longer counted in the till or in the student\'s account.';

  @override
  String get finDashDelaySameDay => 'the same day';

  @override
  String finDashDelayDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days later',
      one: '1 day later',
    );
    return '$_temp0';
  }

  @override
  String finReceiptConversionValue(String currency, String rate) {
    return 'fees in $currency · 1 \$ = $rate FC';
  }

  @override
  String get finReceiptPreviewTitle => 'Payment receipt';

  @override
  String get finReceiptOriginal => 'Original';

  @override
  String get finReceiptDuplicate => 'Duplicate';

  @override
  String finReceiptNumberOf(String number, String name) {
    return 'No. $number · $name';
  }

  @override
  String get finReceiptFormat => 'Format';

  @override
  String get finReceiptTicket => '80 mm ticket';

  @override
  String get finReceiptTicketHint => 'till printer';

  @override
  String get finReceiptSheet => 'A4 page';

  @override
  String get finReceiptSheetHint => 'office printer';

  @override
  String get finReceiptCopiesParent => 'parent';

  @override
  String get finReceiptCopiesSame => 'identical';

  @override
  String get finReceiptContent => 'Content';

  @override
  String get finReceiptBalance => 'Left to pay';

  @override
  String get finReceiptBalanceHint => 'per fee, after this payment';

  @override
  String get finReceiptHistory => 'Latest payments';

  @override
  String get finReceiptHistoryHint => 'the student\'s, this year';

  @override
  String get finReceiptNoteOriginal =>
      'Never printed: this print will be the **original**. Later ones will be marked DUPLICATE.';

  @override
  String get finReceiptNoteDuplicate =>
      'Already printed: this print will be marked **DUPLICATE**.';

  @override
  String get finReceiptZoomIn => 'Zoom in';

  @override
  String get finReceiptZoomOut => 'Zoom out';

  @override
  String finReceiptZoomValue(int percent) {
    return '$percent%';
  }

  @override
  String get finReceiptZoomFit => 'Fit';

  @override
  String get finReceiptDownload => 'Download PDF';

  @override
  String finReceiptDownloaded(String file) {
    return 'PDF saved: $file';
  }

  @override
  String get finReceiptPrinting => 'Printing…';

  @override
  String get finReceiptOptions => 'Options';

  @override
  String get finReceiptCancelledPreviewTitle => 'Cancellation ticket';

  @override
  String get finReaderDocument => 'PDF document';

  @override
  String finReceiptPaperA11y(String number) {
    return 'Ticket preview $number';
  }

  @override
  String get finDashCancelQueued =>
      'Cancellation saved on the tablet: it will go at the next sync.';

  @override
  String finDashCancelFailed(String message) {
    return 'The cancellation could not be saved: $message';
  }

  @override
  String get finDashClose => 'Close';

  @override
  String get finDashReasonWrongAmount => 'Wrong amount';

  @override
  String get finDashReasonWrongStudent => 'Wrong student selected';

  @override
  String get finDashReasonWrongAllocation => 'Wrong fee';

  @override
  String get finDashReasonWrongCurrency => 'Wrong currency';

  @override
  String get finDashReasonDuplicate => 'Entered twice';

  @override
  String get finDashReasonOther => 'Other';

  @override
  String get finDashReasonsA11y => 'Reasons';

  @override
  String finDashJournalSubtitle(int count, String n, String amounts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n receipts · $amounts',
      one: '1 receipt · $amounts',
    );
    return '$_temp0';
  }

  @override
  String finDashJournalTotals(String status, String amounts) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'valid': 'valid: $amounts',
      'cancelled': 'cancelled: $amounts',
      'other': 'total, cancelled included: $amounts',
    });
    return '$_temp0';
  }

  @override
  String finDashJournalRange(String from, String to, String total) {
    return '$from–$to of $total receipts';
  }

  @override
  String finDashConverted(String rate) {
    return 'converted · rate $rate';
  }

  @override
  String get treasuryConfigTitle => 'Cash register settings';

  @override
  String get treasuryConfigSubtitle =>
      'The school\'s registers and the amount each one holds. One register = one currency.';

  @override
  String get treasuryNewRegister => 'New register';

  @override
  String get treasuryNewRegisterHint => 'in dollars or Congolese francs';

  @override
  String get treasuryCurrencyUsd => 'Dollars';

  @override
  String get treasuryCurrencyCdf => 'Congolese francs';

  @override
  String get treasuryBadgeNew => 'New';

  @override
  String get treasuryHeldToday => 'held today · day open';

  @override
  String treasuryDeclaredAt(String time) {
    return 'declared at the $time closing';
  }

  @override
  String treasuryDeclaredAtWithGap(String time, String gap) {
    return 'declared at the $time closing · gap $gap';
  }

  @override
  String get treasuryInService => 'In service since';

  @override
  String get treasuryOpeningAmount => 'Opening amount';

  @override
  String get treasuryAdjustments => 'Adjustments';

  @override
  String treasuryAdjustmentsSee(int count) {
    return '$count · view';
  }

  @override
  String get treasuryAdjustmentsHide => 'Hide';

  @override
  String get treasuryAdjustmentsEmpty => 'No adjustment.';

  @override
  String get treasuryAdjustmentsLoading => 'Loading adjustments';

  @override
  String treasuryAdjustmentsLoadFailed(String reason) {
    return 'History unavailable: $reason';
  }

  @override
  String treasuryAdjustmentLine(DateTime date, String time, String author) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString · $time · $author';
  }

  @override
  String get treasuryAdjustButton => 'Adjust the amount held';

  @override
  String get treasuryClosedShort =>
      'Closed today: adjustment possible tomorrow';

  @override
  String get treasuryGoodToKnow =>
      'Good to know. Dollar and franc amounts are never added together or converted. Changing the amount of an existing register creates a dated adjustment with a reason: the past is never rewritten. Bank and mobile money accounts are not handled in this version.';

  @override
  String get treasuryEmptyTitle => 'No register';

  @override
  String get treasuryEmptyConfig =>
      'Create the dollar register and the Congolese franc register, with the amount they hold today.';

  @override
  String get treasuryCreateRegister => 'Create a register';

  @override
  String get treasuryRegistersLoading => 'Loading registers';

  @override
  String get treasuryReadOnlyPromoter =>
      'Read only: only the promoter creates a register or adjusts its amount.';

  @override
  String get treasuryFormEyebrow => 'Treasury · Settings';

  @override
  String get treasuryFormCurrency => 'Currency';

  @override
  String get treasuryFormName => 'Register name';

  @override
  String treasuryCurrencyTaken(String currency) {
    return 'The school already has its $currency register.';
  }

  @override
  String get treasuryHoldsToday => 'How much the register holds today';

  @override
  String treasuryOneCurrencyHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'A register holds a single currency. This amount becomes its opening balance from today ($dateString).';
  }

  @override
  String get treasuryCreate => 'Create the register';

  @override
  String get treasuryCancel => 'Cancel';

  @override
  String get treasuryAmountInvalid =>
      'Enter an amount (0 if the register is empty).';

  @override
  String get treasuryAmountWholeFrancs => 'Congolese francs have no cents.';

  @override
  String get treasuryDuplicateName => 'A register already has this name.';

  @override
  String treasuryAdjustTitle(String name) {
    return 'Adjust the amount of $name';
  }

  @override
  String get treasuryAdjustCurrent => 'Current amount (expected)';

  @override
  String get treasuryAdjustAfter => 'After adjustment';

  @override
  String get treasuryAdjustActual => 'Amount actually held';

  @override
  String treasuryAdjustDelta(String delta) {
    return 'Adjustment of $delta';
  }

  @override
  String get treasuryAdjustReason => 'Reason (required)';

  @override
  String get treasuryAdjustReasonHint =>
      'e.g. Recount after the start-of-year inventory';

  @override
  String get treasuryAdjustReasonShort =>
      'The reason must be at least 5 characters long.';

  @override
  String get treasuryAdjustHint =>
      'The adjustment is recorded as a movement dated today, with your name and the reason. It appears in the day\'s detail and report; past days are not changed.';

  @override
  String get treasuryAdjustClosedWarning =>
      'This register is already closed today: the adjustment will be possible tomorrow morning, at opening.';

  @override
  String get treasuryAdjustSave => 'Save the adjustment';

  @override
  String get treasuryAdjustNoChange =>
      'The new amount equals the current amount.';

  @override
  String treasuryAdjustExpectedChanged(String before, String after) {
    return 'The current amount changed while you were typing: it went from $before to $after. Check the new amount before saving.';
  }

  @override
  String get treasuryMotif1 => 'Register recount';

  @override
  String get treasuryMotif2 => 'Entry error corrected';

  @override
  String get treasuryMotif3 => 'Contribution from the promoter';

  @override
  String get treasuryMotif4 => 'Withdrawal by the promoter';

  @override
  String treasuryRegisterCreated(String name, String amount) {
    return '$name created · $amount in the register';
  }

  @override
  String treasuryRegisterAdjusted(String name, String delta, String reference) {
    return '$name amount adjusted · $delta · $reference';
  }

  @override
  String treasurySaveFailed(String reason) {
    return 'Could not save: $reason';
  }

  @override
  String get treasuryErrorNetworkTitle => 'No connection';

  @override
  String get treasuryErrorNetwork =>
      'The treasury is read online. Check the tablet connection, then try again.';

  @override
  String get treasuryErrorUnauthorizedTitle => 'Session expired';

  @override
  String get treasuryErrorUnauthorized => 'Sign in again to continue.';

  @override
  String get treasuryErrorForbiddenTitle => 'Access denied';

  @override
  String get treasuryErrorForbidden =>
      'Your account cannot access the treasury. If this is a mistake, contact the administrator.';

  @override
  String get treasuryErrorServerTitle => 'The server did not respond';

  @override
  String get treasuryErrorServer =>
      'A server error occurred. Try again in a moment.';

  @override
  String get treasuryErrorContactAdmin => 'Contact the administrator';

  @override
  String get treasuryErrorReconnect => 'Sign in again';

  @override
  String get treasuryRetry => 'Try again';

  @override
  String get treasuryRefreshTooltip => 'Reload the screen (F5)';

  @override
  String treasuryErrorIncident(String code) {
    return 'Incident code: $code';
  }

  @override
  String get treasuryReasonNetwork => 'Check the connection, then try again.';

  @override
  String get treasuryReasonForbidden =>
      'Your account does not have this permission.';

  @override
  String get treasuryReasonServer =>
      'The server could not process the request. Try again in a moment.';

  @override
  String get treasuryReasonClosed => 'The register is already closed today.';

  @override
  String get treasuryReasonCurrencyTaken =>
      'The school already has a register in this currency.';

  @override
  String treasuryDateShort(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get subMenuTreasuryClosing => 'Cash closing';

  @override
  String get treasuryClosingTitle => 'Cash closing';

  @override
  String get treasuryClosingSubtitle =>
      'What came in and went out of each register, what remains, and the evening closing.';

  @override
  String get treasuryDayLoading => 'Loading the day';

  @override
  String get treasuryPrevDay => 'Previous day';

  @override
  String get treasuryNextDay => 'Next day';

  @override
  String get treasuryToday => 'Today';

  @override
  String get treasuryTodayLower => 'today';

  @override
  String treasuryDayLong(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get treasuryDayOpenTitle => 'Day in progress';

  @override
  String get treasuryDayClosedTitle => 'Day closed';

  @override
  String treasuryClosedCount(int closed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      closed,
      locale: localeName,
      other: '$closed registers out of $total closed',
      one: '1 register out of $total closed',
      zero: 'No register closed out of $total',
    );
    return '$_temp0';
  }

  @override
  String get treasuryDayReportPending =>
      'the day\'s report will be available after the last closing.';

  @override
  String get treasuryDayReportAvailable => 'the day\'s reports are available.';

  @override
  String treasuryCloseShortcut(String register) {
    return 'Close $register';
  }

  @override
  String get treasuryOpenToClose => 'Open · to close';

  @override
  String treasuryClosedAtShort(String time) {
    return 'Closed $time';
  }

  @override
  String treasuryClosedAtGapShort(String time) {
    return 'Closed $time · gap';
  }

  @override
  String get treasuryNotClosed => 'Not closed';

  @override
  String get treasuryOpening => 'Opening';

  @override
  String get treasuryInflows => 'Inflows';

  @override
  String get treasuryOutflows => 'Outflows';

  @override
  String get treasurySeeDetail => 'Show detail';

  @override
  String get treasuryHideDetail => 'Hide detail';

  @override
  String get treasuryRemainingExpected =>
      'Remaining in the register (expected)';

  @override
  String get treasuryRemaining => 'Remaining in the register';

  @override
  String get treasuryRemainingDeclared => 'Remaining declared at closing';

  @override
  String get treasuryRemainingHint => 'Opening + inflows − outflows';

  @override
  String treasuryExpectedShort(String amount) {
    return 'Expected $amount';
  }

  @override
  String get treasuryCloseHint =>
      'At the end of the day, check that the remaining amount matches the money in the register.';

  @override
  String get treasuryCloseButton => 'Close the register';

  @override
  String get treasuryCloseOffline =>
      'Closing is not possible offline. Reconnect the tablet.';

  @override
  String treasuryClosePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count movements not yet sent to the server. Closing will be possible once everything is sent.',
      one:
          '1 movement not yet sent to the server. Closing will be possible once everything is sent.',
    );
    return '$_temp0';
  }

  @override
  String treasuryCloseAfterClosurePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments received after yesterday\'s closing to confirm.',
      one: '1 payment received after yesterday\'s closing to confirm.',
    );
    return '$_temp0';
  }

  @override
  String get treasuryReadOnlyCashier =>
      'Read only: closing is done by the cashier or the promoter.';

  @override
  String treasuryClosedBy(String time, String name) {
    return 'Closed at $time by $name';
  }

  @override
  String treasuryClosedByPromoter(String time, String name) {
    return 'Closed at $time by $name (promoter)';
  }

  @override
  String get treasuryClosedMatched =>
      'the remaining amount matched the register';

  @override
  String get treasuryClosedWithGap => 'with a justified gap';

  @override
  String treasuryGapTitle(String gap) {
    return 'Closing gap $gap';
  }

  @override
  String get treasuryGapMissing => 'missing';

  @override
  String get treasuryGapSurplus => 'surplus';

  @override
  String treasuryExpectedDeclared(String expected, String declared) {
    return 'expected $expected · declared $declared';
  }

  @override
  String treasuryGapAuthor(String name, String time) {
    return 'Justification by $name · $time · included in the day\'s report';
  }

  @override
  String get treasuryReopenButton => 'Reopen the day';

  @override
  String treasuryReopenTitle(String register) {
    return 'Reopen the closing of $register';
  }

  @override
  String get treasuryReopenReason => 'Reason for reopening (required)';

  @override
  String get treasuryReopenHint =>
      'The closing stays readable: it is marked reopened, never deleted. Its gap is reversed, the day\'s report becomes provisional again, and the register can be closed again.';

  @override
  String get treasuryReopenSave => 'Reopen';

  @override
  String treasuryReopened(String register, String time) {
    return '$register reopened · the $time closing is cancelled. The day\'s report is provisional again.';
  }

  @override
  String get treasuryMovesTime => 'Time';

  @override
  String get treasuryMovesIn => 'Inflow';

  @override
  String get treasuryMovesOut => 'Outflow';

  @override
  String get treasuryMovesAmount => 'Amount';

  @override
  String treasuryMovesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movements',
      one: '1 movement',
    );
    return '$_temp0';
  }

  @override
  String get treasuryMovesEmptyIn => 'No inflow that day.';

  @override
  String get treasuryMovesEmptyOut => 'No outflow that day.';

  @override
  String get treasuryMovesLoading => 'Loading movements';

  @override
  String treasuryMovesLoadFailed(String reason) {
    return 'Movements unavailable: $reason';
  }

  @override
  String get treasuryMovesSearchIn => 'Search a student, a receipt…';

  @override
  String get treasuryMovesSearchOut => 'Search an outflow, a voucher…';

  @override
  String treasuryMovesNoResult(String query) {
    return 'No result for “$query”.';
  }

  @override
  String treasuryMovesShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show the $count others',
      one: 'Show the other one',
    );
    return '$_temp0';
  }

  @override
  String get treasuryMovesShowLess => 'Show less';

  @override
  String get treasurySourceBankDeposit => 'Bank deposit';

  @override
  String get treasurySourceGap => 'Closing gap';

  @override
  String get treasuryNatureCancellation => 'Cancellation';

  @override
  String get treasuryNatureOffset => 'Offset';

  @override
  String treasuryAfterClosureLabel(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'received after the closing of $dateString';
  }

  @override
  String get treasuryAfterClosureAlready => 'Already in the register yesterday';

  @override
  String get treasuryAfterClosureToday => 'Arrived today';

  @override
  String get treasuryAfterClosureAnsweredAlready =>
      'already counted the day before';

  @override
  String get treasuryAfterClosureAnsweredToday => 'counted today';

  @override
  String get treasuryAfterClosureToastAlready =>
      'Payment confirmed · already in the register yesterday: it is not counted twice.';

  @override
  String get treasuryAfterClosureToastToday =>
      'Payment confirmed · arrived today: it counts in the day.';

  @override
  String get treasuryCloseAfterClosureWhere =>
      'Answer them in the inflow or outflow detail of the day they are recorded on.';

  @override
  String treasuryCloseEyebrow(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Closing · $dateString';
  }

  @override
  String treasuryCloseTitle(String register) {
    return 'Close $register';
  }

  @override
  String get treasuryDayPoint => 'The day at a glance';

  @override
  String get treasuryLedgerOpening => 'Register opening';

  @override
  String get treasuryLedgerFormula => 'opening + inflows − outflows';

  @override
  String treasuryCloseQuestion(String amount) {
    return 'Do you really have $amount in the register?';
  }

  @override
  String get treasuryCloseQuestionHint =>
      'Count the money in the register and compare it with the remaining amount above.';

  @override
  String get treasuryAnswerYes => 'Yes, it\'s right';

  @override
  String get treasuryAnswerYesHint => 'The amount matches the register';

  @override
  String get treasuryAnswerNo => 'No, there is a difference';

  @override
  String get treasuryAnswerNoHint => 'I enter what is really there';

  @override
  String get treasuryDeclaredQuestion => 'How much is really in the register?';

  @override
  String treasuryGapMissingBanner(String gap, String amount) {
    return 'Gap $gap · $amount missing';
  }

  @override
  String treasuryGapSurplusBanner(String gap, String amount) {
    return 'Gap $gap · $amount more than expected';
  }

  @override
  String get treasuryNoGap =>
      'This is exactly the expected amount: there is no gap.';

  @override
  String get treasuryPickYes => 'Choose “Yes”';

  @override
  String get treasuryGapReason => 'Gap justification (required)';

  @override
  String get treasuryGapReasonHint =>
      'Explain where the difference comes from…';

  @override
  String get treasuryGapReasonVisible =>
      'The justification will appear in the day\'s report and when this day is viewed.';

  @override
  String get treasuryGapReasonShort =>
      'The justification must be at least 5 characters long.';

  @override
  String get treasuryGapSuggest1 => 'Change-giving error';

  @override
  String get treasuryGapSuggest2 => 'Banknote refused or damaged';

  @override
  String get treasuryCloseWithGap => 'Close with this gap';

  @override
  String get treasuryLockWarning =>
      'After closing, this register takes no more cash collection today. Outflows (expenses, payroll) remain possible and count for the next day. A correction will go through an adjustment dated the next day.';

  @override
  String treasuryClosedToastMatched(String register, String amount) {
    return '$register closed · remaining confirmed: $amount';
  }

  @override
  String treasuryClosedToastGap(String register, String gap) {
    return '$register closed · justified gap of $gap, included in the day\'s report';
  }

  @override
  String treasuryAlreadyClosedToast(String time, String name) {
    return 'Register already closed at $time by $name: the figures have been updated.';
  }

  @override
  String treasuryExpectedChangedMessage(String before, String after) {
    return 'A movement arrived in the meantime: the expected amount went from $before to $after. Check the register and answer again.';
  }

  @override
  String get treasuryReasonExpectedChanged =>
      'The expected amount changed: check and answer again.';

  @override
  String get treasuryReasonAfterClosurePending =>
      'Payments received after yesterday\'s closing are waiting for your answer.';

  @override
  String get treasuryReasonAlreadyAnswered =>
      'This line has already been answered.';

  @override
  String get treasuryReasonNotAfterClosure =>
      'This line did not arrive after a closing.';

  @override
  String get treasuryReasonAfterClosureNotCovered =>
      'No closure covers this line any more (its day was reopened): answer “Arrived today”.';

  @override
  String get treasuryReasonGestureIdReused =>
      'This action carries the identifier of another one. Reload the page and try again.';

  @override
  String get treasuryCloseSunday =>
      'Sunday is not closed: its operations count for Monday, which is closed on Monday.';

  @override
  String get treasurySignatoriesTitle => 'Report signatories';

  @override
  String get treasurySignatoriesSubtitle =>
      'Printed at the foot of cash reports, left to right.';

  @override
  String get treasurySignatoriesLoading => 'Loading signatories';

  @override
  String get treasurySignatoriesDefaults =>
      'Default blocks: no signatory is designated. Names come from the holders of the school\'s roles.';

  @override
  String treasurySignatoriesUpdatedBy(String when, String name) {
    return 'Changed on $when by $name.';
  }

  @override
  String treasurySignatoriesUpdatedAt(String when) {
    return 'Changed on $when.';
  }

  @override
  String treasuryDateAtTime(String date, String time) {
    return '$date at $time';
  }

  @override
  String get treasurySignatoryBlank => 'Name to write by hand';

  @override
  String get treasurySignatoryCloserHint =>
      'Daily report: the person who closed';

  @override
  String get treasurySignatoriesEdit => 'Edit signatories';

  @override
  String get treasurySignatoriesReadOnly =>
      'Read only: only the promoter edits the signatories.';

  @override
  String get treasurySignatoriesEditHint =>
      'Four blocks at most, printed in this order. An archived report keeps its signatories.';

  @override
  String treasurySignatoryBlock(int number) {
    return 'Block $number';
  }

  @override
  String treasurySignatoryUp(int number) {
    return 'Move block $number up';
  }

  @override
  String treasurySignatoryDown(int number) {
    return 'Move block $number down';
  }

  @override
  String treasurySignatoryRemove(int number) {
    return 'Remove block $number';
  }

  @override
  String get treasurySignatoryCaption => 'Caption';

  @override
  String get treasurySignatoryCaptionHint => 'PREPARED BY';

  @override
  String get treasurySignatoryName => 'Name (optional)';

  @override
  String get treasurySignatoryNameHint => 'Empty: signed by hand';

  @override
  String get treasurySignatoryFunction => 'Function';

  @override
  String get treasurySignatoryFunctionHint => 'Cashier';

  @override
  String get treasurySignatoryCloser =>
      'On the daily report, use the name of the person who closed';

  @override
  String get treasurySignatoryCaptionRequired =>
      'Caption required, 40 characters at most.';

  @override
  String get treasurySignatoryFunctionRequired =>
      'Function required, 60 characters at most.';

  @override
  String get treasurySignatoryNameTooLong => '100 characters at most.';

  @override
  String get treasurySignatoryAdd => 'Add a signatory';

  @override
  String treasurySignatoriesMax(int count) {
    return '$count signatories at most';
  }

  @override
  String get treasurySignatoriesUseDefaults => 'Back to the default blocks';

  @override
  String get treasurySignatoriesSave => 'Save';

  @override
  String get treasurySignatoriesSaved => 'Signatories saved.';

  @override
  String get treasurySignatoriesRestored => 'Default blocks restored.';

  @override
  String get treasurySignatoriesChanged =>
      'The list was just changed: here it is. Review it before saving.';

  @override
  String treasurySignatoriesChangedBy(String name) {
    return '$name just changed the list: here it is. Review it before saving.';
  }

  @override
  String get treasuryReasonSignatoriesChanged =>
      'The list of signatories changed in the meantime.';

  @override
  String get treasuryReasonSignatoriesInvalid =>
      'A signatory is incomplete or too long.';

  @override
  String get treasuryReportArchived => 'Archived';

  @override
  String get treasuryReportArchivedHint =>
      'Frozen content; the PDF carries a verification QR code.';

  @override
  String get treasurySignatoriesFreezeWarning =>
      'These are the default blocks. Saving designates this list: its names will no longer follow the role holders.';

  @override
  String get treasurySignatoriesDefaultsConfirm =>
      'The designated list will be erased; reports not yet archived will use the default blocks again.';

  @override
  String get treasuryReportColReport => 'Report';

  @override
  String get treasuryReportColPeriod => 'Period covered';

  @override
  String get treasuryReportColStatus => 'Status';

  @override
  String get treasuryReportColConsult => 'Open';

  @override
  String get treasuryReportUntilToday => 'until today';

  @override
  String get treasuryChartOpenHint =>
      'Tap a point to see its balance and open its report';

  @override
  String get treasuryChartOpenHintMouse => 'Click a point to open its report';

  @override
  String get treasuryChartOpenReport => 'Open the report';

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
  String get treasuryDayColumn => 'Day';

  @override
  String treasuryDayRegisterColumn(String name) {
    return '$name · in / out / balance';
  }

  @override
  String get treasuryClosureColumn => 'Closing';

  @override
  String get treasuryReportFormat => 'Report format';

  @override
  String get treasuryViewerProvisional =>
      'Provisional report: the register is not closed yet, figures may still change. The document is marked “PROVISIONAL”.';

  @override
  String get treasuryViewerLoading => 'Loading the report';

  @override
  String get treasuryViewerSaveSheet => 'Save the sheet';

  @override
  String get treasuryXlsxSheets => 'Workbook sheets';

  @override
  String get treasuryXlsxEmptySheet => 'This sheet is empty.';

  @override
  String get treasuryXlsxUnreadable =>
      'This sheet cannot be previewed. You can save it and open it in Excel.';

  @override
  String get treasuryMovesReceipt => 'Receipt no.';

  @override
  String get treasuryMovesPiece => 'Voucher no.';

  @override
  String get treasuryMovesStudent => 'Student';

  @override
  String get treasuryMovesLabel => 'Label';

  @override
  String get treasuryMovesFee => 'Fee';

  @override
  String get treasuryMovesDetail => 'Detail';

  @override
  String get treasurySignatureAndDate => 'Signature and date';

  @override
  String get treasuryReasonNotToday => 'This can only be done for today.';

  @override
  String get treasuryReasonInvalidDeclaration =>
      'Enter an amount different from the expected amount.';

  @override
  String get treasuryReasonAlreadyReopened =>
      'This closing has already been reopened.';

  @override
  String get treasuryReasonInvalidDate => 'This day is not a cash day.';

  @override
  String get treasuryReasonInvalidRange => 'This period has not started yet.';

  @override
  String get treasuryReasonInvalidReportId => 'This report does not exist.';

  @override
  String get treasuryScopeLabel => 'Show';

  @override
  String get treasuryScopeDay => 'Daily';

  @override
  String get treasuryScopeWeek => 'Weekly';

  @override
  String get treasuryScopeMonth => 'Monthly';

  @override
  String get treasuryScopeDayShort => 'Day';

  @override
  String get treasuryScopeWeekShort => 'Week';

  @override
  String get treasuryScopeMonthShort => 'Month';

  @override
  String treasuryWeekOf(DateTime from, DateTime to) {
    final intl.DateFormat fromDateFormat = intl.DateFormat.MMMd(localeName);
    final String fromString = fromDateFormat.format(from);
    final intl.DateFormat toDateFormat = intl.DateFormat.yMMMd(localeName);
    final String toString = toDateFormat.format(to);

    return 'Week of $fromString to $toString';
  }

  @override
  String treasuryMonthOf(DateTime month) {
    final intl.DateFormat monthDateFormat = intl.DateFormat.yMMMM(localeName);
    final String monthString = monthDateFormat.format(month);

    return '$monthString';
  }

  @override
  String get treasuryInProgress => 'in progress';

  @override
  String get treasuryCurrentWeek => 'This week';

  @override
  String get treasuryCurrentMonth => 'This month';

  @override
  String get treasuryPrevPeriod => 'Previous period';

  @override
  String get treasuryNextPeriod => 'Next period';

  @override
  String get treasuryPeriodLoading => 'Loading the period';

  @override
  String get treasuryPeriodEmpty => 'No elapsed cash day in this period.';

  @override
  String get treasuryDayByDay => 'Day by day';

  @override
  String get treasuryDayByDayHint =>
      'Tap a day to see its detail and its gaps.';

  @override
  String treasuryDayShort(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMEd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get treasuryStatusClosed => 'Closed';

  @override
  String get treasuryStatusOpen => 'Open';

  @override
  String get treasuryGapTag => 'Gap';

  @override
  String treasuryCellGap(String gap) {
    return 'gap $gap';
  }

  @override
  String treasuryCellJustification(String justification) {
    return '“$justification”';
  }

  @override
  String get treasuryPeriodClosing => 'Balance at period end';

  @override
  String get treasurySeeDay => 'See this register\'s day';

  @override
  String get treasuryReportsTitle => 'Cash reports';

  @override
  String get treasuryReportsSubtitle =>
      'Look at a report before downloading, printing or sharing it.';

  @override
  String get treasuryReportKindDaily => 'Daily';

  @override
  String get treasuryReportKindWeekly => 'Weekly';

  @override
  String get treasuryReportKindMonthly => 'Monthly';

  @override
  String get treasuryReportKindYearly => 'Yearly';

  @override
  String get treasuryReportKindPeriod => 'Range';

  @override
  String get treasuryReportFinal => 'Final';

  @override
  String get treasuryReportProvisionalDay => 'Provisional · not closed';

  @override
  String get treasuryReportProvisionalPeriod => 'Provisional · in progress';

  @override
  String get treasuryReportProvisionalHint =>
      'The register is not closed yet: the figures may still change.';

  @override
  String get treasuryReportGenerate => 'Generate the report';

  @override
  String get treasuryReportEmptyTitle => 'No range report';

  @override
  String get treasuryReportEmptyBody =>
      'Choose the dates, then « Generate the report ».';

  @override
  String get treasuryReportsEmpty => 'No report yet.';

  @override
  String get treasuryReportsLoading => 'Loading the reports';

  @override
  String get treasuryReportPdf => 'PDF';

  @override
  String get treasuryReportExcel => 'Excel';

  @override
  String get treasuryReportOpenPdf => 'View the PDF';

  @override
  String get treasuryReportOpenExcel => 'Open the Excel sheet';

  @override
  String treasuryReportSaved(String name) {
    return 'Sheet saved: $name';
  }

  @override
  String get treasuryReportBusy =>
      'Another report is being prepared: try again in a moment.';

  @override
  String treasuryReportProvisionalRef(String id) {
    return '$id · provisional';
  }

  @override
  String get treasuryReportOneDaily => 'Daily report';

  @override
  String get treasuryReportOneWeekly => 'Weekly report';

  @override
  String get treasuryReportOneMonthly => 'Monthly report';

  @override
  String get treasuryReportLockedLast =>
      'Available once the last register is closed.';

  @override
  String get treasuryReportLockedAll =>
      'Available once every register is closed.';

  @override
  String get treasuryReportAfterClose => 'PDF · Excel after closing';

  @override
  String get treasuryReportNeverClosed =>
      'Day not closed: its report stays provisional, available on the dashboard.';

  @override
  String get treasuryPagePrev => 'Previous page';

  @override
  String get treasuryPageNext => 'Next page';

  @override
  String get subMenuTreasuryDashboard => 'Dashboard';

  @override
  String get treasuryDashboardTitle => 'How much do we have in the registers?';

  @override
  String treasuryDashboardSubtitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'As of $dateString · each register in its own currency, never added together.';
  }

  @override
  String treasuryEyebrowYear(String year) {
    return 'Treasury · $year';
  }

  @override
  String get treasuryKpiToClose => 'To close';

  @override
  String treasuryKpiClosedAt(String time) {
    return 'Closed $time';
  }

  @override
  String get treasuryKpiToday => 'today';

  @override
  String get treasuryKpiLast8Days => 'Last 8 days';

  @override
  String get treasuryKpiSeeClosing => 'See the register\'s closing';

  @override
  String get treasuryDashboardLoading => 'Loading the dashboard';

  @override
  String get treasuryEmptyDashboard =>
      'Create at least one register, with its opening balance, to follow the treasury.';

  @override
  String get treasuryEvolutionTitle => 'Registers over time';

  @override
  String get treasuryEvolutionSubtitle =>
      'One curve per register, each currency on its own axis';

  @override
  String get treasuryPeriodToday => 'Today';

  @override
  String get treasuryPeriodWeek => 'This week';

  @override
  String get treasuryPeriodMonth => 'This month';

  @override
  String get treasuryPeriodYear => 'This year';

  @override
  String get treasuryPeriodYearShort => 'Year';

  @override
  String get treasuryPeriodCustom => 'Range';

  @override
  String get treasuryRangeFrom => 'From';

  @override
  String get treasuryRangeTo => 'To';

  @override
  String treasuryRangeTooLong(int days) {
    return 'A period spans at most $days days.';
  }

  @override
  String get treasuryRangeInvalid => 'The end is before the start.';

  @override
  String get treasuryRangeChooseValid => 'Choose a valid range.';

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
      other: '$count cash days',
      one: '1 cash day',
    );
    return '$_temp0';
  }

  @override
  String get treasuryGranHour => 'hour by hour';

  @override
  String get treasuryGranDay => 'day by day';

  @override
  String get treasuryGranWeek => 'week by week';

  @override
  String get treasuryGranMonth => 'month by month';

  @override
  String treasuryDisplayAs(String granularity) {
    return 'shown $granularity';
  }

  @override
  String get treasuryAutoChosen => '(chosen automatically from the length)';

  @override
  String treasuryChartBalance(String granularity) {
    return 'Balance $granularity';
  }

  @override
  String get treasuryChartBalanceLabel => 'Balance';

  @override
  String get treasuryChartGaps => 'Gaps';

  @override
  String get treasuryChartUpcoming => 'Upcoming';

  @override
  String get treasuryErrorRefusedTitle => 'Nothing to show';

  @override
  String get treasuryErrorNoYear =>
      'The school has no current school year: the treasury has nothing to show yet.';

  @override
  String get treasuryChartNoPoint => 'No point in this range.';

  @override
  String get treasuryEvolutionLoading => 'Loading the evolution';

  @override
  String treasuryWeekBucket(int index) {
    return 'W$index';
  }

  @override
  String treasuryHourBucket(int hour) {
    return '$hour:00';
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
    return '$register over time: opening $opening, balance $balance';
  }

  @override
  String get treasuryEmptyClosing =>
      'Create a register in Treasury ▸ Settings to get started.';

  @override
  String get treasuryConfigureRegisters => 'Configure the registers';

  @override
  String calendarWeekdayShort(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      'other': 'Sun',
    });
    return '$_temp0';
  }

  @override
  String calendarMonthMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count more',
      one: '+1 more',
    );
    return '$_temp0';
  }

  @override
  String get syncAggregateCalendarEvents => 'School calendar events';

  @override
  String get menuAgenda => 'Calendar & Timetables';

  @override
  String get subMenuSchoolCalendar => 'School calendar';

  @override
  String get schoolCalendarEyebrow => 'Calendar & Timetables · School calendar';

  @override
  String get schoolCalendarTitle => 'School calendars';

  @override
  String schoolCalendarTitleYear(String year) {
    return 'Calendar $year';
  }

  @override
  String get schoolCalendarSubtitle =>
      'National framework + school events, one school year per calendar.';

  @override
  String get schoolCalendarNew => 'New calendar';

  @override
  String get schoolCalendarAll => 'All calendars';

  @override
  String schoolCalendarPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'DRAFT': 'Draft',
      'UPCOMING': 'Upcoming',
      'IN_FORCE': 'In force',
      'ENDED': 'Ended',
      'ARCHIVED': 'Archived',
      'other': 'Draft',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarFrameworkIntegrated => 'National framework included';

  @override
  String get schoolCalendarFrameworkAwaited => 'National framework pending';

  @override
  String schoolCalendarToVerifyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to check',
      one: '1 to check',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarCounts(int national, int school) {
    return '$national national · $school school';
  }

  @override
  String get schoolCalendarCurrentYear => 'Current year';

  @override
  String schoolCalendarWeek(int week, int count) {
    return 'Week $week / $count';
  }

  @override
  String get schoolCalendarPeriod => 'Period';

  @override
  String get schoolCalendarNow => 'Right now';

  @override
  String get schoolCalendarNextDeadline => 'Next deadline';

  @override
  String get schoolCalendarOutOfPeriod => 'Outside a period';

  @override
  String get schoolCalendarNormalClasses => 'Regular classes';

  @override
  String schoolCalendarInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarPeriodLabel(int rank, String order, String rhythm) {
    String _temp0 = intl.Intl.selectLogic(rhythm, {
      'SEMESTER': 'semester',
      'other': 'term',
    });
    return 'P$rank · $_temp0 $order';
  }

  @override
  String get schoolCalendarOpen => 'Open the calendar';

  @override
  String get schoolCalendarUpcomingSection => 'Coming up';

  @override
  String get schoolCalendarDraftNotPublished =>
      'Not published yet: teachers, students and parents cannot see it.';

  @override
  String schoolCalendarModifiedLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'modified $count days ago',
      one: 'modified yesterday',
      zero: 'modified today',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarFutureSection => 'Upcoming';

  @override
  String get schoolCalendarArchiveSection => 'Archives';

  @override
  String schoolCalendarPublishedOn(String date) {
    return 'Published on $date';
  }

  @override
  String schoolCalendarDuplicateFor(String year) {
    return 'Duplicate for $year';
  }

  @override
  String get schoolCalendarViewYear => 'Year';

  @override
  String get schoolCalendarViewMonth => 'Month';

  @override
  String get schoolCalendarViewList => 'List';

  @override
  String get schoolCalendarCurrentMonth => 'Current month';

  @override
  String get schoolCalendarPreviousMonth => 'Previous month';

  @override
  String get schoolCalendarNextMonth => 'Next month';

  @override
  String get schoolCalendarSourceAll => 'All';

  @override
  String get schoolCalendarSourceNational => 'National';

  @override
  String get schoolCalendarSourceSchool => 'School';

  @override
  String get schoolCalendarRhythmSemesters => 'Semesters';

  @override
  String get schoolCalendarRhythmTrimesters => 'Terms';

  @override
  String schoolCalendarNature(String nature) {
    String _temp0 = intl.Intl.selectLogic(nature, {
      'PERIOD': 'School period',
      'ASSESSMENT': 'Tests',
      'EXAM': 'Exams',
      'BREAK': 'Holidays',
      'PUBLIC_HOLIDAY': 'Public holiday',
      'other': 'School life',
    });
    return '$_temp0';
  }

  @override
  String schoolCalendarNatureShort(String nature) {
    String _temp0 = intl.Intl.selectLogic(nature, {
      'PERIOD': 'Periods',
      'ASSESSMENT': 'Tests',
      'EXAM': 'Exams',
      'BREAK': 'Holidays',
      'PUBLIC_HOLIDAY': 'Holidays',
      'other': 'School life',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarHelpDesktop =>
      'Click a free day to add an event there, or an element for its details.';

  @override
  String get schoolCalendarHelpTouch =>
      'Tap a day to see what it holds and add an event.';

  @override
  String get schoolCalendarHelpRead => 'Click an element to see its details.';

  @override
  String get schoolCalendarHelpArchived => 'Archived calendar: read only.';

  @override
  String get schoolCalendarHelpTouchWide =>
      'Tap a free day to add an event there, or an element for its details.';

  @override
  String get schoolCalendarHelpReadTouch =>
      'Tap an element to see its details.';

  @override
  String get schoolCalendarMoreActions => 'More actions';

  @override
  String schoolCalendarVerifyNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count elements carried over from last year to check: their dates moved 52 weeks.',
      one:
          '1 element carried over from last year to check: its date moved 52 weeks.',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarReview => 'Review them';

  @override
  String get schoolCalendarShowAll => 'Show all';

  @override
  String get schoolCalendarWholeMonth => 'Whole month';

  @override
  String get schoolCalendarNothingThisMonth => 'Nothing this month.';

  @override
  String get schoolCalendarNothingThisDay =>
      'Nothing that day: regular classes.';

  @override
  String get schoolCalendarAddEvent => 'Add an event';

  @override
  String schoolCalendarAddOn(String date) {
    return 'Add on $date';
  }

  @override
  String get schoolCalendarAdd => 'Add';

  @override
  String get schoolCalendarPublish => 'Publish';

  @override
  String get schoolCalendarPrint => 'Print';

  @override
  String get schoolCalendarDuplicate => 'Duplicate';

  @override
  String get schoolCalendarEmptyFiltered => 'No element matches';

  @override
  String get schoolCalendarEmptyFilteredHint =>
      'Turn natures back on in the legend.';

  @override
  String get schoolCalendarDates => 'Dates';

  @override
  String get schoolCalendarConcerns => 'Concerns';

  @override
  String get schoolCalendarSource => 'Source';

  @override
  String get schoolCalendarAddedBy => 'Added by';

  @override
  String get schoolCalendarNationalFramework => 'National framework';

  @override
  String get schoolCalendarInternal => 'School';

  @override
  String schoolCalendarWhen(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'now': 'In progress',
      'past': 'Ended',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String schoolCalendarDetailInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarFormEyebrow(String year) {
    return 'Calendar $year';
  }

  @override
  String get schoolCalendarFormNoteLabel => 'Note';

  @override
  String get schoolCalendarFormOptional => '(optional)';

  @override
  String schoolCalendarFormTitleHint(String nature) {
    String _temp0 = intl.Intl.selectLogic(nature, {
      'ASSESSMENT': 'P2 tests',
      'EXAM': 'Mock exams',
      'other': 'Parents\' meeting',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarNewEyebrow => 'School calendar';

  @override
  String schoolCalendarPrintEyebrow(String year) {
    return 'Calendar $year · published version';
  }

  @override
  String get schoolCalendarPrintIntro =>
      'One landscape A4 page: the eleven months of the year, the legend of the kinds and the key dates.';

  @override
  String schoolCalendarPublishFramework(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'yes': 'national framework included',
      'other': 'no national framework',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarPublishAudience =>
      'Teachers, students and parents will see this calendar.';

  @override
  String schoolCalendarPublishRelay(
    String current,
    String end,
    String year,
    String start,
  ) {
    return '$current stays in force until $end; $year takes over on $start.';
  }

  @override
  String get schoolCalendarPublishReference =>
      'Its periods, tests and exams become the reference for assessments, report cards and the timetable.';

  @override
  String get schoolCalendarDuplicateShift =>
      'Dates move 52 weeks: a Friday event stays on a Friday. Each carried-over element is marked to check.';

  @override
  String schoolCalendarDuplicateFramework(String state, String year) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'integrated':
          'The $year national framework is not copied: the official version published by ETEELO is included.',
      'awaited':
          'The $year national framework is not published yet. It will be added automatically once published.',
      'other':
          'The $year national framework is not copied: the official version is included once published.',
    });
    return '$_temp0';
  }

  @override
  String schoolCalendarDuplicateDraft(String state, String year) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'inForce': 'The result is a draft: $year stays in force.',
      'other': 'The result is a draft: $year is not changed.',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarToVerify => 'To check';

  @override
  String get schoolCalendarNationalLocked =>
      'National framework element: it applies to every school and cannot be changed here.';

  @override
  String get schoolCalendarCarriedOver =>
      'Carried over from last year and moved 52 weeks. Check the date before publishing.';

  @override
  String get schoolCalendarDelete => 'Delete';

  @override
  String get schoolCalendarEdit => 'Edit';

  @override
  String get schoolCalendarDateVerified => 'Date checked';

  @override
  String get schoolCalendarClose => 'Close';

  @override
  String schoolCalendarDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarScopeSchool => 'Whole school';

  @override
  String schoolCalendarScopeCycle(String name) {
    return 'Cycle · $name';
  }

  @override
  String schoolCalendarScopeLevel(String name) {
    return 'Level · $name';
  }

  @override
  String schoolCalendarScopeRhythm(String rhythm) {
    String _temp0 = intl.Intl.selectLogic(rhythm, {
      'SEMESTER': 'Semester schools',
      'other': 'Term schools',
    });
    return '$_temp0';
  }

  @override
  String schoolCalendarScopeCatalog(String codes) {
    return 'Levels $codes';
  }

  @override
  String schoolCalendarRejected(String reason) {
    return 'Refused: $reason';
  }

  @override
  String schoolCalendarSupersededNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count events were changed on another device: their latest version is kept.',
      one:
          'An event was changed on another device: its latest version is kept.',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarFormAddTitle => 'Add an event';

  @override
  String get schoolCalendarFormEditTitle => 'Edit the event';

  @override
  String get schoolCalendarFormNature => 'Nature';

  @override
  String get schoolCalendarFormTitle => 'Title';

  @override
  String get schoolCalendarFormFrom => 'From';

  @override
  String get schoolCalendarFormTo => 'To (inclusive)';

  @override
  String get schoolCalendarFormNote => 'Note (optional)';

  @override
  String get schoolCalendarFormCancel => 'Cancel';

  @override
  String get schoolCalendarFormSave => 'Save';

  @override
  String get schoolCalendarErrorEndBeforeStart =>
      'The end date is before the start date.';

  @override
  String schoolCalendarErrorOutOfYear(String start, String end) {
    return 'Outside the school year ($start → $end).';
  }

  @override
  String get schoolCalendarErrorTitleTooLong =>
      'The title is longer than 80 characters.';

  @override
  String schoolCalendarWarnOverlap(String title, String dates) {
    return 'Overlaps “$title” ($dates).';
  }

  @override
  String schoolCalendarWarnExam(String title) {
    return 'During “$title”: check the pupils concerned are available.';
  }

  @override
  String get schoolCalendarAbandonTitle => 'Discard your entry?';

  @override
  String get schoolCalendarAbandonBody => 'What you entered will be lost.';

  @override
  String get schoolCalendarAbandonKeep => 'Keep editing';

  @override
  String get schoolCalendarAbandonConfirm => 'Discard';

  @override
  String get schoolCalendarDeleteTitle => 'Delete this event?';

  @override
  String schoolCalendarDeleteBody(String title, String dates, String year) {
    return '“$title” ($dates) leaves the $year calendar. Teachers, pupils and parents will no longer see it.';
  }

  @override
  String schoolCalendarSnackAdded(String dates) {
    return 'Event added · $dates';
  }

  @override
  String get schoolCalendarSnackEdited => 'Event updated';

  @override
  String get schoolCalendarFormReplaceTitle => 'Replace a national element';

  @override
  String get schoolCalendarReplace => 'Replace';

  @override
  String get schoolCalendarReplaceNotice =>
      'This replacement applies to your school only. It keeps the national element\'s kind and scope; change the title, the dates or the note.';

  @override
  String get schoolCalendarReplacesLabel => 'Replaces the national element';

  @override
  String get schoolCalendarNationalReplaceable =>
      'National framework element: it cannot be changed, but your school can replace it in its calendar (for instance to move it).';

  @override
  String get schoolCalendarReplaceAction => 'Replace…';

  @override
  String get schoolCalendarRestoreNational => 'Restore the national date';

  @override
  String schoolCalendarSnackReplaced(String dates) {
    return 'Replacement saved: $dates';
  }

  @override
  String get schoolCalendarRestoreTitle => 'Restore the national element?';

  @override
  String schoolCalendarRestoreBody(String title, String dates) {
    return 'The replacement is removed: “$title” goes back to its national framework dates ($dates).';
  }

  @override
  String schoolCalendarRestoreLinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other replacements',
      one: '1 other replacement',
    );
    return 'The $_temp0 of this period are restored with it, in the same batch.';
  }

  @override
  String get schoolCalendarSnackRestored => 'National element restored';

  @override
  String get schoolCalendarOfficialDocument => 'Ministry document';

  @override
  String get schoolCalendarOfficialDocumentFailed =>
      'The ministry document could not be opened.';

  @override
  String schoolCalendarOfficialDocumentTitle(String year) {
    return 'Official calendar $year';
  }

  @override
  String get schoolCalendarSnackDeleted => 'Event deleted';

  @override
  String get schoolCalendarSnackVerified => 'Date checked';

  @override
  String schoolCalendarSnackCreated(String year) {
    return 'Draft $year created';
  }

  @override
  String schoolCalendarSnackPublished(String year) {
    return 'Calendar $year published';
  }

  @override
  String get schoolCalendarOffline =>
      'Offline. You see the version saved on this device; your additions and changes stay here and will be sent when the network returns. Publishing waits for the network.';

  @override
  String get schoolCalendarEmptyTitle => 'No school calendar';

  @override
  String get schoolCalendarEmptyBody =>
      'Create this year\'s calendar: the national framework published by ETEELO is included automatically, then you add the school\'s events.';

  @override
  String schoolCalendarEmptyCreate(String year) {
    return 'Create the $year calendar';
  }

  @override
  String schoolCalendarPublishedLine(String date) {
    return 'published on $date';
  }

  @override
  String schoolCalendarPublishedBy(String date, String name) {
    return 'published on $date by $name';
  }

  @override
  String schoolCalendarActorRole(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'DIRECTOR': 'Principal',
      'ACADEMIC_ADMIN': 'Academic advisor',
      'SUPER_ADMIN': 'Administrator',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarProgressMarkers => 'marks: start of each period';

  @override
  String schoolCalendarUntil(String date) {
    return 'until $date';
  }

  @override
  String schoolCalendarMoreOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count others',
      one: '+ 1 other',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarItemDays(String nature, int count) {
    return '$nature · $count d';
  }

  @override
  String schoolCalendarDueIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarShow => 'Show';

  @override
  String get schoolCalendarHide => 'Hide';

  @override
  String schoolCalendarModifiedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modified $count days ago',
      one: 'Modified yesterday',
      zero: 'Modified today',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarSchoolItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count school items',
      one: '1 school item',
      zero: 'no school item',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarTip(String year) {
    return 'Tip: duplicate $year to prepare the next year.';
  }

  @override
  String schoolCalendarPercent(int percent) {
    return '$percent%';
  }

  @override
  String get schoolCalendarLoading => 'Loading the school calendar';

  @override
  String get schoolCalendarError401 =>
      'Your session expired for your security. Sign in again to see the school calendar.';

  @override
  String get schoolCalendarError403 =>
      'Your account may not view the school calendar. Ask your school administrator for access.';

  @override
  String schoolCalendarRefusal(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'CALENDAR_NATURE_FORBIDDEN':
          'Your account cannot add this kind of event.',
      'CALENDAR_DATES_INVALID': 'The end date is before the start date.',
      'CALENDAR_OUT_OF_YEAR': 'The date is outside the school year.',
      'CALENDAR_ARCHIVED':
          'This calendar is archived and can no longer change.',
      'CALENDAR_ELEMENT_LOCKED': 'A national framework element cannot change.',
      'CALENDAR_NOT_FOUND': 'This calendar no longer exists.',
      'CALENDAR_SCOPE_INVALID': 'What the event concerns is not recognised.',
      'CALENDAR_EVENT_INVALID': 'The title or note is not valid.',
      'CALENDAR_FRAMEWORK_MISSING':
          'This year\'s national framework is not published yet.',
      'CALENDAR_CHANGED':
          'The calendar changed since you read it: it was reloaded.',
      'CALENDAR_YEAR_TAKEN': 'This year already has a calendar.',
      'CALENDAR_YEAR_NOT_CREATABLE': 'This year cannot be prepared yet.',
      'CALENDAR_REPLACEMENT_INVALID':
          'This replacement does not match the national element: same kind and scope, on an element of this year\'s framework.',
      'CALENDAR_ALREADY_REPLACED':
          'The school already replaces this national element.',
      'CALENDAR_PERIODS_INVALID':
          'The year\'s periods would no longer be complete: a sub-period must stay within its period, with no overlap.',
      'other': 'The server refused this action.',
    });
    return '$_temp0';
  }

  @override
  String get schoolCalendarErrorNetworkTitle => 'Cannot connect';

  @override
  String get schoolCalendarErrorNetwork =>
      'The calendar could not be read again. Check the connection, then try again.';

  @override
  String get schoolCalendarErrorUnauthorizedTitle => 'Session expired';

  @override
  String get schoolCalendarErrorForbiddenTitle => 'Access denied';

  @override
  String get schoolCalendarErrorServerTitle => 'The calendar could not open';

  @override
  String get schoolCalendarErrorServer =>
      'Something went wrong. Try again in a moment.';

  @override
  String schoolCalendarDuplicateEyebrow(String year) {
    return 'From $year';
  }

  @override
  String get schoolCalendarDuplicateEvents => 'School events';

  @override
  String schoolCalendarDuplicateEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elements (meetings, celebrations, internal exams…)',
      one: '1 element (meetings, celebrations, internal exams…)',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarDuplicateWindows => 'Test windows';

  @override
  String schoolCalendarDuplicateWindowsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count windows set by the academic adviser',
      one: '1 window set by the academic adviser',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarNewYear => 'School year';

  @override
  String schoolCalendarNewFrameworkReady(String year) {
    return 'The $year national framework is published: periods, national exams, holidays and public holidays will be included.';
  }

  @override
  String schoolCalendarNewFrameworkAwaited(String year) {
    return 'The $year national framework is not published yet. The calendar starts empty and receives it as soon as it is published.';
  }

  @override
  String get schoolCalendarNewTip =>
      'To carry over the school\'s events, use “Duplicate” on last year\'s calendar instead.';

  @override
  String get schoolCalendarNewCreate => 'Create the draft';

  @override
  String get schoolCalendarNewNoYear => 'No year can be prepared for now.';

  @override
  String schoolCalendarPublishTitle(String year) {
    return 'Publish the $year calendar?';
  }

  @override
  String schoolCalendarPublishSummary(int total, int school) {
    return '$total elements · $school school';
  }

  @override
  String schoolCalendarPublishNoFramework(String year) {
    return 'The $year national framework is not published yet: publishing waits for it.';
  }

  @override
  String get schoolCalendarPublishOffline =>
      'Offline: publishing waits for the network.';

  @override
  String get schoolCalendarPublishPending =>
      'Changes are waiting to be sent: publishing waits until they are gone.';

  @override
  String schoolCalendarPublishToVerify(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elements still to check. They will be published as is.',
      one: '1 element still to check. It will be published as is.',
    );
    return '$_temp0';
  }

  @override
  String get accueilModuleAgendaDescription =>
      'The year\'s calendar: periods, exams, holidays and school events.';

  @override
  String get schoolCalendarPrintTitle => 'Print the calendar';

  @override
  String schoolCalendarPdfTitle(String year) {
    return 'School calendar — School year $year';
  }

  @override
  String schoolCalendarPdfPublished(String date) {
    return 'Published version of $date';
  }

  @override
  String get schoolCalendarPdfKeyDates => 'Key dates';

  @override
  String get schoolCalendarPdfNationalNote =>
      'National framework public holidays and breaks apply to every school.';

  @override
  String schoolCalendarPdfPrinted(String date) {
    return 'Printed on $date';
  }

  @override
  String get schoolCalendarPrintFailed => 'The print could not be prepared.';

  @override
  String schoolCalendarWeeksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarNationalCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'national',
      one: 'national',
    );
    return '$_temp0';
  }

  @override
  String schoolCalendarInternalCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'internal',
      one: 'internal',
    );
    return '$_temp0';
  }

  @override
  String get schoolCalendarKeyNational => 'national';

  @override
  String get schoolCalendarKeyInternal => 'internal';

  @override
  String get schoolCalendarKeyNationalSolid => 'national (solid)';

  @override
  String get schoolCalendarKeyInternalDashed => 'internal (dashed)';

  @override
  String get schoolCalendarToday => 'Today';

  @override
  String get schoolCalendarDuplicateNextYear => 'Duplicate for next year';

  @override
  String calendarWeekdayName(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Monday',
      '2': 'Tuesday',
      '3': 'Wednesday',
      '4': 'Thursday',
      '5': 'Friday',
      '6': 'Saturday',
      'other': 'Sunday',
    });
    return '$_temp0';
  }

  @override
  String calendarWeekdayTwo(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Mo',
      '2': 'Tu',
      '3': 'We',
      '4': 'Th',
      '5': 'Fr',
      '6': 'Sa',
      'other': 'Su',
    });
    return '$_temp0';
  }

  @override
  String get subMenuClassTimetable => 'Timetable';

  @override
  String get classTimetableEyebrow => 'Calendar & Timetables · Timetable';

  @override
  String get classTimetableTitle => 'Timetables by class';

  @override
  String get classTimetableCycle => 'Cycle';

  @override
  String get classTimetableLevel => 'Level';

  @override
  String get classTimetableClass => 'Class';

  @override
  String get classTimetablePickHint => 'Pick a class to see its timetable.';

  @override
  String get classTimetablePublished => 'Published';

  @override
  String get classTimetableDraft => 'Draft';

  @override
  String classTimetablePublishedOn(String date, String name) {
    return 'Published on $date by $name';
  }

  @override
  String get classTimetableNeverPublished => 'Never published';

  @override
  String get classTimetableDraftOpen =>
      'The published version stays in force until the draft is published.';

  @override
  String get classTimetableKpiHours => 'Hours placed';

  @override
  String get classTimetableKpiSessions => 'Sessions / week';

  @override
  String get classTimetableKpiTeachers => 'Teachers';

  @override
  String classTimetableKpiRemaining(int count) {
    return '$count h left to place';
  }

  @override
  String get classTimetableKpiComplete => 'full volume';

  @override
  String classTimetableTextCounts(int sessions, int teachers) {
    return '$sessions sessions / week · $teachers teachers';
  }

  @override
  String get classTimetableWeek => 'Week';

  @override
  String get classTimetableDay => 'Day';

  @override
  String get classTimetableDistribution => 'Weekly distribution';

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
    return 'No timetable yet for $name';
  }

  @override
  String get classTimetableEmptyBody => 'It has not been published yet.';

  @override
  String get classTimetableNoProgrammeTitle => 'No course in the programme';

  @override
  String classTimetableNoProgrammeBody(String name) {
    return 'Add courses to $name before building its timetable.';
  }

  @override
  String get classTimetableNoClassTitle => 'No open class';

  @override
  String get classTimetableNoClassBody =>
      'No class is open for the current year.';

  @override
  String get classTimetableLoading => 'Loading timetables';

  @override
  String get classTimetableEdit => 'Edit';

  @override
  String get classTimetableCreate => 'Create the timetable';

  @override
  String get classTimetableAbandon => 'Discard';

  @override
  String get classTimetablePublish => 'Publish';

  @override
  String get classTimetableHelpDraft =>
      'Tap a slot in the grid to place a course.';

  @override
  String get classTimetableReserveTitle => 'Courses to place';

  @override
  String classTimetableReserveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses to place',
      one: '1 course to place',
      zero: 'All courses placed',
    );
    return '$_temp0';
  }

  @override
  String classTimetableRemaining(int count) {
    return '$count h left';
  }

  @override
  String get classTimetableComplete => 'complete';

  @override
  String classTimetableOver(int count) {
    return '+$count h';
  }

  @override
  String classTimetableSlotTitle(String start, String end) {
    return 'Slot $start – $end';
  }

  @override
  String get classTimetableSlotHelp =>
      'Pick the course to place; courses with a teacher conflict are blocked.';

  @override
  String get classTimetableSlotFree => 'Free the slot';

  @override
  String get classTimetableConflict => 'Conflict';

  @override
  String classTimetableBusyIn(String name, String classroom) {
    return '$name already teaches $classroom';
  }

  @override
  String classTimetableConflictWith(String classroom) {
    return 'Conflict with $classroom';
  }

  @override
  String get classTimetableConflictsKpi => 'Conflicts';

  @override
  String get classTimetablePartial =>
      'Conflict checks unavailable: editing resumes once the other classes are loaded.';

  @override
  String get classTimetableOfflineDraft =>
      'Offline. Your changes stay on this device and will be sent when the network returns. Conflicts are checked against the timetables known to this device; publishing waits for the network.';

  @override
  String get classTimetablePublishTitle => 'Publish the timetable';

  @override
  String classTimetablePublishSessions(int count) {
    return '$count sessions per week';
  }

  @override
  String classTimetablePublishTeachers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count teachers will see this new timetable in Courses ▸ Timetable and My journal',
      one:
          '1 teacher will see this new timetable in Courses ▸ Timetable and My journal',
    );
    return '$_temp0';
  }

  @override
  String get classTimetableNoConflict => 'No teacher conflict';

  @override
  String classTimetableConflictsBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teacher conflicts to resolve before publishing',
      one: '1 teacher conflict to resolve before publishing',
    );
    return '$_temp0';
  }

  @override
  String get classTimetablePublishPending =>
      'Changes are waiting to be sent: publishing waits until they are gone.';

  @override
  String get classTimetablePublishOffline =>
      'Offline: publishing waits for the network.';

  @override
  String get classTimetablePublishConsequence =>
      'The teachers concerned see their timetable and journal updated at once. The previous version is replaced.';

  @override
  String get classTimetableAbandonTitle => 'Discard the draft?';

  @override
  String classTimetableAbandonBody(String name) {
    return 'The changes to $name will be lost. The published version stays in force.';
  }

  @override
  String classTimetableAbandonBodyNew(String name) {
    return 'The timetable of $name will be deleted.';
  }

  @override
  String get classTimetableCancel => 'Cancel';

  @override
  String get classTimetableSnackPublished =>
      'Timetable published · visible to teachers';

  @override
  String get classTimetableSnackAbandoned => 'Draft discarded';

  @override
  String get classTimetableSaveFailed => 'Could not save — Retry';

  @override
  String classTimetableRefusal(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'TIMETABLE_DRAFT_UNKNOWN':
          'The server does not know this draft yet: its changes will follow it.',
      'TIMETABLE_GESTURE_INVALID': 'A change was incomplete and was not saved.',
      'TIMETABLE_CONFLICT':
          'Another timetable now takes one of your teachers: resolve the flagged conflicts before publishing.',
      'TIMETABLE_EMPTY': 'Place at least one session before publishing.',
      'TIMETABLE_OUT_OF_PROGRAMME':
          'A session holds a course removed from the programme: free it before publishing.',
      'TIMETABLE_DRAFT_CHANGED':
          'The draft was changed from another device: it was reloaded.',
      'TIMETABLE_DRAFT_ENDED':
          'This draft was published or discarded meanwhile.',
      'TIMETABLE_VERSION_CHANGED':
          'The timetable was republished meanwhile: try again to print the new version.',
      'TIMETABLE_NOT_PUBLISHED':
          'This class has no published timetable to print yet.',
      'other': 'The server refused this action.',
    });
    return '$_temp0';
  }

  @override
  String get syncAggregateTimetableDraft => 'Timetable drafts';

  @override
  String get classTimetableCopy => 'Copy…';

  @override
  String get classTimetableCopyFrom => 'Copy from another class';

  @override
  String classTimetableCopyEyebrow(String name) {
    return 'To $name';
  }

  @override
  String get classTimetableCopyTitle => 'Copy a timetable';

  @override
  String classTimetableCopySource(int sessions, String status) {
    return '$sessions sessions · $status';
  }

  @override
  String classTimetableCopyTaken(int count) {
    return '$count sessions taken';
  }

  @override
  String classTimetableCopyConflicts(int count) {
    return '$count teacher conflicts';
  }

  @override
  String classTimetableCopyNoEquivalent(int count) {
    return '$count without an equivalent course';
  }

  @override
  String get classTimetableCopyNotice =>
      'The result is a draft: nothing is published until you publish.';

  @override
  String get classTimetableCopySubmit => 'Copy as draft';

  @override
  String get classTimetableCopyNone =>
      'No other class has a timetable to copy.';

  @override
  String get classTimetableCopyReplaceTitle => 'Replace the draft?';

  @override
  String classTimetableCopyReplaceBody(String name, int count) {
    return 'The draft of $name ($count sessions) will be replaced by the copy.';
  }

  @override
  String get classTimetableCopyReplace => 'Replace';

  @override
  String classTimetableSnackCopied(int count) {
    return 'Copied as draft · $count sessions';
  }

  @override
  String classTimetableEndedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count changes made offline were not kept: the draft was published or discarded meanwhile.',
      one:
          '1 change made offline was not kept: the draft was published or discarded meanwhile.',
    );
    return '$_temp0';
  }

  @override
  String get classTimetableEndedResume => 'Resume in a new draft';

  @override
  String get classTimetableEndedDiscard => 'Ignore';

  @override
  String classTimetableSuperseded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count slots were changed from another device: the latest version is kept.',
      one:
          'A slot was changed from another device: the latest version is kept.',
    );
    return '$_temp0';
  }

  @override
  String classTimetableWeekOf(String start, String end) {
    return 'Week of $start to $end';
  }

  @override
  String get classTimetableThisWeek => 'This week';

  @override
  String get classTimetableBackToThisWeek => 'Back to this week';

  @override
  String get classTimetablePreviousWeek => 'Previous week';

  @override
  String get classTimetableNextWeek => 'Next week';

  @override
  String classTimetablePeriodKind(String nature) {
    String _temp0 = intl.Intl.selectLogic(nature, {
      'PUBLIC_HOLIDAY': 'Public holiday',
      'BREAK': 'Holidays',
      'other': 'Exams',
    });
    return '$_temp0';
  }

  @override
  String classTimetablePeriodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days this week',
      one: '1 day this week',
    );
    return '$_temp0';
  }

  @override
  String get classTimetableWholeWeek => 'The whole week';

  @override
  String get classTimetableNoClasses => 'no classes';

  @override
  String get classTimetableOutOfYear => 'Outside the school year';

  @override
  String classTimetableNextStart(String date) {
    return 'school starts on $date';
  }

  @override
  String get classTimetableNoClassToday => 'No classes today';

  @override
  String classTimetablePublishRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count slots were refused by the server: set them again or clear them.',
      one: '1 slot was refused by the server: set it again or clear it.',
    );
    return '$_temp0';
  }

  @override
  String calendarMonthMoreCompact(int count) {
    return '+$count';
  }

  @override
  String get classTimetableErrorNetworkTitle => 'Cannot connect';

  @override
  String get classTimetableErrorNetwork =>
      'The timetable could not be reloaded. Check the connection, then try again.';

  @override
  String get classTimetableErrorUnauthorizedTitle => 'Session expired';

  @override
  String get classTimetableError401 =>
      'Your session expired for your security. Sign in again to view the timetable.';

  @override
  String get classTimetableErrorForbiddenTitle => 'Access denied';

  @override
  String get classTimetableError403 =>
      'Your account is not allowed to view the timetable. Ask your school administrator for access.';

  @override
  String get classTimetableErrorServerTitle => 'The timetable could not open';

  @override
  String get classTimetableErrorServer =>
      'Something went wrong. Try again in a moment.';

  @override
  String get classTimetableNow => 'Now';

  @override
  String classTimetableNowAt(String time) {
    return 'Now · $time';
  }

  @override
  String classTimetableNext(String course, String time) {
    return 'Next: $course at $time';
  }

  @override
  String get classTimetableNoClassNow => 'No class right now';

  @override
  String get classTimetableNoMoreToday => 'No more classes today';

  @override
  String get classTimetableDrop => 'Drop';

  @override
  String get classTimetableOutOfProgramme => 'Not in the programme';

  @override
  String get classTimetableRejectedCell => 'Refused by the server';

  @override
  String classTimetablePublishOutOfProgramme(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions not in the programme to clear before publishing.',
      one: '1 session not in the programme to clear before publishing.',
    );
    return '$_temp0';
  }

  @override
  String get classTimetableKpiConflictsOpen => 'to resolve before publishing';

  @override
  String get classTimetableKpiConflictsNone => 'no teacher booked twice';

  @override
  String get classTimetableHelpDrag =>
      'Drag a course from the reserve, or tap a slot to choose it.';

  @override
  String get classTimetableReserveDragHint =>
      'Drag to the grid · drop here to remove';

  @override
  String get classTimetableReserveDropToRemove =>
      'Drop to remove from the grid';

  @override
  String get classTimetableReserveShow => 'Show';

  @override
  String get classTimetableReserveHide => 'Hide';

  @override
  String classTimetableDropConflict(String name, String classroom) {
    return '$name already teaches $classroom at this slot';
  }

  @override
  String get classTimetableHoverHint =>
      'Hover over a course to find it in the grid';

  @override
  String get classTimetableTapHint => 'Tap a course to find it in the grid';

  @override
  String get classTimetableAllDomains => 'All domains';

  @override
  String get classTimetableNoDomain => 'No domain';

  @override
  String get classTimetableSessionTeacher => 'Teacher';

  @override
  String get classTimetableSessionRoom => 'Room';

  @override
  String get classTimetableSessionVolume => 'Weekly hours';

  @override
  String get classTimetableSessionClass => 'Class';

  @override
  String get classTimetableSessionWeek => 'All sessions of the week';

  @override
  String get classTimetableSessionClose => 'Close';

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
    return 'No classes · $kind · $period. A make-up session can still be recorded.';
  }

  @override
  String get classTimetablePrint => 'Print';

  @override
  String get classTimetablePrintOffline =>
      'Printing needs a connection: the document is composed by the server.';

  @override
  String classTimetablePrintTitle(String name) {
    return 'Timetable · $name';
  }

  @override
  String get classTimetablePrintFailed =>
      'The document could not be fetched. Try again in a moment.';

  @override
  String recouvrementControlEyebrow(String year) {
    return 'Collections · $year';
  }

  @override
  String get recouvrementControlTitle => 'Who has paid, who hasn’t?';

  @override
  String get recouvrementControlSubtitle =>
      'Fee by fee, class by class: settled, partial or nothing paid — with call list, reminder and student record.';

  @override
  String get recouvrementClassLabel => 'Class';

  @override
  String get recouvrementClassPlaceholder => 'Choose a class';

  @override
  String get recouvrementUnassigned => 'Not assigned';

  @override
  String get recouvrementFeesQuestion => 'Which fees to analyse?';

  @override
  String get recouvrementFeesForWhich => 'For which fees?';

  @override
  String get recouvrementFeesOneOrMore => '· one or more';

  @override
  String get recouvrementFeesEdit => 'Change';

  @override
  String recouvrementFeesMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count others',
      one: '+$count other',
      zero: 'No other',
    );
    return '$_temp0';
  }

  @override
  String get recouvrementFeesMixedNotice =>
      'Francs and dollars ticked together: each currency reads on its own, never added up or converted. Comparing with an amount is then not offered.';

  @override
  String recouvrementFeesCheckedFooter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fees ticked',
      one: '$count fee ticked',
      zero: 'No fee ticked',
    );
    return '$_temp0 · at least one stays ticked.';
  }

  @override
  String get recouvrementFeesAllOfThese => 'All of these';

  @override
  String get recouvrementFeesGroupUsd => 'Fees in dollars';

  @override
  String get recouvrementFeesGroupCdf => 'Fees in francs';

  @override
  String recouvrementFeesGroupOther(String currency) {
    return 'Fees in $currency';
  }

  @override
  String get recouvrementAtLeastMixed =>
      'Unavailable: francs and dollars ticked together';

  @override
  String get recouvrementClose => 'Close';

  @override
  String get recoveryDashboardTitle => 'How much is left to collect?';

  @override
  String recoveryDashboardSubtitle(String date) {
    return 'Position at $date · each fee in its own currency, francs and dollars never added together.';
  }

  @override
  String get recoveryDashboardSubtitleNoDate =>
      'Each fee in its own currency, francs and dollars never added together.';

  @override
  String recoveryOfflineBanner(String date, String time) {
    return 'Offline · figures from $date at $time. Exports need the network.';
  }

  @override
  String get recoveryExportsAwaitNetwork => 'Exports need the network.';

  @override
  String get recoveryEmptyTitle => 'No fee configured for this year';

  @override
  String get recoveryEmptyDescription =>
      'The collection dashboard is computed from the year\'s fees and enrolled students. Configure the fees, then enrol at least one student.';

  @override
  String get recoveryEmptyAction => 'Open the configuration';

  @override
  String recoveryScopeCycle(String cycle) {
    return '$cycle cycle';
  }

  @override
  String recoveryPerimeterFooter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '$count student',
      zero: 'No student',
    );
    return '$_temp0 · every figure on this page is about these fees';
  }

  @override
  String get recoveryExportReference => 'Collection';

  @override
  String recoveryExportReferenceNumber(String number) {
    return 'Collection · $number';
  }

  @override
  String recoveryStudentSheetUnavailable(String name) {
    return '$name\'s record is not on this device yet: synchronise, then try again.';
  }

  @override
  String get recoveryErrorNetworkTitle => 'Cannot connect';

  @override
  String get recoveryErrorNetwork =>
      'The collection dashboard is computed on the server. Check the connection, then try again.';

  @override
  String get recoveryErrorUnauthorizedTitle => 'Session expired';

  @override
  String get recoveryErrorUnauthorized =>
      'Your session has expired. Sign in again to view collection.';

  @override
  String get recoveryErrorForbiddenTitle => 'Access denied';

  @override
  String get recoveryErrorForbidden =>
      'Your account is not allowed to view collection. Ask your school\'s administrator for access.';

  @override
  String get recoveryErrorForbiddenList =>
      'Your account can read the figures, but not the named list of students. Ask your school\'s administrator for access.';

  @override
  String get recoveryErrorServerTitle => 'Server error';

  @override
  String get recoveryErrorServer =>
      'The collection figures could not be computed. Try again in a moment; if the problem persists, contact support.';

  @override
  String recoveryErrorIncident(String code) {
    return 'Incident code: $code';
  }

  @override
  String get recoveryClassesTitle => 'Leading classes and classes to chase';

  @override
  String get recoveryClassesSubtitle =>
      'One fee at a time · tap a class to see its students';

  @override
  String get recoveryClassesFeeField => 'Ranked fee';

  @override
  String recoveryClassesFeeOption(String label, String symbol) {
    return '$label ($symbol)';
  }

  @override
  String get recoveryClassesTop => 'Leading';

  @override
  String get recoveryClassesBottom => 'Chase first';

  @override
  String recoveryClassesCounts(int settled, int billed, int noPayment) {
    return '$settled/$billed settled · $noPayment without payment';
  }

  @override
  String recoveryClassesRate(int percent) {
    return '$percent%';
  }

  @override
  String get recoveryClassesRateNone => '—';

  @override
  String recoveryClassesOutstanding(String amount) {
    return '$amount left';
  }

  @override
  String get recoveryClassesSingle => 'Only one class in the scope.';

  @override
  String get recoveryClassesNone => 'No class in the scope.';

  @override
  String get recoveryClassesUnassignedHeading => 'Unassigned · not ranked';

  @override
  String recoveryClassesView(String name) {
    return 'View class $name';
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
      other: '$count students',
      one: '$count student',
      zero: 'No students',
    );
    return '$_temp0 · as of $date';
  }

  @override
  String get recoveryClassSheetRate => 'Collection rate';

  @override
  String recoveryClassSheetDueOf(String amount) {
    return 'of $amount expected';
  }

  @override
  String get recoveryClassSheetOutstanding => 'Outstanding';

  @override
  String get recoveryClassSheetAll => 'All';

  @override
  String get recoveryClassSheetNoPayment => 'Nothing paid';

  @override
  String get recoveryClassSheetPartial => 'Partial';

  @override
  String get recoveryClassSheetSettled => 'Settled';

  @override
  String get recoveryClassSheetFilterLabel => 'Filter students';

  @override
  String recoveryClassSheetFilterA11y(String label, int count) {
    return '$label, $count students';
  }

  @override
  String get recoveryClassSheetEmpty => 'No student in this filter.';

  @override
  String get recoveryClassSheetLoading => 'Loading the class\'s students';

  @override
  String get recoveryClassSheetOpenControl => 'Open in fee control';

  @override
  String recoveryClassSheetPaidOf(String paid, String due) {
    return 'paid $paid / $due';
  }

  @override
  String recoveryClassSheetViewStudent(String name) {
    return 'View $name\'s record';
  }

  @override
  String get recoveryStudentsTitle => 'Where does each student stand?';

  @override
  String get recoveryStudentsSubtitle =>
      'Choose the rule, then the tab: the list and the exports follow.';

  @override
  String recoveryStudentsFeesPill(String fees) {
    return 'On $fees';
  }

  @override
  String get recoveryStudentsRuleHeading =>
      'A student is in good standing who…';

  @override
  String get recoveryStudentsRuleHint =>
      'one choice · also applies to the exports and the simulation';

  @override
  String get recoveryStudentsRuleSomePayment => 'has paid something';

  @override
  String get recoveryStudentsRuleFullySettled => 'has settled everything';

  @override
  String get recoveryStudentsRuleAtLeast => 'has paid at least';

  @override
  String get recoveryStudentsRuleExigibleSettled => 'has paid everything due';

  @override
  String get recoveryStudentsRuleAmountLabel => 'Minimum amount';

  @override
  String recoveryStudentsRuleInOrderCount(int count) {
    return '$count in good standing';
  }

  @override
  String get recoveryStudentsRuleEnterAmount => 'enter an amount';

  @override
  String get recoveryStudentsRuleContrarySomePayment =>
      'So not in good standing: has paid nothing at all.';

  @override
  String get recoveryStudentsRuleContraryFullySettled =>
      'So not in good standing: has paid nothing or only part.';

  @override
  String get recoveryStudentsRuleContraryExigibleSettled =>
      'So not in order: an instalment already due is still unpaid.';

  @override
  String recoveryStudentsRuleContraryAtLeast(String amount) {
    return 'So not in good standing: has paid less than the amount entered ($amount).';
  }

  @override
  String get recoveryStudentsRuleContraryAtLeastEmpty =>
      'So not in good standing: has paid less than the amount entered.';

  @override
  String get recoveryStudentsTabToChase => 'To chase';

  @override
  String recoveryStudentsTabToChaseSub(String amount) {
    return 'outstanding $amount';
  }

  @override
  String get recoveryStudentsTabInOrder => 'In good standing';

  @override
  String recoveryStudentsTabInOrderSub(int percent) {
    return '$percent% of the headcount';
  }

  @override
  String get recoveryStudentsTabAll => 'All';

  @override
  String get recoveryStudentsTabAllSub => 'green + red';

  @override
  String get recoveryStudentsVerbOkSomePayment => 'have paid something';

  @override
  String get recoveryStudentsVerbKoSomePayment => 'have paid nothing';

  @override
  String get recoveryStudentsVerbOkFullySettled => 'have settled everything';

  @override
  String get recoveryStudentsVerbKoFullySettled =>
      'have not settled everything';

  @override
  String get recoveryStudentsVerbOkExigibleSettled =>
      'have paid everything due';

  @override
  String get recoveryStudentsVerbKoExigibleSettled =>
      'still owe an instalment due';

  @override
  String recoveryStudentsVerbOkAtLeast(String amount) {
    return 'have paid at least $amount';
  }

  @override
  String recoveryStudentsVerbKoAtLeast(String amount) {
    return 'have paid less than $amount';
  }

  @override
  String recoveryStudentsHelpToChase(String verb) {
    return 'These students $verb: to chase.';
  }

  @override
  String get recoveryStudentsTabPromised => 'Promised';

  @override
  String get recoveryStudentsTabPromisedSub => 'promise in force';

  @override
  String recoveryStudentsHelpPromised(String verb) {
    return 'These students $verb, but promised to pay: sending home waits for the promised date.';
  }

  @override
  String get recoveryStudentsEmptyPromised => 'No payment promise in force.';

  @override
  String get recoveryStudentsMarkedFilter => 'Marked to send home only';

  @override
  String get recoveryStudentsMarked => 'To send home';

  @override
  String get recoveryStudentsRemind => 'Remind these families';

  @override
  String recoveryStudentsReminded(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders',
      one: '1 reminder',
    );
    return 'Reminded on $date · $_temp0';
  }

  @override
  String recoveryStudentsMarkedOn(String date) {
    return 'To send home · marked on $date';
  }

  @override
  String recoveryStudentsMarkedOnBy(String date, String name) {
    return 'To send home · marked on $date by $name';
  }

  @override
  String get recoveryStudentsPromiseKept => 'Promise kept';

  @override
  String get recoveryEvolutionTitle => 'Recovery rate over time';

  @override
  String get recoveryEvolutionByWeek =>
      'week by week, since the start of the year';

  @override
  String get recoveryEvolutionByMonth =>
      'month by month, since the start of the year';

  @override
  String get recoveryEvolutionEmpty =>
      'Nothing issued on these fees since the start of the year.';

  @override
  String recoveryEvolutionCurrent(
    String currency,
    int rate,
    String paid,
    String due,
  ) {
    return '$currency · $rate% recovered · $paid of $due';
  }

  @override
  String recoveryEvolutionTooltip(
    String date,
    int rate,
    String paid,
    String due,
  ) {
    return 'On $date: $rate%\n$paid of $due';
  }

  @override
  String recoveryEvolutionNothingDue(String date) {
    return 'On $date: nothing issued';
  }

  @override
  String recoveryEvolutionA11y(String currency) {
    return 'Recovery rate curve in $currency';
  }

  @override
  String get recoveryPriorArrearsTitle => 'Arrears from earlier years';

  @override
  String get recoveryPriorArrearsSubtitle =>
      'kept apart: outside this year\'s rate, rule and counts';

  @override
  String recoveryPriorArrearsStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get recoveryClassOrderLabel => 'Class order';

  @override
  String get recoveryClassOrderRate => 'By rate';

  @override
  String get recoveryClassOrderOutstanding => 'By amount owed';

  @override
  String get recoveryYearLabel => 'Year';

  @override
  String recoveryYearCurrent(String name) {
    return '$name (current)';
  }

  @override
  String recoveryPastYearNote(String name) {
    return 'Year $name, closed: everything in it is due. Whole school only, without student sheets or reminders.';
  }

  @override
  String recoveryStudentsHelpInOrder(String verb) {
    return 'These students $verb: nothing to claim.';
  }

  @override
  String get recoveryStudentsHelpAllGreen => 'Green';

  @override
  String get recoveryStudentsHelpAllRed => 'Red';

  @override
  String recoveryStudentsHelpAll(String okVerb, String koVerb) {
    return 'Green: $okVerb · Red: $koVerb.';
  }

  @override
  String recoveryStudentsListCount(int count) {
    return '· $count';
  }

  @override
  String get recoveryStudentsSearch => 'Name, registration number or parent';

  @override
  String get recoveryStudentsColStudent => 'Student';

  @override
  String get recoveryStudentsColClass => 'Class';

  @override
  String get recoveryStudentsColPaid => 'Paid';

  @override
  String get recoveryStudentsColOutstanding => 'Outstanding';

  @override
  String get recoveryStudentsColSituation => 'Status';

  @override
  String get recoveryStudentsColStudentClass => 'Student · class';

  @override
  String get recoveryStudentsColOutstandingPaid => 'Outstanding · paid';

  @override
  String get recoveryStudentsSituationNone => 'Nothing paid';

  @override
  String get recoveryStudentsSituationPartial => 'Partial';

  @override
  String get recoveryStudentsSituationSettled => 'Settled';

  @override
  String get recoveryStudentsInOrder => 'In good standing';

  @override
  String get recoveryStudentsToChase => 'To chase';

  @override
  String recoveryStudentsViewSheet(String name) {
    return 'View $name\'s record';
  }

  @override
  String recoveryStudentsPaidUnder(String amount) {
    return 'paid $amount';
  }

  @override
  String recoveryStudentsExigibleUnder(String amount) {
    return 'of which $amount due';
  }

  @override
  String get recoveryStudentsCardPaid => 'Paid';

  @override
  String get recoveryStudentsCardOutstanding => 'Outstanding';

  @override
  String get recoveryStudentsCardExigible => 'Due';

  @override
  String recoveryStudentsRange(int from, int to, int total) {
    return '$from–$to of $total students';
  }

  @override
  String get recoveryStudentsEmptyToChase =>
      'Every student is in good standing under this rule.';

  @override
  String get recoveryStudentsEmptyInOrder =>
      'No student is in good standing under this rule.';

  @override
  String get recoveryStudentsEmptyAll => 'No students.';

  @override
  String recoveryStudentsEmptySearch(String search) {
    return 'No student matches “$search”.';
  }

  @override
  String get recoveryStudentsLoading => 'Loading students…';

  @override
  String recoveryStudentsExportLead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export these $count students',
      one: 'Export this student',
      zero: 'No student to export',
    );
    return '$_temp0';
  }

  @override
  String get recoveryStudentsExportRest =>
      ' — one section per class, green in good standing, red to chase';

  @override
  String get recoveryStudentsExportEmpty => 'No student to export in this tab.';

  @override
  String get recoveryStudentsExportAwaitList =>
      'Exports wait for the list to load.';

  @override
  String get recoveryFiguresA11yLabel => 'Recovery key figures';

  @override
  String get recoveryFiguresExpected => 'Expected';

  @override
  String recoveryFiguresExpectedSubline(String currency) {
    String _temp0 = intl.Intl.selectLogic(currency, {
      'USD': 'dollars',
      'CDF': 'francs',
      'other': '$currency',
    });
    return 'Fees due in $_temp0';
  }

  @override
  String get recoveryFiguresExpectedMixedSubline =>
      'Francs and dollars, never added together';

  @override
  String get recoveryFiguresCollected => 'Collected to date';

  @override
  String recoveryFiguresSettledSubline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students have fully paid',
      one: '$count student has fully paid',
      zero: 'No student has fully paid',
    );
    return '$_temp0';
  }

  @override
  String get recoveryFiguresRemaining => 'Still to collect';

  @override
  String recoveryFiguresRemainingSubline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From $count students not fully paid',
      one: 'From $count student not fully paid',
      zero: 'Every student has fully paid',
    );
    return '$_temp0';
  }

  @override
  String recoveryFiguresExigibleNote(String date, String amounts) {
    return 'Already due on $date: $amounts';
  }

  @override
  String recoveryFiguresRateRing(int rate) {
    return '$rate%';
  }

  @override
  String recoveryFiguresRateRingA11y(int rate) {
    return '$rate% of the expected amount collected';
  }

  @override
  String recoveryFiguresSituationTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Status of the $count students',
      one: 'Status of the student',
      zero: 'No students',
    );
    return '$_temp0';
  }

  @override
  String get recoveryFiguresSituationNoPayment => 'Paid nothing';

  @override
  String get recoveryFiguresSituationPartial => 'Partly paid';

  @override
  String get recoveryFiguresSituationSettled => 'Fully paid';

  @override
  String get recoveryFiguresSituationRowHint =>
      'See these students in fee control';

  @override
  String recoveryFiguresSituationRowA11y(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '$count student',
      zero: 'no students',
    );
    return '$label: $_temp0';
  }

  @override
  String recoveryFiguresSituationBarA11y(int none, int partial, int settled) {
    return 'Paid nothing: $none · partly paid: $partial · fully paid: $settled';
  }

  @override
  String get recoveryRatesTitle => 'Recovery rate by fee';

  @override
  String get recoveryRatesSubtitleOne =>
      'A single fee selected · each currency reads on its own';

  @override
  String recoveryRatesSubtitleMany(int count) {
    return '$count fees selected · each currency reads on its own';
  }

  @override
  String recoveryRatesSubtitleAll(int count) {
    return 'All $count fees · each currency reads on its own';
  }

  @override
  String recoveryRatesCurrencyChip(String currency) {
    String _temp0 = intl.Intl.selectLogic(currency, {
      'USD': 'dollars',
      'CDF': 'francs',
      'other': '$currency',
    });
    return 'Fees in $_temp0';
  }

  @override
  String recoveryRatesGroupSummary(
    String collected,
    String expected,
    int rate,
  ) {
    return '$collected of $expected · $rate% recovered';
  }

  @override
  String recoveryRatesGroupSummaryNoDue(String collected, String expected) {
    return '$collected of $expected · —';
  }

  @override
  String recoveryRatesRowRateOf(int rate, String expected) {
    return '$rate% of $expected';
  }

  @override
  String recoveryRatesRowRemaining(String amount) {
    return '$amount left';
  }

  @override
  String recoveryRatesRowA11y(
    String label,
    String collected,
    String expected,
    int rate,
    String remaining,
  ) {
    return '$label: $collected collected of $expected, $rate%, $remaining left';
  }

  @override
  String recoveryRatesRowNotBilledA11y(String label) {
    return '$label: billed to no student';
  }

  @override
  String get recoverySimulationTitle =>
      'Simulation: if students not in good standing were sent home';

  @override
  String get recoverySimulationSubtitle =>
      'Current headcount → remaining headcount, class by class. Nothing is applied: this is a trade-off calculation.';

  @override
  String get recoverySimulationCriterionHeading =>
      'Criterion (the same as above)';

  @override
  String get recoverySimulationChange => 'Change';

  @override
  String get recoverySimulationChangeA11y =>
      'Change the “in good standing” rule, higher up the page';

  @override
  String get recoverySimulationCriterionNoPayment => 'Have paid nothing';

  @override
  String get recoverySimulationCriterionNotSettled =>
      'Have not settled everything';

  @override
  String get recoverySimulationCriterionExigibleUnpaid =>
      'Still owe an instalment due';

  @override
  String recoverySimulationCriterionBelow(String amount) {
    return 'Have paid less than $amount';
  }

  @override
  String get recoverySimulationTargetedNoPayment =>
      'No payment on the selected fees';

  @override
  String get recoverySimulationTargetedNotSettled =>
      'Nothing paid or partly paid';

  @override
  String get recoverySimulationTargetedExigibleUnpaid =>
      'An instalment already due is still unpaid';

  @override
  String get recoverySimulationTargetedBelow => 'Below a minimum amount';

  @override
  String recoverySimulationUnmanageableSlider(String percent) {
    return 'Critical headcount below $percent of the class';
  }

  @override
  String recoverySimulationPercent(int percent) {
    return '$percent%';
  }

  @override
  String get recoverySimulationHeadcount => 'Headcount today';

  @override
  String get recoverySimulationHeadcountSub => 'enrolled students';

  @override
  String get recoverySimulationTargeted => 'Students targeted';

  @override
  String get recoverySimulationRemaining => 'Remaining headcount';

  @override
  String recoverySimulationRemainingSub(int percent) {
    return '$percent% of the headcount kept';
  }

  @override
  String get recoverySimulationUnmanageable => 'Classes at critical headcount';

  @override
  String get recoverySimulationUnmanageableNone => 'none below the threshold';

  @override
  String recoverySimulationUnmanageableTwo(String first, String second) {
    return '$first, $second';
  }

  @override
  String recoverySimulationUnmanageableMore(String names) {
    return '$names…';
  }

  @override
  String get recoverySimulationColClass => 'Class';

  @override
  String get recoverySimulationColHeadcount => 'Headcount';

  @override
  String get recoverySimulationColLeaving => 'Sent home';

  @override
  String get recoverySimulationColRemaining => 'Remaining';

  @override
  String get recoverySimulationColKept => 'Headcount kept';

  @override
  String get recoverySimulationColVerdict => 'Verdict';

  @override
  String recoverySimulationLeaving(int count) {
    return '−$count';
  }

  @override
  String get recoverySimulationCardHeadcount => 'Headcount';

  @override
  String get recoverySimulationCardLeaving => 'Sent home';

  @override
  String get recoverySimulationCardRemaining => 'Remaining';

  @override
  String get recoveryVerdictUnmanageable => 'Critical';

  @override
  String get recoveryVerdictFragile => 'Fragile';

  @override
  String get recoveryVerdictTenable => 'Tenable';

  @override
  String recoverySimulationShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show the $count other classes',
      one: 'Show the other class',
      zero: 'No other class',
    );
    return '$_temp0';
  }

  @override
  String recoverySimulationShowLess(int count) {
    return 'Keep only the $count most affected classes';
  }

  @override
  String recoverySimulationOpenList(String classroom) {
    return 'Show the named list for $classroom';
  }

  @override
  String recoverySimulationRowA11y(
    String classroom,
    int headcount,
    int remaining,
    int percent,
  ) {
    return '$classroom: $headcount → $remaining students, $percent% of the headcount kept';
  }

  @override
  String get recoverySimulationNoteLead =>
      'Tap a class to open the named list to be signed.';

  @override
  String recoverySimulationNoteNothingLost(String amount) {
    return 'These students have paid nothing: sending them home would lose no collected revenue, but it gives up the $amount expected from them.';
  }

  @override
  String recoverySimulationNoteWithLoss(String lost, String missing) {
    return 'Sending them home would also lose $lost already collected from these families, without recovering the $missing still missing.';
  }

  @override
  String recoveryAmountsAnd(String first, String second) {
    return '$first and $second';
  }

  @override
  String get recoverySimulationCallListPrint => 'Print';

  @override
  String get recoverySimulationCallListSignature => 'Parent\'s signature';

  @override
  String get recoverySimulationCallListCollectorVisa => 'Bursar\'s approval';

  @override
  String get recoverySimulationCallListDirectionVisa =>
      'Management\'s approval';

  @override
  String get recoveryInsightWorstFeeTitle => 'The most overdue fee';

  @override
  String recoveryInsightWorstFeeBody(String fee, int percent, String amount) {
    return '$fee tops out at $percent% recovery: $amount is still missing.';
  }

  @override
  String get recoveryInsightControl => 'Check the students';

  @override
  String get recoveryInsightSpreadTitle => 'Gap between classes';

  @override
  String recoveryInsightSpreadBody(
    String fee,
    int bestPercent,
    String bestClass,
    int worstPercent,
    String worstClass,
  ) {
    return 'On $fee, from $bestPercent% ($bestClass) to $worstPercent% ($worstClass): the gap owes more to follow-up than to families.';
  }

  @override
  String get recoveryInsightSimulationTitle => 'What the simulation says';

  @override
  String recoveryInsightSimulationUnmanageable(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '$count class',
      zero: 'no class',
    );
    return 'Sending them home would push $_temp0 below $percent% of its headcount. A staggered follow-up costs less there than an emptied class.';
  }

  @override
  String recoveryInsightSimulationTenable(
    int percent,
    int remaining,
    int headcount,
  ) {
    return 'No class would fall below $percent%: the measure would remain tenable, with $remaining of $headcount students kept.';
  }

  @override
  String feeControlExportTitle(String question) {
    return 'Fee control · $question';
  }

  @override
  String get feeControlExportReference => 'Fee control';

  @override
  String get feeControlNotifyAction => 'Notify parents';

  @override
  String get feeControlNotifyOfflineTooltip =>
      'The reminder needs the network.';

  @override
  String get feeControlNotifyEyebrow => 'Reminder';

  @override
  String feeControlNotifyTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notify $count parents',
      one: 'Notify $count parent',
      zero: 'No parent to notify',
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
      other: '$count characters',
      one: '$count character',
      zero: '$count characters',
    );
    return '$_temp0';
  }

  @override
  String feeControlNotifyMessage(String context, String date, String school) {
    return 'Dear parent, the $context fees for your child are not settled. Please come to the school\'s cash desk before $date. The management of $school.';
  }

  @override
  String feeControlNotifyMessageNoSchool(String context, String date) {
    return 'Dear parent, the $context fees for your child are not settled. Please come to the school\'s cash desk before $date. The school management.';
  }

  @override
  String get feeControlNotifyRecipients => 'Recipients';

  @override
  String feeControlNotifyRecipientFor(String student) {
    return 'for $student';
  }

  @override
  String get feeControlNotifyUnknownParent => 'Parent not recorded';

  @override
  String feeControlNotifyWithoutPhone(int count) {
    return 'No known phone ($count)';
  }

  @override
  String get feeControlNotifyWithoutPhoneNote =>
      'No number is known on this device for these parents: the reminder names them, but they will have to be reached another way.';

  @override
  String get feeControlNotifyShareNote =>
      '“Send” hands the reminder to the device\'s share sheet: pick the app that sends it there.';

  @override
  String get feeControlNotifySend => 'Send';

  @override
  String get feeControlNotifySending => 'Sending…';

  @override
  String get feeControlNotifyFailed =>
      'Sharing did not go through. Your message is kept: try again.';

  @override
  String feeControlNotifySent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reminder sent to $count parents.',
      one: 'Reminder sent to $count parent.',
      zero: 'No reminder sent.',
    );
    return '$_temp0';
  }

  @override
  String get feeControlNotifyPdfTitle => 'Parent reminder';

  @override
  String get feeControlNotifyPdfParent => 'Parent';

  @override
  String get feeControlNotifyPdfPhone => 'Phone';

  @override
  String get recouvrementAmountHintFrancs => '50,000';

  @override
  String get recouvrementAmountHintDollars => '120';

  @override
  String get recoveryExportEmpty => 'No student to export in this list.';

  @override
  String classTimetablePickerSummary(String name, String cycle, String level) {
    return '$name · $cycle › $level';
  }

  @override
  String get classTimetableChange => 'Change';

  @override
  String get classTimetableAbandonDraft => 'Abandon the draft';

  @override
  String get classTimetablePrintIcon => 'Print the timetable';

  @override
  String classTimetableDraftTraceKept(String when) {
    return 'The published version stays in force until publication · edited $when';
  }

  @override
  String classTimetableDraftTraceNew(String when) {
    return 'Never published · edited $when';
  }

  @override
  String get classTimetableWhenJustNow => 'just now';

  @override
  String classTimetableWhenToday(String time) {
    return 'today · $time';
  }

  @override
  String classTimetableWhenYesterday(String time) {
    return 'yesterday · $time';
  }

  @override
  String classTimetableWhenOn(String date, String time) {
    return 'on $date · $time';
  }

  @override
  String get classTimetableGridMore => 'More';

  @override
  String get classTimetableGridMoreHint => 'See the rest of the week';

  @override
  String get classTimetableDayNoClass => 'No class';

  @override
  String get classTimetableViewSession => 'View the session';

  @override
  String get classTimetableDistributionSubtitle => 'Hours placed / planned';

  @override
  String get desktopUpdateEyebrow => 'Update';

  @override
  String desktopUpdateAvailableTitle(String version) {
    return 'Version $version is available';
  }

  @override
  String get desktopUpdateMandatoryTitle => 'Update required';

  @override
  String desktopUpdateMandatoryBody(String version) {
    return 'The server no longer accepts this version. Install version $version to continue.';
  }

  @override
  String desktopUpdateAvailableBody(String size) {
    return '$size MB download. The app will close and restart; your data stays on this computer.';
  }

  @override
  String get desktopUpdateNotesTitle => 'What\'s new';

  @override
  String desktopUpdateNotesVersion(String version) {
    return 'Version $version';
  }

  @override
  String get desktopUpdateNoNotes => 'No notes for this version.';

  @override
  String get desktopUpdateLater => 'Later';

  @override
  String get desktopUpdateNow => 'Update';

  @override
  String get desktopUpdateQuit => 'Quit';

  @override
  String get desktopUpdatePreparing => 'Sending pending operations…';

  @override
  String desktopUpdatePendingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count operations have not been sent yet. They will be kept and sent after the update.',
      one:
          '1 operation has not been sent yet. It will be kept and sent after the update.',
    );
    return '$_temp0';
  }

  @override
  String get desktopUpdateContinue => 'Continue';

  @override
  String get desktopUpdateCancel => 'Cancel';

  @override
  String desktopUpdateDownloading(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get desktopUpdateInstalling =>
      'Installing. The app will close and restart.';

  @override
  String get desktopUpdateErrorNetwork =>
      'The download did not complete. Check the connection and try again.';

  @override
  String get desktopUpdateErrorIntegrity =>
      'The downloaded file failed verification. It was deleted; the current version stays installed.';

  @override
  String get desktopUpdateErrorInstall =>
      'The installer could not start. The current version stays installed.';

  @override
  String get desktopUpdateErrorStorage =>
      'The file could not be saved on this computer.';

  @override
  String get desktopUpdateErrorUnknown =>
      'The update failed. The current version stays installed.';

  @override
  String get desktopUpdateRetry => 'Try again';

  @override
  String get desktopUpdateClose => 'Close';

  @override
  String desktopUpdateMenuEntry(String version) {
    return 'Update available ($version)';
  }

  @override
  String desktopUpdateJustUpdated(String version) {
    return 'App updated to version $version.';
  }

  @override
  String get desktopUpdatePendingUnknown =>
      'Pending operations could not be checked. If there are any, they will be kept and sent after the update.';

  @override
  String get desktopUpdateWaitingInstaller =>
      'The installer is running. It will close the app and restart it; Windows may first ask for an administrator\'s approval.';

  @override
  String get phoneCountryCD => 'DR Congo';

  @override
  String get phoneCountryCG => 'Congo-Brazzaville';

  @override
  String get phoneCountryAO => 'Angola';

  @override
  String get phoneCountryRW => 'Rwanda';

  @override
  String get phoneCountryUG => 'Uganda';

  @override
  String get phoneCountryZM => 'Zambia';

  @override
  String get phoneCountryBE => 'Belgium';

  @override
  String get phoneCountryFR => 'France';

  @override
  String get phoneCountryOther => 'Other country';

  @override
  String get phoneCountryPickerTooltip => 'Choose the country';

  @override
  String phoneNumberIncomplete(int count) {
    return 'Incomplete number: $count digits expected';
  }

  @override
  String get phoneNumberForeignInvalid =>
      'Incomplete number: 8 to 15 digits, country code included';

  @override
  String get longDateMonth1 => 'January';

  @override
  String get longDateMonth2 => 'February';

  @override
  String get longDateMonth3 => 'March';

  @override
  String get longDateMonth4 => 'April';

  @override
  String get longDateMonth5 => 'May';

  @override
  String get longDateMonth6 => 'June';

  @override
  String get longDateMonth7 => 'July';

  @override
  String get longDateMonth8 => 'August';

  @override
  String get longDateMonth9 => 'September';

  @override
  String get longDateMonth10 => 'October';

  @override
  String get longDateMonth11 => 'November';

  @override
  String get longDateMonth12 => 'December';

  @override
  String longDatePattern(String day, String month, String year) {
    return '$month $day, $year';
  }

  @override
  String get longDateFirstDay => '1';

  @override
  String get studentFirstNameOptional => 'First name (optional)';

  @override
  String get optionalStepLead => 'Optional step.';

  @override
  String get optionalStepTail =>
      'You can continue without filling it in: the record will be saved as “Enrolled — to complete” and the student billed as usual.';

  @override
  String get optionalStepAddress => 'The address can be completed later.';

  @override
  String get optionalStepPreviousYear =>
      'The previous year\'s information can be completed later.';

  @override
  String get optionalStepGuardians =>
      'Without a guardian, no number is recorded: no reminders and no parent portal access until the record is completed.';

  @override
  String get optionalStepAttachments =>
      'Add the birth certificate and report cards if the family brought them.';

  @override
  String get enrollmentFinalConfirm => 'Confirm enrollment';

  @override
  String get enrollmentFinalSaveChanges => 'Save changes';

  @override
  String get enrollmentFinalConfirmReenrollment => 'Confirm re-enrollment';

  @override
  String get dossierIncompleteStatus => 'Enrolled — to complete';

  @override
  String get dossierIncompleteShort => 'To complete';

  @override
  String dossierMissingSentence(String gaps) {
    return 'Missing: $gaps. The student is billed as usual.';
  }

  @override
  String dossierMissingList(String gaps) {
    return 'Missing: $gaps';
  }

  @override
  String get dossierNoGuardianWarning =>
      'Without a guardian, no number: no payment reminders and no parent portal.';

  @override
  String get dossierPrintedSheetInvites =>
      'The printed sheet will invite the parent to complete the record.';

  @override
  String get dossierGapFirstName => 'Student\'s first name';

  @override
  String get dossierGapBirthDate => 'Student\'s date of birth';

  @override
  String get dossierGapBirthPlace => 'Student\'s place of birth';

  @override
  String get dossierGapNationality => 'Student\'s nationality';

  @override
  String get dossierGapAddress => 'Address';

  @override
  String get dossierGapPreviousYear => 'Previous year';

  @override
  String get dossierGapGuardian => 'Guardian';

  @override
  String get summaryToCompleteNotProvided => 'To complete — not provided';

  @override
  String get summaryToCompleteNoGuardian =>
      'To complete — no guardian provided';

  @override
  String get listColumnClassroom => 'Class';

  @override
  String get listColumnEnrolledOn => 'Enrolled on';

  @override
  String get listStatusEnrolled => 'Enrolled';

  @override
  String get arrearsUpToDate => 'Up to date';

  @override
  String arrearsAmount(String amount) {
    return 'Arrears $amount';
  }

  @override
  String arrearsFilterLabel(String year) {
    return 'Arrears $year';
  }

  @override
  String get arrearsFilterLabelNoYear => 'Previous year\'s arrears';

  @override
  String get arrearsFilterAll => 'All';

  @override
  String get arrearsFilterWith => 'With arrears';

  @override
  String get arrearsFilterUpToDate => 'Up to date';

  @override
  String get arrearsFilterHint =>
      '“With arrears” alone shows every student to remind.';

  @override
  String get adjournedPending => 'Adjourned · pending';

  @override
  String get previousArrearsTitle => 'Outstanding — previous year';

  @override
  String get previousArrearsTotal => 'Total arrears';

  @override
  String get previousArrearsGrandTotal => 'Total due (arrears + new year)';

  @override
  String get previousArrearsNotBlocking =>
      'Arrears do not block re-enrollment: they remain due and appear in reminders.';

  @override
  String classReenrollAdmitted(String level, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count admitted to re-enroll',
      one: '1 admitted to re-enroll',
    );
    return '$level: $_temp0 in $target';
  }

  @override
  String classReenrollAdmittedNoLevel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students admitted to re-enroll',
      one: '1 student admitted to re-enroll',
    );
    return '$_temp0';
  }

  @override
  String classReenrollAdjournedExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adjourned students excluded (second session)',
      one: '1 adjourned student excluded (second session)',
    );
    return '$_temp0';
  }

  @override
  String classReenrollAlreadyDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count already re-enrolled',
      one: '1 already re-enrolled',
    );
    return '$_temp0';
  }

  @override
  String classReenrollAction(int count) {
    return 'Re-enroll the class ($count)';
  }

  @override
  String get classReenrollDone => 'Class re-enrolled';

  @override
  String get classReenrollDialogEyebrow => 'Re-enrollment by class';

  @override
  String classReenrollDialogTitle(int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Re-enroll $count students',
      one: 'Re-enroll 1 student',
    );
    return '$_temp0$target';
  }

  @override
  String classReenrollDialogTargetSuffix(String target) {
    return ' in $target';
  }

  @override
  String classReenrollDialogExcluded(String names) {
    return 'Excluded: $names — adjourned, to re-enroll one by one after the second session.';
  }

  @override
  String get classReenrollDialogRules =>
      'Records carried over as is (identity, address, guardians, registration number). Fees billed from the target level\'s scale; reductions to select again. Arrears remain due, without blocking.';

  @override
  String classReenrollConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Re-enroll $count students',
      one: 'Re-enroll 1 student',
    );
    return '$_temp0';
  }

  @override
  String classReenrollQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students re-enrolled',
      one: '1 student re-enrolled',
    );
    return '$_temp0';
  }

  @override
  String get classReenrollFailed =>
      'The class re-enrollment could not be saved. Try again.';

  @override
  String get cancel_reenroll => 'Cancel';

  @override
  String get reenrollBatchPending => 'Re-enrollment waiting to be sent';

  @override
  String reenrollBatchDone(String year) {
    return 'Re-enrolled $year';
  }

  @override
  String get reenrollBatchRejected => 'Re-enrollment refused';

  @override
  String get adjournedManageAction => 'Manage adjourned students';

  @override
  String get adjournedManageTitle => 'Adjourned students';

  @override
  String get adjournedManageMessage =>
      'An adjourned student is waiting for the second session: they are left out of the class re-enrollment and re-enroll alone, after the result.';

  @override
  String get adjournedManageSave => 'Save';

  @override
  String get adjournedManageNoLink =>
      'Link to last year\'s enrollment unavailable: sync the device.';

  @override
  String get adjournedManageSaved => 'Adjourned students saved.';

  @override
  String get dirTypeNew => 'New student';

  @override
  String get dirTypeFormer => 'Former student';

  @override
  String get dirPrevious => 'Previous page';

  @override
  String get dirNext => 'Next page';

  @override
  String get dirExportPdf => 'PDF';

  @override
  String get dirExportExcel => 'Excel';

  @override
  String get guardianPhonesTitle => 'Phone numbers';

  @override
  String guardianPhonesCount(int count) {
    return '$count of 3';
  }

  @override
  String get guardianPhonePrimaryHint => 'Main · reminders and parent portal';

  @override
  String get guardianPhonePrimaryBadge => 'Main';

  @override
  String get guardianPhoneAdd => 'Add a number';

  @override
  String get guardianPhoneMakePrimary => 'Make main';

  @override
  String get guardianPhoneRemove => 'Remove';

  @override
  String get guardianPhoneOneParentRule =>
      'A number belongs to one parent only: an existing parent\'s number cannot be added to another.';

  @override
  String guardianPhoneOwnedInline(String parent) {
    return 'Already assigned to $parent: cannot be added here.';
  }

  @override
  String get guardianPhoneOwnedTitle =>
      'Number already assigned to another parent';

  @override
  String guardianPhoneOwnedBody(String phone, String parent) {
    return 'Number $phone already belongs to $parent: it cannot be added to this guardian. Remove it or enter another number.';
  }

  @override
  String get guardianPhoneRemoveThis => 'Remove this number';

  @override
  String get guardianLinkSameParent => 'Same parent: link their record';

  @override
  String get guardianPhoneSharedInDossier =>
      'Already entered for another guardian of this student.';

  @override
  String get guardianHomonymTitle =>
      'A parent with the same name already exists';

  @override
  String guardianHomonymBody(String parent, String phones) {
    return '$parent · $phones. If this is the same person, link their record to avoid a duplicate.';
  }

  @override
  String get guardianHomonymLink => 'Link their record';

  @override
  String get guardianHomonymDismiss => 'Not the same person';

  @override
  String get guardianAlreadyInDossier =>
      'This parent is already a guardian of this student.';

  @override
  String get guardianFooterLinkExisting => 'Link an existing parent';

  @override
  String get guardianNewAction => 'Enter a new guardian';

  @override
  String get guardianLinkFooterHint =>
      'A parent already known to the school is linked: their details stay unique and shared between their children.';

  @override
  String get dossierReviewBadge => 'To check';

  @override
  String dossierReviewPhoneOwned(String phone, String parent) {
    return 'Number $phone was not saved: it already belongs to $parent.';
  }

  @override
  String get dossierReviewUnknownOwner => 'another parent';

  @override
  String returnDeactivatedLine(String date, String classroom) {
    return 'Already a student of the school, deactivated on $date$classroom. To avoid creating a second student, open their record and reactivate them: registration number, history, grades and payments are kept.';
  }

  @override
  String returnDeactivatedClassroom(String classroom) {
    return ' · $classroom';
  }

  @override
  String get returnOpenRecord => 'Open their record';

  @override
  String get returnFormerStudentLine =>
      'Last year\'s student, not yet re-enrolled: they come back through re-enrollment, which keeps their registration number and history.';

  @override
  String get returnOpenReenrollment => 'Re-enroll them';

  @override
  String get remapTitle => 'This student already exists on the server';

  @override
  String remapBody(String matricule) {
    return 'The record was refused: the server recognises an existing student$matricule. Link this record to that student: fees and payments recorded on the tablet follow, then the record is sent again.';
  }

  @override
  String remapMatricule(String number) {
    return ' (registration number $number)';
  }

  @override
  String get remapAction => 'Link to this student';

  @override
  String get remapDone => 'Record linked: it is being sent again.';

  @override
  String get remapAlreadyEnrolled =>
      'This student already has this year\'s record on the tablet: open it and reactivate it if deactivated.';

  @override
  String get remapFailed => 'The link could not be saved. Try again.';

  @override
  String get attachmentsStepTitle => 'Attachments';

  @override
  String get attachmentsStepCardTitle => 'Attachments';

  @override
  String get attachmentsStepSubtitle =>
      'Birth certificate, report cards and other record documents';

  @override
  String get attachmentsKindBirth => 'Birth certificate';

  @override
  String get attachmentsKindReports => 'Report cards';

  @override
  String get attachmentsKindOther => 'Other document';

  @override
  String get attachmentsNoFile => 'No file';

  @override
  String attachmentsFileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get attachmentsTakePhoto => 'Take a photo';

  @override
  String get attachmentsPickFile => 'Choose a file (PDF or image)';

  @override
  String attachmentsAddedOn(String size, String date) {
    return '$size · added on $date';
  }

  @override
  String get attachmentsRemove => 'Remove';

  @override
  String get attachmentsPending => 'Waiting to be sent';

  @override
  String get attachmentsRefused => 'Refused';

  @override
  String get attachmentsRefusedFormat =>
      'Format refused: only PDF, JPEG and PNG are accepted.';

  @override
  String get attachmentsRefusedQuota =>
      'Limit reached: 10 MB of documents per student and per year. Remove a document.';

  @override
  String get attachmentsRefusedOther =>
      'The server refused this document. Remove it and add it again.';

  @override
  String get attachmentsAddFailed => 'This file could not be added.';

  @override
  String attachmentsCaptureTitle(String kind) {
    return '$kind — add a document';
  }

  @override
  String get attachmentsTabletHint =>
      'On a tablet, “Take a photo” opens the camera; “Choose a file” opens the files already saved.';

  @override
  String get attachmentsNotProvided => 'Not provided';

  @override
  String get attachmentsPdf => 'PDF';

  @override
  String optionalFieldLabel(String label) {
    return '$label (optional)';
  }

  @override
  String get addressUnknownFeminine => 'Unknown';

  @override
  String get addressUnknownMasculine => 'Unknown';

  @override
  String get wizardExitEyebrow => 'Record in progress';

  @override
  String get wizardExitKeptMessage =>
      'Steps already saved stay as a draft; only unsaved changes on the current step will be lost.';

  @override
  String wizardExitFindHint(String status) {
    return 'To resume this record: Enrolments › First registration, filter on the « $status » status.';
  }

  @override
  String get attachmentsReportCardsTitle => 'Report cards for previous classes';

  @override
  String attachmentsReportCardsHint(int max) {
    return 'Up to $max files per class.';
  }

  @override
  String attachmentsReportCardOf(String level) {
    return 'Report card · $level';
  }

  @override
  String get attachmentsReportCardsNone =>
      'No previous class in this cycle: no report card to ask for.';

  @override
  String get attachmentsReportCardsOther => 'Other report cards';

  @override
  String get attachmentsAlreadyOnFile => 'Already on file';

  @override
  String attachmentsFileCountOf(int count, int max) {
    return '$count of $max';
  }

  @override
  String get attachmentsRefusedLevelQuota =>
      'Limit reached: 10 MB of report cards for this class. Remove one.';

  @override
  String get attachmentsRefusedPerLevel =>
      'This class already has 5 report cards. Remove one.';

  @override
  String get attachmentsRefusedLevel =>
      'This report card\'s class is not recognised. Remove it and add it again.';

  @override
  String paginationGoToPage(int page) {
    return 'Go to page $page';
  }

  @override
  String paginationCurrentPage(int page) {
    return 'Page $page, current page';
  }

  @override
  String get exportPdf => 'PDF';

  @override
  String get exportExcel => 'Excel';

  @override
  String get exportOpenPdf => 'Download the PDF';

  @override
  String get exportOpenExcel => 'Download the Excel file';

  @override
  String studentFileEyebrow(String year) {
    return 'Student file · $year';
  }

  @override
  String get studentFileCurrentYear => 'Current year';

  @override
  String get studentFileClassToDefine => 'Class to be set';

  @override
  String get studentFilePhotoLabel => 'ID photo';

  @override
  String get studentFilePhotoAdd => 'Add a photo';

  @override
  String get studentFilePhotoChange => 'Change the photo';

  @override
  String get studentFileBandStatus => 'Status';

  @override
  String get studentFileStatusConfirmed => 'Enrollment confirmed';

  @override
  String get studentFileStatusToComplete => 'Enrolled — to complete';

  @override
  String studentFileStatusSuspended(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Deactivated on $dateString';
  }

  @override
  String get studentFileBandStudent => 'Student';

  @override
  String get studentFileBandAge => 'Age';

  @override
  String studentFileAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get studentFileBandGuardian => 'Main guardian';

  @override
  String get studentFileBandGuardianNone => 'None';

  @override
  String studentFileBandArrears(String year) {
    return 'Balance due $year';
  }

  @override
  String get studentFileBandArrearsNoYear => 'Balance due';

  @override
  String get studentFileGapsTitle => 'File to complete';

  @override
  String studentFileGapsSentence(String gaps) {
    return ' — missing: $gaps. The student is billed as usual.';
  }

  @override
  String get studentFileGapsNoGuardian =>
      'Without a guardian, no reminders and no parent portal.';

  @override
  String studentFileCompleteGap(String gap) {
    return 'Complete: $gap';
  }

  @override
  String get studentFileToComplete => 'To complete';

  @override
  String get studentFileSectionIdentity => 'Student identity';

  @override
  String get studentFileSectionAddress => 'Address';

  @override
  String get studentFileSectionSchooling => 'Schooling';

  @override
  String get studentFileSectionGuardians => 'Parents / guardians';

  @override
  String studentFileSectionGuardiansCount(int count) {
    return 'Parents / guardians ($count)';
  }

  @override
  String get studentFileSectionAttachments => 'Attachments';

  @override
  String get studentFileSectionFees => 'School fees';

  @override
  String get studentFileSectionHasGap => 'Section to complete';

  @override
  String get studentFileEdit => 'Edit';

  @override
  String studentFileEditSection(String section) {
    return 'Edit: $section';
  }

  @override
  String get studentFileEditPreviousYear => 'Edit the previous year';

  @override
  String get studentFileAdd => 'Add';

  @override
  String get studentFileEditAll => 'Edit the file';

  @override
  String get studentFileClose => 'Close';

  @override
  String get studentFileBackToFile => 'Back to the file';

  @override
  String get studentFileAddressComplement => 'Details';

  @override
  String studentFilePreviousYear(String year) {
    return 'Previous year · $year';
  }

  @override
  String get studentFilePreviousYearNoYear => 'Previous year';

  @override
  String studentFileTargetClass(String year) {
    return 'Requested class · $year';
  }

  @override
  String get studentFileAverage => 'Average obtained';

  @override
  String get studentFileRank => 'Rank';

  @override
  String get studentFileNoGuardian =>
      'No guardian on file — no number, so no payment reminders and no parent portal.';

  @override
  String get studentFileAddGuardian => 'Add a guardian';

  @override
  String get studentFileGuardianPrincipal => 'Main';

  @override
  String get studentFileColRelation => 'Relationship';

  @override
  String get studentFileColName => 'Full name';

  @override
  String get studentFileColPhone => 'Phone';

  @override
  String get studentFileColEmail => 'Email';

  @override
  String studentFileCallNumber(String phone) {
    return 'Call $phone';
  }

  @override
  String get studentFileNotProvided => 'not provided';

  @override
  String get studentFileFeesColLabel => 'Item';

  @override
  String get studentFileFeesColAmount => 'Amount';

  @override
  String get studentFileFeesTotal => 'Annual total';

  @override
  String get studentFileFeesUnavailable => 'Fee schedule unavailable';

  @override
  String studentFileFeesArrears(String year, String amount) {
    return 'Balance due for $year: $amount — does not prevent re-enrollment.';
  }

  @override
  String studentFileFeesArrearsNoYear(String amount) {
    return 'Balance due from last year: $amount — does not prevent re-enrollment.';
  }

  @override
  String get studentFileFeesNote =>
      'Fees follow the level\'s schedule; payments and receipts are in the student\'s account.';

  @override
  String studentFileLongDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String studentFileAttachmentOpen(String name) {
    return 'Open $name';
  }

  @override
  String get studentFileAttachmentUnavailable =>
      'This file is not on this device yet; it will open once downloaded.';

  @override
  String get studentFileAttachmentNotViewable =>
      'This kind of file cannot be displayed.';

  @override
  String get chargeTimelinessLate => 'Overdue';

  @override
  String get chargeTimelinessUpcoming => 'Upcoming';

  @override
  String get chargeTimelinessPaid => 'Paid';

  @override
  String chargeDueOn(String date) {
    return 'Due: $date';
  }

  @override
  String get facturationDetailHeaderKpiExigible => 'Due today';

  @override
  String get facturationDetailExigibleNone => 'Nothing due';

  @override
  String get facturationDetailExigibleSettledMeanwhile =>
      'Nothing is due any more: the instalments were settled in the meantime.';

  @override
  String get facturationDetailSettleExigibleAction => 'Settle what is due';

  @override
  String paymentCorrectionCashEffectCancel(String amount) {
    return 'Cash out today: $amount, from the till of each currency.';
  }

  @override
  String get paymentCorrectionCashEffectNotCash =>
      'Not a cash payment: nothing moves in the till.';

  @override
  String paymentCorrectionCashEffectEntryUndone(String amount, String day) {
    return 'The $amount that came in on $day is taken out of the till today.';
  }

  @override
  String paymentCorrectionCashEffectDayClosed(String amount, String day) {
    return 'Nothing moves for $amount: the $day till is already closed.';
  }

  @override
  String paymentCorrectionCashEffectNoCashDay(String amount) {
    return 'Nothing moves for $amount: it never came into a till day.';
  }

  @override
  String get facturationPaymentPossibleDuplicate =>
      'Possible duplicate: the same amount was collected less than 30 min apart on another tablet. Cancel one of the two with the reason “Entered twice”.';

  @override
  String get paymentCorrectionCashEffectReplace =>
      'Today\'s till records the old payment going out and the new one coming in.';

  @override
  String get ticketOriginalMention => 'Original';

  @override
  String get ticketDuplicateMention => 'Duplicate';

  @override
  String get ticketExigibleLabel => 'Still due';

  @override
  String get ticketExigibleNoneLabel => 'Instalments up to date';

  @override
  String get ticketChangeGivenLabel => 'Change given';

  @override
  String get ticketMethodLabel => 'Method:';

  @override
  String get ticketMobileMoneyMethod => 'Mobile money';

  @override
  String get ticketOperatorLabel => 'Operator:';

  @override
  String get ticketOperatorReferenceLabel => 'Transaction ref.:';

  @override
  String ticketAllocationsInLabel(String currency) {
    return 'Breakdown · $currency';
  }

  @override
  String get tabletEnrollmentTitle => 'Receipt book';

  @override
  String get tabletEnrollmentNotYet =>
      'This tablet is not registered for the receipt book yet: its tickets keep a provisional number.';

  @override
  String tabletEnrollmentRevoked(String code, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'The server no longer recognises this tablet (till $code, noticed on $dateString): its tickets no longer carry a receipt book number or a signed QR code. The management can register it again; it will get a new till code.';
  }

  @override
  String tabletEnrollmentDone(String code, String label) {
    return 'Tablet registered: till $code “$label”.';
  }

  @override
  String get tabletEnrollmentLabel => 'Till name';

  @override
  String get tabletEnrollmentLabelHint => 'Front desk till';

  @override
  String get tabletEnrollmentAction => 'Register this tablet';

  @override
  String get tabletEnrollmentReenrollAction => 'Register this tablet again';

  @override
  String get tabletEnrollmentRefusedIdConflict =>
      'This tablet is already registered with another key. Register it again: it will get a new till code.';

  @override
  String get tabletEnrollmentRefusedKeyTaken =>
      'This key already belongs to another tablet.';

  @override
  String get tabletEnrollmentRefusedInvalidKey =>
      'The server refused the tablet\'s key.';

  @override
  String get tabletEnrollmentOffline =>
      'A connection is needed to register the tablet.';

  @override
  String get tabletEnrollmentFailed =>
      'Registration failed for now. Try again.';

  @override
  String get schoolTabletsTitle => 'School tablets';

  @override
  String get schoolTabletsHint =>
      'Each tablet has its till code, printed in its receipt numbers. Revoke a lost, stolen or replaced tablet: it gets no more numbers, and the QR codes it signs afterwards are no longer recognised.';

  @override
  String get schoolTabletsLoading => 'Loading the school\'s tablets';

  @override
  String get schoolTabletsEmpty => 'No tablet registered';

  @override
  String get schoolTabletsEmptyHint =>
      'Register this tablet above: it will show here with its till code.';

  @override
  String get schoolTabletsErrorNetwork =>
      'The tablet list is read online. Check the connection, then try again.';

  @override
  String get schoolTabletsErrorForbidden =>
      'Only the management manages the school\'s tablets. If this is a mistake, contact the administrator.';

  @override
  String schoolTabletName(String code, String label) {
    return '$code · $label';
  }

  @override
  String get schoolTabletThisOne => 'This tablet';

  @override
  String get schoolTabletActive => 'In service';

  @override
  String get schoolTabletRevokedBadge => 'Revoked';

  @override
  String schoolTabletEnrolledOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Registered on $dateString';
  }

  @override
  String schoolTabletRevokedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Revoked on $dateString';
  }

  @override
  String get schoolTabletRevokeAction => 'Revoke';

  @override
  String schoolTabletRevokeTitle(String code, String label) {
    return 'Revoke till $code “$label”?';
  }

  @override
  String get schoolTabletRevokeEffect =>
      'The tablet will get no more receipt book numbers; its remaining numbers are declared unused. A QR code it signs after the revocation will be judged not authentic. Its till code is never reassigned. This is final: to put it back in service, it must be registered again, under a new code.';

  @override
  String get schoolTabletRevokeOwnWarning =>
      'This is the tablet you are holding: its next tickets will carry neither a receipt book number nor a signed QR code.';

  @override
  String get schoolTabletRevokeReason => 'Reason';

  @override
  String get schoolTabletRevokeReasonHint => 'Tablet lost';

  @override
  String get schoolTabletRevokeCancel => 'Cancel';

  @override
  String get schoolTabletRevokeFailed =>
      'Revocation not possible right now. Check the connection, then try again.';

  @override
  String schoolTabletRevoked(String code, String label) {
    return 'Till $code “$label” revoked.';
  }

  @override
  String get paymentAnomalyBookNumberTitle => 'Receipt book number refused';

  @override
  String paymentAnomalyBookNumberDetail(String sent, String sealed) {
    return 'The ticket shows $sent, the receipt is sealed as $sealed';
  }

  @override
  String paymentAnomalyBookNumberPending(String sent) {
    return 'The ticket shows $sent, the receipt will take a server number';
  }

  @override
  String get paymentAnomalyBookReasonOutOfRange =>
      'number outside the tablet\'s ranges';

  @override
  String get paymentAnomalyBookReasonAlreadyUsed => 'number already used';

  @override
  String get paymentAnomalyBookReasonVoided =>
      'number declared unused (tablet revoked?)';

  @override
  String get paymentAnomalyBookReasonOtherDevice => 'another tablet\'s number';

  @override
  String get paymentAnomalyBookReasonOther => 'number refused';

  @override
  String get feesEyebrow => 'FINANCE';

  @override
  String get feesTitle => 'Dashboard';

  @override
  String feesSubtitle(String year) {
    return 'School year $year · school fees collected, in dollars and in francs';
  }

  @override
  String get feesSubtitleNoYear =>
      'School fees collected, in dollars and in francs';

  @override
  String get feesLoading => 'Loading collected fees…';

  @override
  String get feesCurrencyUsd => 'dollars';

  @override
  String get feesCurrencyCdf => 'francs';

  @override
  String get feesPeriodA11y => 'Period shown';

  @override
  String get feesPeriodDay => 'Today';

  @override
  String get feesPeriodWeek => 'This week';

  @override
  String get feesPeriodMonth => 'This month';

  @override
  String get feesPeriodYear => 'School year';

  @override
  String get feesPeriodCustom => 'Date range';

  @override
  String get feesPeriodFrom => 'From';

  @override
  String get feesPeriodTo => 'To';

  @override
  String feesPeriodRange(String from, String to) {
    return 'from $from to $to';
  }

  @override
  String feesComparedTo(String period) {
    return 'compared with $period';
  }

  @override
  String feesWeekOf(String day) {
    return 'week of $day';
  }

  @override
  String get feesKpiBandA11y =>
      'Fees collected by currency, and receipts issued';

  @override
  String feesKpiCollected(String currency) {
    return '$currency · fees collected';
  }

  @override
  String feesKpiReceiptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receipts',
      one: '1 receipt',
      zero: 'No receipt',
    );
    return '$_temp0';
  }

  @override
  String feesKpiPrevious(String period, String amount) {
    return '$period: $amount';
  }

  @override
  String get feesKpiReceipts => 'Receipts issued';

  @override
  String get feesKpiReceiptsSubline => 'all currencies';

  @override
  String get feesKpiReceiptsMixed =>
      'all currencies · a payment in \$ and FC counts once';

  @override
  String get feesTrendNotStarted => 'The period has not started yet';

  @override
  String get feesTrendBeforeSchoolYear =>
      'no comparison before the school year started';

  @override
  String feesDailyTitle(String currency) {
    return 'Fees collected day by day · $currency';
  }

  @override
  String get feesDailyLastSevenDays => 'Last 7 days — today highlighted';

  @override
  String feesDailyA11y(String currency) {
    return 'Fees collected in $currency, day by day';
  }

  @override
  String feesDailyEmpty(String currency) {
    return 'No fees collected in $currency over the period';
  }

  @override
  String get feesDailyEmptyHint => 'Widen the period to look further back.';

  @override
  String feesByFeeCodeTitle(String currency) {
    return 'By fee · $currency';
  }

  @override
  String feesByFeeCodeSubtitle(String currency) {
    return 'What came in in $currency, split across the fees paid';
  }

  @override
  String feesByFeeCodeEmpty(String currency) {
    return 'Nothing came in in $currency';
  }

  @override
  String feesByFeeCodeA11y(String currency) {
    return 'Fees collected in $currency, by fee';
  }

  @override
  String feesByFeeCodeRowA11y(String label, String amount, int percent) {
    return '$label: $amount, $percent% of the total';
  }

  @override
  String feesShareOfTotal(int percent) {
    return '$percent% of the total';
  }

  @override
  String get feesUnallocated => 'Not allocated';

  @override
  String get feesEmptyTitle => 'No fees collected over the period';

  @override
  String get feesEmptyMessage =>
      'No school fee payment was recorded. The tiles stay at zero so both currencies remain in view.';

  @override
  String get feesEmptyWidenWeek => 'Show the week';

  @override
  String get feesEmptyWidenMonth => 'Show the month';

  @override
  String get feesEmptyWidenYear => 'Show the school year';

  @override
  String get feesInsightBestTitle => 'Strongest day';

  @override
  String feesInsightBestLine(
    String when,
    String amount,
    int percent,
    String currency,
  ) {
    return 'In $currency: $when, $amount, i.e. $percent% of what is shown.';
  }

  @override
  String get feesInsightTrendTitle => 'Trend';

  @override
  String feesInsightTrendUp(
    String currency,
    String percent,
    String period,
    String amount,
  ) {
    return 'In $currency: up $percent% compared with $period ($amount), over the same number of days.';
  }

  @override
  String feesInsightTrendDown(
    String currency,
    String percent,
    String period,
    String amount,
  ) {
    return 'In $currency: down $percent% compared with $period ($amount), over the same number of days.';
  }

  @override
  String feesInsightTrendFlat(String currency, String period, String amount) {
    return 'In $currency: flat compared with $period ($amount), over the same number of days.';
  }

  @override
  String feesInsightTrendNothingBefore(String currency, String period) {
    return 'In $currency: nothing had been collected over the compared period ($period).';
  }

  @override
  String get feesPaymentsTitle => 'Payments';

  @override
  String feesPaymentsLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines',
      one: '1 line',
      zero: 'No line',
    );
    return '$_temp0';
  }

  @override
  String feesPaymentsUnsealed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count without a sealed receipt',
      one: '$count without a sealed receipt',
    );
    return '$_temp0';
  }

  @override
  String get feesPaymentsEmpty => 'No payment over the period';

  @override
  String get feesPaymentsEmptyFiltered => 'No payment matches these filters';

  @override
  String get feesPaymentsForbiddenTitle => 'Named list not allowed';

  @override
  String get feesPaymentsForbidden =>
      'You can see the figures but not the names: the payment list requires an extra permission. Contact the administrator.';

  @override
  String get feesPaymentsMixedNote =>
      'A payment made in dollars and in francs appears on two lines under the same receipt number: it is not a duplicate.';

  @override
  String get feesColumnDate => 'Date';

  @override
  String get feesColumnReceipt => 'Receipt';

  @override
  String get feesColumnStudent => 'Student';

  @override
  String get feesColumnSettled => 'Paid for';

  @override
  String get feesColumnAmount => 'Collected';

  @override
  String get feesPaymentNoStudent => 'Unknown student';

  @override
  String get feesPaymentNoNumber => '—';

  @override
  String get feesPaymentNoClassroom => 'Not assigned';

  @override
  String feesPaymentCollectedBy(String name) {
    return 'collected by $name';
  }

  @override
  String feesPillPaid(String label) {
    return '$label · settled';
  }

  @override
  String feesPillPartial(String label) {
    return '$label · part payment';
  }

  @override
  String get feesPillReconstructedHint =>
      'State of the fee right after this payment, read against today\'s expected amount. The printed receipt keeps the state of that day.';

  @override
  String get feesFilterSearch => 'Search';

  @override
  String get feesFilterSearchHint => 'Student or receipt no.';

  @override
  String get feesFilterCurrency => 'Currency';

  @override
  String get feesFilterAllCurrencies => 'All';

  @override
  String get feesFilterClassroom => 'Class';

  @override
  String get feesFilterAllClassrooms => 'All';

  @override
  String get feesFilterUnassigned => 'Not assigned';

  @override
  String get feesFilterUnknown => 'Class from another year';

  @override
  String get feesFilterFeeCode => 'Fee';

  @override
  String get feesFilterAllFeeCodes => 'All';

  @override
  String get feesExportTitle => 'Fees collected — payment list';

  @override
  String get feesExportReference => 'Fees collected report';

  @override
  String feesExportReferenceNumber(String number) {
    return 'Fees collected report no. $number';
  }

  @override
  String get feesExportNothing => 'No payment to export';

  @override
  String get feesExportFailed => 'Export failed';

  @override
  String feesExportTooLarge(int lines, int cap) {
    return '$lines lines: the PDF stops at $cap. Narrow the period or the filters, or take the Excel file, which has no cap.';
  }

  @override
  String feesExportBusy(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other:
          'A report is already being prepared. Try again in $seconds seconds.',
      one: 'A report is already being prepared. Try again in $seconds second.',
      zero: 'A report is already being prepared. Try again in a moment.',
    );
    return '$_temp0';
  }

  @override
  String feesPercentSigned(String sign, String value) {
    return '$sign$value%';
  }

  @override
  String feesPaymentsRange(int from, int to, int total) {
    return '$from–$to of $total lines';
  }

  @override
  String get feesFiltersReset => 'Clear filters';

  @override
  String get feesDailyBandCaption => 'in total on the curve';

  @override
  String dashboardSituationAt(String time) {
    return 'As of $time';
  }

  @override
  String dashboardSituationAtDate(String date, String time) {
    return 'As of $date at $time';
  }

  @override
  String get dashboardRefresh => 'Refresh';

  @override
  String get expenseKpiDisbursed => 'Disbursed';

  @override
  String get expenseKpiCommitted => 'Committed, unpaid';

  @override
  String get expenseKpiTotal => 'Total';

  @override
  String get expenseKpiBacklog => 'Left to pay';

  @override
  String expenseKpiBacklogOldest(String date) {
    return 'all dates · oldest from $date';
  }

  @override
  String get expenseKpiBacklogNone => 'no approved expense waiting';

  @override
  String expenseTrendCurrency(String currency, String variation) {
    return '$currency $variation%';
  }

  @override
  String expenseTrendVersus(String trends, String from, String to) {
    return '$trends vs $from – $to';
  }

  @override
  String get expenseTrendNotStarted => 'period not started yet';

  @override
  String get expenseTrendBeforeSchoolYear =>
      'nothing to compare before the school year';

  @override
  String get expenseTrendPreviousEmpty => 'nothing in the previous period';

  @override
  String get expensePaidOnNote =>
      'Disbursements count on the payment day, not the cash day: a payment made on a Sunday or after closing may differ by one day from the cash reports.';

  @override
  String get expenseCurrencyUsd => 'In dollars';

  @override
  String get expenseCurrencyCdf => 'In francs';

  @override
  String expenseCurrencyOther(String currency) {
    return 'In $currency';
  }

  @override
  String get expenseLegendDisbursed => 'Disbursed';

  @override
  String get expenseLegendCommitted => 'Committed';

  @override
  String get expenseBreakdownTotalSubtitle =>
      'Share of each item in the total, disbursed and committed. Tap an item to open it in the register.';

  @override
  String get expenseBreakdownEmpty =>
      'No expense in this currency over the period.';

  @override
  String expenseMiscAlert(int percent) {
    return '“Miscellaneous” weighs $percent% of the total: move these expenses to a specific item.';
  }

  @override
  String expenseInsightWhereCurrency(
    String currency,
    String types,
    int percent,
  ) {
    return '$currency: $types weigh $percent% of the total.';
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
      other: '$count approved expenses are waiting for payment',
      one: '1 approved expense is waiting for payment',
    );
    return '$_temp0, all dates, for $amounts. The oldest dates from $date: $number.';
  }

  @override
  String get expenseInsightBacklogNone =>
      'No approved expense is waiting for payment. No supplier arrears.';

  @override
  String get expenseInsightAsideTitle => 'Beside the total';

  @override
  String expenseAsidePending(String amounts) {
    return 'Awaiting decision, not in total: $amounts';
  }

  @override
  String expenseAsideTransfers(String amounts) {
    return 'Bank deposits, not in total: $amounts';
  }

  @override
  String expenseAsideAdvances(String amounts) {
    return 'Of which staff advances, included: $amounts';
  }

  @override
  String expenseAsideVisa(int toVisa, int flagged) {
    return 'Declarations: $toVisa to endorse, $flagged flagged';
  }

  @override
  String get expenseAsideNothing =>
      'No pending request, no bank deposit, no staff advance.';

  @override
  String expenseEvolutionCurrencyA11y(String currency, String detail) {
    return 'Expense trend $currency, $detail';
  }

  @override
  String expenseInsightWhereAll(String currency, String types) {
    return '$currency: the whole total goes to $types.';
  }

  @override
  String expenseBreakdownMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other items',
      one: '1 other item',
    );
    return '+ $_temp0 in the ring';
  }

  @override
  String expenseTrendCurrencyGap(String currency, String reason) {
    return '$currency: $reason';
  }

  @override
  String get bulletinsMenu => 'Report cards';

  @override
  String bulletinsStageLabel(int n) {
    return 'Stage $n';
  }

  @override
  String bulletinsDone(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count report cards issued',
      one: '1 report card issued',
      zero: 'no new report card',
    );
    return '$label sealed: $_temp0.';
  }

  @override
  String bulletinsDoneRange(String first, String last) {
    return 'No. $first to $last.';
  }

  @override
  String bulletinsDoneSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students already had a report card.',
      one: '1 student already had a report card.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsClosePreviousOpen(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'period': 'The previous term',
      'other': 'The previous stage',
    });
    return '$_temp0 is not sealed yet: close it first.';
  }

  @override
  String get bulletinsCloseUncertain =>
      'The server\'s answer did not arrive. The status has been reloaded: a started generation shows up; if the step is incomplete, resume it.';

  @override
  String get bulletinsCloseForbidden => 'Your account is not allowed to close.';

  @override
  String get bulletinsCloseRefused => 'The closing was refused.';

  @override
  String bulletinsListTitle(String label) {
    return 'Class report cards · $label';
  }

  @override
  String get bulletinsPrintClass => 'Print the whole class';

  @override
  String get bulletinsOpenBulletin => 'Open';

  @override
  String get bulletinsColPlace => 'Rank';

  @override
  String get bulletinsColStudent => 'Student';

  @override
  String get bulletinsColNumber => 'Report card no.';

  @override
  String get bulletinsNotRanked => 'Unranked';

  @override
  String get bulletinsNoUnitsTitle => 'No stage or term';

  @override
  String get bulletinsNoUnitsDescription =>
      'This class has no breakdown of the year yet: no report card can be sealed.';

  @override
  String get bulletinsPrintFailed =>
      'The PDF could not be obtained. Try again.';

  @override
  String get bulletinsNothingSealed => 'No sealed report card to print.';

  @override
  String get bulletinsViewerTitle => 'Report card';

  @override
  String get bulletinsRunningStarting => 'Starting the closing…';

  @override
  String bulletinsRunningLine(int done, int total) {
    return 'Generating: $done / $total. It continues on the server, even if you leave the screen.';
  }

  @override
  String get bulletinsRunningLost =>
      'Tracking lost the network; generation continues on the server. Retrying.';

  @override
  String get bulletinsCloseInterrupted =>
      'Generation was interrupted by a server restart. Report cards already sealed are kept: resume the closing for the missing students.';

  @override
  String get bulletinsCloseStalled =>
      'Generation stopped making progress. Report cards already sealed are kept: launch the closing again for the missing students.';

  @override
  String get bulletinsCloseBusy =>
      'The server is already generating many report cards. Nothing has started: try again in a few minutes.';

  @override
  String bulletinsOfflineCopy(String date) {
    return 'Offline: list from $date. Report cards already downloaded open without network.';
  }

  @override
  String get rtbStable => 'stable';

  @override
  String rtbDeltaPts(String delta) {
    return '$delta pts';
  }

  @override
  String get rtbStatutClosed => 'Closed';

  @override
  String get rtbStatutClosedGroup => 'Closed';

  @override
  String get rtbStatutCurrent => 'In progress';

  @override
  String get rtbStatutProvisional => 'Provisional';

  @override
  String get rtbStatutUpcoming => 'Upcoming';

  @override
  String rtbVersus(String delta, String versus) {
    return '$delta vs $versus';
  }

  @override
  String get rtbPickerCycle => 'Cycle';

  @override
  String get rtbPickerLevel => 'Level';

  @override
  String get rtbPickerClassroom => 'Class';

  @override
  String get rtbAllCycles => 'All cycles';

  @override
  String get rtbAllLevels => 'All levels';

  @override
  String get rtbAllClassrooms => 'All classes';

  @override
  String get rtbPalmares => 'Rankings';

  @override
  String rtbCloseCode(String code) {
    return 'Close $code';
  }

  @override
  String get rtbProvisionalTitle => 'Provisional.';

  @override
  String rtbProvisionalSomeOpen(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Some stages are not closed yet',
      'other': 'Some periods are not closed yet',
    });
    return '$_temp0';
  }

  @override
  String rtbProvisionalCurrent(String label) {
    return 'Entry for “$label” is in progress';
  }

  @override
  String rtbProvisionalCurrentPercent(String label, String percent) {
    return 'Entry for “$label” is in progress ($percent% of marks entered)';
  }

  @override
  String rtbProvisionalBody(String lead) {
    return '$lead. Averages and ranks will move until closing.';
  }

  @override
  String get rtbFigureEntry => 'Marks entered';

  @override
  String rtbPodiumPlace(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      '1': '1st',
      '2': '2nd',
      '3': '3rd',
      'other': '${place}th',
    });
    return '$_temp0';
  }

  @override
  String get rtbCloseDialogAfter => 'After closing:';

  @override
  String rtbCloseDialogReady(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Every class has its marks: the stage is ready.',
      'other': 'Every class has its marks: the period is ready.',
    });
    return '$_temp0';
  }

  @override
  String get rtbCancel => 'Cancel';

  @override
  String rtbPrepReady(int ready, int total) {
    return '$ready / $total classes ready';
  }

  @override
  String get rtbPrepAllClasses => 'All classes';

  @override
  String get rtbPrepAllReady => 'Every class is ready';

  @override
  String get rtbErrorNetworkTitle => 'No connection';

  @override
  String get rtbErrorNetworkMessage =>
      'Results are computed on the server. Check the connection, then try again.';

  @override
  String get rtbErrorUnauthorizedTitle => 'Session expired';

  @override
  String get rtbErrorUnauthorizedMessage => 'Sign in again to see the results.';

  @override
  String get rtbErrorForbiddenTitle => 'Restricted access';

  @override
  String get rtbErrorForbiddenMessage =>
      'The results dashboard is reserved for the management. Ask them if you need it.';

  @override
  String get rtbErrorServerTitle => 'The server could not answer';

  @override
  String get rtbErrorServerMessage =>
      'Computing the results failed. Try again in a moment.';

  @override
  String rtbErrorIncident(String code) {
    return 'Incident code: $code';
  }

  @override
  String get rtbRetry => 'Try again';

  @override
  String get rtbClosureNothing => 'Nothing to close.';

  @override
  String get rtbClosureRefused => 'Closing is not possible for now.';

  @override
  String get rtbClosureAllReady => 'Every class is ready.';

  @override
  String rtbReopenImpossible(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'This stage cannot be reopened.',
      'other': 'This period cannot be reopened.',
    });
    return '$_temp0';
  }

  @override
  String rtbReopenCode(String code) {
    return 'Reopen $code';
  }

  @override
  String rtbClosingStarting(String code) {
    return 'Closing $code: starting…';
  }

  @override
  String rtbClosingRunning(String code, int done, int total) {
    return 'Closing $code: $done / $total classes';
  }

  @override
  String rtbClosingPartial(String code, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refused classes',
      one: '1 refused class',
    );
    return '$code closed, except $_temp0.';
  }

  @override
  String rtbClosingDone(String code) {
    return '$code closed: marks locked, ranks frozen. Report cards and rankings are available.';
  }

  @override
  String get rtbClosingLost =>
      'No news from the server: trying again soon. Closing goes on on the server.';

  @override
  String rtbClosingRefusedClass(String classe, String reason) {
    return '$classe: $reason';
  }

  @override
  String rtbClosingStale(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The number of pupils without marks changed: $count pupils. Check, then start again.',
      one:
          'The number of pupils without marks changed: 1 pupil. Check, then start again.',
      zero:
          'The number of pupils without marks changed: there are none left. Start closing again.',
    );
    return '$_temp0';
  }

  @override
  String rtbClosingPreviousOpen(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'The previous stage is not closed: close it first.',
      'other': 'The previous period is not closed: close it first.',
    });
    return '$_temp0';
  }

  @override
  String rtbClosingNotStarted(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'This stage has not started yet.',
      'other': 'This period has not started yet.',
    });
    return '$_temp0';
  }

  @override
  String rtbClosingAlreadyClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'This stage is already closed.',
      'other': 'This period is already closed.',
    });
    return '$_temp0';
  }

  @override
  String rtbClosingForbidden(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'You are not allowed to close a stage.',
      'other': 'You are not allowed to close a period.',
    });
    return '$_temp0';
  }

  @override
  String get rtbClosingUncertain =>
      'No answer from the server: closing may have started. Start again: nothing will be done twice.';

  @override
  String get rtbClosingTaskFailed =>
      'Closing stopped on the server. Start it again: classes already closed stay closed.';

  @override
  String get rtbClosingRefused => 'Closing was refused.';

  @override
  String rtbHistoryCodeCycles(String code, String cycles) {
    return '$code ($cycles)';
  }

  @override
  String rtbHistoryClosed(String what, String day, String who) {
    return '$what closed on $day by $who';
  }

  @override
  String rtbHistoryReopened(String what, String day, String who) {
    return '$what reopened on $day by $who';
  }

  @override
  String rtbHistoryMotif(String base, String motif) {
    return '$base, reason: “$motif”';
  }

  @override
  String rtbReopenTitle(String code) {
    return 'Reopen $code';
  }

  @override
  String rtbReopenDelivered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count report cards were already handed over to families: those that change must be replaced by their corrected version.',
      one:
          '1 report card was already handed over to its family: if it changes, the corrected one must be handed over.',
    );
    return '$_temp0';
  }

  @override
  String get rtbReopenMotif => 'Reason';

  @override
  String rtbReopenMotifShort(int min) {
    return 'The reason must be at least $min characters long.';
  }

  @override
  String rtbReopenDone(String code) {
    return '$code reopened: entry resumes.';
  }

  @override
  String rtbReopenNotLast(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Only the last closed stage can be reopened.',
      'other': 'Only the last closed period can be reopened.',
    });
    return '$_temp0';
  }

  @override
  String rtbReopenPublished(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'A report card of this stage was published to parents: it can no longer be reopened.',
      'other':
          'A report card of this period was published to parents: it can no longer be reopened.',
    });
    return '$_temp0';
  }

  @override
  String rtbReopenForbidden(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'You are not allowed to reopen a stage.',
      'other': 'You are not allowed to reopen a period.',
    });
    return '$_temp0';
  }

  @override
  String get rtbReopenNetwork =>
      'No answer from the server. Try again: nothing will be done twice.';

  @override
  String rtbClosureAllClosedTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Every stage is closed',
      'other': 'Every period is closed',
    });
    return '$_temp0';
  }

  @override
  String get rtbClosureAllClosedText => 'The year\'s results are final.';

  @override
  String rtbClosureTitle(String libelle) {
    return 'Close: $libelle';
  }

  @override
  String rtbClosureTitleMany(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Closing stages',
      'other': 'Closing periods',
    });
    return '$_temp0';
  }

  @override
  String get rtbStudentsEmptyTitle => 'No pupil';

  @override
  String rtbStudentsEmptyMessage(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Nobody in this list for the chosen stage.',
      'other': 'Nobody in this list for the chosen period.',
    });
    return '$_temp0';
  }

  @override
  String get rtbStudentsMore => 'Show more';

  @override
  String get rtbStudentsLoading => 'Loading…';

  @override
  String rtbPalmaresNotClosedTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Stage not closed yet',
      'other': 'Period not closed yet',
    });
    return '$_temp0';
  }

  @override
  String get rtbEmptyTitle => 'No results yet';

  @override
  String get rtbEmptyMessage =>
      'No marks have been entered this year yet. Results will appear here as soon as the first marks are entered.';

  @override
  String get rtbEmptyAction => 'Open mark entry';

  @override
  String rtbUpdatingCopy(String date) {
    return 'Figures from $date, updating…';
  }

  @override
  String rtbOfflineCopy(String date) {
    return 'Offline: figures from $date. They will be updated when the network is back.';
  }

  @override
  String coteBandTitle(String classe, String etape) {
    return 'Class $classe · $etape';
  }

  @override
  String get coteBandTitleNoClass => 'No class open';

  @override
  String coteBandStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get coteBandStepShare => 'of the step entered';

  @override
  String coteBandPercent(String value) {
    return '$value%';
  }

  @override
  String get coteBandSaveIdle => 'Saved automatically';

  @override
  String get coteModeCourseTitle => 'By course';

  @override
  String get coteModeStudentTitle => 'By student';

  @override
  String coteStepPeriodLong(int numero) {
    String _temp0 = intl.Intl.pluralLogic(
      numero,
      locale: localeName,
      other: 'Period $numero',
      two: '2nd period',
      one: '1st period',
    );
    return '$_temp0';
  }

  @override
  String get coteStepExam => 'Exam';

  @override
  String coteStepExamOf(String group) {
    return 'Exam · $group';
  }

  @override
  String coteStepSaisi(String value) {
    return '$value% entered';
  }

  @override
  String coteStepSaisiExam(String value) {
    return '$value% entered · out of 2 × the maximum';
  }

  @override
  String get coteStepStatusClosed => 'Closed';

  @override
  String get coteStepStatusOpen => 'Open';

  @override
  String get coteStepStatusUpcoming => 'Upcoming';

  @override
  String coteClosedBannerLead(String etape) {
    return '$etape closed.';
  }

  @override
  String get coteClosedBannerText =>
      'Grades are locked. To correct them, the management reopens the stage from the dashboard.';

  @override
  String get coteClosedBannerAction => 'Dashboard';

  @override
  String get coteCourseListTitle => 'Courses';

  @override
  String coteCourseListDone(int done, int total) {
    return '$done / $total';
  }

  @override
  String coteCourseOutOf(int max) {
    return 'out of $max';
  }

  @override
  String coteCourseInvalidCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count out of range',
      one: '1 out of range',
    );
    return '$_temp0';
  }

  @override
  String get coteCourseDomainOther => 'Other courses';

  @override
  String get coteCourseHelpKey => 'Enter';

  @override
  String coteCourseNextEmptyShort(String name) {
    return 'Next empty cell · $name';
  }

  @override
  String coteCourseColNote(String etape, int max) {
    return '$etape · out of $max';
  }

  @override
  String get coteCourseStateEntered => 'Entered';

  @override
  String coteCourseCompleteGo(String next) {
    return 'Go to $next';
  }

  @override
  String get coteRibbonAverage => 'Average';

  @override
  String get coteRibbonHigh => 'Highest';

  @override
  String get coteRibbonLow => 'Lowest';

  @override
  String get coteRibbonBelow => 'Below half';

  @override
  String coteCourseCompleteLead(String branche) {
    return '$branche complete';
  }

  @override
  String coteCourseCompleteNext(String etape, String next) {
    return 'for $etape. Next course: $next';
  }

  @override
  String coteCourseCompleteAll(String etape) {
    return 'for $etape. Every course of the step is entered.';
  }

  @override
  String get rclTitle => 'Class results';

  @override
  String get rclPickCycle => 'Cycle';

  @override
  String get rclPickLevel => 'Level';

  @override
  String get rclChooseClassTitle => 'Choose a class';

  @override
  String get rclChooseClassMessage =>
      'Results are shown one class at a time: pick the cycle, the level, then the class.';

  @override
  String rclHeaderTitle(String classe, String cible) {
    return 'Class $classe · $cible';
  }

  @override
  String rclMotifStepsAhead(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre upcoming steps are not counted.',
      one: '1 upcoming step is not counted.',
    );
    return '$_temp0';
  }

  @override
  String rclMotifUnreturned(String libelle, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subjects not returned, counted as 0',
      one: '1 subject not returned, counted as 0',
    );
    return '$libelle: $_temp0';
  }

  @override
  String get rclFigureAverage => 'Class average';

  @override
  String get rclFigurePassRate => 'Pass rate';

  @override
  String get rclFigureRanked => 'Ranked students';

  @override
  String get rclFigureLevelPlace => 'Place in the level';

  @override
  String get rclExAequo => 'tied';

  @override
  String get rclTabRanking => 'Ranking';

  @override
  String get rclTabCourses => 'By subject';

  @override
  String get rclGirl => 'Girl';

  @override
  String get rclBoy => 'Boy';

  @override
  String get rclSearchInClass => 'Search this class';

  @override
  String get rclColStudent => 'Student';

  @override
  String get rclColAverage => 'Average';

  @override
  String get rclUnranked => 'Unranked';

  @override
  String get rclMentionPassable => 'Pass';

  @override
  String get rclMentionSatisfaction => 'Satisfactory';

  @override
  String get rclMentionDistinction => 'Distinction';

  @override
  String get rclMentionGrande => 'High distinction';

  @override
  String get rclMentionPlusGrande => 'Highest distinction';

  @override
  String get rclEmptyClassTitle => 'No student in this class';

  @override
  String get rclEmptyClassMessage =>
      'Check the chosen class or how classes are made up.';

  @override
  String get rclNoCourseTitle => 'No subject in the grading scheme';

  @override
  String get rclNoCourseMessage =>
      'This class\'s grading scheme has no subject.';

  @override
  String get rclClassNotFound =>
      'This class no longer exists or is not from this year.';

  @override
  String get rclFinderLabel => 'Find a student in the school';

  @override
  String get rclFinderTooShort => 'Type at least 2 letters';

  @override
  String rclFinderNone(String texte) {
    return 'No student matches “$texte”.';
  }

  @override
  String get rclFinderUnavailable =>
      'School-wide search requires permission to view classes.';

  @override
  String rclFinderClassLevel(String classe, String niveau) {
    return '$classe · $niveau';
  }

  @override
  String get rclPrintRanking => 'Print';

  @override
  String rclRankingDocTitle(String classe, String cible) {
    return 'Ranking · $classe · $cible';
  }

  @override
  String get rclRankingReference => 'Class ranking';

  @override
  String rclRankingReferenceNumber(String number) {
    return 'Ranking no. $number';
  }

  @override
  String rclSheetBack(String classe) {
    return 'Class $classe';
  }

  @override
  String rclSheetPosition(int index, int count) {
    return '$index / $count';
  }

  @override
  String get rclSheetPrevious => 'Previous student';

  @override
  String get rclSheetNext => 'Next student';

  @override
  String get rclSheetBulletin => 'Report card';

  @override
  String get rclSheetEvolution => 'Progress sheet';

  @override
  String get rclSheetGap => 'Gap to the class';

  @override
  String get rclSheetNotInClass => 'This student is no longer in this class.';

  @override
  String get rclBulletinSealed => 'Sealed report card';

  @override
  String get rclBulletinProvisional => 'Provisional report card';

  @override
  String get rclBulletinProvisionalNote =>
      'Provisional: no number or QR, grades may still change.';

  @override
  String get rclDocumentPreparing => 'Preparing the document…';

  @override
  String get rclDocumentForbidden =>
      'You are not allowed to issue this document.';

  @override
  String get rclDocumentBusy =>
      'The server is busy preparing documents. Try again in a moment.';

  @override
  String get rclDocumentFailed => 'The document could not be prepared.';

  @override
  String get rclDocumentOffline => 'Documents are prepared online.';

  @override
  String rclPercent(String value) {
    return '$value%';
  }

  @override
  String get rclColExam => 'Exam';

  @override
  String get rclColExamShort => 'Ex.';

  @override
  String get rclColEvolution => 'Trend';

  @override
  String get rclOpenEntryFull => 'Open grade entry';

  @override
  String get rclBelowThreshold => 'Below the pass mark';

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
    return 'Prize list · $scope · $cible';
  }

  @override
  String get rplStatusFinal => 'Final prize list';

  @override
  String get rplStatusProvisional => 'Provisional prize list';

  @override
  String rplClassTitle(String classe) {
    return 'Class $classe';
  }

  @override
  String rplBlockTitle(String classe, String niveau) {
    return 'Class $classe · $niveau';
  }

  @override
  String get rplBlockPrint => 'Print';

  @override
  String rplPlaceTied(String ordinal) {
    return '$ordinal tied';
  }

  @override
  String rplPlaceTiedShort(String ordinal) {
    return '$ordinal tied';
  }

  @override
  String get rplDecisionPass => 'Passes';

  @override
  String get rplDecisionRepeat => 'Repeats';

  @override
  String get rplUnrankedTitle => 'Unranked';

  @override
  String get rplOpenEntry => 'Open grade entry';

  @override
  String get rplDocumentReference => 'Prize list';

  @override
  String rplDocumentReferenceNumber(String number) {
    return 'Prize list no. $number';
  }

  @override
  String rplGridSortedChip(String branche) {
    return 'Sorted by $branche';
  }

  @override
  String rplGridDocumentTitle(String classe) {
    return 'Grade grid · Class $classe';
  }

  @override
  String get rplGridMention => 'Honour';

  @override
  String get rplGridClassAverage => 'Class average';

  @override
  String get rplGridBestNote => 'best grade in the subject';

  @override
  String rplGridBelow(int count) {
    return '$count below 50';
  }

  @override
  String get rplGridNoneBelow => 'none';

  @override
  String get rplGridPanelNote =>
      'grades out of the selection’s maximum, students in ranking order';

  @override
  String get rplGridHint =>
      'Tap a subject to rank the students in that subject.';

  @override
  String get rplGridBelowLegend => 'in red: below half';

  @override
  String rplGridUnranked(String selection) {
    return 'Unranked: no grade entered for $selection.';
  }

  @override
  String get rplGridAverageSub => 'and students below half';

  @override
  String get rplGridTotalSub => 'points';

  @override
  String rplCeremonyHeader(String classe) {
    return 'Prize list · Class $classe';
  }

  @override
  String get rplCeremonyQuit => 'Quit';

  @override
  String get rplCeremonyProclamation => 'Proclamation';

  @override
  String get rplCeremonyFirstToLast => 'First to last';

  @override
  String get rplCeremonyLastToFirst => 'Last to first';

  @override
  String get rplCeremonyPerStudent => 'Student by student';

  @override
  String get rplCeremonyPerMention => 'Honour by honour';

  @override
  String get rplCeremonyIncludeBelow =>
      'Also name students below the pass mark';

  @override
  String get rplCeremonyStart => 'Start';

  @override
  String get rplCeremonyKeys =>
      'Space or → to advance · ← to go back · Esc to quit';

  @override
  String get rplCeremonyBack => 'Back';

  @override
  String get rplCeremonyNext => 'Next';

  @override
  String rplCeremonyStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get rplCeremonyCongratulations => 'Congratulations to the winners';

  @override
  String get rplCeremonyEnd => 'End of the proclamation';

  @override
  String get recoverySettingsTitle => 'Debt recovery';

  @override
  String get recoverySettingsSubtitle =>
      'The \"in order\" rule the recovery dashboard proposes when it opens.';

  @override
  String recoverySettingsCurrent(String rule) {
    return 'Preselected rule: $rule.';
  }

  @override
  String get recoverySettingsCurrentNone =>
      'No rule received from the server: the dashboard opens on \"has paid something\".';

  @override
  String get recoverySettingsRuleLabel => 'A student is in order who…';

  @override
  String get recoverySettingsRuleFullySettled => 'has paid everything';

  @override
  String get recoverySettingsRuleExigibleSettled => 'has paid everything due';

  @override
  String get recoverySettingsHintFullySettled =>
      'Any remaining amount, due or not, means a reminder.';

  @override
  String get recoverySettingsHintExigibleSettled =>
      'Only instalments already due count; a student with nothing due yet is in order.';

  @override
  String get recoverySettingsSave => 'Save';

  @override
  String get recoverySettingsSaved => 'Recovery rule saved.';

  @override
  String get recoverySettingsErrorNetwork =>
      'No connection: the rule was not saved.';

  @override
  String get recoverySettingsErrorForbidden =>
      'You are not allowed to change this setting.';

  @override
  String get recoverySettingsErrorServer =>
      'The server did not save the rule. Try again later.';

  @override
  String configurationTariffRescheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count charges moved to the new due date.',
      one: '1 charge moved to the new due date.',
    );
    return '$_temp0';
  }

  @override
  String recoveryLiftTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lift $count marks',
      one: 'Lift the mark',
    );
    return '$_temp0';
  }

  @override
  String get recoveryLiftHint => 'The lift stays on record, with its reason.';

  @override
  String get recoveryLiftField => 'Reason for lifting';

  @override
  String get recoveryLiftRequired => 'Give the reason for lifting.';

  @override
  String get recoveryLiftConfirm => 'Lift';

  @override
  String get recoveryMarkSuspended => 'Send-home suspended: promise in force';

  @override
  String get recoveryPromiseSection => 'Payment promise';

  @override
  String get recoveryPromiseNone => 'No promise in force.';

  @override
  String recoveryPromiseFor(String date) {
    return 'Promised for $date';
  }

  @override
  String recoveryPromiseAmount(String amount) {
    return 'Promised amount: $amount';
  }

  @override
  String get recoveryPromiseStateInForce => 'In force';

  @override
  String get recoveryPromiseStateBroken => 'Promise not kept';

  @override
  String get recoveryPromiseStateKept => 'Kept';

  @override
  String get recoveryPromiseAdd => 'Record a promise';

  @override
  String get recoveryPromiseEdit => 'Edit the promise';

  @override
  String get recoveryPromiseCancel => 'Cancel the promise';

  @override
  String get recoveryPromiseDialogTitle => 'Payment promise';

  @override
  String get recoveryPromiseDialogHint =>
      'Until the date has passed, the student leaves the students to chase and their send-home mark is suspended.';

  @override
  String get recoveryPromiseDateLabel => 'Promised date';

  @override
  String get recoveryPromiseDateRequired => 'Choose the promised date.';

  @override
  String recoveryPromiseAmountLabel(String currency) {
    return 'Promised amount in $currency (optional)';
  }

  @override
  String get recoveryPromiseAmountInvalid => 'Unreadable amount.';

  @override
  String get recoveryPromiseNoteLabel => 'Note (optional)';

  @override
  String get recoveryPromiseSave => 'Save';

  @override
  String get recoveryPromiseSaved => 'Promise saved.';

  @override
  String get recoveryPromiseCancelled => 'Promise cancelled.';

  @override
  String get recoveryPromiseCancelField => 'Reason for cancelling (optional)';

  @override
  String get recoveryFollowUpErrorPast =>
      'The promised date has already passed.';

  @override
  String get recoveryFollowUpErrorReason =>
      'Give a reason of at most 200 characters.';

  @override
  String get recoveryFollowUpErrorStorage =>
      'The action could not be saved on this device.';

  @override
  String bulletinsBandTitle(String classe, String etape) {
    return 'Report cards · Class $classe · $etape';
  }

  @override
  String bulletinsBandTitleClass(String classe) {
    return 'Report cards · Class $classe';
  }

  @override
  String bulletinsBandStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: 'no students',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPrintShort => 'Print the class';

  @override
  String bulletinsPeriodOrdinal(int n) {
    return 'Period $n';
  }

  @override
  String bulletinsPeriodShort(int n) {
    return 'P$n';
  }

  @override
  String bulletinsTrimesterOrdinal(int n) {
    return 'Term $n';
  }

  @override
  String bulletinsTrimesterShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Term $n',
      one: 'Term 1',
    );
    return '$_temp0';
  }

  @override
  String bulletinsSemesterOrdinal(int n) {
    return 'Semester $n';
  }

  @override
  String bulletinsSemesterShort(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sem. $n',
      one: 'Sem. 1',
    );
    return '$_temp0';
  }

  @override
  String bulletinsStageShort(int n) {
    return 'S$n';
  }

  @override
  String bulletinsWithExamName(String etape) {
    return '$etape (with the exam)';
  }

  @override
  String get bulletinsStepsTitle => 'The steps of the year';

  @override
  String get bulletinsStepsRule =>
      'sealed in order; each sealing numbers the report cards and freezes their grades';

  @override
  String get bulletinsStepWithExam => 'with the exam';

  @override
  String get bulletinsStepSealed => 'Sealed';

  @override
  String bulletinsStepSealedOn(String date) {
    return 'Sealed $date';
  }

  @override
  String get bulletinsStepReady => 'Ready';

  @override
  String bulletinsStepIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incomplete',
      one: '1 incomplete',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsStepUpcoming => 'Upcoming';

  @override
  String bulletinsStepRunning(int done, int total) {
    return 'Sealing $done/$total';
  }

  @override
  String get bulletinsStepNextTag => 'To seal';

  @override
  String bulletinsNextLead(String etape) {
    return 'Next step to seal: $etape.';
  }

  @override
  String bulletinsNextIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incomplete report cards.',
      one: '1 incomplete report card.',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsNextReady => 'All its report cards are complete.';

  @override
  String get bulletinsNextPrepare => 'Prepare the sealing';

  @override
  String bulletinsPrepTitle(String etape) {
    return 'Before sealing · $etape';
  }

  @override
  String get bulletinsPrepSubtitle =>
      'What is still missing for complete report cards.';

  @override
  String get bulletinsPrepSubtitleReady => 'All grades are entered.';

  @override
  String bulletinsPrepCompleteOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'complete report cards out of $count',
      one: 'complete report card out of 1',
    );
    return '$_temp0';
  }

  @override
  String bulletinsPrepSeal(String etape) {
    return 'Seal the report cards · $etape';
  }

  @override
  String get bulletinsPrepSealFirstLead => 'Seal first: ';

  @override
  String get bulletinsPrepGoThere => 'Go there';

  @override
  String get bulletinsPrepOpenEntry => 'Open grade entry';

  @override
  String get bulletinsPrepByCourse => 'By course';

  @override
  String get bulletinsPrepByStudent => 'By student';

  @override
  String bulletinsPrepCourse(String cours, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$cours · $_temp0';
  }

  @override
  String bulletinsPrepCourseExam(String cours, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$cours · exam · $_temp0';
  }

  @override
  String bulletinsPrepCourseStageEval(String cours, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$cours · step test · $_temp0';
  }

  @override
  String bulletinsPrepNoGrade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students with no grade at all',
      one: '1 student with no grade at all',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPrepExamNote =>
      'The exam is not entered yet in these courses, for the whole class.';

  @override
  String bulletinsPrepMoreStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more students',
      one: 'and 1 more student',
    );
    return '$_temp0';
  }

  @override
  String bulletinsPrepAllReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No missing grade: the $count report cards are ready to be sealed.',
      one: 'No missing grade: the report card is ready to be sealed.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsSealedTitle(String etape) {
    return 'Sealed report cards · $etape';
  }

  @override
  String bulletinsSealedSubtitle(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbered report cards',
      one: '1 numbered report card',
    );
    return 'Sealed on $date · $_temp0 · grades frozen';
  }

  @override
  String bulletinsSealedRange(String first, String last) {
    return 'No. $first to $last';
  }

  @override
  String bulletinsSealedNumber(String number) {
    return 'No. $number';
  }

  @override
  String get bulletinsRemiseDelivered => 'Handed over';

  @override
  String bulletinsRemiseDeliveredOn(String date) {
    return 'Handed over on $date';
  }

  @override
  String get bulletinsRemisePending => 'Not handed over';

  @override
  String bulletinsListOrder(int classes, int unranked) {
    String _temp0 = intl.Intl.pluralLogic(
      classes,
      locale: localeName,
      other: '$classes ranked',
      one: '1 ranked',
      zero: 'none ranked',
    );
    String _temp1 = intl.Intl.pluralLogic(
      unranked,
      locale: localeName,
      other: '$unranked unranked',
      one: '1 unranked',
      zero: 'none unranked',
    );
    return 'In ranking order · $_temp0, $_temp1';
  }

  @override
  String get bulletinsListProvisional => 'provisional, “PROVISIONAL” watermark';

  @override
  String bulletinsFilterAll(int count) {
    return 'All $count';
  }

  @override
  String bulletinsFilterIncomplete(int count) {
    return 'Incomplete $count';
  }

  @override
  String bulletinsFilterPending(int count) {
    return 'Not handed over $count';
  }

  @override
  String bulletinsFilterDelivered(int count) {
    return 'Handed over $count';
  }

  @override
  String get bulletinsFilterEmpty => 'No report card matches this filter.';

  @override
  String get bulletinsColState => 'Delivery';

  @override
  String get bulletinsSelectAll => 'Select all';

  @override
  String bulletinsSelectStudent(String name) {
    return 'Select the report card of $name';
  }

  @override
  String bulletinsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPrintSelection => 'Print the selection';

  @override
  String get bulletinsMarkDelivered => 'Mark as handed over';

  @override
  String get bulletinsCancelDelivery => 'Undo the handover';

  @override
  String get bulletinsClearSelection => 'Cancel';

  @override
  String get bulletinsRowComplete => 'Complete';

  @override
  String bulletinsRowMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missing grades',
      one: '1 missing grade',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsRowNoGrade => 'No grade';

  @override
  String bulletinsSealEyebrow(String classe) {
    return 'Sealing · Class $classe';
  }

  @override
  String bulletinsSealTitle(String etape) {
    return 'Seal the report cards · $etape';
  }

  @override
  String get bulletinsSealAfter => 'After sealing:';

  @override
  String bulletinsSealNumbered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '**$count report cards** get',
      one: '**1 report card** gets',
    );
    return '$_temp0 a **number**, a date and a verification QR code;';
  }

  @override
  String bulletinsSealFrozen(String classe, String etape) {
    return 'the grades of class $classe ($etape) are **locked**, and the ranks frozen;';
  }

  @override
  String get bulletinsSealReopen =>
      'to correct afterwards, management reopens the step on the dashboard: a **corrected report card** replaces the old one.';

  @override
  String bulletinsSealIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incomplete report cards',
      one: '1 incomplete report card',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsSealAck =>
      'Seal anyway: a missing grade counts as 0 in the average and the ranking.';

  @override
  String bulletinsSealConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seal the $count report cards',
      one: 'Seal the report card',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPrevious => 'Previous report card';

  @override
  String get bulletinsNext => 'Next report card';

  @override
  String bulletinsPosition(int index, int total) {
    return '$index / $total';
  }

  @override
  String get bulletinsOfficial => 'Official report card';

  @override
  String get bulletinsProvisional => 'Provisional report card';

  @override
  String bulletinsClassLabel(String classe) {
    return 'class $classe';
  }

  @override
  String get bulletinsPrintOne => 'Print the report card';

  @override
  String get bulletinsDocumentFailed => 'The report card could not be opened.';

  @override
  String get bulletinsEditionsTitle => 'The versions of this report card';

  @override
  String bulletinsEditionSealedOn(String date) {
    return 'sealed on $date';
  }

  @override
  String get bulletinsEditionCurrent => 'current';

  @override
  String get bulletinsEditionSuspended => 'suspended (step reopened)';

  @override
  String get bulletinsEditionReplaced => 'replaced';

  @override
  String bulletinsEditionViewerTitle(String number) {
    return 'Report card $number';
  }

  @override
  String bulletinsDoneRectified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corrected report cards.',
      one: '1 corrected report card.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsDoneKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unchanged report cards, kept with their number.',
      one: '1 unchanged report card, kept with its number.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsRemiseDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count report cards marked as handed over.',
      one: '1 report card marked as handed over.',
      zero: 'No report card marked as handed over.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsRemiseCancelled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count handovers undone.',
      one: '1 handover undone.',
      zero: 'No handover undone.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsRemiseNotToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count handovers were made on another day: they can no longer be undone.',
      one: '1 handover was made on another day: it can no longer be undone.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsRemiseRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count report cards are no longer sealed (step reopened).',
      one: '1 report card is no longer sealed (step reopened).',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsRemiseFailed =>
      'The handover could not be saved. Try again.';

  @override
  String get bulletinsRemiseForbidden =>
      'Your account is not allowed to mark a report card as handed over.';

  @override
  String get bulletinsSelectionNotSealed =>
      'A selected report card is no longer sealed (step reopened): the list has been reloaded.';

  @override
  String get bulletinsNoStudentToPrint => 'No student to print in this class.';

  @override
  String get bulletinsSealedHelpLead =>
      'A sealed report card cannot be changed. To correct a grade, the management reopens the step on the ';

  @override
  String get bulletinsSealedHelpLink => 'dashboard';

  @override
  String get bulletinsSealedHelpTail =>
      ' ; the new sealing produces a **corrected report card** (number followed by \"-R1\").';

  @override
  String bulletinsFilledTo(String kind, String etape) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'other': 'filled in through $etape',
    });
    return '$_temp0';
  }

  @override
  String bulletinsFilledToExam(String kind, String etape) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'other': 'filled in through the $etape exam',
    });
    return '$_temp0';
  }

  @override
  String bulletinsPrintTooMany(int max) {
    return 'Print at most $max report cards at a time, or the whole class.';
  }

  @override
  String get bulletinsNoCourseTitle => 'No subject in the grading scheme';

  @override
  String get bulletinsNoCourseMessage =>
      'This class\'s grading scheme has no subject: its report cards cannot be composed.';

  @override
  String insTdbOvertitle(String year) {
    return 'Enrolment · school year $year';
  }

  @override
  String insTdbHeadcountUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'students enrolled',
      one: 'student enrolled',
    );
    return '$_temp0';
  }

  @override
  String insTdbAddedToday(String count) {
    return '+$count today';
  }

  @override
  String insTdbAddedWeek(String count) {
    return '+$count this week';
  }

  @override
  String insTdbAsOf(String date) {
    return 'as of $date';
  }

  @override
  String get insTdbGaugeGirls => 'Girls';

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
      other: '$girls girls',
      one: '1 girl',
    );
    String _temp1 = intl.Intl.pluralLogic(
      boysCount,
      locale: localeName,
      other: '$boys boys',
      one: '1 boy',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get insTdbGaugeNew => 'New students';

  @override
  String insTdbGaugeNewDetail(String newCount, String former) {
    return '$newCount new · $former returning';
  }

  @override
  String get insTdbGaugeComplete => 'Complete files';

  @override
  String insTdbGaugeCompleteDetail(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown files to complete',
      one: '1 file to complete',
      zero: 'no file to complete',
    );
    return '$_temp0';
  }

  @override
  String insTdbPercent(String value) {
    return '$value%';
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
    return '$count students enrolled for $year, as of $date. $girls% girls, $newPercent% new students, $complete% complete files.';
  }

  @override
  String insTdbOffline(String date, String time) {
    return 'Offline · figures from $date at $time. Exports wait for the network.';
  }

  @override
  String get insTdbTabOverview => 'Overview';

  @override
  String get insTdbTabOverviewShort => 'Overview';

  @override
  String get insTdbTabStudents => 'Students';

  @override
  String get insTdbTabReenrollment => 'Re-enrolment';

  @override
  String get insTdbTabsLabel => 'Dashboard sections';

  @override
  String get insTdbRefreshFailed =>
      'The dashboard could not be refreshed; the figures shown are the previous ones.';

  @override
  String get insTdbToProcessTitle => 'To process';

  @override
  String insTdbToProcessSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items, most urgent first. Tap an item to see the students concerned.',
      one: '1 item. Tap it to see the students concerned.',
    );
    return '$_temp0';
  }

  @override
  String get insTdbNothingToProcess =>
      'Nothing to process: every file is complete.';

  @override
  String insTdbPointNoGuardian(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown students without a guardian',
      one: '1 student without a guardian',
    );
    return '$_temp0';
  }

  @override
  String get insTdbPointNoGuardianDetail =>
      'No number: no payment reminders, no parent portal.';

  @override
  String insTdbPointReenrollment(int count, String shown, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown students from $year not yet re-enrolled',
      one: '1 student from $year not yet re-enrolled',
    );
    return '$_temp0';
  }

  @override
  String insTdbPointReenrollmentDetail(String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
      zero: 'today',
    );
    return 'Automatically marked “Not re-enrolled” on $date, $_temp0.';
  }

  @override
  String get insTdbPointReenrollmentNoDate =>
      'Last year’s students who have not come back yet.';

  @override
  String insTdbPointIncomplete(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown files to complete',
      one: '1 file to complete',
    );
    return '$_temp0';
  }

  @override
  String insTdbPointIncompleteDetail(String list) {
    return 'Missing: $list. These students are billed as usual.';
  }

  @override
  String insTdbGapInline(String label, String count) {
    return '$label ($count)';
  }

  @override
  String get insTdbGapGuardianInline => 'guardian';

  @override
  String get insTdbGapAddressInline => 'address';

  @override
  String get insTdbGapPreviousYearInline => 'previous year';

  @override
  String get insTdbGapFirstNameInline => 'first name';

  @override
  String get insTdbGapBirthDateInline => 'date of birth';

  @override
  String get insTdbGapBirthPlaceInline => 'place of birth';

  @override
  String get insTdbGapNationalityInline => 'nationality';

  @override
  String get insTdbGapGuardian => 'Guardian';

  @override
  String get insTdbGapGuardianHint => 'no guardian with a valid number';

  @override
  String get insTdbGapAddress => 'Address';

  @override
  String get insTdbGapAddressHint => 'municipality or district missing';

  @override
  String get insTdbGapPreviousYear => 'Previous year';

  @override
  String get insTdbGapPreviousYearHint => 'last year’s school and class';

  @override
  String get insTdbGapFirstName => 'First name';

  @override
  String get insTdbGapFirstNameHint => 'the student’s first name';

  @override
  String get insTdbGapBirthDate => 'Date of birth';

  @override
  String get insTdbGapBirthDateHint => 'the student’s date of birth';

  @override
  String get insTdbGapBirthPlace => 'Place of birth';

  @override
  String get insTdbGapNationality => 'Nationality';

  @override
  String get insTdbGapBirthPlaceHint => 'the student’s place of birth';

  @override
  String get insTdbGapNationalityHint => 'the student’s nationality';

  @override
  String insTdbPointDrafts(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown enrolments started on this device, not yet confirmed',
      one: '1 enrolment started on this device, not yet confirmed',
    );
    return '$_temp0';
  }

  @override
  String get insTdbPointDraftsDetail =>
      'Drafts to finish in First enrolment. These students are not counted yet.';

  @override
  String insTdbPointArrears(int count, String shown, String year) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown students with arrears from $year',
      one: '1 student with arrears from $year',
    );
    return '$_temp0';
  }

  @override
  String insTdbPointArrearsDetail(String amounts) {
    return '$amounts in total. Arrears do not block re-enrolment.';
  }

  @override
  String get insTdbLastYear => 'last year';

  @override
  String insTdbPointDeactivated(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown deactivated students',
      one: '1 deactivated student',
    );
    return '$_temp0';
  }

  @override
  String get insTdbPointDeactivatedDetail =>
      'Still enrolled, but out of roll calls, grades and future billing.';

  @override
  String get insTdbSeeStudents => 'See the students';

  @override
  String get insTdbSeeFiles => 'See the files';

  @override
  String get insTdbSeeDrafts => 'See the drafts';

  @override
  String get insTdbSeeReenrollment => 'See re-enrolment';

  @override
  String get insTdbMissingShow => 'What is missing, in detail';

  @override
  String get insTdbMissingHide => 'Hide the detail';

  @override
  String get insTdbMissingNote =>
      'One file can miss several pieces of information: the numbers do not add up.';

  @override
  String get insTdbClassesTitle => 'Headcount by class';

  @override
  String insTdbClassesSubtitle(String count) {
    return 'The $count enrolled students, by cycle. Unfold a cycle to see its classes; tap a class to see its students.';
  }

  @override
  String get insTdbExpandAll => 'Unfold all';

  @override
  String get insTdbCollapseAll => 'Fold all';

  @override
  String get insTdbColCycleClass => 'Cycle and class';

  @override
  String get insTdbColCycleClassShort => 'Cycle · class';

  @override
  String get insTdbColGirls => 'Girls';

  @override
  String get insTdbColBoys => 'Boys';

  @override
  String get insTdbColTotal => 'Headcount';

  @override
  String get insTdbColNew => 'New';

  @override
  String get insTdbColFormer => 'Returning';

  @override
  String get insTdbColIncomplete => 'To complete';

  @override
  String get insTdbColNoGuardian => 'No guardian';

  @override
  String get insTdbColArrears => 'Arrears';

  @override
  String insTdbCycleClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes',
      one: '1 class',
    );
    return '$_temp0';
  }

  @override
  String insTdbCycleMeta(String classes, int percent) {
    return '$classes · $percent %';
  }

  @override
  String get insTdbUnassigned => 'Not assigned';

  @override
  String get insTdbUnassignedHint => 'students without a class';

  @override
  String get insTdbSchoolTotal => 'School total';

  @override
  String get insTdbSchoolTotalShort => 'School';

  @override
  String insTdbSchoolGirls(String count, int percent) {
    return '$count girls · $percent %';
  }

  @override
  String insTdbSchoolBoys(String count, int percent) {
    return '$count boys · $percent %';
  }

  @override
  String get insTdbClassesNarrowNote =>
      'New, returning and files by class: on a wider screen, or in the export.';

  @override
  String insTdbMirrorA11y(String girls, String boys) {
    return '$girls girls, $boys boys';
  }

  @override
  String get insTdbNone => '—';

  @override
  String insTdbCycleA11y(String label, String classes, String total) {
    return '$label, $classes, headcount $total';
  }

  @override
  String insTdbClassA11y(String name, String total) {
    return '$name, headcount $total. See its students.';
  }

  @override
  String get insTdbClassesExportRef => 'Headcount by class and gender';

  @override
  String insTdbExportRefNumber(String number) {
    return 'Document $number';
  }

  @override
  String get insTdbExportsOffline => 'Exports wait for the network.';

  @override
  String get insTdbRhythmTitle => 'Enrolment pace';

  @override
  String insTdbRhythmHourly(String date) {
    return 'Hour by hour, $date';
  }

  @override
  String insTdbRhythmDaily(String from, String to) {
    return 'Day by day, from $from to $to';
  }

  @override
  String insTdbRhythmWeekly(String date) {
    return 'Week by week since $date';
  }

  @override
  String insTdbRhythmTodayRelief(String text) {
    return '$text · today highlighted';
  }

  @override
  String insTdbRhythmWeekRelief(String text) {
    return '$text · current week highlighted';
  }

  @override
  String get insTdbPeriodToday => 'Today';

  @override
  String get insTdbPeriodWeek => 'This week';

  @override
  String get insTdbPeriodMonth => 'This month';

  @override
  String get insTdbPeriodOpening => 'Since opening';

  @override
  String get insTdbPeriodCustom => 'Custom period';

  @override
  String get insTdbPeriodLabel => 'Period';

  @override
  String get insTdbLegendNew => 'New students';

  @override
  String get insTdbLegendFormer => 'Returning students';

  @override
  String get insTdbLegendHeadcount => 'School headcount (right scale)';

  @override
  String get insTdbFigureEnrolled => 'Enrolled';

  @override
  String get insTdbFigureNew => 'New';

  @override
  String get insTdbFigureFormer => 'Returning';

  @override
  String get insTdbLatestTitle => 'Latest enrolments';

  @override
  String get insTdbLatestNew => 'New student';

  @override
  String get insTdbLatestFormer => 'Returning student';

  @override
  String get insTdbLatestNone => 'None in this period.';

  @override
  String insTdbSeePeriod(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See the $shown enrolments of the period',
      one: 'See the enrolment of the period',
    );
    return '$_temp0';
  }

  @override
  String get insTdbRhythmEmpty => 'No enrolment in this period.';

  @override
  String insTdbUnknownHour(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown enrolments with no known time',
      one: '1 enrolment with no known time',
    );
    return '$_temp0';
  }

  @override
  String insTdbHourLabel(int hour) {
    return '${hour}h';
  }

  @override
  String insTdbTimeLabel(String hour, String minute) {
    return '$hour:$minute';
  }

  @override
  String insTdbChartA11y(String count, String headcount) {
    return 'Enrolment pace: $count enrolments in the period, school headcount $headcount.';
  }

  @override
  String insTdbTipNew(String count) {
    return 'New: $count';
  }

  @override
  String insTdbTipFormer(String count) {
    return 'Returning: $count';
  }

  @override
  String insTdbTipHeadcount(String count) {
    return 'Headcount at the end: $count';
  }

  @override
  String insTdbWeekLabel(int n) {
    return 'Wk $n';
  }

  @override
  String insTdbWeekTip(int n, String date) {
    return 'Wk $n · week of $date';
  }

  @override
  String get insTdbRhythmFailed => 'The pace could not be read.';

  @override
  String get insTdbRetry => 'Retry';

  @override
  String get insTdbDayMon => 'Mon';

  @override
  String get insTdbDayLongMon => 'Monday';

  @override
  String get insTdbDayTue => 'Tue';

  @override
  String get insTdbDayLongTue => 'Tuesday';

  @override
  String get insTdbDayWed => 'Wed';

  @override
  String get insTdbDayLongWed => 'Wednesday';

  @override
  String get insTdbDayThu => 'Thu';

  @override
  String get insTdbDayLongThu => 'Thursday';

  @override
  String get insTdbDayFri => 'Fri';

  @override
  String get insTdbDayLongFri => 'Friday';

  @override
  String get insTdbDaySat => 'Sat';

  @override
  String get insTdbDayLongSat => 'Saturday';

  @override
  String get insTdbDaySun => 'Sun';

  @override
  String get insTdbDayLongSun => 'Sunday';

  @override
  String insTdbDayLabel(String weekday, int day) {
    return '$weekday $day';
  }

  @override
  String insTdbLongDayWithWeekday(String weekday, String date) {
    return '$weekday $date';
  }

  @override
  String get insTdbStudentsTitle => 'Student list';

  @override
  String get insTdbStudentsHint =>
      'Most recently enrolled first · tap a student to open their file';

  @override
  String insTdbStudentsSubtitle(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$shown students · most recently enrolled first · tap a student to open their file',
      one:
          '1 student · most recently enrolled first · tap a student to open their file',
    );
    return '$_temp0';
  }

  @override
  String insTdbStudentsSubtitleOf(int count, String shown, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$shown students of $total · most recently enrolled first · tap a student to open their file',
      one:
          '1 student of $total · most recently enrolled first · tap a student to open their file',
    );
    return '$_temp0';
  }

  @override
  String get insTdbStudentsExportRef => 'List of enrolled students';

  @override
  String get insTdbSearchLabel => 'Search';

  @override
  String get insTdbSearchHint => 'Student or guardian';

  @override
  String get insTdbFilterClass => 'Class';

  @override
  String get insTdbFilterType => 'Type';

  @override
  String get insTdbFilterGender => 'Gender';

  @override
  String get insTdbFilterDossier => 'File';

  @override
  String get insTdbFilterMissing => 'Missing';

  @override
  String get insTdbFilterGuardian => 'Guardian';

  @override
  String get insTdbFilterArrears => 'Arrears';

  @override
  String get insTdbAll => 'All';

  @override
  String get insTdbAllFeminine => 'All';

  @override
  String get insTdbGenderGirl => 'Girl';

  @override
  String get insTdbGenderBoy => 'Boy';

  @override
  String get insTdbDossierComplete => 'Complete';

  @override
  String get insTdbDossierIncomplete => 'To complete';

  @override
  String get insTdbDossierDeactivated => 'Deactivated';

  @override
  String get insTdbGuardianWith => 'With guardian';

  @override
  String get insTdbGuardianWithout => 'No guardian';

  @override
  String get insTdbArrearsWith => 'With arrears';

  @override
  String get insTdbArrearsUpToDate => 'Up to date';

  @override
  String insTdbChipSearch(String text) {
    return '“$text”';
  }

  @override
  String get insTdbChipGirls => 'Girls';

  @override
  String get insTdbChipBoys => 'Boys';

  @override
  String get insTdbChipComplete => 'Complete files';

  @override
  String get insTdbChipIncomplete => 'Files to complete';

  @override
  String get insTdbChipDeactivated => 'Deactivated students';

  @override
  String insTdbChipMissing(String gap) {
    return 'Missing: $gap';
  }

  @override
  String get insTdbChipToday => 'Enrolled today';

  @override
  String get insTdbChipWeek => 'Enrolled this week';

  @override
  String get insTdbChipMonth => 'Enrolled this month';

  @override
  String get insTdbChipOpening => 'Enrolled since opening';

  @override
  String get insTdbChipPeriod => 'Enrolled in the period';

  @override
  String insTdbChipOn(String date) {
    return 'Enrolled on $date';
  }

  @override
  String insTdbChipRange(String from, String to) {
    return 'Enrolled from $from to $to';
  }

  @override
  String get insTdbRemoveFilter => 'Remove this filter';

  @override
  String get insTdbClearAll => 'Clear all';

  @override
  String get insTdbStudentsEmpty =>
      'No student matches these criteria. Remove a filter.';

  @override
  String insTdbStudentsRange(int from, int to, int total) {
    return '$from–$to of $total students';
  }

  @override
  String get insTdbColStudent => 'Student';

  @override
  String get insTdbColClassroom => 'Class';

  @override
  String get insTdbColType => 'Type';

  @override
  String get insTdbColGuardian => 'Guardian';

  @override
  String get insTdbColDossier => 'File';

  @override
  String insTdbOpenFile(String name) {
    return 'Open $name’s file';
  }

  @override
  String insTdbEnrolledGirl(String date) {
    return 'Girl · enrolled on $date';
  }

  @override
  String insTdbEnrolledBoy(String date) {
    return 'Boy · enrolled on $date';
  }

  @override
  String insTdbEnrolledOn(String date) {
    return 'Enrolled on $date';
  }

  @override
  String insTdbMissingList(String list) {
    return 'Missing: $list';
  }

  @override
  String insTdbArrearsLine(String amount) {
    return 'Arrears: $amount';
  }

  @override
  String get insTdbNoClass => 'No class';

  @override
  String get insTdbReRateTitle => 'Re-enrolment rate';

  @override
  String insTdbReRateSubtitle(String previous, String current) {
    return 'Students of $previous back in $current';
  }

  @override
  String insTdbReCountdown(int days) {
    return 'D – $days';
  }

  @override
  String get insTdbReToday => 'Today';

  @override
  String get insTdbRePassed => 'Switch done';

  @override
  String insTdbReCountdownText(String date) {
    return 'On $date, students still pending will automatically become “Not re-enrolled”. Adjourned students will not.';
  }

  @override
  String insTdbRePassedText(String date) {
    return 'On $date, students still pending became “Not re-enrolled”. Adjourned students did not.';
  }

  @override
  String get insTdbReNoDeadline =>
      'No date is set for the switch to “Not re-enrolled”.';

  @override
  String insTdbReRateA11y(int percent) {
    return '$percent% of last year’s students re-enrolled';
  }

  @override
  String get insTdbReSituationsTitle => 'Where last year’s students stand';

  @override
  String get insTdbReSituationsSubtitle =>
      'Each expected student is in exactly one of these three situations.';

  @override
  String get insTdbReExpected => 'Expected';

  @override
  String insTdbReExpectedHint(String previous) {
    return 'students of $previous, final class excluded';
  }

  @override
  String get insTdbReReenrolled => 'Re-enrolled';

  @override
  String insTdbReReenrolledHint(int percent) {
    return '$percent% of expected';
  }

  @override
  String get insTdbRePending => 'Not yet re-enrolled';

  @override
  String get insTdbReNotReenrolled => 'Not re-enrolled';

  @override
  String get insTdbReToChaseHint => 'to follow up';

  @override
  String get insTdbReAdjourned => 'Adjourned';

  @override
  String get insTdbReAdjournedHint => 'second session · counted apart';

  @override
  String get insTdbReClassesTitle => 'Re-enrolment by class';

  @override
  String get insTdbReClassesSubtitle =>
      'Last year’s class, this year’s target class. Green from 80%, red below 60%. Tap a class to see its students to follow up.';

  @override
  String insTdbReClassRatio(int reenrolled, int expected) {
    return '$reenrolled/$expected';
  }

  @override
  String insTdbReClassToChase(int count) {
    return '$count to follow up';
  }

  @override
  String insTdbReClassAdjourned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adjourned',
      one: '1 adjourned',
    );
    return '$_temp0';
  }

  @override
  String get insTdbReNoClass => 'No class last year';

  @override
  String insTdbReClassA11y(String from, String to, int percent, String detail) {
    return '$from, to $to: $percent% re-enrolled, $detail';
  }

  @override
  String get insTdbRePendingTitle => 'To follow up';

  @override
  String insTdbRePendingSubtitle(int count, String shown, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shown students',
      one: '1 student',
      zero: 'No student',
    );
    return '$_temp0 · $status';
  }

  @override
  String get insTdbRePendingStatus => 'not yet re-enrolled';

  @override
  String get insTdbReNotReenrolledStatus => 'not re-enrolled';

  @override
  String insTdbRePendingInClass(String text, String className) {
    return '$text · $className';
  }

  @override
  String get insTdbReOpenModule => 'Open Re-enrolment';

  @override
  String get insTdbRePendingPill => 'Not yet re-enrolled';

  @override
  String get insTdbReNotReenrolledPill => 'Not re-enrolled';

  @override
  String insTdbRePendingLine(String level, String year, String target) {
    return '$level in $year → $target';
  }

  @override
  String insTdbRePendingLineNoTarget(String level, String year) {
    return '$level in $year';
  }

  @override
  String get insTdbNoStudentsTitle => 'No students enrolled yet';

  @override
  String get insTdbNoStudentsOpen => 'Open First enrolment';

  @override
  String insTdbNoStudentsBody(String year) {
    return 'Enrolments for $year will appear here from the first one.';
  }

  @override
  String get insTdbReNothingTitle => 'No re-enrolment to follow';

  @override
  String get insTdbReNothingBody =>
      'Last year is not in Eteelo yet: re-enrolment will be followed here from next year.';

  @override
  String get insTdbRePendingEmpty => 'No student to follow up.';

  @override
  String get insTdbRePendingEmptyClass =>
      'No student to follow up in this class.';

  @override
  String get insTdbRePendingExportRef => 'Students to follow up';

  @override
  String get feTitle => 'First enrollment';

  @override
  String feSchoolYear(String year) {
    return 'School year $year';
  }

  @override
  String get feNewEnrollment => 'New enrollment';

  @override
  String get feSearchTitle => 'Find a student';

  @override
  String get feSearchSubtitle =>
      'By cycle and level, then last name, middle name and first name. Press Enter to search.';

  @override
  String get feCycle => 'Cycle';

  @override
  String get feAllCycles => 'All cycles';

  @override
  String get feLevel => 'Level';

  @override
  String get feAllLevels => 'All levels';

  @override
  String get feDossier => 'File';

  @override
  String get feAllDossiers => 'All files';

  @override
  String get feDossierDraft => 'Draft';

  @override
  String get feDossierComplete => 'Complete';

  @override
  String get feDossierIncomplete => 'To complete';

  @override
  String get feDossierWithoutGuardian => 'No guardian';

  @override
  String get feDossierDeactivated => 'Deactivated';

  @override
  String get feLastName => 'Last name';

  @override
  String get feSurname => 'Middle name';

  @override
  String get feFirstName => 'First name';

  @override
  String get feSearchAction => 'Search';

  @override
  String get feMoreCriteria => 'Student ID, enrollment period';

  @override
  String get feLessCriteria => 'Fewer criteria';

  @override
  String get feMatricule => 'Student ID';

  @override
  String get feEnrolled => 'Enrolled';

  @override
  String get fePeriodYear => 'Whole year';

  @override
  String get fePeriodWeek => 'This week';

  @override
  String get fePeriodDay => 'Today';

  @override
  String get feCriteria => 'Criteria:';

  @override
  String get feClearAll => 'Clear all';

  @override
  String feChip(String label, String value) {
    return '$label $value';
  }

  @override
  String feChipRemove(String label) {
    return 'Remove the $label criterion';
  }

  @override
  String get feLists => 'Lists';

  @override
  String get feList => 'List';

  @override
  String get feListAll => 'All students';

  @override
  String get feListDrafts => 'Drafts to finish';

  @override
  String get feListComplete => 'Complete files';

  @override
  String get feListIncomplete => 'Files to complete';

  @override
  String get feListWithoutGuardian => 'No guardian';

  @override
  String get feListDeactivated => 'Deactivated';

  @override
  String get feGapGuardian => 'Guardian';

  @override
  String get feGapAddress => 'Address';

  @override
  String get feGapPreviousYear => 'Previous year';

  @override
  String get feGapFirstName => 'First name';

  @override
  String get feGapBirthDate => 'Date of birth';

  @override
  String get feGapBirthPlace => 'Place of birth';

  @override
  String get feGapNationality => 'Nationality';

  @override
  String get feListsFooter =>
      'Files to complete are enrolled and billed as usual.';

  @override
  String feListWithCount(String label, String count) {
    return '$label · $count';
  }

  @override
  String feStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: '0 students',
    );
    return '$_temp0';
  }

  @override
  String feMatchCount(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students of $total',
      one: '1 student of $total',
      zero: '0 students of $total',
    );
    return '$_temp0';
  }

  @override
  String get feSearching => 'Searching…';

  @override
  String get feListDraftsHint => 'enrollments started, not yet confirmed';

  @override
  String get feListIncompleteHint => 'enrolled and billed as usual';

  @override
  String get feNewestFirst => 'Most recent first';

  @override
  String get feViewList => 'List';

  @override
  String get feViewByLevel => 'By class';

  @override
  String get feSortBy => 'Sort by';

  @override
  String get feSortNewest => 'Most recent';

  @override
  String get feSortMatricule => 'Student ID';

  @override
  String get feSortName => 'Name';

  @override
  String get feSortClassroom => 'Class';

  @override
  String get feSearchExpand => 'Expand the search';

  @override
  String get feSearchCollapse => 'Collapse the search';

  @override
  String get feColMatricule => 'Student ID';

  @override
  String get feColStudentClass => 'Student · class';

  @override
  String get feColStudentFull => 'Student · ID · class';

  @override
  String get feColStudent => 'Student';

  @override
  String get feColClassroom => 'Class';

  @override
  String get feColGuardian => 'Guardian';

  @override
  String get feColDossier => 'File';

  @override
  String get feColFees => 'Fees for the year';

  @override
  String get feColActions => 'Actions';

  @override
  String get feGirl => 'Girl';

  @override
  String get feBoy => 'Boy';

  @override
  String feAge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get feFirstNameMissing => 'first name to complete';

  @override
  String get feNoClassroom => 'No level chosen';

  @override
  String feDraftStep(int step, int total) {
    return 'Draft · step $step/$total';
  }

  @override
  String get feStartedToday => 'started today';

  @override
  String get feStartedYesterday => 'started yesterday';

  @override
  String feStartedDaysAgo(int count) {
    return 'started $count days ago';
  }

  @override
  String get feResume => 'Resume';

  @override
  String get fePrintSheet => 'Print the enrollment form';

  @override
  String get feDeactivate => 'Deactivate the student';

  @override
  String get feSeeFile => 'Open the file';

  @override
  String get feAlreadyDeactivated => 'Student deactivated';

  @override
  String feSelectRow(String name) {
    return 'Select $name';
  }

  @override
  String get feSelectPage => 'Select all on this page';

  @override
  String fePageRange(String from, String to, String total) {
    return '$from–$to of $total';
  }

  @override
  String get feEmptyTitle => 'No student enrolled yet';

  @override
  String get feEmptyBody =>
      'Start with a first enrollment: the wizard guides you step by step.';

  @override
  String get feNoMatchTitle => 'No student matches';

  @override
  String get feNoMatchBodyIdentity =>
      'Check the student ID or the spelling. If the student is not registered yet, enroll them.';

  @override
  String get feNoMatchBodyOther => 'Remove a criterion or choose another list.';

  @override
  String get feEnrollThis => 'Enroll this student';

  @override
  String get feClearCriteria => 'Clear the criteria';

  @override
  String feGroupDrafts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drafts',
      one: '1 draft',
    );
    return '$_temp0';
  }

  @override
  String feGroupIncomplete(int count) {
    return '$count to complete';
  }

  @override
  String feGroupWithoutGuardian(int count) {
    return '$count without guardian';
  }

  @override
  String feGroupToggle(String level, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$level: $_temp0';
  }

  @override
  String feSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students selected',
      one: '1 student selected',
    );
    return '$_temp0';
  }

  @override
  String get feSelectionPrint => 'Print the forms';

  @override
  String feSelectionDeactivate(int count) {
    return 'Deactivate ($count)';
  }

  @override
  String get feSelectionCancel => 'Cancel';

  @override
  String get feSheetsTooMany => '100 forms at most per print';

  @override
  String get feSelectionExportTooMany => '500 students at most per export';

  @override
  String get feNeedsNetwork => 'Available online only';

  @override
  String feSheetsWaitingSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count forms are waiting for their enrollment to be sent',
      one: '1 form is waiting for its enrollment to be sent',
    );
    return '$_temp0';
  }

  @override
  String feSheetsNotCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files still in progress cannot be printed',
      one: '1 file still in progress cannot be printed',
    );
    return '$_temp0';
  }

  @override
  String get feSheetsTitle => 'Enrollment forms';

  @override
  String feSheetsReference(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count forms',
      one: '1 form',
    );
    return '$_temp0';
  }

  @override
  String feExportTitle(String list) {
    return 'First enrollment — $list';
  }

  @override
  String get feExportSelectionTitle => 'First enrollment — selection';

  @override
  String get feExportReference => 'Student list';

  @override
  String feExportReferenceNumber(String number) {
    return 'Document no. $number';
  }

  @override
  String feExportNotIncluded(int count) {
    return 'Drafts and enrollments not yet sent ($count) are not included';
  }

  @override
  String get feDocRefusedTitle => 'No form was printed';

  @override
  String feDocRefusedBody(String names) {
    return 'These files cannot be printed yet: $names. Remove them from the selection, then print again.';
  }

  @override
  String get feDocBusyTitle => 'A document is already being prepared';

  @override
  String get feDocBusy => 'Wait a few seconds, then try again.';

  @override
  String get feDocNetworkTitle => 'No connection';

  @override
  String get feDocNetwork =>
      'The document is prepared on the server: reconnect the tablet, then try again.';

  @override
  String get feDocUnauthorizedTitle => 'Session expired';

  @override
  String get feDocUnauthorized => 'Sign in again to prepare this document.';

  @override
  String get feDocForbiddenTitle => 'Access denied';

  @override
  String get feDocForbidden =>
      'Your account is not allowed to produce this document.';

  @override
  String get feDocServerTitle => 'The document could not be prepared';

  @override
  String get feDocServer =>
      'The server did not respond as expected. Try again in a moment.';

  @override
  String feDocIncident(String code) {
    return 'Reference: $code';
  }

  @override
  String get feDeactivateInProgress =>
      'File still in progress: it can be deactivated once completed';

  @override
  String get feReadFailedTitle => 'The list could not be read';

  @override
  String get feReadFailed =>
      'The tablet could not read its enrollments. Try again; if it persists, restart the app.';

  @override
  String feSelectionUnsentNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enrollments not yet sent may be missing',
      one: '1 enrollment not yet sent may be missing',
    );
    return '$_temp0';
  }

  @override
  String get feHideDeactivated => 'Hide deactivated';

  @override
  String feHideDeactivatedCount(int count) {
    return '($count)';
  }

  @override
  String get fePageSizeShow => 'Show';

  @override
  String get fePageSizePerPage => 'per page';

  @override
  String get fePageSizeLabel => 'Students per page';

  @override
  String feBornFemale(String date) {
    return 'born $date';
  }

  @override
  String feBornMale(String date) {
    return 'born $date';
  }

  @override
  String get feDiscardDraftTooltip => 'Delete this draft';

  @override
  String feDiscardDraftSemantic(String student) {
    return 'Delete the draft of $student';
  }

  @override
  String get feDiscardDraftTitle => 'Delete this draft?';

  @override
  String get feDiscardDraftLead =>
      'What was entered is erased: identity, address, guardians and attachments. This cannot be undone.';

  @override
  String feDiscardDraftStopped(
    String level,
    int step,
    int total,
    String stepName,
  ) {
    return '$level · stopped at step $step of $total · $stepName';
  }

  @override
  String get feDiscardDraftNoCharge =>
      'The student was not yet on the roll: nothing is billed, nothing is to be refunded.';

  @override
  String get feDiscardDraftKeep => 'Keep the draft';

  @override
  String get feDiscardDraftAction => 'Delete the draft';

  @override
  String feDiscardDraftDone(String student) {
    return 'Draft of $student deleted.';
  }

  @override
  String get feDiscardDraftFailed =>
      'The draft could not be deleted. Try again.';

  @override
  String get feDiscardDraftGone =>
      'This draft can no longer be deleted: it was confirmed or deleted in the meantime. The list is up to date.';

  @override
  String feLevelShown(String level) {
    return 'Class $level shown, sorted by name.';
  }

  @override
  String get asstModeNew => 'First enrollment · new';

  @override
  String get asstModeDraft => 'First enrollment · draft';

  @override
  String get asstModeConfirmed => 'First enrollment · confirmed';

  @override
  String get asstNewStudent => 'New student';

  @override
  String get asstStepIdentity => 'Identity';

  @override
  String get asstStepAddress => 'Address';

  @override
  String get asstStepPreviousYear => 'Previous year';

  @override
  String get asstStepTarget => 'Requested class';

  @override
  String get asstStepGuardians => 'Guardians';

  @override
  String get asstStepAttachments => 'Documents';

  @override
  String get asstStepFees => 'Fees';

  @override
  String get asstStepReview => 'Review';

  @override
  String get asstOptional => 'optional';

  @override
  String asstStepEyebrow(int n, String step) {
    return 'Step $n of 6 · $step';
  }

  @override
  String asstStepSemantics(int n, String step, String status) {
    return 'Step $n, $step, $status';
  }

  @override
  String get asstStepStatusDone => 'done';

  @override
  String get asstStepStatusCurrent => 'current';

  @override
  String get asstStepStatusLocked => 'not reached yet';

  @override
  String get asstStepStatusOpen => 'reached';

  @override
  String get asstTitleIdentity => 'Who are you enrolling?';

  @override
  String get asstTitleAddress => 'Where does the student live?';

  @override
  String get asstTitlePreviousYear => 'Where was the student last year?';

  @override
  String get asstTitleTarget => 'Which class are you enrolling them in?';

  @override
  String get asstTitleGuardians => 'Who looks after the student?';

  @override
  String get asstTitleAttachments => 'Which documents did the family bring?';

  @override
  String get asstTitleFees => 'What the year will cost';

  @override
  String get asstTitleReview => 'Is everything right?';

  @override
  String get asstHelpIdentity =>
      'As on the birth certificate. The first name and the photo can wait.';

  @override
  String get asstHelpAddress =>
      'Optional: useful to reach the family and for statistics by municipality.';

  @override
  String get asstHelpPreviousYear =>
      'Optional: used to suggest the right class and to follow new students.';

  @override
  String get asstHelpTarget =>
      'Required: the class sets the headcount and the fee schedule.';

  @override
  String get asstHelpGuardians =>
      'Optional, but without a guardian number: no payment reminders and no parent portal. First look for a parent the school already knows.';

  @override
  String get asstHelpAttachments =>
      'Optional: birth certificate, report cards… as a photo or a PDF. They can be added later.';

  @override
  String get asstHelpFees =>
      'Based on the requested class. Tell the parent before confirming.';

  @override
  String get asstHelpReview =>
      'Read it through with the parent, then confirm. The form is signed after confirmation.';

  @override
  String get asstCancel => 'Cancel';

  @override
  String get asstPrevious => 'Previous';

  @override
  String get asstContinue => 'Continue';

  @override
  String get asstSkipStep => 'Skip this step';

  @override
  String get asstSkip => 'Skip';

  @override
  String get asstConfirm => 'Confirm the enrollment';

  @override
  String get asstConfirming => 'Confirming…';

  @override
  String asstMissing(String list) {
    return 'Missing: $list.';
  }

  @override
  String get asstMissingLastName => 'last name';

  @override
  String get asstMissingSurname => 'middle name';

  @override
  String get asstMissingDateOfBirth => 'date of birth';

  @override
  String get asstBirthDateUnknown => 'Date of birth unknown';

  @override
  String get asstBirthPlaceUnknown => 'Place of birth unknown';

  @override
  String get asstBirthDateToComplete => 'To be completed';

  @override
  String get asstMissingBirthPlace => 'place of birth';

  @override
  String get asstMissingNationality => 'nationality';

  @override
  String get asstMissingGender => 'gender';

  @override
  String get asstMissingFirstName => 'first name';

  @override
  String get asstMissingPreviousYear => 'previous year';

  @override
  String get asstMissingGuardianPhone => 'guardian number';

  @override
  String get asstErrorTarget => 'Choose the cycle, then the class.';

  @override
  String get asstErrorRate => 'The average goes from 0 to 100.';

  @override
  String get asstErrorGuardians =>
      'A phone number is incomplete or already used by another parent.';

  @override
  String get asstErrorBlockedByConfirm =>
      'Complete this step before confirming.';

  @override
  String get asstErrorConfirm =>
      'Confirmation failed: check the connection, then try again. The draft is kept.';

  @override
  String get asstSaveIdle =>
      'The draft is saved as soon as the last name and middle name are entered.';

  @override
  String get asstSaveIdleShort => 'No draft yet';

  @override
  String get asstSaving => 'Saving the draft…';

  @override
  String get asstSavingShort => 'Saving…';

  @override
  String asstSavedAt(String time) {
    return 'Draft saved at $time';
  }

  @override
  String asstSavedAtShort(String time) {
    return 'Draft · $time';
  }

  @override
  String get asstSavedOnOpen => 'Draft saved when opened';

  @override
  String get asstSaveFailed => 'Draft not saved: retrying automatically.';

  @override
  String get asstSaveFailedShort => 'Not saved';

  @override
  String get asstPreviewTitle => 'File preview';

  @override
  String get asstPreviewMatricule => 'Student ID';

  @override
  String get asstPreviewMatriculeLater => 'on confirmation';

  @override
  String get asstPreviewYearFees => 'Fees for the year';

  @override
  String get asstPreviewGuardian => 'Guardian';

  @override
  String get asstPreviewGuardianNone => 'none';

  @override
  String get asstPreviewBorn => 'Born on';

  @override
  String get asstPreviewComplete => 'complete';

  @override
  String get asstPreviewNoFirstName => 'no first name';

  @override
  String get asstPreviewLater => 'to complete later';

  @override
  String get asstPreviewFirstSchool => 'first schooling';

  @override
  String get asstPreviewToChoose => 'to choose';

  @override
  String get asstPreviewClassToChoose => 'class to choose';

  @override
  String get asstPreviewWithNumber => 'with number';

  @override
  String get asstPreviewNoNumber => 'no reminders, no parent portal';

  @override
  String asstPreviewIssues(String list) {
    return 'missing: $list';
  }

  @override
  String asstPreviewRemaining(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n required items left before confirming.',
      one: '1 required item left before confirming.',
    );
    return '$_temp0';
  }

  @override
  String asstPreviewRemainingShort(int n) {
    return '$n required';
  }

  @override
  String get asstPreviewConfirmable =>
      'Can be confirmed now: the file will be “Enrolled — to complete”, and the student billed normally.';

  @override
  String get asstPreviewReady => 'Complete file: ready to confirm.';

  @override
  String get asstPreviewExpand => 'Show the file preview';

  @override
  String get asstPreviewCollapse => 'Hide the file preview';

  @override
  String get asstLeaveTitle => 'Leave the enrollment?';

  @override
  String get asstLeaveKept =>
      'Nothing is lost: what you entered is kept as a draft.';

  @override
  String get asstLeaveWhere =>
      'Resume it later from First enrollment › Drafts to finish.';

  @override
  String get asstLeaveHeadcount =>
      'The student does not count in the headcount until the enrollment is confirmed.';

  @override
  String get asstLeaveKeepAction => 'Leave, resume later';

  @override
  String get asstLeaveStay => 'Keep entering';

  @override
  String get asstLeaveSaving => 'Saving in progress…';

  @override
  String get asstLeaveSavingAction => 'Leave anyway';

  @override
  String get asstLeaveLostNoDraftHint =>
      'Enter at least the last name and middle name to keep a draft.';

  @override
  String get asstLeaveLostFailedHint =>
      'Stay on the page: the draft saves again as soon as the connection is back.';

  @override
  String get asstLeaveLostTitle => 'Leave without saving?';

  @override
  String get asstLeaveLostWill => 'Will be lost:';

  @override
  String get asstLeaveLostAction => 'Leave and lose everything';

  @override
  String get asstLeaveLostNoDraft =>
      'No draft exists yet: it is created as soon as the last name and middle name are entered.';

  @override
  String get asstLeaveLostFailed =>
      'The draft could not be saved: the connection is down.';

  @override
  String get asstPreviousSchoolName => 'School name';

  @override
  String get asstPreviousAcademicYear => 'School year';

  @override
  String get asstPreviousCycle => 'Cycle';

  @override
  String get asstPreviousLevel => 'Class';

  @override
  String get asstPreviousRate => 'Average obtained (%)';

  @override
  String get asstPreviousRank => 'Rank in class';

  @override
  String get asstPreviousPassed => 'Did they pass their year?';

  @override
  String get asstPreviousPassedYes => 'Yes, passed';

  @override
  String get asstPreviousPassedNo => 'No, repeating';

  @override
  String asstTargetProposal(String previous, String proposed) {
    return 'Last year in $previous: we suggest $proposed.';
  }

  @override
  String get asstTargetRestore => 'Use the suggestion again';

  @override
  String get asstTargetYear => 'School year';

  @override
  String get asstTargetCycle => 'Cycle';

  @override
  String get asstTargetLevel => 'Class';

  @override
  String get asstTargetChooseCycleFirst => 'Choose the cycle first';

  @override
  String get asstTargetFrozen =>
      'Reactivation: the student gets this year’s class back.';

  @override
  String get asstFeesDueAtEnrollment => 'Due at enrollment';

  @override
  String asstFeesYearTotal(String level) {
    return 'Total for the year · $level';
  }

  @override
  String asstFeesSchedule(String cycle, String year) {
    return '$cycle $year schedule';
  }

  @override
  String get asstFeesNote =>
      'Amounts set by the school for this cycle: they cannot be changed here. Payment is made at the cash desk after confirmation.';

  @override
  String get asstFeesEmpty => 'No fee is set for this class.';

  @override
  String get asstFeesNoTarget => 'Choose the requested class first.';

  @override
  String get asstFeesReadFailed => 'The fee schedule could not be read.';

  @override
  String get asstFeesWithheld => 'Your account cannot see the fee schedule.';

  @override
  String get asstFeesDetail => 'See the detail';

  @override
  String get asstReviewEdit => 'Edit';

  @override
  String get asstReviewComplete => 'Complete';

  @override
  String asstReviewFees(String due, String total, String cycle) {
    return '$due due at enrollment · $total for the year ($cycle)';
  }

  @override
  String get asstReviewNone => '—';

  @override
  String asstReviewDocuments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n documents',
      one: '1 document',
      zero: 'no document',
    );
    return '$_temp0';
  }

  @override
  String get asstDoneTitle => 'Enrollment confirmed';

  @override
  String get asstDoneComplete =>
      'Complete file. The student is in the class headcount and billed according to the schedule.';

  @override
  String asstDoneToComplete(String list) {
    return 'File saved “to complete”: missing $list. The student is in the headcount and billed normally.';
  }

  @override
  String get asstDoneMatriculeWaiting => 'Student ID being assigned…';

  @override
  String get asstDoneMatriculeAtSync => 'Student ID assigned at sync';

  @override
  String get asstDoneCash => 'Collect the enrollment fees';

  @override
  String asstDoneCashHint(String amount) {
    return '$amount · enrollment fees';
  }

  @override
  String get asstDoneCashNoFees => 'no enrollment fee';

  @override
  String get asstDonePrint => 'Print the enrollment form';

  @override
  String get asstDonePrintHint => 'to be signed by the parent';

  @override
  String get asstDonePrintWaiting => 'available after sync';

  @override
  String get asstDoneOpen => 'Open the student’s file';

  @override
  String get asstDoneOpenHint => 'view or edit';

  @override
  String get asstDoneNew => 'New enrollment';

  @override
  String get asstDoneNewHint => 'next student at the desk';

  @override
  String get asstDoneBack => 'Back to the list';

  @override
  String get asstLoadFailed => 'The draft could not be read.';

  @override
  String get asstClose => 'Close';

  @override
  String get asstSex => 'Gender';

  @override
  String get asstDateOfBirth => 'Date of birth';

  @override
  String get asstDateInvalid => 'Date as dd/mm/yyyy, not in the future.';

  @override
  String get asstOpenCalendar => 'Open the calendar';

  @override
  String get asstRequiredLegend => '* Required fields';

  @override
  String asstStepEyebrowOptional(int n, String step) {
    return 'Step $n of 6 · $step · optional';
  }

  @override
  String asstTargetRecap(String year, String cycle, String total) {
    return 'Year $year · $cycle schedule: $total per year';
  }

  @override
  String asstTargetRecapNoFees(String year) {
    return 'Year $year · no fee set for this class';
  }

  @override
  String get asstFeesDueHint => 'enrollment fees';

  @override
  String asstReviewBorn(String date, String place, String nationality) {
    return 'Born on $date in $place · $nationality';
  }

  @override
  String get asstReviewNoGuardian =>
      'No guardian: no payment reminders, no parent portal.';

  @override
  String get asstReviewAttachmentsTitle => 'Attachments';

  @override
  String get asstReviewToCompleteLabel => 'File “to complete”:';

  @override
  String asstReviewToCompleteRest(String list) {
    return 'missing $list. You can confirm now: the student joins the headcount and is billed normally.';
  }

  @override
  String get asstLoadFailedHint => 'Go back to the list and reopen it.';

  @override
  String asstLeaveSummary(String level, int n, int total, String step) {
    return '$level · stopped at step $n of $total · $step';
  }

  @override
  String asstLeaveSavedPill(String time) {
    return 'Saved at $time';
  }

  @override
  String get asstLeaveSavingPill => 'Saving…';

  @override
  String get asstLeaveNotSavedPill => 'Not saved';

  @override
  String get asstLeaveWhereLead => 'Resume it later from ';

  @override
  String get asstLeaveWherePath => 'First enrollment › Drafts to finish';

  @override
  String get asstDocsBirthHint => 'or substitute judgment';

  @override
  String get asstDocsReportsTitle => 'Report cards of past classes';

  @override
  String asstDocsReportsHint(String level) {
    return 'One report card per class, based on the requested class ($level).';
  }

  @override
  String get asstDocsReportsNone =>
      'No past class in this cycle: no report card to ask for.';

  @override
  String get asstDocsOtherHint =>
      'attendance certificate, leaving certificate…';

  @override
  String get asstDocsToBring => 'To bring';

  @override
  String get asstDocsFile => 'File';

  @override
  String get asstDocsNote =>
      'On a tablet, “Take a photo” opens the camera. Missing documents can be added later from the student file.';

  @override
  String get asstDocsPickFile => 'Choose a file';

  @override
  String asstReviewBornGender(
    String gender,
    String date,
    String place,
    String nationality,
  ) {
    return 'Born on $date in $place · $nationality';
  }

  @override
  String asstReviewBirthLine(String state) {
    return 'Birth certificate: $state';
  }

  @override
  String get asstReviewBirthProvided => 'provided';

  @override
  String asstReviewReportsLine(int filled, int total) {
    return 'Report cards: $filled of $total';
  }

  @override
  String get asstReviewBirthReceived => 'received';

  @override
  String get asstDoneOpenHintToComplete => 'to complete later';

  @override
  String asstReturningTitle(String name) {
    return '$name is already a student of the school, deactivated';
  }

  @override
  String asstReturningDeactivatedOn(String date) {
    return 'Deactivated on $date';
  }

  @override
  String get asstReturningReactivateHint =>
      'To avoid creating a second student, attach this enrollment to their file: student number, history, grades and payments are kept, and the student is reactivated on confirmation.';

  @override
  String get asstReturningReenrollHint =>
      'To avoid creating a second student, attach this enrollment to their file: student number and history are kept, and the student is re-enrolled this year on confirmation.';

  @override
  String get asstReturningAttach => 'Attach to their file';

  @override
  String get asstReturningNotSame => 'This is not the same student';

  @override
  String get asstReturningNeedsDirection =>
      'Only the management can reactivate a student: call them to attach this file.';

  @override
  String asstReturningAttachedReactivate(String name) {
    return 'Attached to $name’s file: student number and history kept, reactivated on confirmation.';
  }

  @override
  String asstReturningAttachedReenroll(String name) {
    return 'Attached to $name’s file: student number and history kept, re-enrolled on confirmation.';
  }

  @override
  String get asstReturningNotOnTablet =>
      'This year’s file is not on the tablet yet: synchronise, then try again.';

  @override
  String get asstReturningAttachFailed => 'Attaching failed. Try again.';

  @override
  String get asstReturningReactivationFailed =>
      'The reactivation could not be saved: reactivate the student from their file.';

  @override
  String get asstReviewAttachedReactivate =>
      'Attached file · reactivated on confirmation';

  @override
  String get asstReviewAttachedReenroll =>
      'Attached file · re-enrolled on confirmation';

  @override
  String asstDoneAnnounce(String name, String matricule) {
    return 'Enrolment confirmed · $name · $matricule';
  }

  @override
  String get pdModeLabel => 'First enrollment · student file';

  @override
  String get pdSheet => 'Enrollment form';

  @override
  String get pdSheetShort => 'Form';

  @override
  String get pdStatusComplete => 'Enrolled · file complete';

  @override
  String get pdStatusIncomplete => 'Enrolled — to complete';

  @override
  String get pdStatusDeactivated => 'Deactivated';

  @override
  String get pdNewStudent => 'New student';

  @override
  String get pdFormerStudent => 'Returning student';

  @override
  String pdYear(String year) {
    return 'Year $year';
  }

  @override
  String get pdNoPhoto => 'no photo';

  @override
  String pdPhotoOf(String name) {
    return 'Photo of $name';
  }

  @override
  String get pdLandmarkAge => 'Age';

  @override
  String pdAgeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
      zero: 'under a year',
    );
    return '$_temp0';
  }

  @override
  String pdBornOn(String gender, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'born $dateString';
  }

  @override
  String get pdLandmarkGuardian => 'Main guardian';

  @override
  String get pdGuardianNone => 'None';

  @override
  String get pdGuardianNoneHint => 'no reminders, no parent portal';

  @override
  String get pdLandmarkFees => 'Fees for the year';

  @override
  String pdFeesDue(String amount) {
    return '$amount due';
  }

  @override
  String get pdFeesUpToDate => 'Up to date';

  @override
  String pdFeesPaidOf(String paid, String total) {
    return '$paid paid of $total';
  }

  @override
  String get pdLandmarkAttachments => 'Attachments';

  @override
  String get pdAttachBirthReceived => 'Certificate: received';

  @override
  String get pdAttachBirthMissing => 'Certificate: to bring';

  @override
  String pdAttachReportCardsOf(int count, int expected) {
    return 'Report cards: $count of $expected';
  }

  @override
  String pdAttachReportCardsCount(int count) {
    return 'Report cards: $count';
  }

  @override
  String get pdCall => 'Call';

  @override
  String pdCallName(String name) {
    return 'Call $name';
  }

  @override
  String get pdTodoTitle => 'To complete';

  @override
  String get pdTodoBody => 'The student is enrolled and billed as usual.';

  @override
  String get pdTodoNoGuardian =>
      'No guardian: no payment reminders, no parent portal.';

  @override
  String get pdTodoAddGuardian => 'Add a guardian';

  @override
  String pdTodoComplete(String gap) {
    return 'Complete: $gap';
  }

  @override
  String get pdGapFirstName => 'first name';

  @override
  String get pdGapBirthDate => 'date of birth';

  @override
  String get pdGapBirthPlace => 'place of birth';

  @override
  String get pdGapNationality => 'nationality';

  @override
  String get pdGapCivilStatus => 'civil status';

  @override
  String get pdGapAddress => 'address';

  @override
  String get pdGapPreviousYear => 'previous year';

  @override
  String get pdGapGuardian => 'guardian';

  @override
  String get pdTodoHintFirstName => 'Student’s first name';

  @override
  String get pdTodoHintBirthDate => 'Student’s date of birth';

  @override
  String get pdTodoHintBirthPlace => 'Student’s place of birth';

  @override
  String get pdTodoHintNationality => 'Student’s nationality';

  @override
  String get pdTodoHintAddress => 'Municipality and neighbourhood';

  @override
  String get pdTodoHintPreviousYear => 'Last year’s school and class';

  @override
  String get pdTodoHintGuardian => 'A guardian with a valid number';

  @override
  String get pdSectionIdentity => 'Student identity';

  @override
  String get pdSectionAddress => 'Address';

  @override
  String get pdSectionSchooling => 'Schooling';

  @override
  String get pdSectionGuardians => 'Parents and guardians';

  @override
  String get pdSectionAttachments => 'Attachments';

  @override
  String get pdSectionAttachmentsHint => 'Optional; photo or PDF file';

  @override
  String get pdSectionFees => 'Fees for the year';

  @override
  String pdSectionFeesHint(String cycle) {
    return '$cycle fee schedule · payments and receipts are in the student account (Finance)';
  }

  @override
  String get pdSectionFeesHintNoCycle =>
      'Payments and receipts are in the student account (Finance)';

  @override
  String get pdSectionIncomplete => 'Incomplete section';

  @override
  String get pdEdit => 'Edit';

  @override
  String get pdAdd => 'Add';

  @override
  String pdEditSection(String section) {
    return 'Edit: $section';
  }

  @override
  String get pdFieldLastName => 'Last name';

  @override
  String get pdFieldSurname => 'Middle name';

  @override
  String get pdFieldFirstName => 'First name';

  @override
  String get pdFieldBirthDate => 'Date of birth';

  @override
  String get pdFieldBirthPlace => 'Place of birth';

  @override
  String get pdFieldSex => 'Gender';

  @override
  String get pdFieldNationality => 'Nationality';

  @override
  String get pdFieldMatricule => 'Student number';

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
  String get pdSexBoy => 'Boy';

  @override
  String get pdSexGirl => 'Girl';

  @override
  String get pdEmpty => '—';

  @override
  String get pdToComplete => 'To complete';

  @override
  String get pdFieldCity => 'City';

  @override
  String get pdFieldDistrict => 'District';

  @override
  String get pdFieldMunicipality => 'Municipality';

  @override
  String get pdFieldNeighborhood => 'Neighbourhood';

  @override
  String get pdFieldAddressLine => 'Address line';

  @override
  String get pdEmptyAddress => 'Add the municipality and neighbourhood';

  @override
  String pdEmptyAddressCity(String city) {
    return 'city: $city';
  }

  @override
  String get pdFirstSchooling => 'First schooling';

  @override
  String get pdEmptyPreviousYear => 'Add the previous year';

  @override
  String get pdEmptyGuardianHint =>
      'no number: no payment reminders, no parent portal';

  @override
  String get pdNotProvided => 'not provided';

  @override
  String pdPreviousYearEyebrow(String year) {
    return 'Previous year · $year';
  }

  @override
  String get pdPreviousYearEyebrowNoYear => 'Previous year';

  @override
  String get pdAverage => 'Average';

  @override
  String get pdRank => 'Rank';

  @override
  String pdRankValue(int rank) {
    return '#$rank';
  }

  @override
  String get pdYearResult => 'Year';

  @override
  String get pdValidated => 'passed';

  @override
  String get pdNotValidated => 'not passed';

  @override
  String pdPercent(String value) {
    return '$value%';
  }

  @override
  String pdTargetEyebrow(String year) {
    return 'Requested class · $year';
  }

  @override
  String pdEnrolledOn(String gender, String date) {
    return 'Enrolled on $date';
  }

  @override
  String pdEnrolledOnBy(String gender, String date, String agent) {
    return 'Enrolled on $date by $agent';
  }

  @override
  String pdGuardianRolePrimary(String relation) {
    return '$relation · main';
  }

  @override
  String get pdAttachBirth => 'Birth certificate';

  @override
  String get pdAttachReportCards => 'Report cards';

  @override
  String get pdAttachOther => 'Other document';

  @override
  String pdAttachFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get pdAttachRefused => 'refused by the server';

  @override
  String get pdFeesPaid => 'Paid';

  @override
  String get pdFeesRemaining => 'Balance due';

  @override
  String pdFeesOn(String total) {
    return 'of $total';
  }

  @override
  String pdFeeLinePaid(String amount) {
    return '$amount paid';
  }

  @override
  String get pdFeeStatePaid => 'Paid';

  @override
  String get pdFeeStatePartial => 'Partial';

  @override
  String get pdFeeStateUnpaid => 'To pay';

  @override
  String get pdFeesUnavailable => 'Fee schedule unavailable';

  @override
  String get pdFeesUnavailableHint => 'The rest of the file remains readable.';

  @override
  String get pdRetry => 'Retry';

  @override
  String pdArrears(String label, String amount) {
    return 'Arrears $label: $amount due';
  }

  @override
  String pdArrearsNoLabel(String amount) {
    return 'Arrears: $amount due';
  }

  @override
  String get pdHistoryTitle => 'History';

  @override
  String get pdHistConfirmed => 'Enrollment confirmed';

  @override
  String get pdHistRecordedIncomplete => 'Recorded as to complete';

  @override
  String pdHistMissing(String gaps) {
    return 'missing: $gaps';
  }

  @override
  String pdHistEdited(String sections) {
    return 'File edited: $sections';
  }

  @override
  String get pdHistClassChanged => 'Class changed';

  @override
  String get pdHistDeactivated => 'Student deactivated';

  @override
  String get pdHistReactivated => 'Student reactivated';

  @override
  String get pdHistPhoto => 'ID photo added';

  @override
  String pdHistDocument(String kind) {
    return 'Document added: $kind';
  }

  @override
  String pdHistFee(String amount) {
    return 'Enrollment fee: $amount received';
  }

  @override
  String get pdHistCashier => 'Cash desk';

  @override
  String get pdHistPending => 'awaiting sync';

  @override
  String pdHistTodayAt(String time) {
    return 'today at $time';
  }

  @override
  String get pdHistYou => 'You';

  @override
  String get pdSecWordIdentity => 'identity';

  @override
  String get pdSecWordAddress => 'address';

  @override
  String get pdSecWordSchooling => 'schooling';

  @override
  String get pdSecWordGuardians => 'guardians';

  @override
  String get pdSecWordAttachments => 'attachments';

  @override
  String get pdSecWordFees => 'fees';

  @override
  String pdDateTime(DateTime date, String time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString at $time';
  }

  @override
  String pdTime(String hours, String minutes) {
    return '$hours:$minutes';
  }

  @override
  String get pdEditAll => 'Edit the file';

  @override
  String get pdDeactivate => 'Deactivate the student';

  @override
  String get pdDeactivateShort => 'Deactivate';

  @override
  String get pdReactivate => 'Reactivate';

  @override
  String pdDeactivatedSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Deactivated since $dateString';
  }

  @override
  String pdDeactivatedSinceReason(DateTime date, String reason) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Deactivated since $dateString · $reason';
  }

  @override
  String get pdPendingSync => 'Waiting for sync';

  @override
  String get pdSyncError => 'Refused by the server — to correct';

  @override
  String get pdLoading => 'Opening the file…';

  @override
  String get pdLoadFailed => 'The file cannot be opened';

  @override
  String get pdLoadFailedHint =>
      'Try again; if it still does not open, contact the administrator.';

  @override
  String get dossierRefusalFirstSchooling =>
      '“First schooling” is ticked while the previous year is filled in: choose one or the other, then save.';

  @override
  String get dossierRefusalDuplicateGuardian =>
      'Two guardians have exactly the same name: complete the name or first name of one of them, then save.';

  @override
  String get dossierRefusalSharedPhone =>
      'The same number is on two guardians: remove it from one of them, then save.';

  @override
  String get pdFixGuardians => 'Fix the guardians';

  @override
  String get pdTargetEyebrowNoYear => 'Requested class';

  @override
  String get pdEditing => 'Editing';

  @override
  String get pdEditOthersReadable => 'The other sections stay readable.';

  @override
  String get pdEditAllTogether =>
      'All sections are saved together, at the bottom of the screen.';

  @override
  String get pdSave => 'Save';

  @override
  String get pdSaving => 'Saving…';

  @override
  String pdEditBarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sections open',
      one: '1 section open',
    );
    return 'Editing the file: $_temp0';
  }

  @override
  String get pdSaveAll => 'Save changes';

  @override
  String pdSectionSaved(String section) {
    return 'Section “$section” saved.';
  }

  @override
  String get pdAllSaved => 'Changes saved.';

  @override
  String get pdLeaveEyebrow => 'Student file · editing';

  @override
  String get pdLeaveTitle => 'Leave without saving?';

  @override
  String get pdLeaveCancelOneTitle => 'Cancel this change?';

  @override
  String get pdLeaveCancelAllTitle => 'Cancel the changes?';

  @override
  String pdLeaveLead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sections were changed without being saved.',
      one: 'A section was changed without being saved.',
    );
    return '$_temp0';
  }

  @override
  String get pdLeaveLost =>
      'If you leave, these changes are lost and the file stays as it was.';

  @override
  String get pdLeaveKeep => 'To keep them, go back and click “Save”.';

  @override
  String get pdLeaveStay => 'Keep editing';

  @override
  String get pdLeaveDiscard => 'Leave without saving';

  @override
  String get pdSaveFailed => 'Saving did not go through; your input is kept.';

  @override
  String get pdGuardiansError =>
      'A number is incomplete or already used by another parent.';

  @override
  String get pdTargetLocked => 'The class is changed from “Change class”.';

  @override
  String pdSheetEyebrow(String number) {
    return 'Enrollment form · $number';
  }

  @override
  String get pdSheetNoPhotoLead => 'No photo for this student.';

  @override
  String get pdSheetNoPhotoBody =>
      'The form will be printed with an empty “ID photo” frame — add it now to include it.';

  @override
  String get pdSheetAddPhoto => 'Add a photo';

  @override
  String get pdSheetNetworkMessage =>
      'You seem to be offline. Check your internet connection, then try again.';

  @override
  String get pdSheetForbiddenMessage =>
      'Your account cannot view enrollments. Ask your school administrator for access.';

  @override
  String get pdContactAdmin => 'Contact the administrator';

  @override
  String get pdChangeClass => 'Change class';

  @override
  String get fieldTagRequired => 'required';

  @override
  String get fieldTagOptional => 'optional';

  @override
  String get pdIdentityOptionalNote =>
      'Optional fields can wait: without them, the file is marked “to complete”.';

  @override
  String get pdBirthDateToComplete => 'date of birth to complete';

  @override
  String pdFeesDueAtEnrollment(String amount) {
    return '$amount to pay at enrollment';
  }

  @override
  String pdAttachOfTotal(int count, int total) {
    return '$count of $total';
  }

  @override
  String pdAttachToBring(int count) {
    return '$count to bring';
  }

  @override
  String get pdAttachAllProvided => 'all provided';

  @override
  String get asstScreenIdentity => 'Identity & address';

  @override
  String get asstScreenSchooling => 'Schooling';

  @override
  String get asstScreenFees => 'Fees & discounts';

  @override
  String get asstScreenTitleIdentity =>
      'Who are you enrolling, and where do they live?';

  @override
  String get asstScreenTitleSchooling =>
      'Where does the student come from, and into which class?';

  @override
  String get asstScreenHelpIdentity =>
      'As on the birth certificate. The first name, photo and address can wait.';

  @override
  String get asstScreenHelpSchooling =>
      'The previous year is optional. The requested class is required: it sets the headcount and the fee scale.';

  @override
  String get asstScreenHelpFees =>
      'Based on the requested class, minus the discounts granted. Tell the parent before confirming.';

  @override
  String get asstOptionalFieldsNote =>
      'Optional fields can wait: without them, the record is marked “to complete”.';

  @override
  String get asstSchoolingOurs => 'Already with us';

  @override
  String get asstSchoolingOursHint => 'a former pupil of the school';

  @override
  String get asstSchoolingElsewhere => 'At another school';

  @override
  String get asstSchoolingElsewhereHint =>
      'transfer, with or without a report card';

  @override
  String get asstSchoolingFirst => 'First schooling';

  @override
  String get asstSchoolingFirstHint => 'no school before';

  @override
  String get asstSchoolingFirstDone => 'First schooling: nothing to fill in.';

  @override
  String get asstSchoolingToggleNote =>
      'Clicking the chosen option again cancels it.';

  @override
  String get asstSchoolingClear => 'Clear this choice';

  @override
  String get pdSchoolingLocked =>
      'Re-enrollment: the student was already at our school. Only the details of that year can be corrected here.';

  @override
  String get asstOursManualTitle => 'Not found? Fill in the year spent with us';

  @override
  String get asstOursManualHint =>
      'All optional: left blank, the student is simply recorded as a former student.';

  @override
  String get asstCohortTitle => 'Find last year’s record';

  @override
  String get asstCohortHelp =>
      'Once attached, the pupil keeps their student number and history; their details fill in by themselves.';

  @override
  String get asstCohortAttach => 'Attach';

  @override
  String get asstCohortSearchHint => 'Name, post-name or student number';

  @override
  String get asstCohortTypeMore =>
      'Type at least two letters of the name or student number.';

  @override
  String get asstCohortNone => 'No pupil from last year matches.';

  @override
  String asstCohortBorn(String date) {
    return 'born $date';
  }

  @override
  String get asstCohortAttached => 'Attached to last year’s record';

  @override
  String get asstCohortAttachedHint =>
      'Their student number and history are kept. To undo this, delete the entry and start again.';

  @override
  String get asstAttachFilesDropped =>
      'The photo and documents added before linking are removed: the record keeps its own.';

  @override
  String asstDupEyebrow(String name) {
    return 'Possible duplicate · you are entering $name';
  }

  @override
  String get asstDupTitleOne => 'This pupil may already be registered';

  @override
  String asstDupTitleMany(int count) {
    return '$count pupils look like this entry';
  }

  @override
  String get asstDupBody =>
      'Check before going on: enrolling the same pupil twice creates two student numbers and two invoices. Open the details to compare, and correct the existing record if needed.';

  @override
  String get asstDupExisting => 'Existing record';

  @override
  String get asstDupYours => 'Your entry';

  @override
  String get asstDupFullName => 'Full name';

  @override
  String get asstDupBorn => 'Born';

  @override
  String get asstDupClass => 'Class';

  @override
  String get asstDupGuardian => 'Guardian';

  @override
  String get asstDupEnrolledOn => 'Enrolled on';

  @override
  String get asstDupBoy => 'Boy';

  @override
  String get asstDupGirl => 'Girl';

  @override
  String get asstDupShow => 'Compare';

  @override
  String get asstDupHide => 'Hide';

  @override
  String get asstDupStatusEnrolled => 'Enrolled';

  @override
  String get asstDupStatusDraft => 'Draft';

  @override
  String get asstDupStatusSuspended => 'Deactivated';

  @override
  String get asstDupStatusLastYear => 'Last year’s pupil';

  @override
  String get asstDupMatchCertain =>
      'same name, post-name, first name and date of birth';

  @override
  String get asstDupMatchProbable => 'same name, post-name and date of birth';

  @override
  String get asstDupMatchPossible => 'same name, post-name, first name';

  @override
  String get asstDupCorrect => 'Correct this record';

  @override
  String asstDupCorrectTitle(String matricule) {
    return 'Correct the existing record ($matricule)';
  }

  @override
  String get asstDupSaveCorrection => 'Save the correction';

  @override
  String get asstDupCorrected => 'Correction saved in their record.';

  @override
  String get asstDupCorrectFailed => 'The correction was not saved. Try again.';

  @override
  String get asstDupOpen => 'That’s them: open their record';

  @override
  String get asstDupResume => 'That’s them: resume this draft';

  @override
  String get asstDupAttach => 'That’s them: attach to their record';

  @override
  String get asstDupBack => 'Back to the entry';

  @override
  String get asstDupTypedDroppedEnrolled =>
      'Your entry is dropped: the existing record opens.';

  @override
  String get asstDupTypedDroppedDraft =>
      'Your entry is dropped: the existing draft resumes.';

  @override
  String get asstDupNotSameOne => 'Not the same pupil: continue';

  @override
  String get asstDupNotSameMany => 'None of these pupils: continue';

  @override
  String get asstDupAttachFailed =>
      'Attaching failed: their record is not on this tablet.';

  @override
  String get asstDiscard => 'Delete this entry';

  @override
  String get asstDiscardLead => 'Not going on with this enrolment?';

  @override
  String get asstDiscardTitle => 'Delete this entry?';

  @override
  String get asstDiscardBody =>
      'The draft is removed from the list: identity, address, guardians and attachments. This cannot be undone.';

  @override
  String get asstDiscardNoBill =>
      'The pupil is not in the headcount yet: nothing is billed.';

  @override
  String get asstDiscardConfirm => 'Delete for good';

  @override
  String get asstDiscardKeep => 'Keep the entry';

  @override
  String get asstDiscardFailed => 'The entry could not be deleted. Try again.';

  @override
  String get asstDoneSeeClass => 'See their class';

  @override
  String get asstDoneSeeClassHint => 'headcount, girls and boys';

  @override
  String get asstDoneAfter => 'What next?';

  @override
  String get asstDoneSameClass => 'Enrol a pupil in the same class';

  @override
  String asstDoneSameClassChosen(String level) {
    return '$level already chosen';
  }

  @override
  String get asstDoneSameClassHint => 'the level is already chosen';

  @override
  String asstSameClassBanner(String name, String level) {
    return 'Same class as $name: $level, already chosen. Enter the new student.';
  }

  @override
  String asstClassTitle(String level, String year) {
    return '$level · $year';
  }

  @override
  String asstClassHeadcount(int count, int girls, int boys) {
    return '$count pupils · $girls girls · $boys boys';
  }

  @override
  String asstClassEyebrow(String where) {
    return 'Their class · $where';
  }

  @override
  String get asstClassEnrolled => 'Enrolled students';

  @override
  String get asstClassGirlsBoys => 'Girls · boys';

  @override
  String get asstClassToComplete => 'to complete';

  @override
  String get asstClassOpenList => 'Open the class list';

  @override
  String get asstClassNew => 'New';

  @override
  String get asstClassSearch => 'Search the class';

  @override
  String get asstClassNone => 'No pupil matches.';

  @override
  String get asstClassClose => 'Close';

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
  String get asstAddressCityFirst => 'Choose a city first';

  @override
  String get asstAddressChooseDistrict => 'Select a district';

  @override
  String get asstAddressDistrictFirst => 'Choose a district first';

  @override
  String get asstAddressChooseMunicipality => 'Select a municipality';

  @override
  String get asstAddressMunicipalityFirst => 'Choose a municipality first';

  @override
  String get asstAddressChooseNeighborhood => 'Select a neighborhood';

  @override
  String get asstAddressLinePlaceholder => 'Number and street, landmark…';

  @override
  String get asstReductionsHint => 'optional · tick those that apply';

  @override
  String guardianNumbered(int number) {
    return 'Guardian $number';
  }

  @override
  String get guardianEmailShort => 'E-mail';

  @override
  String get guardianEmailExample => 'joseph.k@email.cd';

  @override
  String get guardianKinship => 'Relationship';

  @override
  String rdEyebrow(String year) {
    return 'Results · school year $year';
  }

  @override
  String rdStatus(String date, String rhythm, int seuil) {
    return 'as of $date · $rhythm · pass mark $seuil%';
  }

  @override
  String rdStatusEntry(String base, String code) {
    return '$base · $code being entered';
  }

  @override
  String get rdTrimesters => 'trimesters';

  @override
  String get rdSemesters => 'semesters';

  @override
  String get rdSteps => 'stages';

  @override
  String get rdMixedRhythms => 'rhythms per cycle';

  @override
  String get rdDocuments => 'Documents';

  @override
  String rdFriseLabel(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Stages of the year',
      'other': 'Periods of the year',
    });
    return '$_temp0';
  }

  @override
  String get rdYear => 'Year';

  @override
  String rdFriseValue(String label, String value, String status) {
    return '$label, average $value%, $status';
  }

  @override
  String rdTileAverage(String time) {
    return 'Average · $time';
  }

  @override
  String get rdTilePassRate => 'Pass rate';

  @override
  String rdTileReady(String code) {
    return 'Classes ready · $code';
  }

  @override
  String rdTileEntry(String code) {
    return 'Marks entered · $code';
  }

  @override
  String get rdFigReadyClasses => 'Classes ready';

  @override
  String get rdClosingReservedTitle => 'Closing is reserved for management';

  @override
  String rdClosingReservedText(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Only management closes and reopens stages.',
      'other': 'Only management closes and reopens periods.',
    });
    return '$_temp0';
  }

  @override
  String get rdRemindYourCourses => 'your courses';

  @override
  String rdRateTitle(String scope) {
    return 'Pass rate · $scope';
  }

  @override
  String rdRateSubtitle(String time, int seuil) {
    return '$time · share of ranked students at $seuil% or above.';
  }

  @override
  String get rdRateCaption => 'pass rate';

  @override
  String rdStableSince(String code) {
    return 'steady since $code';
  }

  @override
  String rdDeltaSince(String delta, String code) {
    return '$delta since $code';
  }

  @override
  String get rdAverage => 'Average';

  @override
  String get rdRanked => 'Ranked students';

  @override
  String get rdRowPassing => 'students pass';

  @override
  String get rdRowNear => 'students close (40-49%)';

  @override
  String get rdRowStruggling => 'students struggling';

  @override
  String get rdByCycle => 'By cycle';

  @override
  String get rdByClass => 'By class';

  @override
  String rdRateByPeriod(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Pass rate by stage',
      'other': 'Pass rate by period',
    });
    return '$_temp0';
  }

  @override
  String rdCurveSoon(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'The curve will appear with the second stage.',
      'other': 'The curve will appear with the second period.',
    });
    return '$_temp0';
  }

  @override
  String get rdClassesTitle => 'The best performing classes';

  @override
  String get rdClassesSubtitle =>
      'Ranked by pass rate. Tap a class to see its students.';

  @override
  String get rdBest => 'Highest';

  @override
  String get rdWorst => 'Lowest';

  @override
  String rdSeeClasses(int count) {
    return 'See all $count classes';
  }

  @override
  String get rdSeeLess => 'See less';

  @override
  String rdClassesNote(String code, int seuil) {
    return 'rate change in points since $code. The line marks the $seuil% threshold.';
  }

  @override
  String rdClassesNoteBare(int seuil) {
    return 'The line marks the $seuil% threshold.';
  }

  @override
  String rdAverageShort(String value) {
    return 'avg. $value%';
  }

  @override
  String rdTopTitle(String scope) {
    return 'Top students · $scope';
  }

  @override
  String rdRanksFinal(String time) {
    return 'Final ranks · $time.';
  }

  @override
  String rdRanksProvisional(String time) {
    return 'Provisional ranks · $time.';
  }

  @override
  String get rdFullRanking => 'Full honours list';

  @override
  String get rdAlertsTitle => 'Points needing attention';

  @override
  String rdAlertsSubtitle(String scope) {
    return 'What calls for action, for $scope.';
  }

  @override
  String rdAlertBelow(int seuil) {
    return 'Students below $seuil%';
  }

  @override
  String rdAlertBelowText(int part) {
    return '$part% of ranked students.';
  }

  @override
  String get rdAlertDrop => 'Down 10 points or more';

  @override
  String rdAlertNobody(String code) {
    return 'Nobody since $code.';
  }

  @override
  String rdAlertDropText(String code) {
    return 'Since $code.';
  }

  @override
  String rdAlertNoCompare(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'No earlier stage to compare yet.',
      'other': 'No earlier period to compare yet.',
    });
    return '$_temp0';
  }

  @override
  String get rdAlertClasses => 'Classes below average';

  @override
  String rdAlertClassesText(String average, String name, String value) {
    return 'Below $average%. The lowest: $name ($value%).';
  }

  @override
  String rdAlertClassesNone(String average) {
    return 'None below $average%.';
  }

  @override
  String get rdAlertCourses => 'Weakest courses';

  @override
  String get rdSeeList => 'See the list';

  @override
  String get rdSeeCourses => 'See all courses';

  @override
  String rdListPassing(int seuil, String scope) {
    return 'Students at $seuil% or above · $scope';
  }

  @override
  String rdListNear(String scope) {
    return 'Students between 40 and 49% · $scope';
  }

  @override
  String rdListStruggling(String scope) {
    return 'Students below 40% · $scope';
  }

  @override
  String rdListBelow(int seuil, String scope) {
    return 'Students below $seuil% · $scope';
  }

  @override
  String rdListDrop(String code, String scope) {
    return 'Down since $code · $scope';
  }

  @override
  String rdListClass(String name) {
    return 'Class $name · ranking';
  }

  @override
  String rdListClasses(String average, String scope) {
    return 'Classes below $average% · $scope';
  }

  @override
  String get rdListClassesHint => 'Tap a class to see its students ranked.';

  @override
  String rdListCourses(String scope) {
    return 'Average by course · $scope';
  }

  @override
  String rdListCoursesHint(int seuil) {
    return 'Weakest to strongest. Average of ranked students and share reaching $seuil%.';
  }

  @override
  String rdStudentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
      zero: 'No student',
    );
    return '$_temp0';
  }

  @override
  String rdPassRate(String value) {
    return '$value% pass rate';
  }

  @override
  String rdPassShort(String value) {
    return '$value% pass';
  }

  @override
  String get rdNoCourses => 'No marked course yet.';

  @override
  String get rdNoRanked => 'No ranked student yet.';

  @override
  String rdCloseThe(String period) {
    return 'Close the $period';
  }

  @override
  String rdCloseTheStage(String stage) {
    return 'Close $stage';
  }

  @override
  String rdCloseSubtitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'For the head office only. Once closed, the stage no longer changes: marks locked, ranks final, reports and honours list available.',
      'other':
          'For the head office only. Once closed, the period no longer changes: marks locked, ranks final, reports and honours list available.',
    });
    return '$_temp0';
  }

  @override
  String get rdLateToggle => 'To complete';

  @override
  String get rdAllToggle => 'All';

  @override
  String get rdToCompleteTitle => 'Classes to complete';

  @override
  String rdCoursesToComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses to complete',
      one: '1 course to complete',
      zero: 'no course to complete',
    );
    return '$_temp0';
  }

  @override
  String rdIncompleteStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incomplete students',
      one: '1 incomplete student',
      zero: 'no incomplete student',
    );
    return '$_temp0';
  }

  @override
  String rdCloseNowZero(String code) {
    return 'You can close now: missing marks will count as 0 for $code.';
  }

  @override
  String rdCloseNowUnranked(int count, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'You can close now: $count students with no mark will be unranked for $code.',
      one:
          'You can close now: 1 student with no mark will be unranked for $code.',
    );
    return '$_temp0';
  }

  @override
  String rdCloseNowExcept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You can close now, except the $count classes above.',
      one: 'You can close now, except the class above.',
    );
    return '$_temp0';
  }

  @override
  String rdCloseNowBlocked(String code) {
    return 'No class can be closed for $code: enter the exams, or declare these courses without exam.';
  }

  @override
  String rdOthersZero(String code) {
    return 'Elsewhere, missing marks will count as 0 for $code.';
  }

  @override
  String rdOthersUnranked(int count, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Elsewhere, $count students with no mark will be unranked for $code.',
      one: 'Elsewhere, 1 student with no mark will be unranked for $code.',
    );
    return '$_temp0';
  }

  @override
  String get rdClosing => 'Closing…';

  @override
  String rdClosedLead(String code) {
    return '$code is closed.';
  }

  @override
  String rdClosedText(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'The reports and honours list for this stage are ready to be generated.',
      'other':
          'The reports and honours list for this period are ready to be generated.',
    });
    return '$_temp0';
  }

  @override
  String rdMakeReports(String code) {
    return 'Generate $code reports';
  }

  @override
  String rdOlderTraces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count earlier actions',
      one: '1 earlier action',
    );
    return '$_temp0';
  }

  @override
  String rdCloseEyebrow(String period) {
    return 'Closing · $period';
  }

  @override
  String rdReopenEyebrow(String code) {
    return 'Reopening · $code';
  }

  @override
  String rdCloseLocked(String code) {
    return '$code marks are locked: no more entry or correction;';
  }

  @override
  String rdCloseFrozen(String code) {
    return 'ranks are final; $code reports and honours list become available;';
  }

  @override
  String rdCloseUnlock(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'only the head office can reopen the stage, with a reason.',
      'other': 'only the head office can reopen the period, with a reason.',
    });
    return '$_temp0';
  }

  @override
  String rdCloseIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Entry incomplete in $count classes',
      one: 'Entry incomplete in 1 class',
    );
    return '$_temp0';
  }

  @override
  String rdCloseClass(String name, String percent, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses to complete',
      one: '1 course to complete',
      zero: 'no course to complete',
    );
    return '$name ($percent%, $_temp0)';
  }

  @override
  String rdCloseAck(int count, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Close anyway: $count incomplete students will get 0 for missing $code marks.',
      one:
          'Close anyway: 1 incomplete student will get 0 for missing $code marks.',
      zero: 'Close anyway.',
    );
    return '$_temp0';
  }

  @override
  String rdCloseAckUnranked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students with no mark will be unranked.',
      one: '1 student with no mark will be unranked.',
    );
    return '$_temp0';
  }

  @override
  String rdReopenText(String code) {
    return '$code entry becomes possible again; $code ranks, reports and honours list are provisional until it is closed again. The reopening is recorded.';
  }

  @override
  String get rdReopenHint => 'E.g. entry mistake in Mathematics, 6e B';

  @override
  String rdPalmaresTitle(String period) {
    return 'Honours list · $period';
  }

  @override
  String rdPalmaresSubtitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'The school’s top 10 for the last closed stage. Final ranks.',
      'other': 'The school’s top 10 for the last closed period. Final ranks.',
    });
    return '$_temp0';
  }

  @override
  String rdNoClosedYet(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'No closed stage yet.',
      'other': 'No closed period yet.',
    });
    return '$_temp0';
  }

  @override
  String rdExamsMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes cannot be closed: exam with no mark',
      one: '1 class cannot be closed: exam with no mark',
    );
    return '$_temp0';
  }

  @override
  String rdExamsMissingClass(String name, String courses) {
    return '$name: $courses';
  }

  @override
  String get rdNoExamAction => 'No exam';

  @override
  String rdNoExamTitle(String course) {
    return '$course without exam';
  }

  @override
  String rdNoExamText(String course, String name) {
    return 'The $course exam leaves the computation for the whole class $name, points and maximum. No exam mark can be entered for it any more.';
  }

  @override
  String get rdNoExamReason => 'Reason (optional)';

  @override
  String rdNoExamHint(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'E.g. no exam for this course this stage',
      'other': 'E.g. no exam for this course this term',
    });
    return '$_temp0';
  }

  @override
  String get rdNoExamConfirm => 'Declare without exam';

  @override
  String rdNoExamDone(String course) {
    return '$course is declared without exam.';
  }

  @override
  String get rdNoExamHasNotes => 'Exam marks already exist for this course.';

  @override
  String rdNoExamClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'The stage is already closed for this class.',
      'other': 'The period is already closed for this class.',
    });
    return '$_temp0';
  }

  @override
  String get rdNoExamNone => 'This course has no exam in the grading scale.';

  @override
  String get rdNoExamRunning =>
      'A closing is running for this class. Try again shortly.';

  @override
  String get rdNoExamNetwork =>
      'No answer from the server. You can safely try again.';

  @override
  String get rdNoExamForbidden =>
      'You are not allowed to make this declaration.';

  @override
  String get coteLegendBelowHalf => 'In red: below half';

  @override
  String get coteLegendHalfOrMore => 'In green: half or more';

  @override
  String get rdExamsWaived => 'Courses declared without exam';

  @override
  String get rdExamRestore => 'Restore the exam';

  @override
  String rdExamRestoreTitle(String course) {
    return 'Restore the $course exam';
  }

  @override
  String rdExamRestoreText(String course, String name) {
    return 'The $course exam counts again for the whole class $name, points and maximum. Its marks must be entered before closing.';
  }

  @override
  String get rdExamRestoreConfirm => 'Restore the exam';

  @override
  String rdExamRestored(String course) {
    return 'The $course exam counts again.';
  }

  @override
  String get rdNoExamFailed => 'The declaration was not saved.';

  @override
  String rdTileClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Closed stages',
      'other': 'Closed periods',
    });
    return '$_temp0';
  }

  @override
  String get rdTileYearOver => 'year over';

  @override
  String get rdTileYearClosed => 'year closed';

  @override
  String get rdWholeSchool => 'whole school';

  @override
  String rdFinal(String scope) {
    return '$scope · final';
  }

  @override
  String rdProvisional(String scope) {
    return '$scope · provisional';
  }

  @override
  String rdPassing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students at 50% or more',
      one: '1 student at 50% or more',
      zero: 'no student at 50% or more',
    );
    return '$_temp0';
  }

  @override
  String rdToComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes to complete',
      one: '1 class to complete',
      zero: 'all ready to close',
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
      other: '$countString missing marks',
      one: '1 missing mark',
      zero: 'no missing mark',
    );
    return '$_temp0';
  }

  @override
  String get rdTabs => 'Dashboard sections';

  @override
  String get rdTabFilling => 'Mark entry';

  @override
  String get rdTabFillingShort => 'Entry';

  @override
  String get rdTabStats => 'Statistics';

  @override
  String get rdTabStatsShort => 'Stats';

  @override
  String get rdTabClosing => 'Closing & rankings';

  @override
  String get rdTabClosingShort => 'Closing';

  @override
  String rdTabBadge(String label, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes to complete',
      one: '1 class to complete',
    );
    return '$label, $_temp0';
  }

  @override
  String get rdFilter => 'Filter';

  @override
  String rdClassLabel(String name) {
    return 'Class $name';
  }

  @override
  String get rdOpenEntry => 'Mark entry';

  @override
  String get rdEnterMarks => 'Enter marks';

  @override
  String rdFillTitle(String period) {
    return 'Mark entry · $period';
  }

  @override
  String rdFillSubtitle(String scope) {
    return '$scope · a class is ready when every student has a mark in every course.';
  }

  @override
  String get rdScopeSchool => 'Whole school';

  @override
  String get rdEntered => 'entered';

  @override
  String rdReadyOf(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes ready out of $total',
      one: '1 class ready out of $total',
      zero: 'No class ready out of $total',
    );
    return '$_temp0';
  }

  @override
  String rdEnteredOf(String total) {
    return ' marks entered out of $total';
  }

  @override
  String get rdFigMissing => 'missing marks';

  @override
  String get rdFigEmptyCourses => 'courses without any mark';

  @override
  String get rdFigEmptyCoursesShort => 'courses without marks';

  @override
  String get rdFigPartialCourses => 'incomplete courses';

  @override
  String get rdFigStudents => 'incomplete students';

  @override
  String get rdByLevel => 'By level';

  @override
  String get rdStateReady => 'Ready';

  @override
  String get rdStateAlmost => 'Almost ready';

  @override
  String get rdStateAlmostShort => 'Almost';

  @override
  String get rdStateLate => 'Late';

  @override
  String get rdStateNoGrid => 'No grading scale';

  @override
  String get rdStateNoStudent => 'No student';

  @override
  String get rdStateUpcoming => 'Upcoming';

  @override
  String get rdStateUnknown => 'Unknown state';

  @override
  String rdStateCount(String state, int count) {
    return '$state $count';
  }

  @override
  String get rdExpandAll => 'Expand all';

  @override
  String get rdCollapseAll => 'Collapse all';

  @override
  String rdLevelReady(int ready, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'classes ready',
      one: 'class ready',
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
      other: '$students students',
      one: '1 student',
      zero: 'no student',
    );
    String _temp1 = intl.Intl.pluralLogic(
      courses,
      locale: localeName,
      other: '$courses courses',
      one: '1 course',
      zero: 'no course',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get rdAllEntered => 'All marks are entered';

  @override
  String get rdNoMark => '(no mark)';

  @override
  String get rdNoMarkTitle => 'No mark';

  @override
  String rdStudentsParen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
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
      'etape': 'Nothing to enter for this stage',
      'other': 'Nothing to enter for this period',
    });
    return '$_temp0';
  }

  @override
  String rdReminded(String date) {
    return 'Reminded on $date';
  }

  @override
  String rdRowSemantics(String name, String percent, String state) {
    return 'Class $name, $percent, $state. See details';
  }

  @override
  String rdPercentEntered(int percent) {
    return '$percent% of marks entered';
  }

  @override
  String get rdNoPercent => 'no mark expected';

  @override
  String rdBackToLevel(String level) {
    return 'All classes of $level';
  }

  @override
  String rdClassLine(String level, String size, String period) {
    return '$level · $size · $period';
  }

  @override
  String get rdSameLevel => 'Same level:';

  @override
  String get rdByCourse => 'By course';

  @override
  String get rdByStudent => 'By student';

  @override
  String rdByCourseTodo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses to complete, from the latest to the closest.',
      one: '1 course to complete.',
      zero: 'All courses are complete.',
    );
    return '$_temp0';
  }

  @override
  String rdByStudentTodo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students with missing marks.',
      one: '1 student with missing marks.',
      zero: 'Every student has all their marks.',
    );
    return '$_temp0';
  }

  @override
  String get rdEveryoneHasMarks => 'Every student has a mark in every course.';

  @override
  String rdCompleteCourses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count complete courses',
      one: '1 complete course',
    );
    return '$_temp0';
  }

  @override
  String rdCourseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses',
      one: '1 course',
    );
    return '$_temp0';
  }

  @override
  String get rdNoTeacher => 'No teacher';

  @override
  String rdDialogEyebrow(String code, String level) {
    return 'Mark entry · $code · $level';
  }

  @override
  String rdDialogState(String state, String missing) {
    return '$state · $missing';
  }

  @override
  String get rdClose => 'Close';

  @override
  String get rdRemind => 'Remind';

  @override
  String get rdRemindBack => 'Back';

  @override
  String get rdRemindMessage => 'Message';

  @override
  String rdRemindText(String code, String classe, String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'Hello, some $code marks are missing in $classe for: your courses. Please enter them before the stage closes. — The management',
      'other':
          'Hello, some $code marks are missing in $classe for: your courses. Please enter them before the period closes. — The management',
    });
    return '$_temp0';
  }

  @override
  String rdRemindSend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send to $count teachers',
      one: 'Send to 1 teacher',
    );
    return '$_temp0';
  }

  @override
  String get rdRemindSending => 'Sending…';

  @override
  String get rdRemindSent => 'Reminder sent';

  @override
  String rdRemindSentTo(int count, String classe) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teachers of $classe notified by message.',
      one: '1 teacher of $classe notified by message.',
    );
    return '$_temp0';
  }

  @override
  String get rdRemindNone => 'No message sent';

  @override
  String rdRemindAlready(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teachers already reminded.',
      one: '1 teacher already reminded.',
    );
    return '$_temp0';
  }

  @override
  String rdRemindNoNumber(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teachers without a phone number.',
      one: '1 teacher without a phone number.',
    );
    return '$_temp0';
  }

  @override
  String rdRemindUncovered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses have no teacher: nobody to notify.',
      one: '1 course has no teacher: nobody to notify.',
    );
    return '$_temp0';
  }

  @override
  String get rdRemindOffline =>
      'No connection: the reminder was not sent. Try again.';

  @override
  String get rdRemindFailed =>
      'The reminder was not sent. Try again in a moment.';

  @override
  String get rdRemindNothing => 'No mark is missing in this class any more.';

  @override
  String rdRemindClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'The stage is closed: there is nothing left to remind.',
      'other': 'The period is closed: there is nothing left to remind.',
    });
    return '$_temp0';
  }

  @override
  String get rdRemindUnavailable => 'Reminders are not available yet.';

  @override
  String rdAllClosedTitle(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'All stages are closed',
      'other': 'All periods are closed',
    });
    return '$_temp0';
  }

  @override
  String get rdAllClosedText => 'No more marks to enter this year.';

  @override
  String get rdNoClassTitle => 'No class';

  @override
  String rdNoClassText(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'No class in this scope for this stage.',
      'other': 'No class in this scope for this period.',
    });
    return '$_temp0';
  }

  @override
  String rcvEyebrow(String niveau) {
    return 'Results by class · $niveau';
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
      other: '$effectif students',
      one: '1 student',
    );
    return '$_temp0 · $classes ranked · as of $date · pass mark $seuil% · $etat';
  }

  @override
  String get rcvProvisional => 'provisional results';

  @override
  String get rcvFinal => 'final results';

  @override
  String get rcvExport => 'Export';

  @override
  String rcvPlaceUnit(int place, int classes) {
    return '/ $classes';
  }

  @override
  String rcvLevelAverage(String value) {
    return 'level: $value%';
  }

  @override
  String rcvLevelGap(String value, String delta) {
    return 'level: $value% · class $delta pts';
  }

  @override
  String get rcvLevelAlone => 'only ranked class of the level';

  @override
  String rcvTied(String detail) {
    return 'tied · $detail';
  }

  @override
  String rcvNoNotes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count without marks',
      zero: 'all ranked',
    );
    return '$_temp0';
  }

  @override
  String get rcvTabs => 'Class views';

  @override
  String rcvExamPartial(int saisis, int total, String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'The exam is entered for only $saisis of $total courses: the others count on their stages only.',
      'other':
          'The exam is entered for only $saisis of $total courses: the others count on their periods only.',
    });
    return '$_temp0';
  }

  @override
  String rcvOngoing(String libelle) {
    return 'Provisional. $libelle: entry in progress, ranks and averages will move until closing.';
  }

  @override
  String get rcvProvisionalPlain =>
      'Provisional. Ranks and averages will move until closing.';

  @override
  String get rcvSeeFilling => 'See the entry progress';

  @override
  String get rcvRise => 'Biggest rise';

  @override
  String get rcvDrop => 'Biggest drop';

  @override
  String get rcvNear => 'Closest to the pass mark';

  @override
  String rcvSince(String code) {
    return 'since $code';
  }

  @override
  String rcvToPass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pts from passing',
      one: '1 pt from passing',
      zero: 'less than 1 pt from passing',
    );
    return '$_temp0';
  }

  @override
  String get rcvNoComparison => 'No comparison';

  @override
  String get rcvNoComparisonYear => 'No comparison for the year';

  @override
  String rcvFirstStep(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'First stage of the year',
      'other': 'First period of the year',
    });
    return '$_temp0';
  }

  @override
  String rcvYearWhole(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Stages are compared with each other',
      'other': 'Periods are compared with each other',
    });
    return '$_temp0';
  }

  @override
  String get rcvNoRise => 'No rise';

  @override
  String rcvNobodyRises(String code) {
    return 'Nobody has risen since $code';
  }

  @override
  String get rcvNoDrop => 'No drop';

  @override
  String rcvNobodyDrops(String code) {
    return 'Nobody has dropped since $code';
  }

  @override
  String get rcvNoneUnder => 'Nobody below the pass mark';

  @override
  String get rcvAllPass => 'Every ranked student passes';

  @override
  String get rcvFilterAll => 'All';

  @override
  String get rcvFilterSupport => 'To support';

  @override
  String get rcvFilterRising => 'Rising';

  @override
  String get rcvFilterFalling => 'Falling';

  @override
  String get rcvFilterUnranked => 'Unranked';

  @override
  String get rcvNoMatch => 'No student matches.';

  @override
  String get rcvColRank => 'Rank';

  @override
  String get rcvColExam => 'Exam';

  @override
  String get rcvColDetail => 'Detail';

  @override
  String get rcvUnranked => 'Unranked · no marks';

  @override
  String rcvFootMoves(String code, int seuil) {
    return '▲▼ places gained or lost since $code. The line in the bar marks the $seuil% pass mark. The eye opens the student’s detail.';
  }

  @override
  String rcvFoot(int seuil) {
    return 'The line in the bar marks the $seuil% pass mark. The eye opens the student’s detail.';
  }

  @override
  String rcvRowRanked(String student, int place, int count, String value) {
    return '$student, $place of $count, $value%';
  }

  @override
  String rcvRowUnranked(String student) {
    return '$student, unranked';
  }

  @override
  String rcvRanksUpdated(String cible) {
    return 'Ranks updated: $cible';
  }

  @override
  String get rcvEmptyTitle => 'No results for this class';

  @override
  String rcvEmptyText(String temps) {
    return 'No marks have been entered yet for $temps in this class.';
  }

  @override
  String rcvCoursesTitle(String classe) {
    return 'Where $classe is strong, where it struggles';
  }

  @override
  String get rcvCoursesText =>
      'Class average per course, compared with the level (line). Tap a course to see its students.';

  @override
  String get rcvWeakestFirst => 'Weakest first';

  @override
  String get rcvReportOrder => 'Report card order';

  @override
  String rcvVsLevel(String delta) {
    return '$delta pts vs level';
  }

  @override
  String rcvVsLevelShort(String delta) {
    return '$delta vs level';
  }

  @override
  String rcvUnderHalf(int count, int seuil) {
    return '$count below $seuil%';
  }

  @override
  String rcvPassRate(String value) {
    return '$value% pass';
  }

  @override
  String get rcvForbidden =>
      'Your account cannot see the results of this class. Ask the management if you need them.';

  @override
  String get rcvNoTeacher => 'No teacher assigned';

  @override
  String get rcvCourseEmpty => 'No marks in this course.';

  @override
  String get rcvHeatTitle => 'Students × courses heat map';

  @override
  String rcvHeatText(int seuil) {
    return 'Red: below $seuil%. Hover to follow a row and a column, tap a name to open the record.';
  }

  @override
  String rcvHeatTextTouch(int seuil) {
    return 'Red: below $seuil%. Tap a cell to read it, a name to open the record.';
  }

  @override
  String get rcvColAverage => 'Avg.';

  @override
  String rcvSheetEyebrow(String classe, String temps) {
    return 'Class $classe · $temps';
  }

  @override
  String rcvSheetRank(int place, int count) {
    return 'Rank $place of $count';
  }

  @override
  String rcvSheetMove(int delta, String code) {
    String _temp0 = intl.Intl.pluralLogic(
      delta,
      locale: localeName,
      other: '$delta places since $code',
      one: '1 place since $code',
    );
    return '$_temp0';
  }

  @override
  String get rcvSheetAverage => 'Average';

  @override
  String rcvSheetSince(String code) {
    return 'Since $code';
  }

  @override
  String rcvSheetPeriods(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'By stage',
      'other': 'By period',
    });
    return '$_temp0';
  }

  @override
  String get rcvSheetPeriodsHint => 'bar: the student · line: the class';

  @override
  String get rcvSheetStrong => 'Strengths';

  @override
  String get rcvSheetWeak => 'To work on';

  @override
  String get rcvSheetCourses => 'All courses';

  @override
  String get rcvSheetCoursesHint => 'line: class average';

  @override
  String get rcvSheetEvolution => 'Progress';

  @override
  String get rcvSheetUnranked =>
      'No marks for this student: they are not ranked.';

  @override
  String bulletinsHeroEyebrow(String niveau) {
    return 'Results · Report cards · $niveau';
  }

  @override
  String bulletinsStatusSealed(String date) {
    return 'sealed on $date';
  }

  @override
  String get bulletinsStatusProvisional => 'provisional report cards';

  @override
  String bulletinsStatusToday(String date) {
    return 'as of $date';
  }

  @override
  String get bulletinsStepsGroup => 'Steps of the year';

  @override
  String get bulletinsHanded => 'in person';

  @override
  String get bulletinsVisible => 'Visible to parents';

  @override
  String get bulletinsVisibleDetail => 'on the portal';

  @override
  String get bulletinsToHand => 'to hand over';

  @override
  String get bulletinsSealedOnLabel => 'Sealed on';

  @override
  String bulletinsNumbered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbered report cards',
      one: '1 numbered report card',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsComplete => 'Complete report cards';

  @override
  String get bulletinsCompleteDetail => 'all grades entered';

  @override
  String get bulletinsIncomplete => 'Incomplete';

  @override
  String bulletinsIncompleteUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'students',
      one: 'student',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsIncompleteDetail => 'missing grades';

  @override
  String get bulletinsMissing => 'Missing grades';

  @override
  String bulletinsMissingUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'grades',
      one: 'grade',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsMissingExam => 'exam included';

  @override
  String bulletinsMissingCourses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count courses',
      one: 'in 1 course',
      zero: 'no course',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsStep => 'Step';

  @override
  String get bulletinsStepNext => 'next to seal';

  @override
  String get bulletinsStepLater => 'not to be sealed yet';

  @override
  String get bulletinsColDetail => 'Details';

  @override
  String get bulletinsColStatus => 'Status';

  @override
  String get bulletinsNumberPending => 'given when sealed';

  @override
  String bulletinsRank(int n) {
    return '#$n';
  }

  @override
  String bulletinsRankTied(String rang) {
    return '$rang tied';
  }

  @override
  String get bulletinsUnrankedShort => 'NR';

  @override
  String bulletinsPreviewEyebrow(String classe, String etape) {
    return 'Report card · Class $classe · $etape';
  }

  @override
  String bulletinsPreviewSealed(String date) {
    return 'Sealed on $date';
  }

  @override
  String get bulletinsPreviewVisible => 'visible to parents';

  @override
  String bulletinsPreviewRectified(int n) {
    return 'correction R$n';
  }

  @override
  String get bulletinsPreviewProvisional => 'Provisional · not sealed';

  @override
  String get bulletinsPreviewComplete =>
      'Complete, waiting for the step to be sealed.';

  @override
  String bulletinsPreviewMissing(String cours) {
    return 'Missing: $cours.';
  }

  @override
  String get bulletinsPreviewNoGrade =>
      'No grade entered: the student will not be ranked.';

  @override
  String get bulletinsPreviewSays => 'What the report card says';

  @override
  String get bulletinsPreviewNoCourse => 'No course counted for this step.';

  @override
  String get bulletinsPreviewOpen => 'View report card';

  @override
  String bulletinsDocumentBack(String classe) {
    return 'Report cards · Class $classe';
  }

  @override
  String get bulletinsDocumentProvisional => 'Provisional: not sealed';

  @override
  String bulletinsRectifiedLead(int n) {
    return 'Corrected report card R$n';
  }

  @override
  String bulletinsRectifiedBody(String date, String numero, String ancien) {
    return ', sealed on $date after the step was reopened. It replaces report card no. $numero of $ancien, kept in the history as \"Replaced\".';
  }

  @override
  String get bulletinsSealReadyNote =>
      'All grades are entered: the report cards are ready.';

  @override
  String get bulletinsCloseExamRequired =>
      'No student has an exam grade in these courses: enter them, or declare the course \"without exam\", then seal.';

  @override
  String rpvEyebrow(String level) {
    return 'Results · Honours list · $level';
  }

  @override
  String rpvTitle(String step) {
    return 'Honours list · $step';
  }

  @override
  String rpvStatus(String classe, String year, String day, int seuil) {
    return 'Class $classe · school year $year · as of $day · pass mark $seuil%';
  }

  @override
  String get rpvLaunch => 'Start the ceremony';

  @override
  String get rpvLocked =>
      'The ceremony starts once the honours list is final: ranks may still change.';

  @override
  String get rpvFinalText =>
      'Ranks no longer change: ready to proclaim and print.';

  @override
  String get rpvProvisionalText =>
      'Prints with the “Provisional” watermark. Ranks may still change.';

  @override
  String rpvPeriodsClosed(int closed, int total, String unit) {
    String _temp0 = intl.Intl.pluralLogic(
      closed,
      locale: localeName,
      other: '$closed stages closed',
      one: '1 stage closed',
    );
    String _temp1 = intl.Intl.pluralLogic(
      closed,
      locale: localeName,
      other: '$closed periods closed',
      one: '1 period closed',
    );
    String _temp2 = intl.Intl.selectLogic(unit, {
      'etape': '$_temp0 out of $total',
      'other': '$_temp1 out of $total',
    });
    return '$_temp2';
  }

  @override
  String rpvExamIn(int done, int total) {
    return 'Exam entered in $done of $total courses';
  }

  @override
  String rpvExamInOf(int done, int total, String step) {
    return 'Exam entered in $done of $total courses ($step)';
  }

  @override
  String get rpvExamsDone => 'Exams complete';

  @override
  String rpvToClose(String step) {
    return '$step to be closed';
  }

  @override
  String get rpvCompleteExam => 'Complete the exam';

  @override
  String get rpvSeeClosing => 'View closing';

  @override
  String get rpvFigProclaim => 'Students to proclaim';

  @override
  String rpvFigPassed(int seuil) {
    return 'at $seuil% or more';
  }

  @override
  String get rpvFigDistinction => 'Distinction or higher';

  @override
  String rpvFigDistinctionDetail(int top, int great) {
    return '$top highest · $great high';
  }

  @override
  String get rpvFigPrinted => 'printed, not read out';

  @override
  String get rpvFigNoGrade => 'no grade';

  @override
  String rpvFigStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'students',
      one: 'student',
    );
    return '$_temp0';
  }

  @override
  String get rpvTabs => 'Honours list views';

  @override
  String get rpvTabPrizes => 'Prizes';

  @override
  String get rpvTabGrid => 'Grade sheet';

  @override
  String get rpvTabGridShort => 'Grades';

  @override
  String rpvListTitle(String classe) {
    return 'Proclamation · Class $classe';
  }

  @override
  String rpvListText(String place, int ranked) {
    String _temp0 = intl.Intl.pluralLogic(
      ranked,
      locale: localeName,
      other: '$ranked ranked students',
      one: '1 ranked student',
    );
    return '$place · $_temp0 · in reading order, by honours';
  }

  @override
  String rpvBelowText(String students) {
    return '$students · printed, not read out at the ceremony';
  }

  @override
  String get rpvUnranked => 'Unranked (no grade):';

  @override
  String get rpvWatermark => 'PROVISIONAL';

  @override
  String rpvRow(String name, String place, String percent) {
    return '$name, $place, $percent. View details';
  }

  @override
  String rpvPrizeRow(
    String branch,
    String name,
    String classe,
    String percent,
  ) {
    return '$branch: $name, $classe, $percent. View details';
  }

  @override
  String rpvSheetEyebrow(String classe, String step) {
    return 'Honours list · Class $classe · $step';
  }

  @override
  String rpvPlaceOf(String place, int count) {
    return '$place of $count';
  }

  @override
  String rpvPoints(String points) {
    return '$points points';
  }

  @override
  String get rpvColBranch => 'Subject';

  @override
  String get rpvColPoints => 'Points';

  @override
  String get rpvColTotal => 'Total';

  @override
  String rpvSheetExam(String periods, String step) {
    return '$periods + Exam · $step. The exam counts double.';
  }

  @override
  String rpvSheetExamPartial(String periods, String step, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses entered',
      one: '1 course entered',
    );
    return '$periods + Exam · $step ($_temp0). The exam counts double.';
  }

  @override
  String get rpvAwardedFor => 'Prizes awarded for';

  @override
  String get rpvWholeSchool => 'Whole school';

  @override
  String rpvExcellence(String scope) {
    return 'Prize for excellence · $scope';
  }

  @override
  String rpvExcellenceText(String step) {
    return 'The top 10, all classes together · $step.';
  }

  @override
  String rpvExcellenceTextProvisional(String step) {
    return 'The top 10, all classes together · $step · provisional.';
  }

  @override
  String rpvBranchPrizes(String scope) {
    return 'Prize by subject · $scope';
  }

  @override
  String get rpvBranchPrizesText =>
      'The winner of each course, with their grade.';

  @override
  String get rpvBranchPrizesTextProvisional =>
      'The winner of each course, with their grade · provisional.';

  @override
  String get rpvBranchPrizesNone => 'No grade yet: no winner.';

  @override
  String get rpvBranchPrizesLevel =>
      'Courses differ from one level to another: subject prizes are awarded level by level.';

  @override
  String rpvBranchPrizesSeeLevel(String level) {
    return 'View prizes · $level';
  }

  @override
  String get rpvPrizesNotOffered => 'This term does not exist everywhere';

  @override
  String get rpvPrizesNotOfferedText =>
      'Not all cycles split the year the same way. Choose the whole year, or a narrower scope.';

  @override
  String get rpvEmptyTitle => 'No ranked student';

  @override
  String rpvEmptyText(String step) {
    return 'No grade has been entered yet for $step. The honours list is drawn up from the grades.';
  }

  @override
  String rpvCeremonyText(String place, int ranked) {
    String _temp0 = intl.Intl.pluralLogic(
      ranked,
      locale: localeName,
      other: '$ranked ranked students',
      one: '1 ranked student',
    );
    return '$place · $_temp0';
  }

  @override
  String docEyebrow(String year) {
    return 'Results · Documents · school year $year';
  }

  @override
  String get docMenu => 'Documents';

  @override
  String get docTitle => 'Documents to print';

  @override
  String get docIntro =>
      'Report cards, summary sheets, honours lists, mark sheets, rankings, progress sheets and prizes: print and find everything here.';

  @override
  String get docTileGenerated => 'Generated documents';

  @override
  String get docTileThisYear => 'this year';

  @override
  String docTileLast(String date) {
    return 'latest: $date';
  }

  @override
  String get docTileNone => 'none yet';

  @override
  String get docTileOutdated => 'To regenerate';

  @override
  String docTileDocuments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'documents',
      one: 'document',
    );
    return '$_temp0';
  }

  @override
  String docTileOutdatedNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'provisional, stage closed',
      'other': 'provisional, period closed',
    });
    return '$_temp0';
  }

  @override
  String get docTileUpToDate => 'everything is up to date';

  @override
  String docTileClosed(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Closed stages',
      'other': 'Closed periods',
    });
    return '$_temp0';
  }

  @override
  String docTileOf(int total) {
    return '/ $total';
  }

  @override
  String docTileCurrent(String period) {
    return '$period being entered';
  }

  @override
  String get docTileYearClosed => 'year closed';

  @override
  String get docTileNoCurrent => 'no period being entered';

  @override
  String get docTabs => 'Documents page views';

  @override
  String get docTabGenerate => 'Generate';

  @override
  String get docTabHistory => 'Already generated';

  @override
  String get docTabHistoryShort => 'Generated';

  @override
  String docTabHistoryBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Already generated, $count to regenerate',
      one: 'Already generated, 1 to regenerate',
    );
    return '$_temp0';
  }

  @override
  String get docReady => 'Ready to print';

  @override
  String docReadyBulletins(String period) {
    return 'Report cards for $period';
  }

  @override
  String docReadyBulletinsNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Whole school · stage closed',
      'other': 'Whole school · period closed',
    });
    return '$_temp0';
  }

  @override
  String docReadyPalmares(String term) {
    return 'Honours list, $term';
  }

  @override
  String get docReadyPalmaresNote => 'Whole school · one page per class';

  @override
  String docReadyFiche(String period) {
    return 'Summary sheets for $period';
  }

  @override
  String docReadyFicheNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Current stage · provisional',
      'other': 'Current period · provisional',
    });
    return '$_temp0';
  }

  @override
  String get docStepWhat => 'Which document?';

  @override
  String get docStepWho => 'For whom?';

  @override
  String docStepWhen(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'For which stage?',
      'other': 'For which period?',
    });
    return '$_temp0';
  }

  @override
  String get docWhoPrizes =>
      'Prizes are awarded for a level, a cycle or the school.';

  @override
  String docWhoSchool(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count classes of the school, across every cycle.',
      one: 'The only class of the school.',
    );
    return '$_temp0';
  }

  @override
  String docWhoSchoolTwo(int count) {
    return 'All $count classes of the school, across both cycles.';
  }

  @override
  String get docWhenNote => 'The timeline above follows your choice.';

  @override
  String docWhenFiche(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'A summary sheet covers one stage.',
      'other': 'A summary sheet covers one step: a period or a term.',
    });
    return '$_temp0';
  }

  @override
  String docWhenEvolution(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'The progress sheet covers every stage already open: nothing to choose here.',
      'other':
          'The progress sheet covers every period already open: nothing to choose here.',
    });
    return '$_temp0';
  }

  @override
  String get docScopeSchool => 'Whole school';

  @override
  String get docScopeCycle => 'A cycle';

  @override
  String get docScopeLevel => 'A level';

  @override
  String get docScopeClassroom => 'A class';

  @override
  String get docScopeStudent => 'A student';

  @override
  String get docPickStudent => 'Student';

  @override
  String get docPickStudentHint => 'Choose a student';

  @override
  String get docNoStudent => 'No student in this class.';

  @override
  String get docKindBulletins => 'Report cards';

  @override
  String get docKindBulletinsNote =>
      'One page per student: marks by subject, total, rank, distinction.';

  @override
  String get docKindFiche => 'Summary sheet';

  @override
  String get docKindFicheNote =>
      'A class’s marks for one step, student by student, subject by subject.';

  @override
  String get docKindPalmares => 'Honours list';

  @override
  String get docKindPalmaresNote =>
      'The proclamation list, by distinction, one page per class.';

  @override
  String get docKindCotes => 'Mark sheet';

  @override
  String get docKindCotesNote =>
      'The official grid of marks, total and percentage.';

  @override
  String get docKindClassement => 'Ranking';

  @override
  String get docKindClassementNote =>
      'Rank, average and distinction of every student.';

  @override
  String get docKindEvolution => 'Progress sheets';

  @override
  String docKindEvolutionNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'One page per student: percentages stage by stage.',
      'other': 'One page per student: percentages period by period.',
    });
    return '$_temp0';
  }

  @override
  String get docKindPrix => 'Prizes';

  @override
  String get docKindPrixNote =>
      'Excellence and subject prizes, for a level, a cycle or the school.';

  @override
  String get docPreview => 'Preview';

  @override
  String get docYearCurrent => 'current year';

  @override
  String get docYear => 'year';

  @override
  String docUnitClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'classes',
      one: 'class',
    );
    return '$_temp0';
  }

  @override
  String docUnitStudents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'students',
      one: 'student',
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
  String get docFinal => 'Final';

  @override
  String get docFinalNote => 'Ranks are frozen: official document.';

  @override
  String get docProvisional => 'Provisional';

  @override
  String docProvisionalSome(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count classes of $total provisional',
      one: '1 class of $total provisional',
    );
    return '$_temp0';
  }

  @override
  String get docProvisionalNote => 'Printed with the “Provisoire” watermark.';

  @override
  String get docClassFinal => 'final';

  @override
  String docClassExam(String step, int done, int total) {
    return '$step exam: $done of $total courses';
  }

  @override
  String docClassExamAny(int done, int total) {
    return 'exam: $done of $total courses';
  }

  @override
  String docClassOpen(String step) {
    return '$step not closed yet';
  }

  @override
  String get docClassAhead => 'steps still ahead';

  @override
  String get docClassToSeal => 'marks closed, to be sealed';

  @override
  String docIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count classes are left out: other schedule, no course or no student.',
      one: '1 class is left out: other schedule, no course or no student.',
    );
    return '$_temp0';
  }

  @override
  String get docOrder => 'Student order';

  @override
  String get docOrderRank => 'By rank';

  @override
  String get docOrderAlpha => 'Alphabetical';

  @override
  String get docFile => 'File';

  @override
  String get docFileSingle => 'A single file';

  @override
  String get docFilePerClass => 'One per class';

  @override
  String docGenerate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Generate $count pages',
      one: 'Generate the document',
    );
    return '$_temp0';
  }

  @override
  String get docGenerateAny => 'Generate the document';

  @override
  String docAlready(String date) {
    return 'Already generated on $date';
  }

  @override
  String get docReopen => 'Reopen the document';

  @override
  String get docRunning => 'Generating…';

  @override
  String docRunningCount(int done, int total) {
    return '$done / $total classes';
  }

  @override
  String docRunningOther(String document) {
    return 'A generation is already running in the school: $document. Yours can start afterwards.';
  }

  @override
  String get docRunningLost =>
      'Connection lost: the generation continues on the server.';

  @override
  String get docDone => 'Ready · added to generated documents';

  @override
  String get docDoneAlready => 'This final document already existed.';

  @override
  String docSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'View the $count pages',
      one: 'View the page',
      zero: 'View the document',
    );
    return '$_temp0';
  }

  @override
  String get docSeeHistory => 'View history';

  @override
  String get docRetry => 'Try again';

  @override
  String get docErrorOffline =>
      'No connection: documents are generated online.';

  @override
  String get docErrorForbidden => 'Your account cannot print this document.';

  @override
  String get docErrorBusy =>
      'Another generation is running in the school. Try again once it is done.';

  @override
  String get docErrorNoStudent => 'No student to print for this choice.';

  @override
  String get docErrorNotStarted => 'This step has not started yet.';

  @override
  String docErrorNotOffered(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'This choice is not available for this document. Change the stage or the scope.',
      'other':
          'This choice is not available for this document. Change the period or the scope.',
    });
    return '$_temp0';
  }

  @override
  String get docErrorNotFound =>
      'This choice no longer exists. Change the class or the student.';

  @override
  String get docErrorInterrupted =>
      'The generation was interrupted. Start it again.';

  @override
  String get docErrorExpired =>
      'This file is no longer kept: a provisional document is kept for 24 hours. Regenerate it.';

  @override
  String get docErrorOpenBusy =>
      'The server is preparing another document. Try again in a moment.';

  @override
  String get docErrorAny => 'The document could not be prepared. Try again.';

  @override
  String get docFilterAll => 'All documents';

  @override
  String docFilterOutdated(int count) {
    return 'To regenerate ($count)';
  }

  @override
  String get docFilterLabel => 'Filter by document';

  @override
  String docSearch(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Class, level, stage…',
      'other': 'Class, level, period…',
    });
    return '$_temp0';
  }

  @override
  String get docOutdated => 'To regenerate';

  @override
  String get docFailed => 'Failed';

  @override
  String get docInProgress => 'In progress';

  @override
  String docRowSize(int classes, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      classes,
      locale: localeName,
      other: '$classes classes',
      one: '1 class',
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
      one: '1 class',
    );
    return '$_temp0 · Excel';
  }

  @override
  String get docYou => 'You';

  @override
  String docOpenDetail(String document) {
    return 'View details of $document';
  }

  @override
  String get docHistoryEmpty => 'No document matches.';

  @override
  String get docHistoryNone => 'No document generated this year.';

  @override
  String get docClearFilters => 'Clear filters';

  @override
  String get docShowMore => 'Show more';

  @override
  String docDetailEyebrow(String date) {
    return 'Generated document · $date';
  }

  @override
  String get docDetailClasses => 'Classes';

  @override
  String get docDetailStudents => 'Students';

  @override
  String get docDetailPages => 'Pages';

  @override
  String get docDetailStatus => 'Status';

  @override
  String get docDetailBy => 'Generated by';

  @override
  String docDetailByValue(String author, String date) {
    return '$author, on $date';
  }

  @override
  String get docDetailContent => 'Content';

  @override
  String get docDetailFrom => 'From';

  @override
  String get docDetailFromHere => 'Documents';

  @override
  String get docDetailFromScreen => 'Another results screen';

  @override
  String get docDetailPart => 'Part';

  @override
  String get docDetailReplaced => 'Redone since';

  @override
  String get docProvisionalMark => 'Provisional · watermarked';

  @override
  String docOutdatedNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape':
          'The stage was closed, or its results changed, since this generation. Regenerate this document to get the current version.',
      'other':
          'The period was closed, or its results changed, since this generation. Regenerate this document to get the current version.',
    });
    return '$_temp0';
  }

  @override
  String get docExpiredNote =>
      'The file is no longer kept: a provisional document is kept for 24 hours.';

  @override
  String get docScreenNote =>
      'Printed from another screen: its file is not kept here.';

  @override
  String get docRegenerate => 'Regenerate';

  @override
  String get docOpenOrigin => 'Open the original screen';

  @override
  String get docFilesTitle => 'One file per class';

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
  String get docNothingTitle => 'Nothing to print yet';

  @override
  String docNothingNote(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'etape': 'Documents will be available once the first stage has started.',
      'other': 'Documents will be available once the first period has started.',
    });
    return '$_temp0';
  }

  @override
  String get docForbidden =>
      'Your account cannot view result documents. Contact the management if you need them.';

  @override
  String get bulletinsPartial =>
      'Sealing stopped before the end: some students do not have their report card yet.';

  @override
  String bulletinsPartialCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students do not have their report card yet.',
      one: '1 student does not have a report card yet.',
    );
    return '$_temp0';
  }

  @override
  String get bulletinsPartialResume => 'Resume sealing';

  @override
  String get bulletinsNextNotStarted => 'It has not started yet.';

  @override
  String get bulletinsPrepNotStarted =>
      'This stage has not started yet: there is nothing to seal for now.';

  @override
  String get bulletinsRowProvisional => 'Provisional';

  @override
  String get bulletinsPreviewUnknown => 'Waiting for the stage to be sealed.';

  @override
  String bulletinsSealZeros(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missing marks will count as 0.',
      one: '1 missing mark will count as 0.',
    );
    return '$_temp0';
  }

  @override
  String bulletinsSealExams(String cours) {
    return 'Nobody has an exam mark in $cours. Sealing will be refused until the exam is entered, or the course is declared “no exam”.';
  }

  @override
  String get bulletinsSealKeepNumbers =>
      'the report cards **keep their number**, with a new date and a new QR code;';

  @override
  String docRunningThis(String document) {
    return 'In progress: $document.';
  }

  @override
  String docOutcomeOther(String document, String reason) {
    return '$document: $reason';
  }

  @override
  String docDoneOther(String document) {
    return 'Ready: $document';
  }

  @override
  String get docOtherFinished =>
      'The other generation is finished: yours can start.';

  @override
  String get docRegenerateBusy =>
      'A generation is already in progress. Regenerate this document once it is finished.';

  @override
  String get boutiquePosOvertitle => 'Shop · point of sale';

  @override
  String get boutiquePosTitle => 'Point of sale';

  @override
  String get boutiquePosSubtitle =>
      'Pick the articles, attach each one to its student, collect cash. The receipt comes out right away.';

  @override
  String boutiquePosSaleMark(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Sale of $dateString · time set at checkout';
  }

  @override
  String boutiquePosSaleMarkBy(String cashier, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMEEEEd(
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return 'Sale of $dateString · time set at checkout · $cashier';
  }

  @override
  String get boutiquePosCartEmpty => 'Empty cart';

  @override
  String boutiquePosCartCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n articles',
      one: '$n article',
    );
    return 'Cart · $_temp0';
  }

  @override
  String boutiquePosArticles(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n articles',
      one: '$n article',
    );
    return '$_temp0';
  }

  @override
  String boutiquePosUnpriced(int n) {
    return '+ $n priced by student';
  }

  @override
  String get boutiquePosSeeCart => 'See the cart';

  @override
  String get boutiquePosSearch => 'Search an article…';

  @override
  String get boutiquePosSearchClear => 'Clear the search';

  @override
  String get boutiquePosAll => 'All';

  @override
  String get boutiquePosByLevel => 'by level';

  @override
  String boutiquePosInStock(int n) {
    return '$n in stock';
  }

  @override
  String boutiquePosInStockLow(int n) {
    return '$n in stock · low';
  }

  @override
  String boutiquePosInStockGaps(int n) {
    return '$n in stock · sizes missing';
  }

  @override
  String get boutiquePosOut => 'Out of stock';

  @override
  String get boutiquePosUntracked => 'Not stocked';

  @override
  String get boutiquePosUncounted => 'Stock not counted';

  @override
  String get boutiquePosNoMatchTitle => 'No article';

  @override
  String get boutiquePosNoMatch => 'No article matches this search.';

  @override
  String boutiquePosUniquePrice(String price) {
    return 'Single price $price';
  }

  @override
  String boutiquePosLevelPrice(String range) {
    return 'Price by level: $range · size does not change the price';
  }

  @override
  String boutiquePosLevelPriceNoSize(String range) {
    return 'Price by level: $range';
  }

  @override
  String boutiquePosFamilyByAge(String family) {
    return '$family · sizes by age';
  }

  @override
  String boutiquePosFamilyByLetter(String family) {
    return '$family · sizes S to XL';
  }

  @override
  String get boutiquePosQuantityBySize => 'Quantity by size';

  @override
  String get boutiquePosQuantity => 'Quantity';

  @override
  String get boutiquePosNothingSelected => 'Nothing selected';

  @override
  String boutiquePosSelected(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n articles selected',
      one: '$n article selected',
    );
    return '$_temp0';
  }

  @override
  String boutiquePosAvailable(int n) {
    return '$n available';
  }

  @override
  String boutiquePosAvailableLater(int later, int n) {
    return '$n available · $later to hand over';
  }

  @override
  String get boutiquePosOutSellable => 'Out of stock · sellable, to hand over';

  @override
  String boutiquePosInCart(int n) {
    return '$n in the cart';
  }

  @override
  String boutiquePosAddLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n articles will be paid now and handed over',
      one: '$n article will be paid now and handed over',
    );
    return '$_temp0 at restocking. Tell the parent.';
  }

  @override
  String get boutiquePosForWhom => 'For which student?';

  @override
  String get boutiquePosOptionalHere => 'optional here';

  @override
  String get boutiquePosChooseStudent => 'Choose the student';

  @override
  String get boutiquePosChooseStudentPrice =>
      'Choose the student (sets the price)';

  @override
  String get boutiquePosStudentLater =>
      'You can also set it line by line in the cart.';

  @override
  String boutiquePosTimesPrice(int n, String price, String total) {
    return '$n × $price = $total';
  }

  @override
  String boutiquePosTimesLevel(int n) {
    return '$n × price by level';
  }

  @override
  String boutiquePosAfterAdd(String total) {
    return 'Cart after adding: $total';
  }

  @override
  String get boutiquePosPriceWithStudent => '(price set with the student)';

  @override
  String boutiquePosAdd(int n) {
    return 'Add $n to the cart';
  }

  @override
  String boutiquePosAdded(String article, int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n $article added',
      one: '$n $article added',
    );
    return '$_temp0 to the cart · $total';
  }

  @override
  String get boutiquePosCancel => 'Cancel';

  @override
  String get boutiquePosCart => 'Cart';

  @override
  String get boutiquePosClear => 'Clear';

  @override
  String get boutiquePosCartHint =>
      'Tap an article to add it.\nEach article is attached to its student.';

  @override
  String boutiquePosLinePrice(int n, String price) {
    return '$price × $n';
  }

  @override
  String get boutiquePosLineByLevel => 'Price by level';

  @override
  String boutiquePosLineLater(int n) {
    return '$n to hand over';
  }

  @override
  String get boutiquePosStudent => 'Student';

  @override
  String boutiquePosStudentRemove(String student) {
    return 'Remove $student';
  }

  @override
  String get boutiquePosOrLevel => 'or level…';

  @override
  String get boutiquePosNoLevel => 'No level';

  @override
  String boutiquePosRemoveLine(String article) {
    return 'Remove $article';
  }

  @override
  String boutiquePosLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n articles to hand over',
      one: '$n article to hand over',
    );
    return '$_temp0';
  }

  @override
  String get boutiquePosLaterNote =>
      ': the sale is paid now, the article is handed over at restocking. Tell the parent.';

  @override
  String get boutiquePosDollars => 'Dollars';

  @override
  String get boutiquePosFrancs => 'Francs';

  @override
  String get boutiquePosDollarPrices => 'Dollar prices, paid in';

  @override
  String get boutiquePosFrancPrices => 'Franc prices, paid in';

  @override
  String get boutiquePosBoth => 'Both';

  @override
  String get boutiquePosGivenDollars => 'Given in dollars';

  @override
  String get boutiquePosRestFrancs => 'Rest in francs';

  @override
  String get boutiquePosMissingDollars => 'the amount given in dollars';

  @override
  String get boutiquePosDollarsCoverAll =>
      'the dollars given cover the full price: choose “Dollars”';

  @override
  String get boutiquePosClearTitle => 'Empty the cart?';

  @override
  String boutiquePosClearBody(String articles) {
    return '$articles, the students and the payer will be cleared.';
  }

  @override
  String get boutiquePosClearKeep => 'Keep the cart';

  @override
  String get boutiquePosStudentMore =>
      'More students match. Refine the name or pick a class.';

  @override
  String get boutiquePosTooSmall =>
      'an amount large enough for francs (under 250 FC: take dollars)';

  @override
  String get boutiquePosNoRate => 'No rate entered for today';

  @override
  String get boutiquePosDue => 'To collect';

  @override
  String boutiquePosGridPrice(String price) {
    return 'list price $price';
  }

  @override
  String boutiquePosDayRate(String rate) {
    return 'rate of the day $rate';
  }

  @override
  String boutiquePosRounding(String delta) {
    return 'rounded to 500 FC: $delta';
  }

  @override
  String get boutiquePosReceived => 'Amount received (optional)';

  @override
  String get boutiquePosChange => 'Change to give';

  @override
  String get boutiquePosShort => 'Missing';

  @override
  String get boutiquePosNamePayer => 'Name the payer (optional)';

  @override
  String get boutiquePosWalkIn => 'Walk-in customer, no name';

  @override
  String get boutiquePosPayerNote =>
      'The receipt is in the payer\'s name; students are attached to each line.';

  @override
  String boutiquePosCollect(String amount) {
    return 'Collect $amount';
  }

  @override
  String get boutiquePosCollectPlain => 'Collect';

  @override
  String boutiquePosMissing(String list) {
    return 'Missing: $list';
  }

  @override
  String boutiquePosMissingLines(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines without student or level',
      one: '$n line without student or level',
    );
    return '$_temp0';
  }

  @override
  String get boutiquePosMissingCash => 'Amount received too low';

  @override
  String get boutiquePosMissingPhone => 'Payer phone incomplete';

  @override
  String get boutiquePosNoRight => 'Your account cannot collect a sale.';

  @override
  String get boutiquePosAmountChanged =>
      'The amount to collect has just changed. Check it before collecting.';

  @override
  String get boutiquePosStudentHint =>
      'The student\'s level sets the price of articles priced by level.';

  @override
  String get boutiquePosStudentSearch => 'Last, middle or first name, or class';

  @override
  String get boutiquePosStudentStart =>
      'Type at least two letters or pick a class.';

  @override
  String get boutiquePosStudentNone => 'No student matches.';

  @override
  String get boutiquePosDone => 'Sale collected';

  @override
  String boutiquePosDoneReceipt(DateTime date, String number, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Receipt $number · $dateString at $timeString';
  }

  @override
  String boutiquePosDonePending(DateTime date, DateTime time) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat timeDateFormat = intl.DateFormat.Hm(localeName);
    final String timeString = timeDateFormat.format(time);

    return 'Receipt awaiting its number · $dateString at $timeString';
  }

  @override
  String get boutiquePosDoneCash => 'cash';

  @override
  String boutiquePosDoneChange(String change) {
    return 'cash · change given $change';
  }

  @override
  String get boutiquePosDoneLater =>
      'The receipt is proof: the article is handed over at restocking, from Shop › Sales journal.';

  @override
  String get boutiquePosTicketPending => 'awaiting number';

  @override
  String get boutiquePosTicketLater => 'to hand over:';

  @override
  String get boutiquePosJournal => 'See in the journal';

  @override
  String get boutiquePosPrint => 'Print';

  @override
  String get boutiquePosNewSale => 'New sale';

  @override
  String get shopDashTitle => 'School shop';

  @override
  String get shopDashOvertitle => 'Shop · dashboard';

  @override
  String get shopDashIntro =>
      'Uniforms, supplies, activities and paperwork: what comes in, what students are still owed and what is missing from stock.';

  @override
  String get shopDashNewSale => 'New sale';

  @override
  String get shopDashPeriodYear => 'This year';

  @override
  String shopDashSince(String day) {
    return 'since $day';
  }

  @override
  String shopDashCaption(String detail) {
    return '· $detail';
  }

  @override
  String get shopDashTileRevenue => 'Money collected';

  @override
  String shopDashTileRevenueSub(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n sales',
      one: '1 sale',
      zero: '0 sales',
    );
    return '$_temp0 · each till in its own currency';
  }

  @override
  String get shopDashTileArticles => 'Items sold';

  @override
  String shopDashTileArticlesSub(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'for $n students',
      one: 'for 1 student',
      zero: 'for 0 students',
    );
    return '$_temp0';
  }

  @override
  String get shopDashTileToDeliver => 'To hand over';

  @override
  String shopDashTileToDeliverSub(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n paid sales, all years',
      one: '1 paid sale, all years',
      zero: 'no sale waiting',
    );
    return '$_temp0';
  }

  @override
  String get shopDashTileStock => 'Stock to watch';

  @override
  String shopDashOutCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n out of stock',
      zero: '0 out of stock',
    );
    return '$_temp0';
  }

  @override
  String shopDashTileStockSub(String out, String low) {
    return '$out · $low running low';
  }

  @override
  String get shopDashViewsA11y => 'Shop dashboard views';

  @override
  String get shopDashJournal => 'Sales journal';

  @override
  String get shopDashTodoSubtitle => 'What needs action, most urgent first.';

  @override
  String get shopDashTodoNone =>
      'Nothing to do: everything is handed over, nothing is missing.';

  @override
  String shopDashOverdueTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n sales waiting for over 7 days',
      one: '1 sale waiting for over 7 days',
    );
    return '$_temp0';
  }

  @override
  String get shopDashOverdueBody =>
      'The parent has paid; the item awaits restocking.';

  @override
  String shopDashOutTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n items out of stock',
      one: '1 item out of stock',
    );
    return '$_temp0';
  }

  @override
  String shopDashCancelledTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n sales cancelled in the period',
      one: '1 sale cancelled in the period',
    );
    return '$_temp0';
  }

  @override
  String shopDashGapsTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n stock count gaps',
      one: '1 stock count gap',
    );
    return '$_temp0';
  }

  @override
  String get shopDashGapsBody => 'The count does not match the expected stock.';

  @override
  String shopDashAnomaliesTitle(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n anomalies to check',
      one: '1 anomaly to check',
    );
    return '$_temp0';
  }

  @override
  String get shopDashAnomaliesBody =>
      'Price, rate or quantity differing from what the server expected.';

  @override
  String get shopDashRhythmTitle => 'Revenue rhythm';

  @override
  String shopDashRhythmDay(String detail) {
    return '$detail · one bar per day · in red below the axis: cancelled sales';
  }

  @override
  String shopDashRhythmWeek(String detail) {
    return '$detail · one bar per week · in red below the axis: cancelled sales';
  }

  @override
  String get shopDashLastSevenDays => 'last 7 days';

  @override
  String get shopDashSeeSales => 'Click to see the sales';

  @override
  String get shopDashNoSale => 'No sale in the period.';

  @override
  String get shopDashFamilies => 'By family';

  @override
  String get shopDashFamiliesSub => 'Items sold · click to see the sales';

  @override
  String get shopDashTop => 'Best-selling items';

  @override
  String get shopDashTopSub => 'By quantity · click to see the sales';

  @override
  String get shopDashSizes => 'Most requested sizes';

  @override
  String get shopDashSizesSub => 'To prepare the next order';

  @override
  String get shopDashSizesAges => 'Uniforms, by age';

  @override
  String get shopDashSizesLetters => 'Sportswear, S to XL';

  @override
  String shopDashSizeCount(String size, int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n items',
      one: '1 item',
      zero: 'no item',
    );
    return '$size: $_temp0';
  }

  @override
  String get shopDashEmptyTitle => 'No sale yet';

  @override
  String get shopDashEmptyBody =>
      'The shop has not collected anything yet. The first sale is made at the point of sale.';

  @override
  String shopDashEmptyPeriodTitle(String period) {
    return 'No sale · $period';
  }

  @override
  String get shopDashEmptyPeriodBody =>
      'The shop collected nothing in this period.';

  @override
  String get shopDashOpenTill => 'Open the point of sale';

  @override
  String get shopDashErrorNetwork =>
      'The shop dashboard is read from the server. Check the connection and try again.';

  @override
  String get shopDashErrorSession =>
      'Your session has expired. Sign in again to see the shop.';

  @override
  String get shopDashErrorForbidden =>
      'Your account is not allowed to view the shop. Ask your school administrator for access.';

  @override
  String shopDashOffline(String at) {
    return 'Offline · figures from $at';
  }

  @override
  String shopDashUnsent(int count, String n, String amounts) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n sales on this device have not been sent yet',
      one: '1 sale on this device has not been sent yet',
    );
    return '$_temp0: $amounts, not included in these figures.';
  }

  @override
  String shopJournalSubtitle(
    String detail,
    int count,
    String n,
    String amounts,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n sales',
      one: '1 sale',
      zero: '0 sales',
    );
    return '$detail · $_temp0 · $amounts collected';
  }

  @override
  String shopJournalSubtitleStudents(String detail, int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n students',
      one: '1 student',
      zero: '0 students',
    );
    return '$detail · $_temp0';
  }

  @override
  String get shopJournalReport => 'Sales report';

  @override
  String get shopJournalBusy => 'Preparing…';

  @override
  String get shopJournalReportDone => 'Report ready';

  @override
  String shopJournalSaved(String name) {
    return 'File saved: $name';
  }

  @override
  String get shopJournalSaveFailed =>
      'The file could not be prepared. Try again.';

  @override
  String shopJournalTooLarge(int lines, int cap) {
    return '$lines sales: the file stops at $cap. Narrow the period or the filters.';
  }

  @override
  String get shopJournalStatusA11y => 'Sale status';

  @override
  String get shopJournalAll => 'All';

  @override
  String get shopJournalDelivered => 'Handed over';

  @override
  String get shopJournalToDeliver => 'To hand over';

  @override
  String get shopJournalCancelled => 'Cancelled';

  @override
  String get shopJournalViewA11y => 'Journal layout';

  @override
  String get shopJournalBySale => 'By sale';

  @override
  String get shopJournalByStudent => 'By student';

  @override
  String get shopJournalSearchHint => 'Payer, student, sale no.…';

  @override
  String get shopJournalFamily => 'Family';

  @override
  String get shopJournalClear => 'Clear filters';

  @override
  String get shopJournalClearChip => 'Remove this filter';

  @override
  String get shopJournalChipOverdue => 'For over 7 days';

  @override
  String get shopJournalChipAll => 'All years';

  @override
  String get shopJournalChipArticle => 'Chosen item';

  @override
  String get shopJournalColPayer => 'Payer';

  @override
  String get shopJournalColSoldAt => 'Sold on';

  @override
  String get shopJournalColSale => 'Sale';

  @override
  String get shopJournalColItems => 'Items';

  @override
  String get shopJournalColAmount => 'Amount';

  @override
  String get shopJournalColDelivery => 'Handover';

  @override
  String get shopJournalWalkIn => 'Walk-in customer';

  @override
  String shopJournalFor(String names) {
    return 'for $names';
  }

  @override
  String get shopJournalNoNumber => 'no number';

  @override
  String get shopJournalTagDelivered => 'Handed over';

  @override
  String get shopJournalTagAllDelivered => 'All handed over';

  @override
  String get shopJournalTagCancelled => 'Cancelled';

  @override
  String shopJournalTagLeft(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n to hand over',
    );
    return '$_temp0';
  }

  @override
  String shopJournalOpen(String number) {
    return 'See sale $number';
  }

  @override
  String shopJournalOpenLast(String name) {
    return 'See the last sale of $name';
  }

  @override
  String shopJournalRange(String from, String to, String total, String view) {
    String _temp0 = intl.Intl.selectLogic(view, {
      'STUDENT': 'students',
      'other': 'sales',
    });
    return '$from–$to of $total $_temp0';
  }

  @override
  String get shopJournalEmpty => 'No matching sale';

  @override
  String get shopJournalEmptyHint =>
      'Change the status, a filter or the search.';

  @override
  String get shopJournalLoading => 'Loading the sales journal';

  @override
  String get shopSaleOvertitle => 'Shop · sale';

  @override
  String shopSaleTitle(String number) {
    return 'Receipt $number';
  }

  @override
  String get shopSaleTitlePending => 'Sale without a receipt number';

  @override
  String shopSaleAt(String day, String time) {
    return '$day at $time';
  }

  @override
  String get shopSaleCollected => 'Collected · cash';

  @override
  String shopSaleItems(String n) {
    return 'Items · $n';
  }

  @override
  String get shopSaleDeliver => 'Hand over';

  @override
  String shopSaleDeliverN(String n) {
    return 'Hand over $n';
  }

  @override
  String shopSaleDeliveredOn(String day) {
    return 'Handed over $day';
  }

  @override
  String get shopSaleWaiting => 'To hand over · awaiting restock';

  @override
  String get shopSaleDeliverDone => 'Item handed over';

  @override
  String shopSaleDeliverDoneSub(String article) {
    return '$article leaves the stock.';
  }

  @override
  String get shopSaleDeliverFailed =>
      'The item could not be handed over. Try again.';

  @override
  String get shopSaleDeliverAbsent =>
      'This sale is not on this device yet: sync, then hand over the item.';

  @override
  String get shopSalePayment => 'Payment';

  @override
  String get shopSaleMode => 'Method';

  @override
  String get shopSaleModeCash => 'Cash, in full';

  @override
  String get shopSaleTill => 'Till';

  @override
  String get shopSaleListPrice => 'List price';

  @override
  String shopSaleListPriceValue(String amount, String rate) {
    return '$amount at a rate of $rate FC';
  }

  @override
  String get shopSalePayer => 'Payer';

  @override
  String get shopSaleName => 'Name';

  @override
  String get shopSalePhone => 'Phone';

  @override
  String get shopSaleTicket => 'Slip';

  @override
  String get shopSaleTicketAbsent =>
      'The slip prints from the device that made the sale, once numbered. Open the A4 receipt.';

  @override
  String get shopSaleReceipt => 'A4 receipt';

  @override
  String get shopSaleReceiptFailed =>
      'The receipt could not be fetched. Try again online.';

  @override
  String get shopSaleCancelHint =>
      'Only management can cancel a sale, on the same day, with a reason.';

  @override
  String get shopSaleCancelOffline => 'A sale cannot be cancelled offline.';

  @override
  String get shopSaleCancelNotToday =>
      'A sale can only be cancelled on the same day.';

  @override
  String get shopSaleCancelCashClosed =>
      'That day’s till is closed: the sale can no longer be cancelled.';

  @override
  String get shopSaleCancelAlready => 'This sale is already cancelled.';

  @override
  String get shopSaleCancel => 'Cancel the sale';

  @override
  String get shopSaleCancelTitle => 'Cancel this sale';

  @override
  String shopSaleCancelBody(String amounts) {
    return 'The sale is not deleted: it stays in the journal, struck through. $amounts leave the till and items already handed over return to stock. Remember to get the items back from the parent.';
  }

  @override
  String shopSaleCancelChange(String amount) {
    return 'Also take back the change given to the parent: $amount, which return to the till.';
  }

  @override
  String shopJournalChange(String amount) {
    return 'Change $amount';
  }

  @override
  String get shopSaleCancelReason => 'Reason (required)';

  @override
  String get shopSaleCancelNote => 'Details (optional)';

  @override
  String get shopSaleCancelBack => 'Go back';

  @override
  String get shopSaleCancelConfirm => 'Confirm cancellation';

  @override
  String get shopSaleCancelDone => 'Sale cancelled';

  @override
  String get shopSaleCancelFailed =>
      'The sale could not be cancelled. Check the connection and try again.';

  @override
  String shopSaleCancelledBy(String date, String name) {
    return 'Sale cancelled on $date by $name';
  }

  @override
  String shopSaleCancelledOn(String date) {
    return 'Sale cancelled on $date';
  }

  @override
  String shopSaleReason(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'WRONG_ARTICLE': 'Wrong item',
      'WRONG_QUANTITY': 'Wrong quantity',
      'WRONG_STUDENT': 'Wrong student',
      'PAYER_WITHDREW': 'Parent changed their mind',
      'DUPLICATE': 'Duplicate',
      'other': 'Other reason',
    });
    return '$_temp0';
  }

  @override
  String get shopAnomalyTitle => 'Anomalies to check';

  @override
  String shopAnomalyPrices(String applied, String expected) {
    return 'Sold at $applied, catalogue $expected';
  }

  @override
  String get shopAnomalyNone => 'No anomaly in the period.';

  @override
  String shopAnomalySource(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'SALE': 'Sale',
      'DELIVERY': 'Handover',
      'COUNT': 'Stock count',
      'other': 'Shop',
    });
    return '$_temp0';
  }

  @override
  String shopAnomalyType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'PRICE_DIVERGENCE': 'Price differs from the catalogue',
      'CATALOG_UNRESOLVABLE': 'Price not found in the catalogue',
      'RATE_DIVERGENCE': 'Rate differs from the school rate',
      'TENDER_UNDECLARED': 'Amount received not declared',
      'SOLD_AT_OUT_OF_YEAR': 'Date outside the school year',
      'SIZE_UNKNOWN': 'Size unknown to stock',
      'DELIVERED_BEYOND_DUE': 'Handed over beyond what was due',
      'DELIVERED_AFTER_CANCELLATION': 'Handed over after cancellation',
      'COUNT_DIFFERS_FROM_SERVER': 'Count differs from the server figure',
      'other': 'Gap to check',
    });
    return '$_temp0';
  }

  @override
  String get boutiqueStockMenu => 'Items and stock';

  @override
  String get boutiqueStockOvertitle => 'Shop · items and stock';

  @override
  String get boutiqueStockTitle => 'Items and stock';

  @override
  String get boutiqueStockSubtitle =>
      'The catalog, its prices per level and the stock size by size. Each sale takes out the item handed over; each delivery and each count is written here.';

  @override
  String get boutiqueStockLoading => 'Loading the catalog and the stock';

  @override
  String get boutiqueStockActionCatalog => 'Price catalog';

  @override
  String get boutiqueStockActionNew => 'New item';

  @override
  String get boutiqueStockActionInventory => 'Stock count';

  @override
  String get boutiqueStockActionReception => 'Stock delivery';

  @override
  String get boutiqueStockActionPrices => 'Edit prices';

  @override
  String get boutiqueStockNeedsNetwork =>
      'Offline: this action needs a connection.';

  @override
  String get boutiqueStockOfflineNote =>
      'Offline. Deliveries and counts are kept and will be sent when the network returns. Prices and items cannot be edited.';

  @override
  String get boutiqueStockCatalogPreparing => 'Preparing…';

  @override
  String get boutiqueStockTabArticles => 'Items and stock';

  @override
  String get boutiqueStockTabArticlesShort => 'Items';

  @override
  String get boutiqueStockTabPrices => 'Price grid';

  @override
  String get boutiqueStockTabPricesShort => 'Prices';

  @override
  String get boutiqueStockTabMovements => 'Movements';

  @override
  String get boutiqueStockTabsA11y => 'Page tabs';

  @override
  String get boutiqueStockTileAvailable => 'Items in stock';

  @override
  String boutiqueStockTileAvailableDetail(int tracked, int untracked) {
    String _temp0 = intl.Intl.pluralLogic(
      tracked,
      locale: localeName,
      other: '$tracked tracked items',
      one: '$tracked tracked item',
    );
    return '$_temp0 · $untracked untracked';
  }

  @override
  String get boutiqueStockTileOut => 'Out of stock';

  @override
  String get boutiqueStockTileOutDetail => 'sizes or items with 0 available';

  @override
  String get boutiqueStockTileLow => 'Low stock';

  @override
  String get boutiqueStockTileLowDetail => 'at or below the alert threshold';

  @override
  String get boutiqueStockTileReserved => 'Reserved, to hand over';

  @override
  String get boutiqueStockTileReservedDetail => 'paid, not handed over yet';

  @override
  String get boutiqueStockSearchHint => 'Search for an item, a code…';

  @override
  String get boutiqueStockSearchClear => 'Clear the search';

  @override
  String get boutiqueStockCards => 'Cards';

  @override
  String get boutiqueStockList => 'List';

  @override
  String get boutiqueStockAllFamilies => 'All families';

  @override
  String boutiqueStockFilterRemove(String filter) {
    return 'Remove the $filter filter';
  }

  @override
  String get boutiqueStockPerLevel => 'by level';

  @override
  String get boutiqueStockUniquePrice => 'single price';

  @override
  String get boutiqueStockNoPrice => 'no price';

  @override
  String boutiqueStockReserved(int count) {
    return '$count reserved';
  }

  @override
  String boutiqueStockOuts(int count) {
    return '$count out of stock';
  }

  @override
  String boutiqueStockLows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sizes low',
      one: '$count size low',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueStockLowSingle => 'Low stock';

  @override
  String get boutiqueStockOutSingle => 'Out of stock';

  @override
  String get boutiqueStockCorrect => 'Stock is fine';

  @override
  String boutiqueStockAlertUnder(int threshold) {
    return 'alert under $threshold';
  }

  @override
  String boutiqueStockCellReserved(int count) {
    return '$count res.';
  }

  @override
  String get boutiqueStockUntracked => 'Not tracked';

  @override
  String get boutiqueStockUntrackedNote =>
      'Not tracked: sold without leaving stock.';

  @override
  String get boutiqueStockUntrackedActe =>
      'Not tracked: an administrative document, sold without leaving stock.';

  @override
  String get boutiqueStockUntrackedActivity =>
      'Not tracked: an activity, sold without leaving stock.';

  @override
  String boutiqueStockAvailableWord(int count) {
    return 'available';
  }

  @override
  String boutiqueStockAvailableShort(int count) {
    return '$count avail.';
  }

  @override
  String get boutiqueStockNeverCounted => 'Not counted yet';

  @override
  String get boutiqueStockNeverCountedNote =>
      'Sold without stock control until it is received or counted.';

  @override
  String get boutiqueStockRetired => 'Withdrawn from sale';

  @override
  String get boutiqueStockReceive => 'Delivery';

  @override
  String get boutiqueStockCount => 'Count';

  @override
  String boutiqueStockOpenSheet(String article) {
    return 'Open $article';
  }

  @override
  String boutiqueStockReceiveOf(String article) {
    return 'Delivery of $article';
  }

  @override
  String boutiqueStockCountOf(String article) {
    return 'Count $article';
  }

  @override
  String get boutiqueStockColArticle => 'Item';

  @override
  String get boutiqueStockColPrice => 'Price';

  @override
  String get boutiqueStockColSizes => 'Stock by size';

  @override
  String get boutiqueStockColAvailable => 'Available';

  @override
  String get boutiqueStockColActions => 'Actions';

  @override
  String get boutiqueStockEmptyTitle => 'No item in the catalog';

  @override
  String get boutiqueStockEmptyMessage =>
      'Add a first item, then record its delivery to open the stock.';

  @override
  String get boutiqueStockEmptyReadOnly =>
      'Management has not added any item for this year yet.';

  @override
  String get boutiqueStockNoMatchTitle => 'No item matches';

  @override
  String get boutiqueStockNoMatchMessage =>
      'Check the spelling or change the family.';

  @override
  String get boutiqueStockNothingTitle => 'Nothing to report here';

  @override
  String get boutiqueStockNothingMessage =>
      'No item in this selection is affected.';

  @override
  String get boutiqueStockShowAll => 'Show all';

  @override
  String boutiqueStockCarryAction(String year) {
    return 'Bring back the $year catalog';
  }

  @override
  String boutiqueStockCarryDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items brought back',
      one: '1 item brought back',
      zero: 'No item brought back',
    );
    return '$_temp0';
  }

  @override
  String boutiqueStockCarryMessage(String year) {
    return 'Items and their prices return for $year. Stock follows each item.';
  }

  @override
  String boutiqueStockCarryMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prices are left to enter: their levels changed.',
      one: '$count price is left to enter: its level changed.',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueStockCarrySkipped => 'Left aside:';

  @override
  String get boutiqueStockCarrySkipAlready => 'already in the catalog';

  @override
  String get boutiqueStockCarrySkipCode => 'code already used';

  @override
  String get boutiqueStockCarrySkipLevels => 'no level matches';

  @override
  String get boutiqueStockCarrySkipOther => 'not brought back';

  @override
  String get boutiqueStockClose => 'Close';

  @override
  String get boutiqueStockCancel => 'Cancel';

  @override
  String get boutiqueStockPopinOvertitle => 'Items and stock';

  @override
  String get boutiqueStockReceptionIntro =>
      'What comes from the supplier, size by size. Items \"to hand over\" can then be handed over.';

  @override
  String get boutiqueStockChooseArticle => 'Choose an item…';

  @override
  String get boutiqueStockQuantities => 'Quantities received';

  @override
  String boutiqueStockQuantityHint(int available, int reserved) {
    return 'avail. $available · $reserved res.';
  }

  @override
  String boutiqueStockExpectedCounted(int expected, int counted) {
    return 'expected $expected, counted $counted';
  }

  @override
  String boutiqueStockQuantityHintPlain(int available) {
    return 'avail. $available';
  }

  @override
  String get boutiqueStockNoSize => 'Quantity';

  @override
  String get boutiqueStockSupplier => 'Supplier';

  @override
  String get boutiqueStockSupplierHint => 'Supplier name';

  @override
  String get boutiqueStockSupplierKnown => 'Already used';

  @override
  String boutiqueStockReceptionStamp(String date, String name) {
    return 'Recorded on $date by $name. The supplier is paid in Expenses.';
  }

  @override
  String boutiqueStockReceptionSave(int count) {
    return 'Save +$count';
  }

  @override
  String get boutiqueStockReceptionSaveEmpty => 'Save';

  @override
  String get boutiqueStockReceptionDone => 'Delivery recorded';

  @override
  String get boutiqueStockInventoryIntro =>
      'Count what is on the shelf and compare it with the expected stock (received, minus handed over). Every gap needs a reason.';

  @override
  String get boutiqueStockOpeningIntro =>
      'First count: what you enter becomes the opening stock. Count every size, including 0.';

  @override
  String get boutiqueStockCountedArticle => 'Item counted';

  @override
  String get boutiqueStockCounting => 'Count';

  @override
  String get boutiqueStockOpeningTitle => 'Opening stock';

  @override
  String get boutiqueStockExpected => 'exp.';

  @override
  String get boutiqueStockCounted => 'counted';

  @override
  String get boutiqueStockMatches => 'matches';

  @override
  String get boutiqueStockReason => 'Reason for the gap (required)';

  @override
  String get boutiqueStockReasonDamaged => 'Broken or damaged item';

  @override
  String get boutiqueStockReasonLost => 'Loss or theft';

  @override
  String get boutiqueStockReasonError => 'Earlier counting error';

  @override
  String get boutiqueStockReasonUnsold => 'Handed over without a recorded sale';

  @override
  String get boutiqueStockGapDirection =>
      'Only management can record a gap. Count again, or ask them to confirm this count.';

  @override
  String get boutiqueStockOpeningDirection =>
      'This item was never counted. Only management sets the opening stock.';

  @override
  String get boutiqueStockInventorySave => 'Confirm the count';

  @override
  String get boutiqueStockInventoryOk => 'Count matches';

  @override
  String get boutiqueStockInventoryGap => 'Count recorded with a gap';

  @override
  String get boutiqueStockOpeningDone => 'Opening stock recorded';

  @override
  String get boutiqueStockQueuedSub => 'Will be sent when the network returns';

  @override
  String get boutiqueStockGestureFailed =>
      'This action could not be kept on the tablet. Try again.';

  @override
  String boutiqueStockSheetOvertitle(String family) {
    return 'Item · $family';
  }

  @override
  String get boutiqueStockSheetTracked => 'Stock tracked, by size';

  @override
  String get boutiqueStockSheetTrackedNoSize => 'Stock tracked';

  @override
  String boutiqueStockSheetSold(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sold since the start of the year',
      one: '1 sold since the start of the year',
      zero: 'no sale since the start of the year',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueStockSheetPrices => 'Prices by level';

  @override
  String get boutiqueStockSheetPrice => 'Single price';

  @override
  String get boutiqueStockSheetPriceNote => 'size never changes the price';

  @override
  String boutiqueStockSheetStock(int threshold) {
    return 'Stock · alert threshold $threshold';
  }

  @override
  String get boutiqueStockSheetReceived => 'received';

  @override
  String get boutiqueStockSheetOnHand => 'on shelf';

  @override
  String get boutiqueStockSheetReserved => 'reserved';

  @override
  String get boutiqueStockSheetNoReceived =>
      'Total received and sales need a connection.';

  @override
  String get boutiqueStockSheetLocked => 'Edit the item: management';

  @override
  String get boutiqueStockEdit => 'Edit';

  @override
  String get boutiqueStockEditorNew => 'New item';

  @override
  String boutiqueStockEditorEdit(String label) {
    return 'Edit · $label';
  }

  @override
  String get boutiqueStockEditorNewIntro =>
      'The price always comes from the grid: the till never types it.';

  @override
  String get boutiqueStockEditorEditIntro =>
      'Past sales keep their price, frozen at the time of sale.';

  @override
  String get boutiqueStockLabel => 'Name';

  @override
  String get boutiqueStockLabelHint => 'e.g. Navy shorts';

  @override
  String get boutiqueStockCode => 'Code';

  @override
  String get boutiqueStockCodeAuto => 'auto';

  @override
  String get boutiqueStockFamily => 'Family';

  @override
  String get boutiqueStockPrice => 'Price';

  @override
  String get boutiqueStockPriceUnique => 'Single price';

  @override
  String get boutiqueStockPriceLevels => 'By level';

  @override
  String boutiqueStockPriceIn(String currency) {
    return 'Price ($currency)';
  }

  @override
  String get boutiqueStockSameForAll => 'Same price for all';

  @override
  String get boutiqueStockApply => 'Apply';

  @override
  String get boutiqueStockPriceKept => 'The new price applies to future sales.';

  @override
  String boutiqueStockPriceKeptSales(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count sales already made keep theirs.',
      one: 'The sale already made keeps its own.',
    );
    return 'The new price applies to future sales. $_temp0';
  }

  @override
  String get boutiqueStockStock => 'Stock';

  @override
  String get boutiqueStockTracked => 'Track stock';

  @override
  String get boutiqueStockSizesNone => 'No size';

  @override
  String get boutiqueStockSizesAge => 'By age';

  @override
  String get boutiqueStockSizesLetter => 'S to XL';

  @override
  String get boutiqueStockThreshold => 'Alert threshold';

  @override
  String get boutiqueStockSettingsLocked =>
      'Stock was already received or counted: tracking and sizes no longer change, to keep the accounts right.';

  @override
  String get boutiqueStockThresholdHint =>
      'At this number or below, the item shows as \"low stock\".';

  @override
  String get boutiqueStockSettingsShared =>
      'These settings apply to every year of this item.';

  @override
  String get boutiqueStockQuantitiesElsewhere =>
      'Quantities are not edited here: they change through a delivery or a count.';

  @override
  String get boutiqueStockRetire => 'Withdraw from sale';

  @override
  String get boutiqueStockRestore => 'Put back on sale';

  @override
  String get boutiqueStockCreate => 'Create the item';

  @override
  String get boutiqueStockSave => 'Save';

  @override
  String boutiqueStockMissing(String what) {
    return 'Missing: $what';
  }

  @override
  String get boutiqueStockMissingLabel => 'the name';

  @override
  String get boutiqueStockMissingPrice => 'the price';

  @override
  String get boutiqueStockCreated => 'Item created';

  @override
  String get boutiqueStockUpdated => 'Item updated';

  @override
  String get boutiqueStockRetiredDone => 'Item withdrawn from sale';

  @override
  String get boutiqueStockRestoredDone => 'Item back on sale';

  @override
  String get boutiqueStockGridRead =>
      'Read only: only management edits prices. Prices apply automatically at the till according to the student\'s level.';

  @override
  String get boutiqueStockGridReadDirection =>
      'Prices apply automatically at the till according to the student\'s level.';

  @override
  String get boutiqueStockGridEditing => 'Editing prices.';

  @override
  String get boutiqueStockGridEditingHint =>
      'Type the new price in the cell; Enter goes down to the next level, Tab moves to the next item. Nothing is saved before you check.';

  @override
  String boutiqueStockGridCycleMeta(int levels, int articles) {
    String _temp0 = intl.Intl.pluralLogic(
      levels,
      locale: localeName,
      other: '$levels levels',
      one: '$levels level',
    );
    String _temp1 = intl.Intl.pluralLogic(
      articles,
      locale: localeName,
      other: '$articles items',
      one: '$articles item',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get boutiqueStockGridLevel => 'Level';

  @override
  String boutiqueStockGridCell(String article, String level) {
    return 'Price of $article, $level';
  }

  @override
  String get boutiqueStockGridNone =>
      'No item on sale: the grid opens with the first item.';

  @override
  String get boutiqueStockShortcut => 'Shortcut';

  @override
  String get boutiqueStockSamePrice => 'same price';

  @override
  String boutiqueStockPriceEverywhere(String price) {
    return '$price everywhere';
  }

  @override
  String boutiqueStockChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prices changed',
      one: '1 price changed',
      zero: 'No change yet',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueStockInvalidPrices => 'A price is empty or unreadable.';

  @override
  String get boutiqueStockQuit => 'Leave';

  @override
  String get boutiqueStockReview => 'Check and save';

  @override
  String get boutiqueStockReviewTitle => 'Check the new prices';

  @override
  String get boutiqueStockReviewIntro => 'They apply from the next sale.';

  @override
  String get boutiqueStockReviewAll => 'All levels';

  @override
  String get boutiqueStockReviewStale =>
      'Another device changed these prices meanwhile. Here is their current value: check, then save.';

  @override
  String get boutiqueStockBack => 'Back to the grid';

  @override
  String boutiqueStockSavePrices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count prices',
      one: 'Save $count price',
    );
    return '$_temp0';
  }

  @override
  String boutiqueStockPricesSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prices saved',
      one: '$count price saved',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueStockLeaveTitle => 'What about the changes?';

  @override
  String boutiqueStockLeaveMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changed prices are not saved.',
      one: '$count changed price is not saved.',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueStockLeaveInvalid => 'A price being typed is not saved.';

  @override
  String get boutiqueStockLeaveDiscard => 'Discard the changes';

  @override
  String get boutiqueStockLeaveStay => 'Keep editing';

  @override
  String get boutiqueStockMovementsTitle => 'Stock movements';

  @override
  String get boutiqueStockMovementsSubtitle =>
      'Deliveries, counts, item and price changes. Outgoing stock is hand-overs, shown in the sales journal.';

  @override
  String boutiqueStockMovementsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count movements',
      one: '$count movement',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueStockMovementsMore => 'Show more';

  @override
  String get boutiqueStockMovementsEmptyTitle => 'No movement this year';

  @override
  String get boutiqueStockMovementsEmptyMessage =>
      'The first delivery or count will be written here.';

  @override
  String get boutiqueStockKindReception => 'Delivery';

  @override
  String get boutiqueStockKindInventory => 'Count';

  @override
  String get boutiqueStockKindOpening => 'Opening stock';

  @override
  String get boutiqueStockKindCreated => 'Creation';

  @override
  String get boutiqueStockKindUpdated => 'Change';

  @override
  String get boutiqueStockKindPrices => 'Price change';

  @override
  String get boutiqueStockKindRetired => 'Withdrawn from sale';

  @override
  String get boutiqueStockKindRestored => 'Back on sale';

  @override
  String get boutiqueStockKindOther => 'Other movement';

  @override
  String boutiqueStockCountedUnits(int count) {
    return '$count counted';
  }

  @override
  String get boutiqueStockAgeUnit => '(years)';

  @override
  String get boutiqueStockAnomaly =>
      'Count to check: the stock had moved meanwhile.';

  @override
  String boutiqueStockLocalPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stock actions are waiting for the network',
      one: '$count stock action is waiting for the network',
    );
    return '$_temp0';
  }

  @override
  String boutiqueStockLocalRefused(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stock actions refused by the server',
      one: '$count stock action refused by the server',
    );
    return '$_temp0';
  }

  @override
  String get boutiqueStockLocalRefusedHint =>
      'The stock shown does not include them. Repeat the action once the cause is fixed.';

  @override
  String get boutiqueStockRefOpeningRequired =>
      'a first count by management is needed';

  @override
  String get boutiqueStockRefAlreadyOpened =>
      'the opening stock was already set';

  @override
  String get boutiqueStockRefReason => 'the reason for the gap was missing';

  @override
  String get boutiqueStockRefSize => 'a size no longer exists for this item';

  @override
  String get boutiqueStockRefUntracked => 'this item is no longer tracked';

  @override
  String get boutiqueStockRefForbidden => 'the gap needs management';

  @override
  String get boutiqueStockRefUnknownArticle =>
      'this item no longer exists on the server';

  @override
  String get boutiqueStockRefOther => 'the server did not accept it';

  @override
  String get boutiqueStockErrNetwork =>
      'The server did not answer. Your entry is kept: try again.';

  @override
  String get boutiqueStockErrSession =>
      'Your session expired. Sign in again: your entry stays here while the window is open.';

  @override
  String get boutiqueStockErrForbidden =>
      'Your account does not have this right. Ask management.';

  @override
  String get boutiqueStockErrServer =>
      'The server could not save. Your entry is kept: try again.';

  @override
  String boutiqueStockErrIncident(String code) {
    return 'Code: $code';
  }

  @override
  String get boutiqueStockErrCodeTaken =>
      'This code is already used by another item.';

  @override
  String get boutiqueStockErrLocked =>
      'Stock was received or counted: tracking and sizes no longer change.';

  @override
  String get boutiqueStockErrInvalid =>
      'The server refused these values. Check the code, prices and sizes.';

  @override
  String get boutiqueStockErrBusy =>
      'Another document is being prepared. Try again in a moment.';

  @override
  String get boutiqueStockErrCatalog =>
      'The catalog could not be prepared. Try again.';

  @override
  String get boutiqueStockRetry => 'Try again';

  @override
  String get boutiqueStockReconnect => 'Sign in again';

  @override
  String get boutiqueStockNetworkTitle => 'No connection';

  @override
  String get boutiqueStockNetworkMessage =>
      'This list comes from the server. Check the network, then try again.';

  @override
  String get boutiqueStockSessionTitle => 'Session expired';

  @override
  String get boutiqueStockSessionMessage => 'Sign in again to continue.';

  @override
  String get boutiqueStockForbiddenTitle => 'Access denied';

  @override
  String get boutiqueStockForbiddenMessage =>
      'Your account cannot view items and stock. Contact the administrator.';

  @override
  String get boutiqueStockServerTitle => 'The stock could not be read';

  @override
  String get boutiqueStockServerMessage =>
      'Something went wrong. Try again; if it returns, give the code to the administrator.';

  @override
  String shopDashShare(int n) {
    return '$n%';
  }

  @override
  String get hrDashTitle => 'Who works at the school?';

  @override
  String hrDashYear(String year) {
    return 'year $year';
  }

  @override
  String hrDashAverage(String value) {
    return 'average seniority $value years';
  }

  @override
  String get hrDashTileFiles => 'Files to complete';

  @override
  String get hrDashTileFilesShort => 'Files';

  @override
  String get hrDashTileFilesSome => 'documents missing from the file';

  @override
  String get hrDashTileFilesNone => 'every file is complete';

  @override
  String get hrDashTileSeniorityShort => 'Seniority';

  @override
  String hrDashNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new this year',
    );
    return '$_temp0';
  }

  @override
  String hrDashNewShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new',
    );
    return '$_temp0';
  }

  @override
  String get hrBandUnderTwoShort => '< 2 years';

  @override
  String get hrBandOverTenShort => '> 10 years';

  @override
  String get hrDashViewOverview => 'Overview';

  @override
  String get hrDashViewOverviewShort => 'View';

  @override
  String get hrDashViewListShort => 'List';

  @override
  String get hrDashViewsA11y => 'Staff dashboard views';

  @override
  String get hrDashCategoryTitle => 'By category';

  @override
  String get hrDashCategoryHint => 'Tap a row to see these staff members';

  @override
  String hrDashShare(int percent) {
    return '$percent% of total';
  }

  @override
  String get hrDashSeniorityTitle => 'Seniority';

  @override
  String get hrDashSeniorityHint =>
      'Since joining the school · tap a band to see these staff members';

  @override
  String hrDashSeniorityUndated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff members without a start date are in no band',
      one: '1 staff member without a start date is in no band',
    );
    return '$_temp0';
  }

  @override
  String get hrBandUnderTwo => 'Under 2 years';

  @override
  String get hrBandTwoToFive => '2 to 5 years';

  @override
  String get hrBandSixToTen => '6 to 10 years';

  @override
  String get hrBandOverTen => 'Over 10 years';

  @override
  String get hrDashFilesTitle => 'Administrative files';

  @override
  String get hrDashFilesHint => 'Documents received per staff member';

  @override
  String hrDashFilesPercent(int percent) {
    return '$percent%';
  }

  @override
  String hrDashFilesDetail(int complete, int total) {
    return 'of files are complete · $complete of $total';
  }

  @override
  String hrDashFilesSee(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See the $count files to complete',
      one: 'See the file to complete',
    );
    return '$_temp0';
  }

  @override
  String get hrDashNote =>
      'Attendance and payroll have their own modules: *HR · Attendance* for clocking and punctuality, *HR · Payroll* for salaries, advances and loans.';

  @override
  String get hrDashTablet =>
      'Offline · figures computed on this tablet, pending entries included';

  @override
  String get hrDashAll => 'All';

  @override
  String get hrDashSortA11y => 'Sort';

  @override
  String get hrDashSortName => 'Name';

  @override
  String get hrDashSortOldest => 'Longest serving';

  @override
  String get hrDashSortNewest => 'Most recent';

  @override
  String get hrDashIncompleteChip => 'Incomplete file';

  @override
  String get hrDashClearChip => 'Remove this filter';

  @override
  String get hrDashClearFilters => 'Clear filters';

  @override
  String hrDashRange(int from, int to, int total) {
    return '$from–$to of $total staff';
  }

  @override
  String get hrDashPdfReady => 'PDF ready';

  @override
  String get hrLegendSynced => 'synced';

  @override
  String get hrLegendPending => 'on the tablet';

  @override
  String get hrLegendFailed => 'sending failed';
}
