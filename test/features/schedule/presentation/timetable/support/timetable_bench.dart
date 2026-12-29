import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/timetable_editor.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/copy_source.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_board.dart';

import '../../../../../helpers/capture_bench.dart';
import 'timetable_samples.dart';

class MockTimetableCubit extends MockCubit<ClassTimetableState>
    implements ClassTimetableCubit {}

/// Les heures, en chasse fixe : sans elle, l'image les montre en carrés.
Future<void> loadMonospace() async {
  if (captureFolder.isEmpty) return;
  final loader = FontLoader('monospace');
  for (final weight in ['Regular', 'Bold']) {
    final file = File('assets/fonts/roboto_mono/RobotoMono-$weight.ttf');
    loader.addFont(file.readAsBytes().then(ByteData.sublistView));
  }
  await loader.load();
}

/// Un cubit figé sur [state], ses gestes réussis.
MockTimetableCubit timetableCubit(
  ClassTimetableState state, {
  List<CopySource> sources = const [],
}) {
  registerFallbackValue(<CellChange>[]);
  registerFallbackValue(sampleThisWeek);
  final cubit = MockTimetableCubit();
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.thisWeek).thenReturn(sampleThisWeek);
  when(
    () => cubit.shownWeek,
  ).thenReturn(state.week ?? state.resumption ?? sampleThisWeek);
  when(() => cubit.copySources()).thenAnswer((_) async => sources);
  for (final gesture in [cubit.startDraft, cubit.publish, cubit.undo]) {
    when(gesture).thenAnswer((_) async => const Right(unit));
  }
  when(cubit.abandonDraft).thenAnswer((_) async => const Right(unit));
  when(() => cubit.setCells(any())).thenAnswer((_) async => const Right(unit));
  when(() => cubit.selectClass(any())).thenAnswer((_) async {});
  when(cubit.followDay).thenAnswer((_) async {});
  when(() => cubit.setWeek(any())).thenAnswer((_) async {});
  when(() => cubit.shiftWeek(any())).thenAnswer((_) async {});
  return cubit;
}

/// L'écran entier dans sa page défilante.
Widget timetableScreen(
  ClassTimetableCubit cubit, {
  bool online = true,
  DateTime? now,
}) => Scaffold(
  body: AppPageBackground(
    width: PageContentWidth.wide,
    child: TimetableBoard(
      state: cubit.state,
      cubit: cubit,
      online: online,
      clock: () => now ?? sampleNow,
    ),
  ),
);
