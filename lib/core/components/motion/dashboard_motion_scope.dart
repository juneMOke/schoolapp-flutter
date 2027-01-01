import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Le tempo d'un tableau de bord : combien de temps défilent ses chiffres,
/// se remplissent ses jauges et ses barres, se tracent son anneau et sa
/// courbe, montent ses panneaux. Les briques partagées (ResultsCount,
/// ResultsGauge, MirrorBar, ResultsRing, ChartEntrance, EteeloScrollReveal)
/// le lisent ; sans [DashboardMotionScope], elles gardent leur tempo
/// d'avant ([DashboardMotion.standard]).
@immutable
class DashboardMotion {
  final Duration count;
  final Duration gauge;
  final Duration bars;
  final Duration ring;
  final Duration chart;

  /// L'entrée d'un panneau : durée, montée, courbe ; le premier part après
  /// [panelLead], les suivants [AppMotion.stagger] plus tard chacun.
  final Duration panel;
  final double panelRise;
  final Curve panelCurve;
  final Duration panelLead;

  /// Faux : chiffres, jauges, barres, anneau et courbe sont posés à leur
  /// valeur d'emblée (un retour sur la page dans la même session, Q12).
  final bool figuresMove;

  const DashboardMotion({
    required this.count,
    required this.gauge,
    required this.bars,
    required this.ring,
    required this.chart,
    required this.panel,
    required this.panelRise,
    required this.panelCurve,
    required this.panelLead,
    this.figuresMove = true,
  });

  /// Le tempo d'avant, celui de toutes les pages sans scope.
  static const standard = DashboardMotion(
    count: AppMotion.entranceSlow,
    gauge: AppMotion.entranceSlow,
    bars: AppMotion.entranceSlow,
    ring: AppMotion.entranceSlow,
    chart: AppMotion.entrance,
    panel: AppMotion.entrance,
    panelRise: EteeloEntrance.defaultOffsetY,
    panelCurve: AppMotion.outCurve,
    panelLead: Duration.zero,
  );

  /// Le tempo des tableaux de bord v2.1 (spec Inscriptions ▸ Tableau de
  /// bord §6.2, M1) : l'ensemble se pose en ≈ 2 s.
  static const v21 = DashboardMotion(
    count: AppMotion.dashFigure,
    gauge: AppMotion.dashFigure,
    bars: AppMotion.dashBars,
    ring: AppMotion.dashTrace,
    chart: AppMotion.dashTrace,
    panel: AppMotion.listCascade,
    panelRise: AppDimensions.listCascadeRise,
    panelCurve: AppMotion.glide,
    panelLead: AppMotion.dashPanelLead,
  );

  DashboardMotion copyWith({bool? figuresMove, Duration? panelLead}) =>
      DashboardMotion(
        count: count,
        gauge: gauge,
        bars: bars,
        ring: ring,
        chart: chart,
        panel: panel,
        panelRise: panelRise,
        panelCurve: panelCurve,
        panelLead: panelLead ?? this.panelLead,
        figuresMove: figuresMove ?? this.figuresMove,
      );

  static DashboardMotion of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<DashboardMotionScope>()
          ?.motion ??
      standard;
}

class DashboardMotionScope extends InheritedWidget {
  final DashboardMotion motion;

  const DashboardMotionScope({
    super.key,
    required this.motion,
    required super.child,
  });

  @override
  bool updateShouldNotify(DashboardMotionScope old) => old.motion != motion;
}
