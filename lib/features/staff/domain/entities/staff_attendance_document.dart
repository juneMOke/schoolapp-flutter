import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';

/// La pièce jointe d'une justification (un certificat), sans ses octets.
class StaffAttendanceDocument extends Equatable {
  final String id;
  final String attendanceId;

  /// Nom d'origine ; `null` pour une numérisation.
  final String? fileName;
  final String mimeType;
  final int sizeBytes;
  final RecordSyncState syncState;

  /// Retirée au serveur par un autre poste ; ce poste en garde la copie et la
  /// remettra avec le motif.
  final bool isWithdrawn;

  const StaffAttendanceDocument({
    required this.id,
    required this.attendanceId,
    required this.mimeType,
    required this.sizeBytes,
    required this.syncState,
    this.fileName,
    this.isWithdrawn = false,
  });

  @override
  List<Object?> get props => [
    id,
    attendanceId,
    fileName,
    mimeType,
    sizeBytes,
    syncState,
    isWithdrawn,
  ];
}

/// Une pièce gardée le temps d'« Annuler » : le motif retiré l'emporte, ici
/// comme au serveur.
class HeldStaffAttendanceDocument {
  final StaffAttendanceDocument document;

  /// `null` : octets hors d'atteinte (ailleurs, et sans réseau).
  final Future<Uint8List?> bytes;

  const HeldStaffAttendanceDocument(this.document, this.bytes);
}
