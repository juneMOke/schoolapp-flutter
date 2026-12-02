import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/former_student_source_reader.dart';

/// R9 : la case « Ancien élève » n'existe que pour les écoles au réglage
/// « case ». Avec le module Réinscription, « ancien » vient de l'inscription
/// de l'an dernier et la case disparaît — jamais les deux.
///
/// Tant que le réglage n'est pas lu (ou s'il n'est pas connu), la case reste
/// affichée : c'est le comportement d'avant la v1.
class FormerStudentSourceGate extends StatefulWidget {
  final Widget child;

  const FormerStudentSourceGate({super.key, required this.child});

  static const String reenrollmentModule = 'REENROLLMENT_MODULE';

  @override
  State<FormerStudentSourceGate> createState() =>
      _FormerStudentSourceGateState();
}

class _FormerStudentSourceGateState extends State<FormerStudentSourceGate> {
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    if (!GetIt.I.isRegistered<FormerStudentSourceReader>()) return;
    try {
      final source = await GetIt.I<FormerStudentSourceReader>()
          .formerStudentSource();
      if (!mounted) return;
      if (source == FormerStudentSourceGate.reenrollmentModule) {
        setState(() => _hidden = true);
      }
    } catch (_) {
      // Illisible : la case reste, comme avant la v1.
    }
  }

  @override
  Widget build(BuildContext context) =>
      _hidden ? const SizedBox.shrink() : widget.child;
}
