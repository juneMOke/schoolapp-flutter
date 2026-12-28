import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_content.dart';
import 'package:school_app_flutter/features/communication/presentation/bloc/pending_announcement_seed.dart';
import 'package:school_app_flutter/features/communication/presentation/helpers/communication_navigation.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_family_notice.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/calendar_notice_scope.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Prévenir les familles quand un calendrier publié change (arbitrage 8) : le
/// message de réussite propose un communiqué prérempli. Rien ne part d'ici :
/// l'école relit, puis envoie elle-même.
extension CalendarAnnouncementActions on SchoolCalendarPageActions {
  /// Un geste sur [calendar] est enregistré : [saved] écrit, ou [removed]
  /// supprimés. [told] est ce que le communiqué citerait, [before] la version
  /// connue des familles.
  ///
  /// Le communiqué n'est proposé qu'une fois le geste reçu par le serveur :
  /// hors ligne ou refusé, il annoncerait ce qui n'existe pas. Un brouillon
  /// n'est pas connu des familles ; les interrogations restent internes.
  Future<void> changed(
    String message, {
    required SchoolCalendar calendar,
    required List<CalendarElement> told,
    CalendarElement? saved,
    List<CalendarElement> removed = const [],
    CalendarElement? before,
  }) async {
    final scope = CalendarNoticeScope.maybeOf(context);
    final turn = scope?.begin();
    AppSnackBar.showSuccess(context, message);
    final known = const {
      CalendarPhase.upcoming,
      CalendarPhase.inForce,
    }.contains(cubit.state.phaseOf(calendar));
    if (!known ||
        !rights.canAnnounce ||
        told.isEmpty ||
        told.any((e) => e.nature == CalendarNature.assessment) ||
        (before != null &&
            CalendarFamilyNotice.sameForFamilies(before, told.single))) {
      return;
    }
    final sent = await _sent(calendar, saved, removed);
    if (!sent || !context.mounted) return;
    if (turn != null && !scope!.isLatest(turn)) return;
    _offer(
      message,
      CalendarFamilyNotice.events(
        context,
        told,
        cubit.state.scopes,
        yearLabel: calendar.yearLabel,
        before: before,
        deleted: saved == null && identical(told, removed),
      ),
    );
  }

  /// [message] ; avec « Prévenir les familles » si le compte peut envoyer un
  /// communiqué.
  void succeeded(String message, AnnouncementContent content) {
    CalendarNoticeScope.maybeOf(context)?.begin();
    if (rights.canAnnounce) return _offer(message, content);
    AppSnackBar.showSuccess(context, message);
  }

  void _offer(String message, AnnouncementContent content) {
    final l10n = AppLocalizations.of(context)!;
    final shown = AppSnackBar.showSuccess(
      context,
      message,
      duration: AppSnackBar.offerDuration,
      persist: false,
      actionLabel: l10n.agdYearNotifyFamilies,
      onAction: () {
        if (!context.mounted) return;
        GetIt.instance<PendingAnnouncementSeed>().request(content);
        openAnnouncements(context, title: l10n.subMenuAnnouncements);
      },
    );
    CalendarNoticeScope.maybeOf(context)?.hold(shown);
  }

  /// Vrai quand le serveur a pris le geste ; faux s'il le refuse, si un autre
  /// appareil a gagné, si le calendrier n'est plus à l'écran, ou si rien
  /// n'arrive à temps.
  Future<bool> _sent(
    SchoolCalendar calendar,
    CalendarElement? saved,
    List<CalendarElement> removed,
  ) async {
    bool? verdict(SchoolCalendarState state) {
      if (state.calendar?.id != calendar.id) return false;
      if (saved != null) {
        final record = state.recordOf(saved.id);
        if (record == null || record.isPending) return null;
        return !record.isRejected &&
            CalendarFamilyNotice.sameForFamilies(record.element, saved);
      }
      for (final e in removed) {
        final record = state.recordOf(e.id);
        // Revenu : la suppression est refusée, ou un autre appareil a gagné.
        if (record != null) return record.isPending ? null : false;
      }
      return state.pendingCount > 0 ? null : true;
    }

    final now = verdict(cubit.state);
    if (now != null) return now;
    return cubit.stream
        .map(verdict)
        .firstWhere((v) => v != null, orElse: () => false)
        .then((v) => v ?? false)
        .timeout(AppSnackBar.sendingDuration, onTimeout: () => false);
  }
}
