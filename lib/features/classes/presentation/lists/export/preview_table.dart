import 'package:flutter/widgets.dart' show Locale;
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_list_request.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/common/lists_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le contenu du document : les intitulés et les cases que le serveur pose. Il
/// ne l'écrit qu'en français, quelle que soit la langue de l'écran.
class PreviewTable {
  final String title;
  final List<String> headers;
  final List<double> weights;
  final List<List<String>> rows;

  /// Les dernières colonnes sont des cases à remplir.
  final int blanks;

  /// La langue du document.
  static final words = lookupAppLocalizations(const Locale('fr'));

  const PreviewTable._({
    required this.title,
    required this.headers,
    required this.weights,
    required this.rows,
    required this.blanks,
  });

  factory PreviewTable.of(ClassListOptions options, BoardClass classroom) {
    final l10n = words;
    final columns = options.orderedColumns;
    final pdf = options.format == ClassListFormat.pdf;
    final extra = switch (options.model) {
      ClassListModel.simple => const <String>[],
      ClassListModel.rollCall =>
        (pdf ? l10n.clsListDocDaysShort : l10n.clsListDocDays).split(','),
      ClassListModel.signature => [l10n.clsListDocSignature],
    };
    return PreviewTable._(
      title: switch (options.model) {
        ClassListModel.simple => l10n.clsListDocSimple,
        ClassListModel.rollCall => l10n.clsListModelRollCall,
        ClassListModel.signature => l10n.clsListModelSignature,
      },
      headers: [
        l10n.clsListDocNumber,
        l10n.clsListColStudent,
        for (final column in columns)
          switch (column) {
            ClassListColumn.matricule => l10n.clsListFieldMatricule,
            ClassListColumn.gender => l10n.clsListColGender,
            ClassListColumn.birthDate => l10n.clsListColBirth,
            ClassListColumn.guardian => l10n.clsListColGuardian,
            ClassListColumn.phone => l10n.clsListFieldPhone,
          },
        ...extra,
      ],
      weights: [
        0.5,
        3.4,
        for (final column in columns)
          switch (column) {
            ClassListColumn.matricule => 1.6,
            ClassListColumn.gender => 0.8,
            ClassListColumn.birthDate => 1.4,
            ClassListColumn.guardian => 2.4,
            ClassListColumn.phone => 2,
          },
        for (final _ in extra)
          options.model == ClassListModel.signature ? 2.2 : 0.7,
      ],
      rows: [
        for (final row in options.rowsOf(classroom))
          [
            '${row.number}',
            [
              ListsText.student(row.student),
              if (row.student.isSuspended) l10n.clsListDocSuspended,
            ].join(' '),
            for (final column in columns) _cell(column, row.student),
            for (final _ in extra) '',
          ],
      ],
      blanks: extra.length,
    );
  }

  static const _none = '—';

  static String _cell(ClassListColumn column, BoardStudent s) =>
      switch (column) {
        ClassListColumn.matricule => s.matricule ?? _none,
        ClassListColumn.gender => switch (s.gender) {
          ClassGender.female => 'F',
          ClassGender.male => 'G',
          ClassGender.other => _none,
        },
        ClassListColumn.birthDate => switch (s.birthDate) {
          final date? => ListsText.day(date),
          null => _none,
        },
        ClassListColumn.guardian => switch (s.guardian) {
          final g? => ListsText.guardian(g),
          null => _none,
        },
        ClassListColumn.phone => ListsText.phone(s.guardian) ?? _none,
      };

  /// Le titulaire, sans civilité, et la salle ; ce qui manque ne se dit pas.
  static String subtitle(BoardClass classroom) {
    final t = classroom.teacher;
    final room = classroom.room?.trim() ?? '';
    return [
      if (t != null)
        words.clsListTeacher(
          PersonNameFormat.full(
            lastName: t.lastName,
            surname: t.surname,
            firstName: t.firstName,
          ),
        ),
      if (room.isNotEmpty) words.clsListRoom(room),
    ].join(' · ');
  }
}
