import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe proposée au filtre (id, nom).
typedef InsTdbClassOption = ({String id, String name});

/// La recherche « Élève ou tuteur » (deux colonnes) et les six filtres
/// (sept avec Arriérés), sur une grille : deux par ligne sous 760, la
/// recherche alors sur toute la largeur.
class InsTdbStudentsFilters extends StatelessWidget {
  final InsTdbStudentFilter filter;
  final List<InsTdbClassOption> classes;
  final bool arrears;
  final TextEditingController search;
  final ValueChanged<String> onSearch;
  final ValueChanged<InsTdbStudentFilter> onChanged;

  const InsTdbStudentsFilters({
    super.key,
    required this.filter,
    required this.classes,
    required this.arrears,
    required this.search,
    required this.onSearch,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final f = filter;
    // La valeur est enveloppée : « Tous » est un choix qui s'affiche, pas
    // l'absence de choix (le champ montrerait « Choisir »).
    EteeloSelectInput<(T?,)> select<T>(
      String label,
      T? value,
      String all,
      List<(T, String)> options,
      InsTdbStudentFilter Function(T?) apply,
    ) => EteeloSelectInput<(T?,)>(
      label: label,
      value: (value,),
      searchable: false,
      items: [
        EteeloSelectItem<(T?,)>(value: (null,), label: all),
        for (final (v, l) in options)
          EteeloSelectItem<(T?,)>(value: (v,), label: l),
      ],
      onChanged: (v) => onChanged(apply(v?.$1)),
    );
    final fields = <Widget>[
      select<String>(
        l10n.insTdbFilterClass,
        f.classroomId,
        l10n.insTdbAllFeminine,
        [for (final c in classes) (c.id, c.name)],
        (v) => f.copyWith(classroomId: v),
      ),
      select<DirectoryType>(l10n.insTdbFilterType, f.type, l10n.insTdbAll, [
        (DirectoryType.newStudent, l10n.insTdbLatestNew),
        (DirectoryType.formerStudent, l10n.insTdbLatestFormer),
      ], (v) => f.copyWith(type: v)),
      select<String>(l10n.insTdbFilterGender, f.gender, l10n.insTdbAll, [
        ('FEMALE', l10n.insTdbGenderGirl),
        ('MALE', l10n.insTdbGenderBoy),
      ], (v) => f.copyWith(gender: v)),
      select<DirectoryDossier>(
        l10n.insTdbFilterDossier,
        f.dossier,
        l10n.insTdbAll,
        [
          (DirectoryDossier.complete, l10n.insTdbDossierComplete),
          (DirectoryDossier.incomplete, l10n.insTdbDossierIncomplete),
          (DirectoryDossier.deactivated, l10n.insTdbDossierDeactivated),
        ],
        // Un motif ne vaut que sur « à compléter » (R2) : un autre état
        // l'efface.
        (v) => f.copyWith(
          dossier: v,
          missing: v == DirectoryDossier.incomplete ? f.missing : null,
        ),
      ),
      select<DossierGap>(
        l10n.insTdbFilterMissing,
        f.missing,
        l10n.insTdbAll,
        [
          for (final gap in DossierGap.values)
            (gap, DossierGapLabels.of(l10n, gap)),
        ],
        (v) => f.copyWith(
          missing: v,
          dossier: v == null ? f.dossier : DirectoryDossier.incomplete,
        ),
      ),
      select<DirectoryGuardian>(
        l10n.insTdbFilterGuardian,
        f.guardian,
        l10n.insTdbAll,
        [
          (DirectoryGuardian.withGuardian, l10n.insTdbGuardianWith),
          (DirectoryGuardian.withoutGuardian, l10n.insTdbGuardianWithout),
        ],
        (v) => f.copyWith(guardian: v),
      ),
      if (arrears)
        select<DirectoryArrears>(
          l10n.insTdbFilterArrears,
          f.arrears,
          l10n.insTdbAll,
          [
            (DirectoryArrears.withArrears, l10n.insTdbArrearsWith),
            (DirectoryArrears.upToDate, l10n.insTdbArrearsUpToDate),
          ],
          (v) => f.copyWith(arrears: v),
        ),
    ];
    final searchField = EteeloTextInput(
      controller: search,
      label: l10n.insTdbSearchLabel,
      placeholder: l10n.insTdbSearchHint,
      capitalization: EteeloTextCapitalization.none,
      prefix: const Icon(Icons.search_rounded, color: AppColors.textMuted),
      onChanged: onSearch,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        const gap = AppSpacing.md;
        final compact = width < AppBreakpoints.detailCompactMax;
        // La recherche compte pour deux filtres ; sept colonnes au plus
        // (maquette : recherche + cinq filtres sur la première ligne).
        final columns = compact
            ? 2
            : (width / AppDimensions.insTdbFilterMin).floor().clamp(3, 7);
        final unit = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: compact ? width : unit * 2 + gap,
              child: searchField,
            ),
            for (final field in fields) SizedBox(width: unit, child: field),
          ],
        );
      },
    );
  }
}
