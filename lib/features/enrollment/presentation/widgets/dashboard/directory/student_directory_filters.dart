import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une classe proposée au filtre (id, nom).
typedef DirectoryClassroomOption = ({String id, String name});

/// Les cinq filtres de la liste nominative (R29) : classe, type, sexe,
/// dossier, arriérés (ce dernier seulement si le serveur sert la colonne).
class StudentDirectoryFilters extends StatelessWidget {
  final List<DirectoryClassroomOption> classrooms;
  final bool arrearsServed;

  const StudentDirectoryFilters({
    super.key,
    required this.classrooms,
    required this.arrearsServed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = context.select((StudentDirectoryCubit c) => c.state.query);
    final cubit = context.read<StudentDirectoryCubit>();
    Widget box(Widget child) => SizedBox(
      width: AppDimensions.enrollmentDirectoryFilterWidth,
      child: child,
    );
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        box(
          EteeloSelectInput<String?>(
            label: l10n.dirFilterClass,
            value: query.classroomId,
            items: [
              EteeloSelectItem(value: null, label: l10n.dirAllFeminine),
              for (final c in classrooms)
                EteeloSelectItem(value: c.id, label: c.name),
            ],
            onChanged: (v) => cubit.refine((q) => q.copyWith(classroomId: v)),
          ),
        ),
        box(
          EteeloSelectInput<DirectoryType?>(
            label: l10n.dirFilterType,
            value: query.type,
            items: [
              EteeloSelectItem(value: null, label: l10n.dirAll),
              EteeloSelectItem(
                value: DirectoryType.newStudent,
                label: l10n.dirTypeNew,
              ),
              EteeloSelectItem(
                value: DirectoryType.formerStudent,
                label: l10n.dirTypeFormer,
              ),
            ],
            onChanged: (v) => cubit.refine((q) => q.copyWith(type: v)),
          ),
        ),
        box(
          EteeloSelectInput<String?>(
            label: l10n.dirFilterGender,
            value: query.gender,
            items: [
              EteeloSelectItem(value: null, label: l10n.dirAll),
              EteeloSelectItem(value: 'FEMALE', label: l10n.dirGenderFemale),
              EteeloSelectItem(value: 'MALE', label: l10n.dirGenderMale),
            ],
            onChanged: (v) => cubit.refine((q) => q.copyWith(gender: v)),
          ),
        ),
        box(
          EteeloSelectInput<DirectoryDossier?>(
            label: l10n.dirFilterDossier,
            value: query.dossier,
            items: [
              EteeloSelectItem(value: null, label: l10n.dirAll),
              EteeloSelectItem(
                value: DirectoryDossier.complete,
                label: l10n.dirDossierComplete,
              ),
              EteeloSelectItem(
                value: DirectoryDossier.incomplete,
                label: l10n.dirDossierIncomplete,
              ),
              EteeloSelectItem(
                value: DirectoryDossier.noGuardian,
                label: l10n.dirDossierNoGuardian,
              ),
              EteeloSelectItem(
                value: DirectoryDossier.deactivated,
                label: l10n.dirDossierDeactivated,
              ),
            ],
            onChanged: (v) => cubit.refine((q) => q.copyWith(dossier: v)),
          ),
        ),
        if (arrearsServed)
          box(
            EteeloSelectInput<DirectoryArrears?>(
              label: l10n.dirFilterArrears,
              value: query.arrears,
              items: [
                EteeloSelectItem(value: null, label: l10n.dirAll),
                EteeloSelectItem(
                  value: DirectoryArrears.withArrears,
                  label: l10n.arrearsFilterWith,
                ),
                EteeloSelectItem(
                  value: DirectoryArrears.upToDate,
                  label: l10n.arrearsFilterUpToDate,
                ),
              ],
              onChanged: (v) => cubit.refine((q) => q.copyWith(arrears: v)),
            ),
          ),
      ],
    );
  }
}
