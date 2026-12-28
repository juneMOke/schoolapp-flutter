import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_category.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_content.dart';
import 'package:school_app_flutter/features/communication/presentation/bloc/pending_announcement_seed.dart';
import 'package:school_app_flutter/features/communication/presentation/helpers/communication_navigation.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre un communiqué prérempli aux parents de [classroom] après une
/// publication. Rien ne part d'ici : l'école relit, puis envoie elle-même.
void announceTimetable(BuildContext context, TimetableClassOption classroom) {
  final l10n = AppLocalizations.of(context)!;
  GetIt.instance<PendingAnnouncementSeed>().request(
    timetableAnnouncement(l10n, classroom),
  );
  openAnnouncements(context, title: l10n.subMenuAnnouncements);
}

/// Le communiqué proposé : information, à la seule classe publiée.
AnnouncementContent timetableAnnouncement(
  AppLocalizations l10n,
  TimetableClassOption classroom,
) => AnnouncementContent(
  category: AnnouncementCategory.info,
  title: l10n.agdTtNoticeTitle(classroom.name),
  body: l10n.agdTtNoticeBody(classroom.name),
  audience: ClassroomsAudience([classroom.classroomId]),
);
