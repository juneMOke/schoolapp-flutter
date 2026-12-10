import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_category.dart';
import 'package:school_app_flutter/features/communication/domain/entities/student_delivery.dart';
import 'package:school_app_flutter/features/communication/domain/repositories/student_delivery_repository.dart';

/// L'historique des communiqués reçus par un élève, **en ligne seulement**
/// (`GET /announcements/students/{id}/deliveries`), lu à la main : une ligne
/// illisible est écartée.
class StudentDeliveryRepositoryImpl implements StudentDeliveryRepository {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const StudentDeliveryRepositoryImpl(this._dio, this._extras);

  @override
  Future<Either<Failure, StudentDeliveryPage>> page(
    String studentId, {
    String? cursor,
    int limit = StudentDeliveryRepository.pageSize,
  }) => guardOnline(() async {
    final response = await _dio.get<Object?>(
      AppConstants.announcementStudentDeliveriesEndpoint.replaceFirst(
        '{studentId}',
        Uri.encodeComponent(studentId),
      ),
      queryParameters: {'cursor': ?cursor, 'limit': limit},
      options: Options(extra: _extras),
    );
    return pageFromJson(response.data);
  });

  static StudentDeliveryPage pageFromJson(Object? body) {
    if (body is! Map) throw const FormatException('Historique illisible');
    final content = body['content'];
    return StudentDeliveryPage(
      content: [
        if (content is List)
          for (final raw in content) ?_delivery(raw),
      ],
      nextCursor: body.text('nextCursor'),
    );
  }

  static StudentDelivery? _delivery(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('announcementId');
    final sentAt = DateTime.tryParse(raw.text('sentAt') ?? '');
    if (id == null || sentAt == null) return null;
    final guardians = raw['guardians'];
    return StudentDelivery(
      announcementId: id,
      title: raw.text('title') ?? '',
      category: AnnouncementCategory.fromWire(raw.text('category')),
      audienceMode: AudienceMode.fromWire(raw.text('audienceMode')),
      reminder: raw['reminder'] == true,
      sentAt: sentAt.toLocal(),
      guardians: [
        if (guardians is List)
          for (final g in guardians)
            if (g is Map)
              DeliveryGuardian(
                guardianName: g.text('guardianName'),
                channels: g.texts('channels'),
                whatsappStatus: DeliveryWhatsappStatus.fromWire(
                  g.text('whatsappStatus'),
                ),
              ),
      ],
    );
  }
}
