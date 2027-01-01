import 'dart:convert';

import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_courses_reader.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../offline_full_db.dart';

/// Une tablette : Mathématiques en 7A et 7B pour `u1`, trois périodes, un
/// chapitre par période.
class TeacherCoursesWorld {
  final Database db;

  TeacherCoursesWorld._(this.db);

  static const a = '11111111-1111-4111-8111-111111111111';
  static const b = '22222222-2222-4222-8222-222222222222';
  static final today = DateTime(2026, 10, 15);

  TeacherCoursesReader reader([String uid = 'u1']) =>
      TeacherCoursesReader(db, uid: () => uid);

  static Future<TeacherCoursesWorld> open() async {
    final w = TeacherCoursesWorld._(await openFullOfflineDb());
    await w.insert('ref_academic_years', {
      'id': 'an',
      'end_date': '2027-07-02',
      'is_current': 1,
    });
    await w.insert('ref_school_level_groups', {
      'id': 'cy',
      'academic_year_id': 'an',
    });
    await w.insert('ref_school_levels', {
      'id': 'n7',
      'name': '7e CTEB',
      'level_group_id': 'cy',
    });
    for (final (id, name, cours) in [
      ('ca', '7e CTEB A', a),
      ('cb', '7e CTEB B', b),
    ]) {
      await w.insert('ref_classrooms', {
        'id': id,
        'name': name,
        'academic_year_id': 'an',
        'school_level_id': 'n7',
        'school_level_group_id': 'cy',
        'total_count': 30,
      });
      await w.insert('ref_cours', {
        'id': cours,
        'owner_uid': 'u1',
        'classroom_id': id,
        'ligne_bareme_id': 'alg',
        'teacher_id': 't1',
      });
    }
    await w.insert('ref_grille', {
      'id': 'g',
      'owner_uid': 'u1',
      'intitule_sous_periode': 'Étape {n}',
      'intitule_court_sous_periode': 'E{n}',
    });
    await w.insert('ref_ligne_bareme', {
      'id': 'alg',
      'owner_uid': 'u1',
      'grille_id': 'g',
    });
    await w.insert('ref_periode', {
      'id': 'sem',
      'owner_uid': 'u1',
      'academic_year_id': 'an',
      'school_level_group_id': 'cy',
      'ordre': 1,
    });
    for (final (i, start, end) in [
      (1, '2026-09-07', '2026-10-31'),
      (2, '2026-11-02', '2026-12-19'),
      (3, '2027-01-05', '2027-02-27'),
    ]) {
      await w.insert('ref_sous_periode', {
        'id': 'p$i',
        'owner_uid': 'u1',
        'periode_scolaire_id': 'sem',
        'ordre': i,
        'rang': i,
        'statut': 'OUVERTE',
        'start_date': start,
        'end_date': end,
      });
    }
    await w.insert('ref_time_slots', {'id': 's1', 'slot_order': 1});
    return w;
  }

  Future<void> programme() async {
    await insert('programme_matiere', {
      'id': 'prog',
      'owner_uid': 'u1',
      'matiere': 'Mathématiques',
      'school_level_id': 'n7',
      'academic_year_id': 'an',
      'sous_branches_json': jsonEncode([
        {'ligneBaremeId': 'alg', 'nom': 'Algèbre'},
      ]),
      'cours_ids_json': jsonEncode([a, b]),
      'changement_json': jsonEncode({
        'le': '2026-10-01T08:00:00.000Z',
        'par': 'La direction',
        'message': 'Les fractions d’abord',
      }),
    });
    // L'ordre du serveur ne suit pas les périodes : elles passent d'abord.
    for (final (id, order, period) in [
      ('ch2', 0, 'p2'),
      ('ch1', 1, 'p1'),
      ('ch3', 2, 'p3'),
    ]) {
      await insert('programme_chapitre', {
        'id': id,
        'owner_uid': 'u1',
        'programme_id': 'prog',
        'ligne_bareme_id': 'alg',
        'ordre': order,
        'titre': 'Chapitre $id',
        'sous_periode_id': period,
        'de_l_ecole': 1,
        'exemplaires_json': jsonEncode([
          {'coursId': a, 'chapitreId': '$id-a'},
          {'coursId': b, 'chapitreId': '$id-b'},
        ]),
        'lecons_json': jsonEncode([
          for (var i = 1; i <= 2; i++) {'id': '$id-l$i', 'titre': 'Leçon $i'},
        ]),
        'server_known': 1,
        'sync_status': 'SYNCED',
      });
    }
  }

  /// Le journal et les marques sont descendus au moins une fois.
  Future<void> followed() async {
    for (final prefix in ['academics_journal', 'academics_lecon_suivis']) {
      for (final id in [a, b]) {
        await insert('sync_meta', {'resource': '$prefix:$id', 'synced_at': 1});
      }
    }
  }

  Future<void> seance(
    String cours,
    String date, {
    required String chapter,
    String? lesson,
    bool finished = false,
  }) => insert('journal_seance', {
    'id': '$cours-$date',
    'cours_id': cours,
    'date_seance': date,
    'time_slot_id': 's1',
    'chapitre_id': chapter,
    'lecon_id': lesson,
    'lecon_terminee': finished ? 1 : 0,
  });

  /// Les colonnes obligatoires que l'essai ne nomme pas sont remplies.
  Future<void> insert(String table, Map<String, Object?> row) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    await db.insert(table, {
      for (final c in columns)
        if (c['notnull'] == 1 &&
            c['dflt_value'] == null &&
            !row.containsKey(c['name']))
          c['name']! as String: c['type'] == 'INTEGER' ? 1 : 'x',
      ...row,
    });
  }
}
