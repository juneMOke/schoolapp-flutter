import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/repositories/teacher_journals_repository.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/retry_id.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/helpers/teacher_journal_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Écrire un message à un enseignant : le champ, des phrases prêtes, puis
/// l'envoi. Un envoi coupé se reprend sans s'écrire deux fois.
class MessageComposer extends StatefulWidget {
  final String label;
  final String? hint;
  final String sendLabel;
  final List<String> suggestions;
  final Future<Failure?> Function(String id, String text) onSend;
  final VoidCallback onClose;

  const MessageComposer({
    super.key,
    required this.label,
    required this.sendLabel,
    required this.onSend,
    required this.onClose,
    this.hint,
    this.suggestions = const [],
  });

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  final _text = TextEditingController();
  final _id = RetryId();
  bool _sending = false;
  Failure? _failure;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (_sending || text.isEmpty) return;
    setState(() {
      _sending = true;
      _failure = null;
    });
    final failure = await widget.onSend(_id.of(text), text);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _failure = failure;
    });
    if (failure == null) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (_failure case final failure?)
          EteeloNotice.error(TeacherJournalLabels.failure(l10n, failure)),
        EteeloTextInput(
          controller: _text,
          label: widget.label,
          placeholder: widget.hint,
          minLines: 1,
          maxLines: 5,
          enabled: !_sending,
          keyboardType: EteeloTextInputType.multiline,
          capitalization: EteeloTextCapitalization.sentence,
          inputFormatters: [
            LengthLimitingTextInputFormatter(TeacherJournalLimits.remark),
          ],
          onChanged: (_) => setState(() {}),
        ),
        if (widget.suggestions.isNotEmpty)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final s in widget.suggestions)
                ChoiceChip(
                  label: Text(s),
                  selected: _text.text == s,
                  showCheckmark: false,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  labelStyle: AppTypography.labelMedium.copyWith(
                    color: _text.text == s
                        ? AppColors.textOnDark
                        : AppColors.textPrimary,
                  ),
                  selectedColor: AppColors.bleuArdoise,
                  backgroundColor: AppColors.surfaceRaised,
                  side: const BorderSide(color: AppColors.border),
                  onSelected: _sending
                      ? null
                      : (_) => setState(() => _text.text = s),
                ),
            ],
          ),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            KubaButton(
              label: l10n.cancel,
              tone: KubaButtonTone.outline,
              onPressed: _sending ? null : widget.onClose,
            ),
            KubaButton(
              label: widget.sendLabel,
              icon: Icons.send_rounded,
              busy: _sending,
              onPressed: _text.text.trim().isEmpty
                  ? null
                  : () => unawaited(_send()),
            ),
          ],
        ),
      ],
    );
  }
}

/// Un message du fil : ocre pour la direction, bleu pour l'enseignant.
class MessageBubble extends StatelessWidget {
  final String text;
  final String detail;
  final bool fromTeacher;

  const MessageBubble({
    super.key,
    required this.text,
    required this.detail,
    this.fromTeacher = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: fromTeacher ? AppColors.crsJnSoft : AppColors.crsNoticeFrom,
      borderRadius: BorderRadius.circular(AppDimensions.crsChoiceRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs / 2,
      children: [
        Text(text, style: AppTypography.bodyMedium),
        Text(
          detail,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}
