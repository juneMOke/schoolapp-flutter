import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/resultats_error_type.dart';

enum PalmaresStatus { idle, loading, ready, noGrid, failure }

/// L'écran du palmarès. [document] : le PDF reçu, à montrer une fois
/// ([documentSerial] change à chaque PDF) ; [documentError] : son refus.
class PalmaresState extends Equatable {
  final PalmaresStatus status;
  final PalmaresQuery? query;
  final Palmares? palmares;
  final ResultatsErrorType errorType;
  final String? incidentCode;
  final bool documentBusy;
  final PrintableDocument? document;
  final int documentSerial;
  final ResultatsErrorType? documentError;

  const PalmaresState({
    this.status = PalmaresStatus.idle,
    this.query,
    this.palmares,
    this.errorType = ResultatsErrorType.none,
    this.incidentCode,
    this.documentBusy = false,
    this.document,
    this.documentSerial = 0,
    this.documentError,
  });

  PalmaresState copyWith({
    PalmaresStatus? status,
    PalmaresQuery? query,
    Palmares? palmares,
    ResultatsErrorType? errorType,
    String? incidentCode,
    bool? documentBusy,
    PrintableDocument? document,
    int? documentSerial,
    ResultatsErrorType? documentError,
    bool clearPalmares = false,
    bool clearDocumentError = false,
  }) => PalmaresState(
    status: status ?? this.status,
    query: query ?? this.query,
    palmares: clearPalmares ? null : palmares ?? this.palmares,
    errorType: errorType ?? this.errorType,
    incidentCode: incidentCode,
    documentBusy: documentBusy ?? this.documentBusy,
    document: document ?? this.document,
    documentSerial: documentSerial ?? this.documentSerial,
    documentError: clearDocumentError
        ? null
        : documentError ?? this.documentError,
  );

  @override
  List<Object?> get props => [
    status,
    query,
    palmares,
    errorType,
    incidentCode,
    documentBusy,
    documentSerial,
    documentError,
  ];
}
