import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_rights.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/banner/calendar_year_hero.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_actions_row.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_detail_body.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_notice_line.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_sticky_bar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_toolbar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un calendrier : le bandeau, les avis (hors ligne, à vérifier), la barre
/// d'outils qui reste collée en haut (sauf au téléphone et dans une fenêtre
/// basse), puis la vue — le mois, l'année ou la liste ; l'agenda du jour
/// remplace le mois au téléphone.
class CalendarDetailView extends StatelessWidget {
  final SchoolCalendarState state;
  final SchoolCalendarCubit cubit;
  final SchoolCalendar calendar;
  final CalendarRights rights;
  final bool online;
  final CalendarActions actions;

  const CalendarDetailView({
    super.key,
    required this.state,
    required this.cubit,
    required this.calendar,
    required this.rights,
    required this.online,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => _page(
      context,
      compact: constraints.maxWidth < AppBreakpoints.calendarMonthCompactMax,
    ),
  );

  Widget _page(BuildContext context, {required bool compact}) {
    final l10n = AppLocalizations.of(context)!;
    final readOnly = state.phaseOf(calendar).isReadOnly;
    final canWrite = rights.canWrite && !readOnly;
    final verify = state.toVerifyCount;
    final low =
        MediaQuery.sizeOf(context).height <
        AppBreakpoints.calendarBannerCompactMaxHeight;
    final gap = compact ? AppSpacing.md : AppSpacing.lg;
    final hasActions =
        canWrite ||
        actions.print != null ||
        actions.duplicate != null ||
        actions.officialDocument != null ||
        actions.publish != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [
        EtRiseIn(
          child: CalendarYearHero(
            state: state,
            cubit: cubit,
            calendar: calendar,
            onBack: actions.back,
            onOpen: actions.openElement,
          ),
        ),
        if (!online)
          EtRiseIn(
            child: CalendarNoticeLine(
              icon: Icons.cloud_off_outlined,
              lead: l10n.agdYearOfflineLead,
              text: l10n.agdYearOfflineBody,
            ),
          ),
        if (verify > 0 && !readOnly)
          EtRiseIn(
            child: CalendarNoticeLine(
              icon: Icons.warning_amber_rounded,
              lead: l10n.agdYearVerifyLead(verify),
              text: l10n.agdYearVerifyBody(verify),
              link: state.verifyOnly
                  ? l10n.schoolCalendarShowAll
                  : l10n.schoolCalendarReview,
              onLink: () => cubit.setVerifyOnly(!state.verifyOnly),
            ),
          ),
        if (compact && hasActions)
          CalendarPhoneActions(actions: actions, canWrite: canWrite),
        // À l'envers : la barre, dernière dessinée, passe au-dessus de la vue.
        Column(
          verticalDirection: VerticalDirection.up,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            EtRiseIn(
              delay: AppMotion.panelStep,
              child: CalendarDetailBody(
                state: state,
                cubit: cubit,
                canWrite: canWrite,
                actions: actions,
                compact: compact,
              ),
            ),
            CalendarStickyBar(
              enabled: !compact && !low,
              child: CalendarToolbar(
                state: state,
                cubit: cubit,
                compact: compact,
                actions: compact || !hasActions
                    ? null
                    : CalendarActionButtons(
                        actions: actions,
                        canWrite: canWrite,
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
