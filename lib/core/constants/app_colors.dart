import 'package:school_app_flutter/core/theme/tokens/app_colors.dart' as tokens;

class AppColors {
  AppColors._();

  static const bleuArdoise = tokens.AppColors.bleuArdoise;
  static const bleuProfond = tokens.AppColors.bleuProfond;
  static const terreCuite = tokens.AppColors.terreCuite;
  static const orDoux = tokens.AppColors.orDoux;
  static const terreCuiteDark = tokens.AppColors.terreCuiteDark;
  static const terreCuiteSoft = tokens.AppColors.terreCuiteSoft;
  static const terreCuiteMuted = tokens.AppColors.terreCuiteMuted;
  static const bleuArdoiseSoft = tokens.AppColors.bleuArdoiseSoft;
  static const vertSavane = tokens.AppColors.vertSavane;
  static const blancCasse = tokens.AppColors.blancCasse;
  static const papier = tokens.AppColors.papier;
  static const noirChaud = tokens.AppColors.noirChaud;
  static const info = tokens.AppColors.info;
  static const error = tokens.AppColors.error;
  static const gestureInfoSoft = tokens.AppColors.gestureInfoSoft;
  static const gestureDangerSoft = tokens.AppColors.gestureDangerSoft;
  static const gestureShadow = tokens.AppColors.gestureShadow;
  static const gestureOk = tokens.AppColors.gestureOk;
  static const gestureOkSoft = tokens.AppColors.gestureOkSoft;
  static const gestureWarn = tokens.AppColors.gestureWarn;
  static const gestureWarnSoft = tokens.AppColors.gestureWarnSoft;
  static const gestureNeutral = tokens.AppColors.gestureNeutral;
  static const gestureNeutralSoft = tokens.AppColors.gestureNeutralSoft;
  static const motionScrim = tokens.AppColors.motionScrim;
  static const motionConfirmVeil = tokens.AppColors.motionConfirmVeil;
  static const rowHoverWarm = tokens.AppColors.rowHoverWarm;
  static const rowHoverWash = tokens.AppColors.rowHoverWash;
  static const rowHoverWashNone = tokens.AppColors.rowHoverWashNone;
  static const textMuted = tokens.AppColors.textMuted;
  static const textOnDark = tokens.AppColors.textOnDark;
  static const surface = tokens.AppColors.surface;
  static const surfaceAlt = tokens.AppColors.surfaceAlt;
  static const surfaceRaised = tokens.AppColors.surfaceRaised;
  static const codeChipSurface = tokens.AppColors.codeChipSurface;
  static const codeChipBorder = tokens.AppColors.codeChipBorder;
  static const surfaceDark = tokens.AppColors.surfaceDark;
  static const borderStrong = tokens.AppColors.borderStrong;
  static const stateHover = tokens.AppColors.stateHover;
  static const statePressed = tokens.AppColors.statePressed;
  static const stateFocus = tokens.AppColors.stateFocus;
  static const stateFocusOnDark = tokens.AppColors.stateFocusOnDark;
  static const stateHoverOnDark = tokens.AppColors.stateHoverOnDark;
  static const statePressedOnDark = tokens.AppColors.statePressedOnDark;
  static const stateDisabled = tokens.AppColors.stateDisabled;
  static const fabBackground = tokens.AppColors.fabBackground;

  // Base palette
  static const indigo = tokens.AppColors.bleuArdoise;
  static const indigoDark = tokens.AppColors.bleuProfond;
  static const green = tokens.AppColors.vertSavane;
  static const red = tokens.AppColors.error;
  static const background = tokens.AppColors.surface;
  static const textPrimary = tokens.AppColors.textPrimary;
  static const textSecondary = tokens.AppColors.textSecondary;
  static const border = tokens.AppColors.border;

  // Page background palette (gradient + halos — partagé entre tous les modules)
  static const pageBackgroundGradientStart = tokens.AppColors.surface;
  static const pageBackgroundGradientEnd = tokens.AppColors.surfaceCool;
  static const pageBackgroundHaloBlue = tokens.AppColors.bleuArdoise;
  static const pageBackgroundHaloTerracotta = tokens.AppColors.terreCuite;

  // Finance detail palette
  static const financeDetailCard = tokens.AppColors.financeDetailCard;
  static const financeDetailMutedSurface =
      tokens.AppColors.financeDetailMutedSurface;
  static const financeDetailAccent = tokens.AppColors.financeDetailAccent;
  static const financeDetailAccentSoft =
      tokens.AppColors.financeDetailAccentSoft;
  static const financeDetailSecondaryAccent =
      tokens.AppColors.financeDetailSecondaryAccent;
  static const financeDetailSecondaryAccentSoft =
      tokens.AppColors.financeDetailSecondaryAccentSoft;
  static const financeDetailSuccessSoft =
      tokens.AppColors.financeDetailSuccessSoft;
  static const financeDetailWarningSoft =
      tokens.AppColors.financeDetailWarningSoft;
  static const financeDetailDangerSoft =
      tokens.AppColors.financeDetailDangerSoft;
  static const financeDetailShadow = tokens.AppColors.financeDetailShadow;

  // Finance — Paiements (violet)
  static const financeDetailPaymentsAccent =
      tokens.AppColors.financeDetailPaymentsAccent;
  static const financeDetailPaymentsAccentLight =
      tokens.AppColors.financeDetailPaymentsAccentLight;
  static const financeDetailPaymentsAccentSoft =
      tokens.AppColors.financeDetailPaymentsAccentSoft;

  // Finance — Charges (émeraude) — utilisé pour la liste des charges
  static const financeDetailChargesAccent =
      tokens.AppColors.financeDetailChargesAccent;
  static const financeDetailChargesAccentSoft =
      tokens.AppColors.financeDetailChargesAccentSoft;

  // Finance — Info charge (orange ardoise) — utilisé pour la page de détail d'une charge
  static const financeDetailChargeInfoAccent =
      tokens.AppColors.financeDetailChargeInfoAccent;
  static const financeDetailChargeInfoAccentSoft =
      tokens.AppColors.financeDetailChargeInfoAccentSoft;
  static const financeDetailChargeInfoSurface =
      tokens.AppColors.financeDetailChargeInfoSurface;
  static const financeDetailChargeInfoSurfaceAlt =
      tokens.AppColors.financeDetailChargeInfoSurfaceAlt;

  // Finance — Méta badge Cycle (ambre)
  static const financeCrossedAccent = tokens.AppColors.financeCrossedAccent;
  static const financeCrossedSurface = tokens.AppColors.financeCrossedSurface;
  static const financeDetailAmber = tokens.AppColors.financeDetailAmber;
  static const financeDetailAmberSoft = tokens.AppColors.financeDetailAmberSoft;

  // Finance — Méta badge Niveau (teal)
  static const financeDetailTeal = tokens.AppColors.financeDetailTeal;
  static const financeDetailTealSoft = tokens.AppColors.financeDetailTealSoft;

  // Finance detail section tones
  static const financeDetailStudentSurface =
      tokens.AppColors.financeDetailStudentSurface;
  static const financeDetailStudentSurfaceAlt =
      tokens.AppColors.financeDetailStudentSurfaceAlt;
  static const financeDetailInfoSurface =
      tokens.AppColors.financeDetailInfoSurface;
  static const financeDetailInfoSurfaceAlt =
      tokens.AppColors.financeDetailInfoSurfaceAlt;
  static const financeDetailPaymentsSurface =
      tokens.AppColors.financeDetailPaymentsSurface;
  static const financeDetailPaymentsSurfaceAlt =
      tokens.AppColors.financeDetailPaymentsSurfaceAlt;
  static const financeDetailChargesSurface =
      tokens.AppColors.financeDetailChargesSurface;
  static const financeDetailChargesSurfaceAlt =
      tokens.AppColors.financeDetailChargesSurfaceAlt;
  static const financeDetailStudentTitle =
      tokens.AppColors.financeDetailStudentTitle;
  static const financeDetailInfoTitle = tokens.AppColors.financeDetailInfoTitle;
  static const financeDetailPaymentsTitle =
      tokens.AppColors.financeDetailPaymentsTitle;
  static const financeDetailChargesTitle =
      tokens.AppColors.financeDetailChargesTitle;

  static const financeDetailChargeRowPaid =
      tokens.AppColors.financeDetailChargeRowPaid;
  static const financeDetailChargeRowPartial =
      tokens.AppColors.financeDetailChargeRowPartial;
  static const financeDetailChargeRowDue =
      tokens.AppColors.financeDetailChargeRowDue;

  // Statut de frais — spec Facturation §20
  static const feeStatusPaid = tokens.AppColors.feeStatusPaid;
  static const feeStatusPaidSoft = tokens.AppColors.feeStatusPaidSoft;
  static const feeStatusPaidOnDark = tokens.AppColors.feeStatusPaidOnDark;
  static const feeStatusPaidBorder = tokens.AppColors.feeStatusPaidBorder;
  static const feeStatusPartial = tokens.AppColors.feeStatusPartial;
  static const feeStatusPartialSoft = tokens.AppColors.feeStatusPartialSoft;
  static const feeStatusPartialBorder = tokens.AppColors.feeStatusPartialBorder;
  static const feeStatusPartialInk = tokens.AppColors.feeStatusPartialInk;
  static const feeStatusDue = tokens.AppColors.feeStatusDue;
  static const feeStatusDueSoft = tokens.AppColors.feeStatusDueSoft;
  static const feeStatusDueOnDark = tokens.AppColors.feeStatusDueOnDark;
  static const feeStatusDueBorder = tokens.AppColors.feeStatusDueBorder;
  static const billingHelpSurface = tokens.AppColors.billingHelpSurface;
  static const billingHelpBorder = tokens.AppColors.billingHelpBorder;
  static const billingPaymentMedallionSoft =
      tokens.AppColors.billingPaymentMedallionSoft;

  // Disciplinary detail palette
  static const disciplinaryDetailCard = tokens.AppColors.disciplinaryDetailCard;
  static const disciplinaryDetailAccent =
      tokens.AppColors.disciplinaryDetailAccent;
  static const disciplinaryDetailAccentSoft =
      tokens.AppColors.disciplinaryDetailAccentSoft;
  static const disciplinaryDetailTeal = tokens.AppColors.disciplinaryDetailTeal;
  static const disciplinaryDetailTealSoft =
      tokens.AppColors.disciplinaryDetailTealSoft;
  static const disciplinaryDetailInfoSurface =
      tokens.AppColors.disciplinaryDetailInfoSurface;
  static const disciplinaryDetailShadow =
      tokens.AppColors.disciplinaryDetailShadow;

  // Classes organisation palette
  static const classesHeroGradientStart =
      tokens.AppColors.classesHeroGradientStart;
  static const classesHeroGradientEnd = tokens.AppColors.classesHeroGradientEnd;
  static const classesSectionSurface = tokens.AppColors.classesSectionSurface;
  static const classesInfoBannerSurface =
      tokens.AppColors.classesInfoBannerSurface;
  static const classesInfoBannerBorder =
      tokens.AppColors.classesInfoBannerBorder;
  static const classesClassroomSurface =
      tokens.AppColors.classesClassroomSurface;
  static const classesMemberSurface = tokens.AppColors.classesMemberSurface;
  static const classesChipGirlsBg = tokens.AppColors.classesChipGirlsBg;
  static const classesChipGirlsFg = tokens.AppColors.classesChipGirlsFg;
  static const classesChipBoysBg = tokens.AppColors.classesChipBoysBg;
  static const classesChipBoysFg = tokens.AppColors.classesChipBoysFg;
  static const classesChipTotalBg = tokens.AppColors.classesChipTotalBg;
  static const classesChipTotalFg = tokens.AppColors.classesChipTotalFg;
  static const classesFocusRing = tokens.AppColors.classesFocusRing;
  static const classesDisabledBg = tokens.AppColors.classesDisabledBg;

  // Relationship colours
  static const relationshipFather = tokens.AppColors.relationshipFather;
  static const relationshipMother = tokens.AppColors.relationshipMother;
  static const relationshipGuardian = tokens.AppColors.relationshipGuardian;
  static const relationshipUncle = tokens.AppColors.relationshipUncle;
  static const relationshipAunt = tokens.AppColors.relationshipAunt;
  static const relationshipGrandparent =
      tokens.AppColors.relationshipGrandparent;
  static const relationshipOther = tokens.AppColors.relationshipOther;

  static const success = tokens.AppColors.success;
  static const warning = tokens.AppColors.warning;
  static const warningInk = tokens.AppColors.warningInk;
  static const muted = tokens.AppColors.textMuted;
  static const danger = tokens.AppColors.error;

  // Enrollment stats dashboard palette
  static const enrollmentStatsAccent = tokens.AppColors.enrollmentStatsAccent;
  static const enrollmentStatsAccentSoft =
      tokens.AppColors.enrollmentStatsAccentSoft;
  static const enrollmentStatsFirst = tokens.AppColors.enrollmentStatsFirst;

  static const presenceSummaryTintTop = tokens.AppColors.presenceSummaryTintTop;
  static const presenceSummaryTintBottom =
      tokens.AppColors.presenceSummaryTintBottom;
  static const enrollmentStatsFirstSoft =
      tokens.AppColors.enrollmentStatsFirstSoft;
  static const enrollmentStatsRe = tokens.AppColors.enrollmentStatsRe;
  static const enrollmentStatsReSoft = tokens.AppColors.enrollmentStatsReSoft;
  static const enrollmentStatsPre = tokens.AppColors.enrollmentStatsPre;
  static const enrollmentStatsPreSoft = tokens.AppColors.enrollmentStatsPreSoft;
  static const enrollmentStatsPaceBar = tokens.AppColors.enrollmentStatsPaceBar;
  static const enrollmentStatsCycleMaternelle =
      tokens.AppColors.enrollmentStatsCycleMaternelle;
  static const enrollmentStatsCyclePrimaire =
      tokens.AppColors.enrollmentStatsCyclePrimaire;
  static const enrollmentStatsCycleSecondaire =
      tokens.AppColors.enrollmentStatsCycleSecondaire;
  static const enrollmentStatsInProgress =
      tokens.AppColors.enrollmentStatsInProgress;
  static const enrollmentStatsInProgressSoft =
      tokens.AppColors.enrollmentStatsInProgressSoft;
  static const enrollmentStatsMale = tokens.AppColors.enrollmentStatsMale;
  static const enrollmentStatsFemale = tokens.AppColors.enrollmentStatsFemale;
  static const enrollmentBannerGaugeGirls =
      tokens.AppColors.enrollmentBannerGaugeGirls;
  static const enrollmentBannerGaugeNew =
      tokens.AppColors.enrollmentBannerGaugeNew;
  static const enrollmentBannerGaugeComplete =
      tokens.AppColors.enrollmentBannerGaugeComplete;
  static const enrollmentBannerTabTray =
      tokens.AppColors.enrollmentBannerTabTray;
  static const enrollmentBannerTabBadgeSelected =
      tokens.AppColors.enrollmentBannerTabBadgeSelected;
  static const enrollmentStatsCardSurface =
      tokens.AppColors.enrollmentStatsCardSurface;
  static const enrollmentStatsChartGrid =
      tokens.AppColors.enrollmentStatsChartGrid;

  // Disciplines — tableau de bord des presences
  static const presenceStatePresentSoft =
      tokens.AppColors.presenceStatePresentSoft;
  static const presenceStateJustifiedSoft =
      tokens.AppColors.presenceStateJustifiedSoft;
  static const presenceStateUnjustifiedSoft =
      tokens.AppColors.presenceStateUnjustifiedSoft;
  static const attendanceOverviewRecordedSoft =
      tokens.AppColors.attendanceOverviewRecordedSoft;
  static const absenceReasonGold = tokens.AppColors.absenceReasonGold;

  // Academics — détail d'un cours (spec Détail-Cours)
  static const academicsInterro = tokens.AppColors.academicsInterro;
  static const academicsInterroSoft = tokens.AppColors.academicsInterroSoft;
  static const academicsDevoir = tokens.AppColors.academicsDevoir;
  static const academicsDevoirSoft = tokens.AppColors.academicsDevoirSoft;
  static const academicsExamen = tokens.AppColors.academicsExamen;
  static const academicsExamenSoft = tokens.AppColors.academicsExamenSoft;
  static const academicsStatutClosed = tokens.AppColors.academicsStatutClosed;
  static const academicsStatutClosedSoft =
      tokens.AppColors.academicsStatutClosedSoft;
  static const academicsStatutCurrent = tokens.AppColors.academicsStatutCurrent;
  static const academicsStatutCurrentSoft =
      tokens.AppColors.academicsStatutCurrentSoft;
  static const academicsStatutUpcoming =
      tokens.AppColors.academicsStatutUpcoming;
  static const academicsStatutUpcomingSoft =
      tokens.AppColors.academicsStatutUpcomingSoft;
  static const academicsScoreFail = tokens.AppColors.academicsScoreFail;
  static const academicsScoreFailSoft = tokens.AppColors.academicsScoreFailSoft;
  static const academicsScoreWeak = tokens.AppColors.academicsScoreWeak;
  static const academicsScoreWeakSoft = tokens.AppColors.academicsScoreWeakSoft;
  static const academicsScoreGood = tokens.AppColors.academicsScoreGood;
  static const academicsScoreGoodSoft = tokens.AppColors.academicsScoreGoodSoft;

  // Inscriptions ▸ tableau de bord — encres et verdicts (spec couleurs)
  static const bleuArdoiseLight = tokens.AppColors.bleuArdoiseLight;
  static const insInkMain = tokens.AppColors.insInkMain;
  static const insInkLabel = tokens.AppColors.insInkLabel;
  static const insInkSub = tokens.AppColors.insInkSub;
  static const insInkUnit = tokens.AppColors.insInkUnit;
  static const insInkMeta = tokens.AppColors.insInkMeta;
  static const insVerdictOk = tokens.AppColors.insVerdictOk;
  static const insVerdictWarn = tokens.AppColors.insVerdictWarn;
  static const orSurPave = tokens.AppColors.orSurPave;
  static const insVerdictBad = tokens.AppColors.insVerdictBad;
  static const ambreInk = tokens.AppColors.ambreInk;
  static const insOcre = tokens.AppColors.insOcre;
  static const insTdbBarTrack = tokens.AppColors.insTdbBarTrack;
  static const textMutedAa = tokens.AppColors.textMutedAa;

  // Écrans de liste (spec Première inscription)
  static const terreCuiteInk = tokens.AppColors.terreCuiteInk;
  static const listeInkSubtitle = tokens.AppColors.listeInkSubtitle;
  static const listeInkDrawerSub = tokens.AppColors.listeInkDrawerSub;

  // Tableaux de bord — sous-lignes teintées et anneau
  static const paveInkAttendu = tokens.AppColors.paveInkAttendu;
  static const paveInkPercu = tokens.AppColors.paveInkPercu;
  static const paveInkReste = tokens.AppColors.paveInkReste;
  static const finRingTrack = tokens.AppColors.finRingTrack;

  static const suspendedInk = tokens.AppColors.suspendedInk;
  static const suspendedSurface = tokens.AppColors.suspendedSurface;
  static const suspendedBorder = tokens.AppColors.suspendedBorder;

  // ── Trésorerie ──
  static const treasuryUsdDeep = tokens.AppColors.treasuryUsdDeep;
  static const treasuryUsdMid = tokens.AppColors.treasuryUsdMid;
  static const treasuryUsdEnd = tokens.AppColors.treasuryUsdEnd;
  static const treasuryCdfDeep = tokens.AppColors.treasuryCdfDeep;
  static const treasuryCdfMid = tokens.AppColors.treasuryCdfMid;
  static const treasuryCdfEnd = tokens.AppColors.treasuryCdfEnd;
  static const treasuryUsdInk = tokens.AppColors.treasuryUsdInk;
  static const treasuryUsdSoft = tokens.AppColors.treasuryUsdSoft;
  static const treasuryUsdBorder = tokens.AppColors.treasuryUsdBorder;
  static const treasuryCdfInk = tokens.AppColors.treasuryCdfInk;
  static const treasuryCdfSoft = tokens.AppColors.treasuryCdfSoft;
  static const treasuryCdfBorder = tokens.AppColors.treasuryCdfBorder;
  static const treasuryOpeningInk = tokens.AppColors.treasuryOpeningInk;
  static const treasuryOpeningSoft = tokens.AppColors.treasuryOpeningSoft;
  static const treasuryOpeningBorder = tokens.AppColors.treasuryOpeningBorder;
  static const treasuryOpeningLine = tokens.AppColors.treasuryOpeningLine;
  static const treasuryOutflowInk = tokens.AppColors.treasuryOutflowInk;
  static const treasuryOutflowSoft = tokens.AppColors.treasuryOutflowSoft;
  static const treasuryOutflowBorder = tokens.AppColors.treasuryOutflowBorder;
  static const treasuryPendingInk = tokens.AppColors.treasuryPendingInk;
  static const treasuryPendingSoft = tokens.AppColors.treasuryPendingSoft;
  static const treasuryPendingBorder = tokens.AppColors.treasuryPendingBorder;
  static const treasuryTableHeaderInk = tokens.AppColors.treasuryTableHeaderInk;
  static const treasuryTableZebra = tokens.AppColors.treasuryTableZebra;
  static const treasuryTableHover = tokens.AppColors.treasuryTableHover;
  static const treasuryNoteBg = tokens.AppColors.treasuryNoteBg;
  static const treasuryNoteBorder = tokens.AppColors.treasuryNoteBorder;
  static const treasuryNoteText = tokens.AppColors.treasuryNoteText;
  static const treasuryNoteStrong = tokens.AppColors.treasuryNoteStrong;
  static const exportPdfInk = tokens.AppColors.exportPdfInk;
  static const exportPdfSoft = tokens.AppColors.exportPdfSoft;
  static const exportExcelInk = tokens.AppColors.exportExcelInk;
  static const exportExcelSoft = tokens.AppColors.exportExcelSoft;
  static const treasuryPdfInk = tokens.AppColors.treasuryPdfInk;
  static const treasuryPdfSoft = tokens.AppColors.treasuryPdfSoft;
  static const treasuryExcelInk = tokens.AppColors.treasuryExcelInk;
  static const treasuryExcelSoft = tokens.AppColors.treasuryExcelSoft;
  static const treasuryRunningPill = tokens.AppColors.treasuryRunningPill;
  static const treasuryRunningPillInk = tokens.AppColors.treasuryRunningPillInk;
  static const treasuryClosedPill = tokens.AppColors.treasuryClosedPill;
  static const treasuryClosedPillInk = tokens.AppColors.treasuryClosedPillInk;
  static const treasuryKpiUpInk = tokens.AppColors.treasuryKpiUpInk;
  static const treasuryKpiDownInk = tokens.AppColors.treasuryKpiDownInk;
  static const treasuryChartGrid = tokens.AppColors.treasuryChartGrid;
  static const treasuryChartAxisInk = tokens.AppColors.treasuryChartAxisInk;
  static const treasuryChartFutureFill =
      tokens.AppColors.treasuryChartFutureFill;
  static const treasuryChartFutureHatch =
      tokens.AppColors.treasuryChartFutureHatch;
  static const treasuryChartFutureInk = tokens.AppColors.treasuryChartFutureInk;
  static const treasuryFilterShadow = tokens.AppColors.treasuryFilterShadow;
  static const treasuryRegisterShadow = tokens.AppColors.treasuryRegisterShadow;
  static const treasuryCardShadow = tokens.AppColors.treasuryCardShadow;

  // ── Résultats ▸ Tableau de bord ──
  static const rtbClosedSoft = tokens.AppColors.rtbClosedSoft;
  static const rtbUpInk = tokens.AppColors.rtbUpInk;
  static const rtbCurrentSoft = tokens.AppColors.rtbCurrentSoft;
  static const rtbCurrentBorder = tokens.AppColors.rtbCurrentBorder;
  static const rtbCurrentText = tokens.AppColors.rtbCurrentText;
  static const rtbUpcomingSoft = tokens.AppColors.rtbUpcomingSoft;
  static const rtbDownSoft = tokens.AppColors.rtbDownSoft;
  static const rtbDownInk = tokens.AppColors.rtbDownInk;
  static const rtbGroupSurface = tokens.AppColors.rtbGroupSurface;
  static const rtbGroupBorder = tokens.AppColors.rtbGroupBorder;
  static const rtbGroupSelectedSurface =
      tokens.AppColors.rtbGroupSelectedSurface;
  static const rtbGroupSelectedBorder = tokens.AppColors.rtbGroupSelectedBorder;
  static const rtbGoldInk = tokens.AppColors.rtbGoldInk;
  static const rtbCellBorder = tokens.AppColors.rtbCellBorder;
  static const rtbCellSelectedBorder = tokens.AppColors.rtbCellSelectedBorder;
  static const rtbCellUpcomingBorder = tokens.AppColors.rtbCellUpcomingBorder;
  static const rtbCellHoverBorder = tokens.AppColors.rtbCellHoverBorder;
  static const rtbGaugeTrack = tokens.AppColors.rtbGaugeTrack;
  static const rtbPicker = tokens.AppColors.rtbPicker;
  static const rtbOutlineButton = tokens.AppColors.rtbOutlineButton;
  static const rtbFail = tokens.AppColors.rtbFail;
  static const rtbMid = tokens.AppColors.rtbMid;
  static const rtbGood = tokens.AppColors.rtbGood;
  static const rtbPlum = tokens.AppColors.rtbPlum;
  static const rclHeat80 = tokens.AppColors.rclHeat80;
  static const rclHeat70 = tokens.AppColors.rclHeat70;
  static const rclHeat60 = tokens.AppColors.rclHeat60;
  static const rclHeat50 = tokens.AppColors.rclHeat50;
  static const rclHeat40 = tokens.AppColors.rclHeat40;
  static const rclHeatLow = tokens.AppColors.rclHeatLow;
  static const rclHeatInkGood = tokens.AppColors.rclHeatInkGood;
  static const rclHeatInkMid = tokens.AppColors.rclHeatInkMid;
  static const rclHeatInkLow = tokens.AppColors.rclHeatInkLow;
  static const rtbPlumSoft = tokens.AppColors.rtbPlumSoft;
  static const rtbGold = tokens.AppColors.rtbGold;
  static const rtbGoldFrom = tokens.AppColors.rtbGoldFrom;
  static const rtbGoldTo = tokens.AppColors.rtbGoldTo;
  static const rtbSilver = tokens.AppColors.rtbSilver;
  static const rtbSilverFrom = tokens.AppColors.rtbSilverFrom;
  static const rtbSilverTo = tokens.AppColors.rtbSilverTo;
  static const rtbBronze = tokens.AppColors.rtbBronze;
  static const rtbBronzeFrom = tokens.AppColors.rtbBronzeFrom;
  static const rtbBronzeTo = tokens.AppColors.rtbBronzeTo;
  static const rtbTooltipTitle = tokens.AppColors.rtbTooltipTitle;
  static const rtbLineSoft = tokens.AppColors.rtbLineSoft;
  static const rtbTrack = tokens.AppColors.rtbTrack;
  static const rtbTrackUpcoming = tokens.AppColors.rtbTrackUpcoming;
  static const rtbReadySurface = tokens.AppColors.rtbReadySurface;
  static const rtbLateSurface = tokens.AppColors.rtbLateSurface;
  static const rtbLateBorder = tokens.AppColors.rtbLateBorder;
  static const rtbReadyBorder = tokens.AppColors.rtbReadyBorder;
  static const rtbAreaTop = tokens.AppColors.rtbAreaTop;
  static const rtbAreaBottom = tokens.AppColors.rtbAreaBottom;
  static const rtbSelectionBand = tokens.AppColors.rtbSelectionBand;
  static const rtbPanelShadow = tokens.AppColors.rtbPanelShadow;
  static const rtbHoverShadow = tokens.AppColors.rtbHoverShadow;
  static const rtbHoverShadowNone = tokens.AppColors.rtbHoverShadowNone;
  static const rtbHoverWash = tokens.AppColors.rtbHoverWash;
  static const rtbShine = tokens.AppColors.rtbShine;
  static const rtbShineClear = tokens.AppColors.rtbShineClear;
  static const rtbSelectedShadow = tokens.AppColors.rtbSelectedShadow;

  static const rtbGaugeMarker = tokens.AppColors.rtbGaugeMarker;
  static const rtbExamSurface = tokens.AppColors.rtbExamSurface;
  static const rtbExamBorder = tokens.AppColors.rtbExamBorder;
  static const bulTrimesterSurface = tokens.AppColors.bulTrimesterSurface;
  static const bulTrimesterBorder = tokens.AppColors.bulTrimesterBorder;
  static const bulNextBorder = tokens.AppColors.bulNextBorder;
  static const bulCompleteSoft = tokens.AppColors.bulCompleteSoft;
  static const bulCompleteInk = tokens.AppColors.bulCompleteInk;
  static const bulSentSoft = tokens.AppColors.bulSentSoft;
  static const bulSentInk = tokens.AppColors.bulSentInk;
  static const bulPendingSoft = tokens.AppColors.bulPendingSoft;
  static const bulPendingInk = tokens.AppColors.bulPendingInk;
  static const bulHelpSurface = tokens.AppColors.bulHelpSurface;

  static const coteModeRail = tokens.AppColors.coteModeRail;
  static const coteModeIconTileOn = tokens.AppColors.coteModeIconTileOn;
  static const coteModeHintOn = tokens.AppColors.coteModeHintOn;
  static const coteClosedSurface = tokens.AppColors.coteClosedSurface;
  static const coteClosedBorder = tokens.AppColors.coteClosedBorder;

  static const coteListActiveBorder = tokens.AppColors.coteListActiveBorder;

  static const coteRibbonSurface = tokens.AppColors.coteRibbonSurface;
  static const coteRibbonShadow = tokens.AppColors.coteRibbonShadow;
  static const coteBelowSoft = tokens.AppColors.coteBelowSoft;

  static const coteGridHeader = tokens.AppColors.coteGridHeader;
  static const coteGridZebra = tokens.AppColors.coteGridZebra;
  static const coteCompleteSurface = tokens.AppColors.coteCompleteSurface;
  static const coteCompleteBorder = tokens.AppColors.coteCompleteBorder;
}
