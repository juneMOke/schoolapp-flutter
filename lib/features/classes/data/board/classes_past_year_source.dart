import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_builder.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_dao.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_rows.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_member_pull_api.dart';
import 'package:school_app_flutter/features/classes/data/datasources/offline/classroom_pull_api.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_dto.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_member_dto.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Une année passée, tirée en entier et gardée à part : elle ne change plus,
/// et ne doit jamais se mêler à l'année courante de `ref_classrooms`.
class ClassesPastYearSource {
  static const _table = 'classroom_year_snapshots';
  static const _pageLimit = 500;

  final Database _db;
  final ClassroomPullApi _classrooms;
  final ClassroomMemberPullApi _members;
  final Map<String, dynamic> _requiredAuth;

  const ClassesPastYearSource({
    required Database db,
    required ClassroomPullApi classrooms,
    required ClassroomMemberPullApi members,
    required Map<String, dynamic> requiredAuth,
  }) : _db = db,
       _classrooms = classrooms,
       _members = members,
       _requiredAuth = requiredAuth;

  /// Tire l'année et la garde. Lève l'erreur du transport telle quelle.
  Future<void> refresh(String academicYearId, int nowMs) async {
    final classrooms = await _pages<ClassroomDto>(
      (cursor) async => (await _classrooms.pullClassrooms(
        _requiredAuth,
        cursor,
        _pageLimit,
        academicYearId,
      )).data,
    );
    final members = await _pages<ClassroomMemberDto>(
      (cursor) async => (await _members.pullMembers(
        _requiredAuth,
        cursor,
        _pageLimit,
        academicYearId,
      )).data,
    );
    await _db.insert(_table, {
      'academic_year_id': academicYearId,
      'payload': jsonEncode({
        'classrooms': [for (final c in classrooms) c.toMap()],
        'members': [for (final m in members) m.toMap()],
      }),
      'fetched_at': nowMs,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<I>> _pages<I>(
    Future<KeysetPageDto<I>> Function(String? cursor) fetch,
  ) async {
    final items = <I>[];
    String? cursor;
    while (true) {
      final KeysetPageDto<I> page;
      try {
        page = await fetch(cursor);
      } on DioException catch (e) {
        // Une année sans rien : le serveur répond 304, sans corps.
        if (e.response?.statusCode == 304) return items;
        rethrow;
      }
      items.addAll(page.items);
      final next = page.page.nextCursor;
      // `hasMore` sans curseur neuf rejouerait la même page sans fin.
      if (!page.page.hasMore || next == null || next == cursor) return items;
      cursor = next;
    }
  }

  /// La copie gardée, ou nul si l'année n'a jamais été ouverte ici.
  Future<(ClassesBoard, int fetchedAt)?> read(String academicYearId) async {
    final rows = await _db.query(
      _table,
      where: 'academic_year_id = ?',
      whereArgs: [academicYearId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final payload = jsonDecode(rows.single['payload']! as String) as Map;
    List<Map<String, Object?>> list(String key) => [
      for (final item in payload[key] as List)
        (item as Map).cast<String, Object?>(),
    ];
    final members = [
      for (final m in list('members')) ClassroomMemberDto.fromMap(m),
    ];
    // Le motif et la date viennent des périodes, tirées toutes années
    // confondues ; l'effectif, lui, reste celui du serveur.
    final suspensions = await ClassesBoardDao.suspensionsOf(
      _db,
      academicYearId,
    );
    final inactive = {
      for (final m in members)
        if (m.status == 'INACTIVE') m.studentId,
    };
    return (
      ClassesBoardBuilder.build(
        ClassesBoardRows(
          academicYearId: academicYearId,
          levels: await ClassesBoardDao.levelsOf(_db, academicYearId),
          classrooms: [
            for (final c in list('classrooms')) ClassroomDto.fromMap(c),
          ],
          members: members,
          suspensions: {
            for (final MapEntry(:key, :value) in suspensions.entries)
              if (inactive.contains(key)) key: value,
          },
        ),
      ),
      rows.single['fetched_at']! as int,
    );
  }
}
