import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/class_timetable_distribution_parts.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La répartition hebdomadaire (EDT §4.6 F), toujours sous la grille : une
/// carte par cours — nom, « 4/6 h » (vert si conforme, ambre sinon), une
/// barre d'un segment par heure au ton du domaine, l'enseignant. Survoler ou
/// focaliser une carte repère le cours dans la grille (I5) ; la légende des
/// domaines, teintée, filtre la page (I6), « Tous les domaines » l'efface.
class ClassTimetableDistribution extends StatelessWidget {
  final ClassTimetableView view;
  final List<ClassTimetableCell> cells;

  /// Les cours repérés, et le survol d'une carte ou d'un enseignant (`null` en
  /// sortant).
  final Set<String>? linked;
  final ValueChanged<Set<String>?>? onLink;

  /// L'aide (« survolez » à la souris, « touchez » au doigt) ; `null` :
  /// aucune, en vue Jour où il n'y a pas de grille.
  final String? hint;

  /// Le domaine filtré (`null` : tous), et le toucher d'un domaine.
  final String? domainFilter;
  final ValueChanged<String?>? onDomainFilter;

  const ClassTimetableDistribution({
    super.key,
    required this.view,
    required this.cells,
    this.linked,
    this.onLink,
    this.hint,
    this.domainFilter,
    this.onDomainFilter,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final order = view.domainOrder;
    final counts = <String, int>{};
    for (final c in cells) {
      final id = c.coursId;
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
    }
    // La légende suit l'ordre des teintes (D10), pas celui du programme.
    final labels = <String, String>{
      for (final c in view.programme)
        ?c.domainId: c.domainLabel ?? c.domainId ?? '',
    };
    final domains = {
      for (final id in [
        ...order.where(labels.containsKey),
        ...labels.keys.where((id) => !order.contains(id)),
      ])
        id: labels[id]!,
    };
    final link = onLink;
    final filter = onDomainFilter;
    final hint = this.hint;
    final linked = this.linked;
    Set<String> taughtBy(TimetableCourse course) => {
      for (final c in view.programme)
        if (c.teacherId == course.teacherId) c.coursId,
    };
    return TimetableCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DistributionHeader(
            title: l10n.classTimetableDistribution,
            subtitle: [
              l10n.classTimetableDistributionSubtitle,
              ?hint,
            ].join(' · '),
          ),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = AppSpacing.sm;
              final columns =
                  ((constraints.maxWidth + gap) /
                          (AppDimensions.timetableDistributionCardMinWidth +
                              gap))
                      .floor()
                      .clamp(1, 99);
              final width =
                  ((constraints.maxWidth - gap * (columns - 1)) / columns)
                      .floorToDouble();
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final course in view.programme)
                    SizedBox(
                      width: width,
                      child: DistributionCard(
                        course: course,
                        tone: CourseDomainTones.forDomain(
                          course.domainId,
                          order,
                        ),
                        placed: counts[course.coursId] ?? 0,
                        linked: linked?.contains(course.coursId) ?? false,
                        dimmed:
                            (domainFilter != null &&
                                course.domainId != domainFilter) ||
                            !(linked?.contains(course.coursId) ?? true),
                        onLink: link == null
                            ? null
                            : (on) => link(on ? {course.coursId} : null),
                        onLinkTeacher: link == null || course.teacherId == null
                            ? null
                            : (on) => link(on ? taughtBy(course) : null),
                      ),
                    ),
                ],
              );
            },
          ),
          if (filter != null && domains.length > 1) ...[
            const SizedBox(height: AppSpacing.xs),
            DomainLegend(
              domains: domains,
              order: order,
              selected: domainFilter,
              onSelected: filter,
              clearLabel: l10n.classTimetableAllDomains,
            ),
          ],
        ],
      ),
    );
  }
}
