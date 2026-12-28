import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/class_lists_cubit.dart';

/// L'adresse retient le cycle, le niveau, la classe, les filtres et la page.
class ListsLocation extends StatelessWidget {
  static const cycle = 'cycle';
  static const level = 'level';
  static const classroom = 'class';
  static const text = 'q';
  static const gender = 'sexe';
  static const suspended = 'desactives';
  static const sort = 'tri';
  static const descending = 'desc';
  static const page = 'page';
  static const pageSize = 'taille';

  final ClassListsState state;
  final Widget child;

  const ListsLocation({super.key, required this.state, required this.child});

  @override
  Widget build(BuildContext context) {
    final query = state.query;
    const initial = RosterQuery();
    return LocationParamsSync(
      quietKeys: const {text, page},
      current: {
        cycle: state.cycle?.name,
        level: state.levelId,
        classroom: state.classId,
        text: query.text.trim().isEmpty ? null : query.text.trim(),
        gender: query.gender == initial.gender ? null : query.gender.name,
        suspended: query.includeSuspended ? '1' : null,
        sort: query.sort == initial.sort ? null : query.sort.name,
        descending: query.descending ? '1' : null,
        page: query.page == 0 ? null : '${query.page + 1}',
        pageSize: query.pageSize == initial.pageSize
            ? null
            : '${query.pageSize}',
      },
      onLocation: (values) => _restore(context, values),
      child: child,
    );
  }

  /// Une valeur inconnue (lien ancien, faute de frappe) vaut son défaut.
  static void _restore(BuildContext context, Map<String, String?> values) {
    const initial = RosterQuery();
    final size = int.tryParse(values[pageSize] ?? '');
    final shown = int.tryParse(values[page] ?? '') ?? 1;
    context.read<ClassListsCubit>().restore(
      cycle: CycleFamily.values.asNameMap()[values[cycle]],
      levelId: values[level],
      classId: values[classroom],
      query: RosterQuery(
        text: values[text] ?? '',
        gender:
            RosterGender.values.asNameMap()[values[gender]] ?? initial.gender,
        includeSuspended: values[suspended] == '1',
        sort: RosterSort.values.asNameMap()[values[sort]] ?? initial.sort,
        descending: values[descending] == '1',
        page: shown < 1 ? 0 : shown - 1,
        pageSize: RosterQuery.pageSizes.contains(size)
            ? size!
            : initial.pageSize,
      ),
    );
  }
}
