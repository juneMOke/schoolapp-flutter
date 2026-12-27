import 'dart:convert';

import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/treasury/data/wire/treasury_wire.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_register.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_snapshots.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Garde une réponse déjà relue par le contrat.
typedef KeepTreasuryBody = Future<void> Function(Object? body);

/// [TreasurySnapshots] sur la table `treasury_snapshots`.
///
/// Une base locale qui échoue ne fait jamais échouer un écran en ligne : tout
/// est avalé ici, et l'absence de photo se lit `null`.
class TreasurySnapshotStore implements TreasurySnapshots {
  static const _table = 'treasury_snapshots';
  static const overviewKind = 'overview';
  static const dayKind = 'day';
  static const registersKind = 'registers';

  static String evolutionKind(EvolutionPeriod period) =>
      'evolution:${period.wire}';

  final Database _db;
  final CurrentUserContext _currentUser;
  final DateTime Function() _now;

  /// La dernière question posée, et par sujet la dernière réponse gardée :
  /// une réponse lente ne remplace jamais celle d'une question plus récente.
  var _asked = 0;
  final _kept = <String, int>{};

  TreasurySnapshotStore(
    this._db,
    this._currentUser, {
    DateTime Function() now = DateTime.now,
  }) : _now = now;

  /// À prendre **avant** la requête : l'école est celle qui a posé la
  /// question, même si la personne en change pendant la réponse.
  KeepTreasuryBody keeping(String kind) {
    final school = _currentUser.schoolId;
    final asked = ++_asked;
    return (body) async {
      if (school == null || school.isEmpty) return;
      final subject = '$school/$kind';
      if ((_kept[subject] ?? 0) > asked) return;
      _kept[subject] = asked;
      try {
        await _db.insert(_table, {
          'school_id': school,
          'kind': kind,
          'payload': jsonEncode(body),
          'fetched_at': _now().millisecondsSinceEpoch,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      } catch (_) {
        // Pas de photo, rien de plus.
      }
    };
  }

  @override
  Future<TreasurySnapshot<TreasuryOverview>?> overview() =>
      _read(overviewKind, TreasuryWire.overviewFromJson);

  @override
  Future<TreasurySnapshot<TreasuryDay>?> day() =>
      _read(dayKind, TreasuryWire.dayFromJson);

  @override
  Future<TreasurySnapshot<List<RegisterConfig>>?> registers() =>
      _read(registersKind, TreasuryWire.registerConfigsFromJson);

  @override
  Future<TreasurySnapshot<TreasuryEvolution>?> evolution(
    EvolutionPeriod period,
  ) async => period == EvolutionPeriod.custom
      ? null
      : _read(evolutionKind(period), TreasuryWire.evolutionFromJson);

  Future<TreasurySnapshot<T>?> _read<T>(
    String kind,
    T Function(Object? body) decode,
  ) async {
    final school = _currentUser.schoolId;
    if (school == null || school.isEmpty) return null;
    try {
      final rows = await _db.query(
        _table,
        columns: const ['payload', 'fetched_at'],
        where: 'school_id = ? AND kind = ?',
        whereArgs: [school, kind],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return (
        value: decode(jsonDecode(rows.first['payload'] as String)),
        at: DateTime.fromMillisecondsSinceEpoch(
          rows.first['fetched_at'] as int,
        ),
      );
    } catch (_) {
      return null;
    }
  }
}
