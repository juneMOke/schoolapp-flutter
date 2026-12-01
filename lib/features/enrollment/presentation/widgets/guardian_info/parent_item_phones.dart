import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_models.dart';

/// Les contrôleurs des numéros d'une carte de tuteur (R11) : le principal,
/// puis au plus deux secondaires. Les gestes « Ajouter un numéro »,
/// « Rendre principal » et « Retirer » vivent ici, la carte ne fait que les
/// relayer.
class ParentItemPhones {
  final VoidCallback _onChanged;
  final TextEditingController primary;
  final List<TextEditingController> secondaries = [];

  ParentItemPhones({
    required String initialPrimary,
    required VoidCallback onChanged,
  }) : _onChanged = onChanged,
       primary = TextEditingController(text: initialPrimary) {
    primary.addListener(_onChanged);
  }

  /// Remet les champs sur [primaryValue] et [secondaryValues].
  void hydrate(String primaryValue, List<String> secondaryValues) {
    primary.text = primaryValue;
    for (final c in secondaries) {
      c
        ..removeListener(_onChanged)
        ..dispose();
    }
    secondaries.clear();
    for (final value in secondaryValues.take(
      ParentItemValue.maxSecondaryPhones,
    )) {
      secondaries.add(_controller(value));
    }
  }

  TextEditingController _controller(String text) =>
      TextEditingController(text: text)..addListener(_onChanged);

  int get count => 1 + secondaries.length;

  bool get canAdd => count < ParentItemValue.maxPhones;

  List<String> get secondaryValues => [for (final c in secondaries) c.text];

  void add() {
    if (!canAdd) return;
    secondaries.add(_controller(''));
    _onChanged();
  }

  void removeSecondary(int index) {
    if (index < 0 || index >= secondaries.length) return;
    secondaries.removeAt(index)
      ..removeListener(_onChanged)
      ..dispose();
    _onChanged();
  }

  /// « Rendre principal » : le secondaire [index] et le principal échangent
  /// leur place.
  void makePrimary(int index) {
    if (index < 0 || index >= secondaries.length) return;
    final promoted = secondaries[index].text;
    secondaries[index].text = primary.text;
    primary.text = promoted;
    _onChanged();
  }

  /// Retire le numéro [phone], où qu'il soit. Le principal retiré, le
  /// premier secondaire monte (R11).
  void removeNumber(String phone) {
    if (PhoneNumberFormat.sameNumber(primary.text, phone)) {
      if (secondaries.isEmpty) {
        primary.text = '';
        return;
      }
      primary.text = secondaries.first.text;
      removeSecondary(0);
      return;
    }
    final index = secondaries.indexWhere(
      (c) => PhoneNumberFormat.sameNumber(c.text, phone),
    );
    if (index >= 0) removeSecondary(index);
  }

  void dispose() {
    primary
      ..removeListener(_onChanged)
      ..dispose();
    for (final c in secondaries) {
      c
        ..removeListener(_onChanged)
        ..dispose();
    }
  }
}
