import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/communication/presentation/bloc/deliveries/student_deliveries_cubit.dart';
import 'package:school_app_flutter/features/communication/presentation/widgets/deliveries/student_deliveries_block.dart';

/// L'historique des communiqués de [studentId], avec son propre cubit : lu à
/// l'ouverture, relu quand l'élève change, fermé avec la fiche. Rien sans le
/// droit de lire les communiqués — pas même un appel.
class StudentDeliveriesSection extends StatefulWidget {
  final String studentId;

  const StudentDeliveriesSection({super.key, required this.studentId});

  @override
  State<StudentDeliveriesSection> createState() =>
      _StudentDeliveriesSectionState();
}

class _StudentDeliveriesSectionState extends State<StudentDeliveriesSection> {
  StudentDeliveriesCubit? _cubit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_cubit != null) return;
    if (!PermissionGate.allowsAccess(context, kAnnouncementReadAccess)) return;
    final cubit = GetIt.instance<StudentDeliveriesCubit>();
    _cubit = cubit;
    unawaited(cubit.load(widget.studentId));
  }

  @override
  void didUpdateWidget(StudentDeliveriesSection old) {
    super.didUpdateWidget(old);
    if (old.studentId != widget.studentId) {
      unawaited(_cubit?.load(widget.studentId));
    }
  }

  @override
  void dispose() {
    unawaited(_cubit?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    return cubit == null
        ? const SizedBox.shrink()
        : StudentDeliveriesBlock(cubit: cubit);
  }
}
