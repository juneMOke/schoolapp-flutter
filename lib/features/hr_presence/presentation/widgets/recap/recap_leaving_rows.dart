import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Une liste dont une ligne partie glisse et s'efface avant de disparaître.
/// La donnée a déjà changé : le fantôme ne reçoit aucun appui.
class RecapLeavingRows<T> extends StatefulWidget {
  final List<T> items;
  final String Function(T item) keyOf;
  final Widget Function(T item) builder;

  const RecapLeavingRows({
    super.key,
    required this.items,
    required this.keyOf,
    required this.builder,
  });

  @override
  State<RecapLeavingRows<T>> createState() => _RecapLeavingRowsState<T>();
}

class _RecapLeavingRowsState<T> extends State<RecapLeavingRows<T>> {
  late List<T> _shown = widget.items;
  Set<String> _leaving = const {};
  Timer? _timer;

  @override
  void didUpdateWidget(RecapLeavingRows<T> old) {
    super.didUpdateWidget(old);
    final now = {for (final item in widget.items) widget.keyOf(item)};
    final gone = {
      for (final item in _shown)
        if (!now.contains(widget.keyOf(item))) widget.keyOf(item),
    };
    _timer?.cancel();
    if (gone.isEmpty || etReduceMotion(context)) {
      _shown = widget.items;
      _leaving = const {};
      return;
    }
    final fresh = {for (final item in widget.items) widget.keyOf(item): item};
    final before = {for (final item in _shown) widget.keyOf(item)};
    _shown = [
      for (final item in _shown) fresh[widget.keyOf(item)] ?? item,
      for (final item in widget.items)
        if (!before.contains(widget.keyOf(item))) item,
    ];
    _leaving = gone;
    _timer = Timer(AppMotion.rowLeave, () {
      if (!mounted) return;
      setState(() {
        _shown = widget.items;
        _leaving = const {};
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final item in _shown)
        EteeloRowLeave(
          key: ValueKey(widget.keyOf(item)),
          leaving: _leaving.contains(widget.keyOf(item)),
          child: widget.builder(item),
        ),
    ],
  );
}
