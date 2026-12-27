import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_page_size_picker.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_footer.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_head.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_row.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste détaillée : la légende, les incidents à justifier, une page
/// d'agents et le pied.
class RegisterList extends StatefulWidget {
  final StaffDayRegister register;
  final StaffDayQuery query;
  final double width;
  final bool canEdit;

  const RegisterList({
    super.key,
    required this.register,
    required this.query,
    required this.width,
    required this.canEdit,
  });

  @override
  State<RegisterList> createState() => _RegisterListState();
}

class _RegisterListState extends State<RegisterList> {
  int _page = 1;
  int _size = HrPageSizePicker.sizes.first;

  @override
  void didUpdateWidget(RegisterList old) {
    super.didUpdateWidget(old);
    // Un autre filtre ou un autre jour repart de la première page ; un
    // pointage, non : la ligne qu'on vient de toucher reste sous le doigt.
    if (old.query != widget.query || old.register.day != widget.register.day) {
      _page = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = widget.register.rows;
    final pages = (rows.length / _size).ceil().clamp(1, rows.length + 1);
    final page = _page.clamp(1, pages);
    final first = (page - 1) * _size;
    final shown = rows.skip(first).take(_size).toList();
    final stacked = widget.width < AppBreakpoints.hrRegisterPhoneMax;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RegisterListLegend(
          toJustify: widget.register.toJustify,
          showGesture: widget.canEdit,
        ),
        const SizedBox(height: AppSpacing.md),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.border),
            boxShadow: AppElevation.shadowCard,
          ),
          child: ClipRRect(
            borderRadius: AppRadius.brCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!stacked) const RegisterListHeader(),
                for (final (index, row) in shown.indexed) ...[
                  if (index > 0)
                    const Divider(height: 1, color: AppColors.border),
                  RegisterListRow(
                    // Un autre jour est une autre ligne : rien ne s'y anime.
                    key: ValueKey((row.day, row.member.id)),
                    row: row,
                    frozen: widget.register.frozen,
                    stacked: stacked,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        RegisterListFooter(
          range: l10n.hrDashRange(first + 1, first + shown.length, rows.length),
          size: _size,
          page: page,
          pages: pages,
          onSize: (size) => setState(() {
            _size = size;
            _page = 1;
          }),
          onPage: (value) => setState(() => _page = value),
        ),
      ],
    );
  }
}
