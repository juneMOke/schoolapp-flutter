import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/support_contact.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/course_state.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/states/my_courses_results_error_state.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';

/// Les lignes en fantôme.
class ProgrammesSkeleton extends StatelessWidget {
  const ProgrammesSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      for (var i = 0; i < 4; i++)
        const EteeloSkeletonBox(
          height: AppDimensions.crsTileHero + AppSpacing.xl,
          borderRadius: AppRadius.brLg,
        ),
    ],
  );
}

class ProgrammesResultsErrorState extends StatelessWidget {
  final Failure? failure;
  final VoidCallback onRetry;

  const ProgrammesResultsErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) => MyCoursesResultsErrorState(
    type: CourseErrorType.of(failure ?? const StorageFailure()),
    onRetry: onRetry,
    onReconnect: () =>
        context.read<AuthBloc>().add(const AuthLogoutRequested()),
    onContactAdmin: contactSupport,
  );
}
