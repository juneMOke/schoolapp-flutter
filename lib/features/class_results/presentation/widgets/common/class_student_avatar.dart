import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';

/// L'avatar d'un élève de la classe : sa photo, sinon ses initiales.
class ClassStudentAvatar extends StatelessWidget {
  final ClassResultsIdentity identity;
  final double size;

  const ClassStudentAvatar({
    super.key,
    required this.identity,
    this.size = AppDimensions.rcvAvatar,
  });

  @override
  Widget build(BuildContext context) => PersonAvatar(
    firstName: identity.prenom ?? identity.postnom ?? '',
    lastName: identity.nom,
    personId: identity.studentId,
    size: size,
  );
}
