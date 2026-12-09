import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up_rules.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/follow_up/recovery_follow_up_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/contracts/fee_control_contracts.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/fee_control_follow_up_actions.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/fiche/fee_control_promise_section.dart';

/// Le suivi d'un élève dans son aperçu : sa promesse, jugée sous la règle de
/// la vue, et les gestes qui la touchent.
///
/// [followUp] est passé tel quel : l'aperçu s'ouvre aussi en modale, hors de
/// portée des blocs de la page.
class FeeControlFollowUpBlock extends StatelessWidget {
  final FeeControlRow row;
  final RecoveryFollowUpCubit followUp;

  /// La question de la vue : la promesse est tenue si l'élève est en ordre
  /// sous elle.
  final FeeControlQuery? query;

  const FeeControlFollowUpBlock({
    super.key,
    required this.row,
    required this.followUp,
    this.query,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecoveryFollowUpCubit, RecoveryFollowUpState>(
      bloc: followUp,
      buildWhen: (prev, curr) =>
          prev.promiseOf(row.studentId) != curr.promiseOf(row.studentId) ||
          prev.markOf(row.studentId) != curr.markOf(row.studentId),
      builder: (context, state) {
        final promise = state.promiseOf(row.studentId);
        final asked = query;
        final question = asked == null
            ? null
            : feeControlMarkQuestion(asked, schoolRule: state.schoolRule);
        return FeeControlPromiseSection(
          promise: promise,
          state: RecoveryFollowUpRules.promiseState(
            promise,
            inOrder: question == null
                ? null
                : row.standing.inOrder(
                    question.rule,
                    threshold: question.threshold,
                  ),
            today: SchoolTime.today(DateTime.now()),
          ),
          suspendsMark:
              state.markOf(row.studentId) == RecoveryMarkState.suspendedPromise,
          onEdit: () => editPromise(context, row, followUp: followUp),
          onCancel: () => cancelPromise(context, row, followUp: followUp),
        );
      },
    );
  }
}
