import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_lists_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/lists/cubit/homeroom_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le titulaire d'une classe : un enseignant de l'école, ou personne. Rend le
/// message de l'enregistrement, ou rien.
class HomeroomPopin extends StatefulWidget {
  final BoardClass classroom;

  const HomeroomPopin({super.key, required this.classroom});

  static Future<String?> open(BuildContext context, BoardClass classroom) =>
      showKubaPopin<String>(
        context,
        BlocProvider(
          create: (_) => getIt<HomeroomCubit>()..load(),
          child: HomeroomPopin(classroom: classroom),
        ),
      );

  @override
  State<HomeroomPopin> createState() => _HomeroomPopinState();
}

class _HomeroomPopinState extends State<HomeroomPopin> {
  final _search = TextEditingController();
  late String? _chosen = widget.classroom.teacher?.id;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static String _name(HomeroomCandidate t) => PersonNameFormat.full(
    lastName: t.lastName,
    surname: t.surname,
    firstName: t.firstName,
  );

  void _done(BuildContext context, HomeroomState state) {
    final l10n = AppLocalizations.of(context)!;
    final chosen = [
      for (final t in state.teachers ?? const <HomeroomCandidate>[])
        if (t.id == _chosen) t,
    ].firstOrNull;
    Navigator.of(context).pop(
      chosen == null
          ? l10n.clsListHomeroomRemoved
          : l10n.clsListHomeroomSaved(_name(chosen)),
    );
  }

  static String _problem(AppLocalizations l10n, Failure failure) =>
      switch (failure) {
        UnauthorizedFailure() => l10n.clsListHomeroomDenied,
        NetworkFailure() => l10n.clsListHomeroomOffline,
        InvalidCredentialsFailure() => l10n.clsListErrSessionBody,
        _ => l10n.clsListHomeroomFailed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<HomeroomCubit, HomeroomState>(
      listenWhen: (p, c) => !p.saved && c.saved,
      listener: _done,
      builder: (context, state) {
        final cubit = context.read<HomeroomCubit>();
        final changed = _chosen != widget.classroom.teacher?.id;
        final ready = state.teachers != null && !state.saving && !state.saved;
        return KubaPopin(
          overtitle: widget.classroom.name.toUpperCase(),
          title: l10n.clsListHomeroomTitle,
          width: AppDimensions.clsListPopinHomeroom,
          locked: state.saving,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              _content(l10n, state),
              if (state.saveFailure ?? state.failure case final failure?)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _problem(l10n, failure),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            KubaButton(
              label: l10n.clsListCancel,
              tone: KubaButtonTone.outline,
              onPressed: state.saving
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
            // Un refus est voulu : le redemander ne le changerait pas.
            if (state.failure != null && state.failure is! UnauthorizedFailure)
              KubaButton(
                label: l10n.clsListRetry,
                icon: Icons.refresh,
                onPressed: cubit.load,
              )
            else
              KubaButton(
                label: l10n.clsListHomeroomSave,
                busy: state.saving,
                quietWhenDisabled: true,
                onPressed: ready && changed
                    ? () => cubit.save(widget.classroom.id, _chosen)
                    : null,
              ),
          ],
        );
      },
    );
  }

  Widget _content(AppLocalizations l10n, HomeroomState state) {
    final teachers = state.teachers;
    if (teachers == null) {
      return state.failure != null
          ? const SizedBox.shrink()
          : EteeloListSkeleton(
              rowCount: 4,
              semanticsLabel: l10n.clsListHomeroomLoading,
            );
    }
    final note = AppTypography.bodyMedium.copyWith(
      color: AppColors.textSecondary,
    );
    if (teachers.isEmpty) return Text(l10n.clsListHomeroomNobody, style: note);
    final wanted = SearchNormalizationHelper.normalize(_search.text);
    final shown = [
      for (final t in teachers)
        if (SearchNormalizationHelper.normalize(_name(t)).contains(wanted)) t,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        EteeloTextInput(
          label: l10n.clsListHomeroomSearch,
          controller: _search,
          capitalization: EteeloTextCapitalization.none,
        ),
        if (shown.isEmpty)
          Text(l10n.clsListHomeroomNone, style: note)
        else
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: AppDimensions.clsListTeacherList,
            ),
            child: Material(
              color: AppColors.surfaceRaised,
              child: ListView(
                shrinkWrap: true,
                children: [for (final t in shown) _teacher(t, state.saving)],
              ),
            ),
          ),
        if (_chosen != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: state.saving
                  ? null
                  : () => setState(() => _chosen = null),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
                minimumSize: const Size.square(AppDimensions.minTouchTarget),
              ),
              icon: const Icon(Icons.person_remove_outlined),
              label: Text(l10n.clsListHomeroomRemove),
            ),
          ),
      ],
    );
  }

  Widget _teacher(HomeroomCandidate t, bool saving) {
    final chosen = t.id == _chosen;
    return ListTile(
      selected: chosen,
      enabled: !saving,
      selectedTileColor: AppColors.bleuArdoiseSoft,
      title: Text(
        _name(t),
        style: AppTypography.labelLarge.copyWith(color: AppColors.financeInk),
      ),
      trailing: chosen
          ? const Icon(Icons.check_circle, color: AppColors.bleuArdoise)
          : null,
      onTap: () => setState(() => _chosen = t.id),
    );
  }
}
