import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/school_tablets_api.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablet.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablets_repository.dart';

class SchoolTabletsRepositoryImpl implements SchoolTabletsRepository {
  final SchoolTabletsApi _api;

  const SchoolTabletsRepositoryImpl(this._api);

  @override
  Future<Either<Failure, List<SchoolTablet>>> list() => guardOnline(_api.list);

  @override
  Future<Either<Failure, SchoolTablet>> revoke(String id, String reason) =>
      guardOnline(() => _api.revoke(id, reason.trim()));
}
