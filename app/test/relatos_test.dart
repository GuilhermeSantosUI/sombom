import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sombom/prototype/app.dart';

void main() {
  testWidgets('relato continua integrado ao adicionar modulos', (tester) async {
    tester.view.physicalSize = const Size(402, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = DemoState();
    await tester.pumpWidget(
      SomBomApp(state: state, initialScreen: DemoScreen.report),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Registro da equipe');
    final send = find.text('Enviar Relato Anônimo');
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(state.reports, hasLength(1));
    await tester.tap(find.text('Ver relato'));
    await tester.pumpAndSettle();
    expect(find.text('Registro da equipe'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('rascunho permanece ao visitar o medidor', (tester) async {
    await tester.pumpWidget(
      SomBomApp(state: DemoState(), initialScreen: DemoScreen.report),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Rascunho preservado');
    await tester.tap(find.text('Medidor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Relato'));
    await tester.pumpAndSettle();
    expect(find.text('Rascunho preservado'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
