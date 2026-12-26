import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_draft_validator.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_duplicate_finder.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_field_messages.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_choice_field.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_day_field.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_phone_field.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_read_value.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_synced_text_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 1 · Identité & contacts.
class StaffIdentityStep extends StatelessWidget {
  final StaffAgentState state;
  final ValueChanged<StaffMemberDraft Function(StaffMemberDraft)> onChanged;

  const StaffIdentityStep({
    super.key,
    required this.state,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = StaffStepStyle.of(0);
    final editable = state.isProfileEditable;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StaffFormBlock(
          title: l10n.staffBlockIdentification,
          subtitle: editable ? l10n.staffBlockIdentificationHint : null,
          icon: Icons.person_outline,
          style: style,
          children: [
            StaffFieldGrid(
              columns: 3,
              children: editable ? _identityInputs(l10n) : _identityRead(l10n),
            ),
            if (state.isCreating)
              if (state.validation.duplicate case final duplicate?)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: EteeloNotice.warning(_duplicate(l10n, duplicate)),
                  ),
                ),
          ],
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        StaffFormBlock(
          title: l10n.staffBlockContacts,
          icon: Icons.call_outlined,
          style: style,
          children: [
            StaffFieldGrid(
              columns: 2,
              children: editable ? _contactInputs(l10n) : _contactRead(l10n),
            ),
          ],
        ),
      ],
    );
  }

  String? _error(AppLocalizations l10n, StaffField field) =>
      StaffFieldMessages.forField(l10n, state.visibleErrors, field);

  List<Widget> _identityInputs(AppLocalizations l10n) {
    final draft = state.draft;
    return [
      StaffSyncedTextInput(
        value: draft.lastName,
        label: l10n.staffFieldLastName,
        placeholder: l10n.hrAgentLastNameHint,
        capitalization: EteeloTextCapitalization.upper,
        required: true,
        errorText: _error(l10n, StaffField.lastName),
        onChanged: (v) => onChanged((d) => d.copyWith(lastName: v)),
      ),
      StaffSyncedTextInput(
        value: draft.middleName,
        label: l10n.staffFieldMiddleName,
        placeholder: l10n.hrAgentMiddleNameHint,
        capitalization: EteeloTextCapitalization.upper,
        required: true,
        errorText: _error(l10n, StaffField.middleName),
        onChanged: (v) => onChanged((d) => d.copyWith(middleName: v)),
      ),
      StaffSyncedTextInput(
        value: draft.firstName,
        label: l10n.staffFieldFirstName,
        placeholder: l10n.hrAgentFirstNameHint,
        capitalization: EteeloTextCapitalization.upper,
        required: true,
        errorText: _error(l10n, StaffField.firstName),
        onChanged: (v) => onChanged((d) => d.copyWith(firstName: v)),
      ),
      StaffChoiceField<StaffSex>(
        label: l10n.staffFieldSex,
        required: true,
        value: draft.sex,
        errorText: _error(l10n, StaffField.sex),
        options: {for (final sex in StaffSex.values) sex: _sex(l10n, sex)},
        onChanged: (v) => onChanged((d) => d.copyWith(sex: () => v)),
      ),
      StaffDayField(
        label: l10n.staffFieldBirthDate,
        value: draft.birthDate,
        errorText: _error(l10n, StaffField.birthDate),
        lastDate: DateTime.now(),
        clearable: true,
        onChanged: (v) => onChanged((d) => d.copyWith(birthDate: () => v)),
      ),
      if (state.member != null) _number(l10n),
    ];
  }

  List<Widget> _identityRead(AppLocalizations l10n) {
    final draft = state.draft;
    final birth = draft.birthDate;
    return [
      StaffReadValue(label: l10n.staffFieldLastName, value: draft.lastName),
      StaffReadValue(label: l10n.staffFieldMiddleName, value: draft.middleName),
      StaffReadValue(label: l10n.staffFieldFirstName, value: draft.firstName),
      StaffReadValue(
        label: l10n.staffFieldSex,
        value: draft.sex == null ? null : _sex(l10n, draft.sex!),
      ),
      StaffReadValue(
        label: l10n.staffFieldBirthDate,
        value: birth == null ? null : formatIsoDay(birth),
      ),
      _number(l10n),
    ];
  }

  Widget _number(AppLocalizations l10n) {
    final number = state.member?.displayNumber;
    return StaffReadValue(
      label: l10n.staffFieldStaffNumber,
      value: number ?? l10n.staffNumberPending,
      mono: number != null,
    );
  }

  List<Widget> _contactInputs(AppLocalizations l10n) => [
    StaffPhoneField(
      value: state.draft.phone,
      label: l10n.staffFieldPhone,
      errorText: _error(l10n, StaffField.phone),
      onChanged: (v) => onChanged((d) => d.copyWith(phone: v)),
    ),
    StaffSyncedTextInput(
      value: state.draft.email,
      label: l10n.staffFieldEmail,
      placeholder: l10n.hrAgentOptional,
      keyboardType: EteeloTextInputType.email,
      errorText: _error(l10n, StaffField.email),
      onChanged: (v) => onChanged((d) => d.copyWith(email: v)),
    ),
  ];

  List<Widget> _contactRead(AppLocalizations l10n) => [
    StaffReadValue(
      label: l10n.staffFieldPhone,
      value: state.draft.phone.isEmpty
          ? null
          : PhoneNumberFormat.display(state.draft.phone),
    ),
    StaffReadValue(label: l10n.staffFieldEmail, value: state.draft.email),
  ];

  static String _sex(AppLocalizations l10n, StaffSex sex) =>
      sex.wire == 'M' ? l10n.staffSexMale : l10n.staffSexFemale;

  static String _duplicate(AppLocalizations l10n, StaffDuplicate duplicate) {
    final member = duplicate.member;
    final job = member.jobTitle?.trim() ?? '';
    final details = [
      if (job.isNotEmpty) job,
      member.displayNumber ?? l10n.staffNumberPending,
    ].join(', ');
    return switch (duplicate.reason) {
      StaffDuplicateReason.name => l10n.hrAgentDuplicateName(
        member.fullName,
        details,
      ),
      StaffDuplicateReason.phone => l10n.hrAgentDuplicatePhone(
        member.fullName,
        details,
      ),
    };
  }
}
