import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_selection.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La bascule entre la fiche d'un cours et le bulletin d'un élève.
class CoteViewSwitch extends StatelessWidget {
  final CoteCourseSelection selection;

  const CoteViewSwitch({super.key, required this.selection});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      container: true,
      label: l10n.coteViewLabel,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: ListenableBuilder(
          listenable: selection,
          builder: (context, _) => SegmentedTabFilter<CoteSaisieView>(
            style: SegmentedTabFilterStyle.window,
            selected: selection.view,
            onSelected: (view) => selection.view = view,
            options: [
              SegmentedTabOption(
                label: l10n.coteViewCourse,
                value: CoteSaisieView.cours,
                icon: Icons.view_list_rounded,
              ),
              SegmentedTabOption(
                label: l10n.coteViewStudent,
                value: CoteSaisieView.eleve,
                icon: Icons.person_outline_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
