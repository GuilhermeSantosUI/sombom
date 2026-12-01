import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sombom/prototype/app.dart';
import 'package:sombom/prototype/design.dart';
import 'package:sombom/prototype/demo_state.dart' show DemoReport;

Future<void> open(
  WidgetTester tester, {
  DemoScreen screen = DemoScreen.login,
  DemoState? state,
  double width = 402,
}) async {
  tester.view.physicalSize = Size(width, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    SomBomApp(key: UniqueKey(), initialScreen: screen, state: state),
  );
  await tester.pumpAndSettle();
}

Finder field(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is DemoField && w.label == label),
  matching: find.byType(TextField),
);
Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    final font = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter.ttf'));
    await font.load();
    final icons = FontLoader("packages/cupertino_icons/CupertinoIcons")
      ..addFont(
        rootBundle.load("packages/cupertino_icons/assets/CupertinoIcons.ttf"),
      );
    await icons.load();
    final material = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await material.load();
  });
  testWidgets(
    'all 13 Figma screens render with packaged assets at 402 and 360 pixels',
    (tester) async {
      for (final width in [402.0, 360.0]) {
        for (final screen in DemoScreen.values) {
          await open(tester, screen: screen, width: width);
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.name} at $width',
          );
        }
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
  testWidgets(
    'login, social navigation, likes, comments and returning from details',
    (tester) async {
      final state = DemoState();
      await open(tester, state: state);
      await tap(tester, 'Entrar');
      expect(find.text('SomBom Feed'), findsOneWidget);
      await tester.tap(find.byTooltip('Curtir relato seed-obras'));
      await tester.pumpAndSettle();
      expect(state.liked, isTrue);
      await tester.tap(find.byTooltip('Ver comentários seed-obras'));
      await tester.pumpAndSettle();
      expect(find.text('Detalhes do Relato'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'Comentário fictício de teste',
      );
      await tester.tap(find.byTooltip('Enviar comentário'));
      await tester.pumpAndSettle();
      expect(state.comments, ['Comentário fictício de teste']);
      await tester.tap(find.byTooltip('Voltar'));
      await tester.pumpAndSettle();
      expect(find.text('SomBom Feed'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
  testWidgets(
    'signup validates fields and confirmation, then enters synthetic session',
    (tester) async {
      final state = DemoState();
      await open(tester, screen: DemoScreen.register, state: state);
      await tap(tester, 'Cadastrar');
      expect(
        find.text('Informe um nome fictício para continuar.'),
        findsOneWidget,
      );
      await tester.enterText(field('Nome completo'), 'Pessoa Teste');
      await tester.enterText(field('E-mail'), 'pessoa@example.com');
      await tester.enterText(field('Senha'), 'teste1234');
      await tester.enterText(field('Confirmar senha'), 'diferente');
      await tap(tester, 'Cadastrar');
      expect(find.text('As senhas não coincidem.'), findsOneWidget);
      await tester.enterText(field('Confirmar senha'), 'teste1234');
      await tap(tester, 'Cadastrar');
      expect(find.text('SomBom Feed'), findsOneWidget);
      expect(state.name, 'Pessoa Teste');
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
  testWidgets('search filters and empty state, map period and marker work', (
    tester,
  ) async {
    await open(tester, screen: DemoScreen.search);
    await tester.enterText(find.byType(TextField), 'xxxxxxxx');
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma região encontrada'), findsOneWidget);
    await tap(tester, 'Ipanema');
    expect(find.text('42 dB'), findsOneWidget);
    await tester.tap(find.byTooltip('Ver região Ipanema'));
    await tester.pumpAndSettle();
    expect(find.text('Mapa de Ruído'), findsOneWidget);
    await tap(tester, '7 dias');
    expect(find.textContaining('relato(s)'), findsWidgets);
    await tester.tap(find.byTooltip('Explorar região selecionada'));
    await tester.pumpAndSettle();
    expect(find.text('Medir aqui'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'measurement pause/resume, linked report and details use the same data',
    (tester) async {
      final state = DemoState();
      await open(tester, screen: DemoScreen.meter, state: state);
      await tap(tester, 'Medir Ruído');
      await tester.pump(const Duration(seconds: 2));
      expect(state.measuring, isTrue);
      await tap(tester, 'Pausar medição');
      final count = state.samples.length;
      await tester.pump(const Duration(seconds: 2));
      expect(state.samples.length, count);
      await tap(tester, 'Continuar medição');
      await tap(tester, 'Finalizar e ver resultado');
      expect(state.measurements, hasLength(1));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tap(tester, 'Usar resultado em um relato');
      await tester.enterText(
        find.byType(TextField),
        'Ruído fictício vinculado',
      );
      await tap(tester, 'Enviar Relato Anônimo');
      final report = state.reports.single;
      expect(report.level, state.latestMeasurement!.average.round());
      expect(report.measurementId, state.latestMeasurement!.id);
      await tap(tester, 'Ver relato');
      expect(find.text('Detalhes do Relato'), findsOneWidget);
      expect(find.text('Ruído fictício vinculado'), findsOneWidget);
      expect(find.text('${report.level} dB'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
  testWidgets(
    'profile edits, appearance, privacy and sign out are interactive',
    (tester) async {
      final state = DemoState();
      await open(tester, screen: DemoScreen.profile, state: state);
      await tester.tap(find.byTooltip('Opções do perfil'));
      await tester.pumpAndSettle();
      await tap(tester, 'Editar perfil');
      await tester.enterText(field('Nome completo'), 'Outro Nome');
      await tap(tester, 'Salvar');
      expect(find.text('Outro Nome'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Opções do perfil'));
      await tester.pumpAndSettle();
      await tap(tester, 'Ajustes');
      await tap(tester, 'Claro');
      expect(state.theme, 1);
      await tap(tester, 'Escuro');
      expect(state.theme, 2);
      await tester.tap(find.byType(CupertinoSwitch));
      await tester.pumpAndSettle();
      expect(state.anonymous, isFalse);
      await tap(tester, 'Sair da Conta');
      expect(find.text('Entrar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
  testWidgets(
    'short phone layouts, paused app and navigation preserve measurement',
    (tester) async {
      final state = DemoState();
      await open(tester, screen: DemoScreen.meter, state: state, width: 360);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pumpAndSettle();
      await tap(tester, 'Medir Ruído');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pumpAndSettle();
      expect(state.measuring, isFalse);
      expect(state.paused, isTrue);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tap(tester, 'Mapa');
      expect(state.measurements, hasLength(1));
      await tester.tap(find.byTooltip('Ampliar mapa'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Reduzir mapa'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Exibir apenas pontos'));
      await tester.pumpAndSettle();
      await tap(tester, 'Agora');
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
  testWidgets('own report deletion and undo keep repository coherent', (
    tester,
  ) async {
    final state = DemoState();
    final own = state.addReport(
      DemoReport(
        type: 'Música',
        intensity: 'Intensa',
        when: state.clock(),
        note: 'Meu relato de teste',
        level: 82,
      ),
    );
    await open(tester, screen: DemoScreen.profile, state: state);
    await tester.tap(find.byTooltip('Abrir meu relato ${own.id}'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Excluir meu relato'));
    await tester.pumpAndSettle();
    await tap(tester, 'Cancelar');
    expect(state.report(own.id), isNotNull);
    await tester.tap(find.byTooltip('Excluir meu relato'));
    await tester.pumpAndSettle();
    await tap(tester, 'Excluir');
    expect(state.report(own.id), isNull);
    await tap(tester, 'Desfazer');
    expect(state.report(own.id), isNotNull);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  testWidgets('cancelled profile edit never changes the saved avatar', (
    tester,
  ) async {
    final state = DemoState();
    await open(tester, screen: DemoScreen.profile, state: state);
    await tester.tap(find.byTooltip('Opções do perfil'));
    await tester.pumpAndSettle();
    await tap(tester, 'Editar perfil');
    await tester.tap(find.byTooltip('Alterar avatar de demonstração'));
    await tester.pumpAndSettle();
    expect(state.avatar, 0);
    await tap(tester, 'Cancelar');
    await tap(tester, 'Descartar');
    expect(state.avatar, 0);
    expect(find.text('Rodrigo Mello'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  if (const bool.fromEnvironment('CAPTURE_DEMO')) {
    testWidgets('export visual review screenshots', (tester) async {
      final output = Directory(
        const String.fromEnvironment(
          'CAPTURE_DIR',
          defaultValue: '/tmp/sombom-figma-review',
        ),
      );
      await tester.runAsync(() => output.create(recursive: true));
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      final boundary = GlobalKey();
      for (final screen in DemoScreen.values) {
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: SomBomApp(
              key: ValueKey(screen),
              initialScreen: screen,
              state: DemoState(clock: () => DateTime(2026, 11, 13, 18)),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await render.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('${output.path}/${screen.name}.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
        expect(tester.takeException(), isNull, reason: screen.name);
      }
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
