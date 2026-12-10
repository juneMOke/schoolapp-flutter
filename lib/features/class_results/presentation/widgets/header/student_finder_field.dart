import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/student_finder_entry.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/student_finder_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_search_field.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une proposition : un élève, ou un message (trop court, rien trouvé).
sealed class _Item {
  const _Item();
}

class _Student extends _Item {
  final StudentFinderEntry entry;
  const _Student(this.entry);
}

class _Message extends _Item {
  final String text;
  const _Message(this.text);
}

/// « Retrouver un élève de l'école » (C18) : dès 2 lettres, 8 élèves au
/// plus avec leur classe et leur niveau ; souris ou clavier (↑ ↓ Entrée
/// Échap). Choisir un élève ouvre sa fiche dans sa classe.
///
/// Sans `classroom.read`, le roster n'est pas sur l'appareil : le champ se
/// montre désactivé, avec la raison au survol.
class StudentFinderField extends StatefulWidget {
  final String? academicYearId;
  final ResultsScopeCatalog catalog;
  final bool allowed;
  final ValueChanged<StudentFinderEntry> onPick;

  const StudentFinderField({
    super.key,
    required this.academicYearId,
    required this.catalog,
    required this.allowed,
    required this.onPick,
  });

  @override
  State<StudentFinderField> createState() => _StudentFinderFieldState();
}

class _StudentFinderFieldState extends State<StudentFinderField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<Iterable<_Item>> _options(TextEditingValue value) async {
    final l10n = AppLocalizations.of(context)!;
    final year = widget.academicYearId;
    final text = value.text.trim();
    if (year == null || text.isEmpty) return const [];
    final cubit = context.read<StudentFinderCubit>();
    await cubit.search(year, text);
    if (!mounted) return const [];
    final state = cubit.state;
    if (!state.searched) return [_Message(l10n.rclFinderTooShort)];
    if (state.matches.isEmpty) return [_Message(l10n.rclFinderNone(text))];
    return [for (final e in state.matches) _Student(e)];
  }

  String _placeOf(AppLocalizations l10n, StudentFinderEntry entry) {
    final room = widget.catalog.classrooms
        .where((c) => c.id == entry.classroomId)
        .firstOrNull;
    final level = widget.catalog.levels
        .where((l) => l.id == room?.parentId)
        .firstOrNull;
    return l10n.rclFinderClassLevel(room?.label ?? '—', level?.label ?? '—');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!widget.allowed) {
      return Tooltip(
        message: l10n.rclFinderUnavailable,
        child: ClassResultsSearchField(
          controller: _controller,
          hint: l10n.rclFinderLabel,
          clearLabel: l10n.selectSearchClear,
          enabled: false,
          onChanged: (_) {},
        ),
      );
    }
    return RawAutocomplete<_Item>(
      textEditingController: _controller,
      focusNode: _focus,
      optionsBuilder: _options,
      displayStringForOption: (item) =>
          item is _Student ? item.entry.fullName : _controller.text,
      onSelected: (item) {
        if (item is! _Student) return;
        _controller.clear();
        context.read<StudentFinderCubit>().clear();
        _focus.unfocus();
        widget.onPick(item.entry);
      },
      fieldViewBuilder: (context, controller, focus, onSubmit) =>
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape): () {
                controller.clear();
                focus.unfocus();
              },
            },
            child: ClassResultsSearchField(
              controller: controller,
              focusNode: focus,
              hint: l10n.rclFinderLabel,
              clearLabel: l10n.selectSearchClear,
              onChanged: (_) {},
              onSubmitted: (_) => onSubmit(),
            ),
          ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Material(
          color: AppColors.surfaceRaised,
          elevation: AppDimensions.spacingS,
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: AppDimensions.rclFinderPanelMaxHeight,
              maxWidth: AppDimensions.rclFinderWidth * 1.4,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.spacingXS,
              ),
              children: [
                for (final (i, item) in options.indexed)
                  _Row(
                    item: item,
                    highlighted: AutocompleteHighlightedOption.of(context) == i,
                    place: item is _Student ? _placeOf(l10n, item.entry) : null,
                    onTap: () => onSelected(item),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final _Item item;
  final bool highlighted;
  final String? place;
  final VoidCallback onTap;

  const _Row({
    required this.item,
    required this.highlighted,
    required this.place,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    if (item is _Message) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingM),
        child: Text(
          item.text,
          style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
        ),
      );
    }
    final entry = (item as _Student).entry;
    if (highlighted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Scrollable.ensureVisible(context);
      });
    }
    return Material(
      color: highlighted ? AppColors.rtbHoverWash : AppColors.surfaceRaised,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.rtbPillHeight + AppDimensions.spacingXS,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingM,
              vertical: AppDimensions.spacingS,
            ),
            child: Row(
              children: [
                PersonAvatar(
                  firstName: entry.prenom ?? '',
                  lastName: entry.nom,
                  personId: entry.studentId,
                  size: AvatarSize.md,
                ),
                const SizedBox(width: AppDimensions.spacingS),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.fullName,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (place != null)
                        Text(
                          place!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
