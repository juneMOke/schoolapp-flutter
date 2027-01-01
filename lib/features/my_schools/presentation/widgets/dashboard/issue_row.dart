import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_links.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_look.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_texts.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/school_tones.dart';
import 'package:school_app_flutter/features/my_schools/presentation/widgets/school_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un point à traiter : sa gravité au liseré, son école, et « Ouvrir » s'il se
/// règle quelque part. Un constat (la caisse d'hier) n'a pas de bouton.
class IssueRow extends StatelessWidget {
  static const double _narrowMax = 620;

  final SchoolLook look;
  final SchoolIssue issue;
  final SchoolsDashboard dashboard;
  final VoidCallback onSheet;
  final ValueChanged<String>? onOpen;

  const IssueRow({
    super.key,
    required this.look,
    required this.issue,
    required this.dashboard,
    required this.onSheet,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = SchoolTone.ofSeverity(issue.severity);
    final link = SchoolLinks.issue(issue);
    final title = SchoolTexts.issue(issue, l10n);
    final body = SchoolTexts.issueBody(issue, dashboard, l10n);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.action.copyWith(color: AppColors.bleuProfond),
        ),
        if (body.isNotEmpty)
          Text(
            body,
            style: AppTextStyles.body.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < _narrowMax;
        final actions = Row(
          mainAxisSize: narrow ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: _school(context, l10n)),
            if (link != null) ...[
              const SizedBox(width: AppSpacing.sm),
              _open(context, l10n, title, link),
            ],
          ],
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            color: tone.fill,
            borderRadius: AppRadius.brMd,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 3),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: AppRadius.brMd,
                border: Border.all(color: AppColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 9, AppSpacing.md, 9),
                child: Row(
                  crossAxisAlignment: narrow
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: tone.soft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        SchoolTexts.issueIcon(issue.code),
                        size: 18,
                        color: tone.ink,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: narrow
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [text, actions],
                            )
                          : text,
                    ),
                    if (!narrow) ...[
                      const SizedBox(width: AppSpacing.md),
                      actions,
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _school(BuildContext context, AppLocalizations l10n) => Semantics(
    button: true,
    label: '${l10n.msSheet}, ${look.school.name}',
    excludeSemantics: true,
    onTap: onSheet,
    child: InkWell(
      onTap: onSheet,
      borderRadius: AppRadius.brSm,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: pointerTarget(context, 36)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SchoolBadge(look: look, size: 26),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                look.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 13.5,
                  color: AppColors.bleuArdoise,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ),
      ),
    ),
  );

  Widget _open(
    BuildContext context,
    AppLocalizations l10n,
    String title,
    String link,
  ) {
    final onOpen = this.onOpen;
    final open = onOpen == null ? null : () => onOpen(link);
    return Semantics(
      button: true,
      enabled: open != null,
      label: l10n.msOpenIn(title, look.school.name),
      excludeSemantics: true,
      onTap: open,
      child: OutlinedButton(
        onPressed: open,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, pointerTarget(context, 36)),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          foregroundColor: AppColors.bleuProfond,
          side: const BorderSide(color: AppColors.finCollectFieldBorder),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.action.copyWith(
            fontFamily: AppTextStyles.moneyTabular.fontFamily,
            fontSize: 13.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.msOpen),
            const SizedBox(width: AppSpacing.sm),
            const Icon(Icons.arrow_forward_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}
