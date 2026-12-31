import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_refusal.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';
import 'package:school_app_flutter/features/school_programmes/domain/repositories/school_programmes_repository.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Demander à un enseignant de reprendre une leçon laissée de côté. Rend
/// l'échec si la leçon a changé entre-temps.
class RedoPopin extends StatefulWidget {
  final UntreatedLesson lesson;
  final Future<Failure?> Function(String? message) send;

  const RedoPopin({super.key, required this.lesson, required this.send});

  @override
  State<RedoPopin> createState() => _RedoPopinState();
}

class _RedoPopinState extends State<RedoPopin> {
  final _message = TextEditingController();
  bool _sending = false;
  bool _sent = false;
  Failure? _failure;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || _sent) return;
    setState(() => _sending = true);
    final text = _message.text.trim();
    final failure = await widget.send(text.isEmpty ? null : text);
    if (!mounted) return;
    if (failure != null &&
        (failure is NotFoundFailure ||
            (ProgrammeRefusal.of(failure)?.outdated ?? false))) {
      Navigator.of(context).pop(failure);
      return;
    }
    setState(() {
      _sending = false;
      _failure = failure;
      _sent = failure == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final lesson = widget.lesson;
    final teacher = lesson.teacher;
    return KubaPopin(
      width: AppDimensions.crsGivePopin,
      overtitle: '${lesson.subject}, ${lesson.className}',
      title: l10n.opgRedoTitle,
      locked: _sending || _sent,
      onSubmit: _send,
      overlay: _sent
          ? EtConfirmOverlay(
              label: teacher == null
                  ? l10n.opgRequestSentBare
                  : l10n.opgRequestSent(teacher),
              onDone: () => Navigator.of(context).pop(),
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          if (_failure case final failure?)
            EteeloNotice.error(ProgrammeLabels.failure(l10n, failure)),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                Text(lesson.lessonTitle, style: AppTypography.titleSmall),
                Text(
                  teacher == null
                      ? l10n.opgReason(lesson.reason)
                      : l10n.opgReasonBy(teacher, lesson.reason),
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          EteeloTextInput(
            controller: _message,
            inputFormatters: [
              LengthLimitingTextInputFormatter(ProgrammeLimits.message),
            ],
            label: l10n.opgMessage,
            placeholder: l10n.opgMessageHint,
            minLines: 3,
            maxLines: 5,
            enabled: !_sending,
            capitalization: EteeloTextCapitalization.sentence,
          ),
          Text(
            l10n.opgRedoNote,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.cancel,
          tone: KubaButtonTone.outline,
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
        ),
        KubaButton(
          label: l10n.opgSend,
          icon: Icons.send_rounded,
          busy: _sending,
          onPressed: _send,
        ),
      ],
    );
  }
}
