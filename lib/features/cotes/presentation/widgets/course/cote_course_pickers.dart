import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_status.dart';
import 'package:school_app_flutter/core/components/results/results_status_picker.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_domains.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Au téléphone, la liste des cours devient une liste déroulante à statut
/// (§4.8) : titres de domaine, « 10 / 11 · sur 20 » et le statut.
class CoteCoursePicker extends StatelessWidget {
  final List<CoteCourseDomain> domains;
  final int students;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const CoteCoursePicker({
    super.key,
    required this.domains,
    required this.students,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final complete = ResultsStatusLook(
      icon: Icons.check_circle_rounded,
      label: l10n.coteRowComplete,
      ink: AppColors.vertSavane,
      soft: AppColors.coteCompleteSurface,
    );
    final open = ResultsStatusLook(
      icon: Icons.edit_outlined,
      label: l10n.coteRowEmpty,
      ink: AppColors.warningInk,
      soft: AppColors.coteBelowSoft,
    );
    return ResultsStatusPicker<String>(
      label: l10n.coteCourseListTitle,
      detailInMenu: true,
      checkColor: AppColors.terreCuite,
      value: selectedId,
      onChanged: onSelected,
      options: [
        for (final (i, domain) in domains.indexed) ...[
          ResultsPickerOption.header(
            value: '#domain$i',
            label: domain.label ?? l10n.coteCourseDomainOther,
          ),
          for (final item in domain.items)
            ResultsPickerOption(
              value: item.cours.coursId,
              label: item.cours.branche,
              detail: l10n.coteCourseOptionDetail(
                item.done,
                students,
                item.max,
              ),
              status: item.completeFor(students) ? complete : open,
            ),
        ],
      ],
    );
  }
}
