import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/core/offline/tombstone/tombstone_pull_repository.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/academics_cours_pull_repository_impl.dart';
import 'package:school_app_flutter/features/academics/data/repositories/offline/academics_metier_pull_repository_impl.dart';
import 'package:school_app_flutter/features/class_journal/data/repositories/journal_pull_repository.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_pull_handlers.dart';

/// Ce qui périme Mes cours : les programmes, les cours, le journal, les
/// marques et les objectifs cochés — et la fin d'un envoi.
class TeacherCoursesChangeSource extends ResourceSyncSignals {
  const TeacherCoursesChangeSource({
    required super.bus,
    required super.engine,
    required super.pull,
  }) : super(watched: watchedResources);

  static const Set<String> watchedResources = {
    kTeacherProgrammesResource,
    kLeconSuivisResourcePrefix,
    kObjectifsAtteintsResourcePrefix,
    kLeconVersionsResource,
    kPreparationsResource,
    kAcademicsCoursResourcePrefix,
    kAcademicsChapitresResourcePrefix,
    kAcademicsJournalResourcePrefix,
    kTombstonesResource,
  };
}
