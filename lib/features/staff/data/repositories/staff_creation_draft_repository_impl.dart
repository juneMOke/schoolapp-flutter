import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_creation_draft_codec.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_creation_draft_repository.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// `staff_member_drafts` : une ligne par compte et par école.
class StaffCreationDraftRepositoryImpl implements StaffCreationDraftRepository {
  static const String table = 'staff_member_drafts';
  static const String _mine = 'school_id = ? AND user_id = ?';

  final Database _db;
  final CurrentUserContext _currentUser;
  final DateTime Function() _now;

  const StaffCreationDraftRepositoryImpl({
    required Database db,
    required CurrentUserContext currentUser,
    DateTime Function() now = DateTime.now,
  }) : _db = db,
       _currentUser = currentUser,
       _now = now;

  /// École puis compte ; `null` sans session.
  List<String>? get _owner {
    final schoolId = _currentUser.schoolId;
    final uid = _currentUser.uid;
    return schoolId == null || uid == null ? null : [schoolId, uid];
  }

  @override
  Future<Either<Failure, StaffCreationDraft?>> load() => _guard(() async {
    final owner = _owner;
    if (owner == null) return null;
    final rows = await _db.query(table, where: _mine, whereArgs: owner);
    if (rows.isEmpty) return null;
    try {
      final json = jsonDecode(rows.single['payload'] as String);
      return StaffCreationDraftCodec.fromJson(json as Map<String, dynamic>);
    } catch (_) {
      // Un brouillon abîmé ne doit pas empêcher de créer un agent.
      return null;
    }
  });

  @override
  Future<Either<Failure, Unit>> save(StaffCreationDraft draft) =>
      _guard(() async {
        final owner = _owner;
        if (owner == null) return unit;
        await _db.insert(table, {
          'school_id': owner.first,
          'user_id': owner.last,
          'payload': jsonEncode(StaffCreationDraftCodec.toJson(draft)),
          'updated_at': _now().millisecondsSinceEpoch,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> clear() => _guard(() async {
    final owner = _owner;
    if (owner == null) return unit;
    await _db.delete(table, where: _mine, whereArgs: owner);
    return unit;
  });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e) {
      return Left(StorageFailure('Brouillon d\'agent : $e'));
    }
  }
}
