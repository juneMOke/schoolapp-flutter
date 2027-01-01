import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_facts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_layout.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_action_bars.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_actions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/card/dossier_student_card.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/dossier_sections.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/dossier_sticky_side.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/history/dossier_history.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/todo/dossier_todo_box.dart';

/// La zone qui défile (§4.1) : bandeaux, carte (A), « À compléter » (B),
/// sections (C), historique (D) ; dès 976, B · actions · D passent dans la
/// colonne de 320 dp, collée en haut. Plafond 1 200 dp, centré.
///
/// M1 : les blocs montent de 18 et passent de 0,99 à 1, en cascade.
class DossierBody extends StatefulWidget {
  final DossierFacts facts;
  final DossierLayout layout;
  final DossierActions actions;
  final ScrollController controller;
  final Map<DossierSection, GlobalKey> sectionKeys;

  /// Les bandeaux B1 à B4, au-dessus de la carte.
  final List<Widget> banners;
  final DossierFormBuilder? formFor;

  const DossierBody({
    super.key,
    required this.facts,
    required this.layout,
    required this.actions,
    required this.controller,
    required this.sectionKeys,
    this.banners = const [],
    this.formFor,
  });

  @override
  State<DossierBody> createState() => _DossierBodyState();
}

class _DossierBodyState extends State<DossierBody> {
  final _rowKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final facts = widget.facts;
    final layout = widget.layout;
    final view = facts.view;
    final todo = view.isSuspended || view.isComplete
        ? null
        : DossierTodoBox(gaps: view.gaps, onGap: widget.actions.onGap);
    final sections = dossierSectionCards(
      context,
      facts: facts,
      actions: widget.actions,
      keys: widget.sectionKeys,
      formFor: widget.formFor,
    );
    final history = DossierHistory(entries: view.history);
    final card = DossierStudentCard(
      facts: facts,
      phone: layout.phone,
      low: layout.low,
    );
    final head = _rise([
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [...widget.banners, card],
      ),
    ], from: 0);
    final blocks = <Widget>[
      ...head,
      if (layout.side)
        Row(
          key: _rowKey,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _column(_rise(sections, from: head.length))),
            const SizedBox(width: PdDim.blockGap),
            SizedBox(
              width: PdDim.sideWidth,
              child: DossierStickySide(
                controller: widget.controller,
                rowKey: _rowKey,
                child: _column(
                  _rise([
                    ?todo,
                    if (DossierActionsPanel.offersAny(widget.actions))
                      DossierActionsPanel(actions: widget.actions),
                    history,
                  ], from: head.length),
                ),
              ),
            ),
          ],
        )
      else
        ..._rise([?todo, ...sections, history], from: head.length),
    ];
    final pad = layout.phone ? AppSpacing.md : AppSpacing.xl;
    return SingleChildScrollView(
      controller: widget.controller,
      padding: EdgeInsets.fromLTRB(pad, AppSpacing.lg, pad, AppSpacing.xl),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: PdDim.maxWidth),
          child: _column(blocks),
        ),
      ),
    );
  }

  Widget _column(List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(height: PdDim.blockGap),
        children[i],
      ],
    ],
  );

  /// M1 : chaque bloc monte de 18 et passe de 0,99 à 1, décalé du
  /// précédent.
  List<Widget> _rise(List<Widget> children, {required int from}) => [
    for (var i = 0; i < children.length; i++)
      EtRiseIn(
        delay: AppMotion.panelStep * (from + i),
        duration: AppMotion.emphasis,
        curve: AppMotion.glide,
        offset: const Offset(0, PdDim.openRise),
        fromScale: PdDim.openFromScale,
        child: children[i],
      ),
  ];
}
