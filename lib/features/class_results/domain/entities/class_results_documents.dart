import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';

/// Le classement en classeur (.xlsx), composé par le serveur, non numéroté.
class ClassResultsSpreadsheet extends Equatable {
  final Uint8List bytes;
  final String fileName;

  const ClassResultsSpreadsheet({required this.bytes, required this.fileName});

  @override
  List<Object?> get props => [bytes, fileName];
}

/// Le bulletin d'un élève : scellé (la pièce BU en vigueur, numérotée) ou
/// provisoire (filigrane, ni numéro ni QR).
class ClassResultsBulletin extends Equatable {
  final bool sealed;
  final PrintableDocument document;

  const ClassResultsBulletin({required this.sealed, required this.document});

  @override
  List<Object?> get props => [sealed, document];
}
