import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_search_text.dart';

/// Ce qui fait penser à un doublon.
enum StaffDuplicateReason { name, phone }

/// Un agent du fichier qui ressemble à celui qu'on saisit.
class StaffDuplicate extends Equatable {
  final StaffMember member;
  final StaffDuplicateReason reason;

  const StaffDuplicate(this.member, this.reason);

  @override
  List<Object?> get props => [member, reason];
}

/// Cherche un doublon probable — par nom complet, sans accents ni casse, puis
/// par téléphone. Il avertit, il ne bloque jamais : deux homonymes existent,
/// et un couple partage parfois un numéro.
abstract final class StaffDuplicateFinder {
  static StaffDuplicate? find(
    StaffMemberDraft draft,
    List<StaffMember> others,
  ) {
    final candidates = others.where((other) => other.id != draft.id);
    if (draft.lastName.trim().isNotEmpty && draft.firstName.trim().isNotEmpty) {
      final mine = _nameKey(draft.lastName, draft.middleName, draft.firstName);
      for (final other in candidates) {
        if (_nameKey(other.lastName, other.middleName, other.firstName) ==
            mine) {
          return StaffDuplicate(other, StaffDuplicateReason.name);
        }
      }
    }
    if (PhoneNumberFormat.isValid(draft.phone)) {
      for (final other in candidates) {
        final phone = other.phoneNumber;
        if (phone != null && PhoneNumberFormat.sameNumber(phone, draft.phone)) {
          return StaffDuplicate(other, StaffDuplicateReason.phone);
        }
      }
    }
    return null;
  }

  static String _nameKey(String last, String? middle, String first) =>
      SearchNormalizationHelper.normalize(
        StaffSearchText.fold(
          [
            last,
            middle ?? '',
            first,
          ].map((part) => part.trim().replaceAll(_spaces, ' ')).join('|'),
        ),
      );

  static final RegExp _spaces = RegExp(r'\s+');
}
