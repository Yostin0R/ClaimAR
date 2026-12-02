import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/features/cases_list/cases_list_screen.dart';
import 'package:claimar/shared/data/mock_repository.dart';

void main() {
  testWidgets('Captura reconstrucciones al seleccionar un caso', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await MockRepository.instance.login(
      'inspector@claimar.app',
      MockRepository.demoPassword,
    );

    final builds = <String>[];
    final originalDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message != null) builds.add(message);
    };
    addTearDown(() => debugPrint = originalDebugPrint);

    await tester.pumpWidget(const MaterialApp(home: CasesListScreen()));
    builds.clear();
    await tester.tap(find.text('LBC-1234'));
    await tester.pumpAndSettle();

    await File('/tmp/cases-list-rebuild-evidence.txt')
        .writeAsString(builds.join('\n'));
    expect(builds, contains('BUILD CasesListScreen'));
    expect(builds, contains('BUILD CasesList'));
    expect(builds, contains('BUILD CaseDetailPanel c1234'));
  });
}
