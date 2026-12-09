import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/fee_control_selection_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/follow_up/recovery_follow_up_cubit.dart';

/// Lit le suivi de [academicYearId], le relit quand l'année change, et
/// recopie ses marques dans le miroir de la sélection.
class FeeControlFollowUpLoader extends StatefulWidget {
  final String academicYearId;
  final Widget child;

  const FeeControlFollowUpLoader({
    super.key,
    required this.academicYearId,
    required this.child,
  });

  @override
  State<FeeControlFollowUpLoader> createState() =>
      _FeeControlFollowUpLoaderState();
}

class _FeeControlFollowUpLoaderState extends State<FeeControlFollowUpLoader> {
  @override
  void initState() {
    super.initState();
    unawaited(
      context.read<RecoveryFollowUpCubit>().load(widget.academicYearId),
    );
  }

  @override
  void didUpdateWidget(FeeControlFollowUpLoader old) {
    super.didUpdateWidget(old);
    if (old.academicYearId != widget.academicYearId) {
      unawaited(
        context.read<RecoveryFollowUpCubit>().load(widget.academicYearId),
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<RecoveryFollowUpCubit, RecoveryFollowUpState>(
        listenWhen: (prev, curr) => prev.book != curr.book,
        listener: (context, state) => context
            .read<FeeControlSelectionCubit>()
            .showMarks(state.book.standingMarks),
        child: widget.child,
      );
}
