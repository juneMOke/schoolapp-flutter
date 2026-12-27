import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_state.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';

/// La question posée au récapitulatif : son mois, ses filtres, l'agent ouvert.
/// Tout tient dans l'adresse ; changer de mois relit, filtrer non.
mixin HrPresenceRecapQuestion on Cubit<HrPresenceRecapState> {
  /// Relit le mois affiché, en repassant par le fantôme.
  Future<void> readMonth();

  Future<void> stepMonth(int direction) {
    if (direction < 0 && !state.canStepBack) return Future.value();
    final month = SchoolDayCalendar.addMonths(state.month, direction);
    if (month.compareTo(state.currentMonth) > 0) return Future.value();
    emit(state.copyWith(month: month));
    return readMonth();
  }

  Future<void> goCurrentMonth() {
    if (state.isCurrentMonth) return Future.value();
    emit(state.copyWith(month: state.currentMonth));
    return readMonth();
  }

  /// Le mois choisi dans le sélecteur ; à venir ou d'avant la rentrée, rien.
  Future<void> showMonth(String month) {
    if (!_isValid(month) || month == state.month) return Future.value();
    emit(state.copyWith(month: month));
    return readMonth();
  }

  /// Le mois lu dans l'adresse ; illisible, à venir ou d'avant la rentrée,
  /// le mois en cours.
  Future<void> applyLocation(String? month) {
    final asked = month != null && _isValid(month) ? month : state.currentMonth;
    if (asked == state.month) return Future.value();
    emit(state.copyWith(month: asked));
    return readMonth();
  }

  bool _isValid(String month) =>
      SchoolDayCalendar.isDay('$month-01') &&
      month.compareTo(state.currentMonth) <= 0 &&
      (state.firstMonth == null || month.compareTo(state.firstMonth!) >= 0);

  void setText(String text) {
    if (text != state.text) emit(state.copyWith(text: text));
  }

  /// Le contrat lu dans l'adresse ; inconnu, tous.
  void applyContract(StaffContractFilter? contract) {
    if (contract != state.contract) emit(state.copyWith(contract: contract));
  }

  /// Le filtre « avec retenue » lu dans l'adresse.
  void applyDeducted(bool deductedOnly) {
    if (deductedOnly != state.deductedOnly) {
      emit(state.copyWith(deductedOnly: deductedOnly));
    }
  }

  /// L'agent dont la fenêtre est ouverte ; `null` la dit fermée.
  void setOpenAgent(String? staffMemberId) {
    if (staffMemberId != state.openAgentId) {
      emit(state.copyWith(openAgentId: staffMemberId));
    }
  }

  void clearFilters() =>
      emit(state.copyWith(text: '', contract: null, deductedOnly: false));
}
