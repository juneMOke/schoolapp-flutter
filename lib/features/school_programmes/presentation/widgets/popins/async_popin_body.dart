import 'package:dartz/dartz.dart' show Either;
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/course_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le corps d'une fenêtre lu en ligne : fantômes, message avec « Réessayer »,
/// ou contenu.
class AsyncPopinBody<T> extends StatefulWidget {
  final Future<Either<Failure, T>> Function() read;
  final Widget Function(BuildContext context, T value) builder;

  const AsyncPopinBody({super.key, required this.read, required this.builder});

  @override
  State<AsyncPopinBody<T>> createState() => _AsyncPopinBodyState<T>();
}

class _AsyncPopinBodyState<T> extends State<AsyncPopinBody<T>> {
  late Future<Either<Failure, T>> _result = widget.read();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _result,
    builder: (context, snapshot) {
      final result = snapshot.data;
      if (result == null || snapshot.connectionState != ConnectionState.done) {
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            EteeloSkeletonBox(
              height: AppDimensions.crsTileHero,
              borderRadius: AppRadius.brLg,
            ),
            EteeloSkeletonBox(
              height: AppDimensions.crsTileHero,
              borderRadius: AppRadius.brLg,
            ),
          ],
        );
      }
      return result.fold((failure) {
        final l10n = AppLocalizations.of(context)!;
        final type = CourseErrorType.of(failure);
        return EteeloNotice.warning(
          switch (type) {
            CourseErrorType.network => l10n.opgReadOffline,
            CourseErrorType.forbidden => l10n.opgErrForbidden,
            _ => l10n.opgReadFailed,
          },
          // Un droit manquant ne revient pas en réessayant.
          action: type == CourseErrorType.forbidden
              ? null
              : KubaButton(
                  label: l10n.opgRetry,
                  tone: KubaButtonTone.outline,
                  dense: true,
                  onPressed: () => setState(() => _result = widget.read()),
                ),
        );
      }, (value) => widget.builder(context, value));
    },
  );
}
