import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_category.dart';

/// L'état de remise WhatsApp d'un message.
enum DeliveryWhatsappStatus {
  pending('PENDING'),
  accepted('ACCEPTED'),
  failed('FAILED');

  const DeliveryWhatsappStatus(this.wire);

  final String wire;

  static DeliveryWhatsappStatus? fromWire(String? raw) {
    for (final value in values) {
      if (value.wire == raw) return value;
    }
    return null;
  }
}

/// Un tuteur joignable à l'envoi, et ce qu'il a reçu.
class DeliveryGuardian extends Equatable {
  /// `null` : il n'avait pas de nom, le message disait « cher parent ».
  final String? guardianName;

  /// Les canaux du communiqué, `PORTAL` toujours compris.
  final List<String> channels;

  /// `null` sans WhatsApp, ou quand rien n'est parti par lui.
  final DeliveryWhatsappStatus? whatsappStatus;

  const DeliveryGuardian({
    this.guardianName,
    this.channels = const [],
    this.whatsappStatus,
  });

  @override
  List<Object?> get props => [guardianName, channels, whatsappStatus];
}

/// Un communiqué envoyé qui a laissé au moins un message pour l'élève
/// (Recouvrement v3, § 3.2).
class StudentDelivery extends Equatable {
  final String announcementId;

  /// Le titre tel que l'élève l'a reçu, variables remplies.
  final String title;
  final AnnouncementCategory category;
  final AudienceMode? audienceMode;

  /// Une relance : retards de paiement ou liste du recouvrement.
  final bool reminder;
  final DateTime sentAt;
  final List<DeliveryGuardian> guardians;

  const StudentDelivery({
    required this.announcementId,
    required this.title,
    required this.category,
    this.audienceMode,
    required this.reminder,
    required this.sentAt,
    this.guardians = const [],
  });

  @override
  List<Object?> get props => [
    announcementId,
    title,
    category,
    audienceMode,
    reminder,
    sentAt,
    guardians,
  ];
}

/// Une page de l'historique, du plus récent au plus ancien.
class StudentDeliveryPage extends Equatable {
  final List<StudentDelivery> content;

  /// `null` : il n'y a rien de plus ancien.
  final String? nextCursor;

  const StudentDeliveryPage({this.content = const [], this.nextCursor});

  @override
  List<Object?> get props => [content, nextCursor];
}
