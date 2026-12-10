import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_category.dart';
import 'package:school_app_flutter/features/communication/domain/entities/student_delivery.dart';
import 'package:school_app_flutter/features/communication/domain/repositories/student_delivery_repository.dart';
import 'package:school_app_flutter/features/communication/presentation/bloc/deliveries/student_deliveries_cubit.dart';

class _Repo implements StudentDeliveryRepository {
  final Map<String?, Either<Failure, StudentDeliveryPage>> pages;
  final calls = <String?>[];

  _Repo(this.pages);

  @override
  Future<Either<Failure, StudentDeliveryPage>> page(
    String studentId, {
    String? cursor,
    int limit = StudentDeliveryRepository.pageSize,
  }) async {
    calls.add(cursor);
    return pages[cursor]!;
  }
}

StudentDelivery _d(String id) => StudentDelivery(
  announcementId: id,
  title: id,
  category: AnnouncementCategory.info,
  reminder: true,
  sentAt: DateTime(2026, 12, 9),
);

void main() {
  test('première page, puis la suivante ajoutée au bout', () async {
    final repo = _Repo({
      null: Right(StudentDeliveryPage(content: [_d('a')], nextCursor: 'c')),
      'c': Right(StudentDeliveryPage(content: [_d('b')])),
    });
    final cubit = StudentDeliveriesCubit(repo);

    await cubit.load('s');
    expect(cubit.state.status, StudentDeliveriesStatus.success);
    expect(cubit.state.hasMore, isTrue);

    await cubit.more();
    expect([for (final d in cubit.state.items) d.announcementId], ['a', 'b']);
    expect(cubit.state.hasMore, isFalse);
    expect(repo.calls, [null, 'c']);
    await cubit.close();
  });

  test('une page suivante en échec garde la liste et son curseur', () async {
    final repo = _Repo({
      null: Right(StudentDeliveryPage(content: [_d('a')], nextCursor: 'c')),
      'c': const Left(NetworkFailure()),
    });
    final cubit = StudentDeliveriesCubit(repo);
    await cubit.load('s');
    await cubit.more();

    expect(cubit.state.status, StudentDeliveriesStatus.success);
    expect(cubit.state.items, hasLength(1));
    expect(cubit.state.failure, const NetworkFailure());
    expect(cubit.state.nextCursor, 'c');

    await cubit.retry();
    expect(repo.calls, [null, 'c', 'c']);
    await cubit.close();
  });

  test(
    'la première page en échec : rien d\'affiché, on peut réessayer',
    () async {
      final cubit = StudentDeliveriesCubit(
        _Repo({null: const Left(NetworkFailure())}),
      );
      await cubit.load('s');
      expect(cubit.state.status, StudentDeliveriesStatus.failure);
      expect(cubit.state.items, isEmpty);
      await cubit.close();
    },
  );
}
