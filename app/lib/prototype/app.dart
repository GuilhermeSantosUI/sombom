// Campos e rotas reservados para as próximas entregas da equipe.
// ignore_for_file: unused_field, unused_element, prefer_final_fields
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'demo_state.dart';
import 'design.dart';
import 'noise_visuals.dart';
export 'demo_state.dart' show DemoScreen, DemoState;
part 'shared/presentation.dart';
part 'modules/relatos/screens.dart';
part 'modules/medidor/screens.dart';

class SomBomApp extends StatefulWidget {
  const SomBomApp({super.key, this.initialScreen, this.state});
  final DemoScreen? initialScreen;
  final DemoState? state;
  @override
  State<SomBomApp> createState() => _SomBomAppState();
}

class _SomBomAppState extends State<SomBomApp> with WidgetsBindingObserver {
  late final DemoState data = widget.state ?? DemoState();
  late final List<DemoScreen> _history;
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late BuildContext _ui;
  Timer? _timer;
  bool _ready = false;
  int _feedFilter = 0;
  bool _mapHeat = true;
  String? _mapRegionId, _mapFocusId;
  String _reportRegionId = 'copacabana', _selectedReportId = 'seed-obras';
  DemoMeasurement? _reportMeasurement;
  int _editAvatar = 0;
  final loginEmail = TextEditingController(),
      loginPassword = TextEditingController();
  final signName = TextEditingController(),
      signEmail = TextEditingController(),
      signPassword = TextEditingController(),
      signConfirm = TextEditingController();
  final search = TextEditingController(),
      comment = TextEditingController(),
      note = TextEditingController();
  late final editName = TextEditingController(text: data.name),
      editBio = TextEditingController(text: 'Monitorando ruído no bairro.'),
      editEmail = TextEditingController(text: data.email);
  final editPassword = TextEditingController();
  bool _terms = true;
  String? _formError;
  int _searchLevel = 0,
      _mapPeriod = 1,
      _mapType = 0,
      _reportType = 0,
      _intensity = 0;
  late DateTime _reportTime = data.clock();
  DemoScreen get screen => _history.last;
  bool get acoustic => [
    DemoScreen.meter,
    DemoScreen.map,
    DemoScreen.report,
    DemoScreen.protection,
  ].contains(screen);
  bool get social => [
    DemoScreen.feed,
    DemoScreen.search,
    DemoScreen.notifications,
    DemoScreen.profile,
  ].contains(screen);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final requested = Uri.base.queryParameters['screen'];
    if (widget.state == null) {
      unawaited(
        data.restore().then((_) {
          if (mounted) _update(() => _ready = true);
        }),
      );
    } else {
      _ready = true;
    }
    _history = [
      widget.initialScreen ??
          DemoScreen.values.where((s) => s.name == requested).firstOrNull ??
          DemoScreen.report,
    ];
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    for (final c in [
      loginEmail,
      loginPassword,
      signName,
      signEmail,
      signPassword,
      signConfirm,
      search,
      comment,
      note,
      editName,
      editBio,
      editEmail,
      editPassword,
    ]) {
      c.dispose();
    }
    if (widget.state == null) {
      data.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && data.measuring) {
      _timer?.cancel();
      _timer = null;
      data.pauseMeasurement();
    }
  }

  void _stopDemo() {
    _timer?.cancel();
    _timer = null;
    if (data.measuring || data.paused) {
      data.finishMeasurement();
    }
  }

  void _update(VoidCallback change) => setState(change);
  void _go(DemoScreen next) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (next == screen) {
      return;
    }
    if (screen == DemoScreen.meter) {
      _stopDemo();
    }
    setState(() {
      _formError = null;
      _history.add(next);
    });
  }

  void _back({bool discard = false}) {
    if (!discard &&
        screen == DemoScreen.editProfile &&
        (editName.text != data.name ||
            editBio.text != data.bio ||
            editEmail.text != data.email ||
            _editAvatar != data.avatar ||
            editPassword.text.isNotEmpty)) {
      unawaited(
        showDialog<bool>(
          context: _ui,
          builder: (context) => AlertDialog(
            title: const Text('Descartar alterações?'),
            content: const Text(
              'As alterações deste perfil ainda não foram salvas.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Continuar editando'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Descartar'),
              ),
            ],
          ),
        ).then((value) {
          if (value == true && mounted) {
            editPassword.clear();
            _back(discard: true);
          }
        }),
      );
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    _stopDemo();
    setState(() {
      _formError = null;
      if (_history.length > 1) {
        _history.removeLast();
      } else {
        _history[0] = DemoScreen.feed;
      }
    });
  }

  void _select(DemoScreen next) {
    if (next == screen) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _stopDemo();
    setState(() {
      _formError = null;
      _history[_history.length - 1] = next;
    });
  }

  void _enter() {
    loginPassword.clear();
    signPassword.clear();
    signConfirm.clear();
    setState(() {
      _formError = null;
      _history
        ..clear()
        ..add(DemoScreen.feed);
    });
  }

  void _toast(String text) {
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 106),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _message(String title, String text) => showDialog<void>(
    context: _ui,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Entendi'),
        ),
      ],
    ),
  );
  Text _text(
    String value, {
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    TextAlign? align,
  }) => Text(
    value,
    style: Design.text(size, weight: weight, color: color, height: height),
    textAlign: align,
  );
  Widget _gap(double size) => SizedBox(height: size);
  Widget _scroll(List<Widget> children, {double padding = 16}) =>
      SingleChildScrollView(
        key: PageStorageKey(
          "$screen-${screen == DemoScreen.detail ? _selectedReportId : ''}",
        ),
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [...children, if (social) const SizedBox(height: 80)],
        ),
      );
  Widget _heading(String title, {String? trailing, VoidCallback? onTrailing}) =>
      Row(
        children: [
          TapTarget(
            label: 'Voltar',
            onTap: _back,
            child: const Padding(
              padding: EdgeInsets.only(right: 12),
              child: FigmaAsset('94ebb.svg', size: 24),
            ),
          ),
          Expanded(
            child: _text(
              title,
              size: screen == DemoScreen.register ? 20 : 18,
              weight: FontWeight.w700,
            ),
          ),
          if (trailing != null)
            TapTarget(
              label: trailing,
              onTap: onTrailing,
              child: _text(trailing, color: Design.muted),
            ),
        ],
      );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: data,
    builder: (context, _) => MaterialApp(
      title: 'SomBom',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
      theme: ThemeData(
        brightness: Brightness.light,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(seedColor: Design.purple),
        scaffoldBackgroundColor: const Color(0xfffaf8fc),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Inter',
        colorScheme: const ColorScheme.dark(
          primary: Design.purple,
          secondary: Design.magenta,
          surface: Design.surface,
        ),
        scaffoldBackgroundColor: Design.background,
        useMaterial3: true,
      ),
      themeMode: data.theme == 0
          ? ThemeMode.system
          : data.theme == 1
          ? ThemeMode.light
          : ThemeMode.dark,
      home: Builder(
        builder: (context) {
          _ui = context;
          final dark = Theme.of(context).brightness == Brightness.dark;
          final overlay = dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: overlay.copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: Colors.transparent,
              systemNavigationBarContrastEnforced: false,
            ),
            child: PopScope(
              canPop: _history.length <= 1 && !acoustic,
              onPopInvokedWithResult: (didPop, result) {
                if (!didPop) {
                  _back();
                }
              },
              child: Scaffold(
                backgroundColor: dark
                    ? (acoustic ? Design.acousticBackground : Design.background)
                    : null,
                body: SafeArea(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Column(
                          children: [
                            if (acoustic) _acousticHeader(),
                            Expanded(
                              child: _ready
                                  ? _body()
                                  : const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                            ),
                            if (social || acoustic) _navigation(),
                            if (screen == DemoScreen.login)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: TapTarget(
                                  label: 'Esqueci minha senha',
                                  onTap: _forgotPassword,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: _text(
                                      'Esqueci minha senha',
                                      size: 13,
                                      color: Design.muted,
                                    ),
                                  ),
                                ),
                              ),
                            if (screen == DemoScreen.detail) _commentBar(),
                          ],
                        ),
                      ),
                      if (social && screen != DemoScreen.notifications)
                        Positioned(right: 16, bottom: 76, child: _measureFab()),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
  void _openReport(DemoReport report) {
    _selectedReportId = report.id;
    comment.clear();
    _go(DemoScreen.detail);
  }

  void _openMap(String regionId) {
    _mapRegionId = regionId;
    _mapFocusId = regionId;
    _mapPeriod = 4;
    _mapType = 0;
    _go(DemoScreen.map);
  }

  void _prepareReport({String? regionId, DemoMeasurement? measurement}) {
    _reportRegionId =
        regionId ?? measurement?.regionId ?? data.measurementRegionId;
    _reportMeasurement = measurement;
    _reportTime = measurement?.when ?? data.clock();
    if (measurement != null) {
      _reportType = measurement.scenario == 'Obra'
          ? 1
          : measurement.scenario == 'Trânsito'
          ? 0
          : 2;
      _intensity = measurement.average < 50
          ? 0
          : measurement.average <= 70
          ? 1
          : 2;
    }
    if (screen != DemoScreen.report) {
      _go(DemoScreen.report);
    } else {
      _update(() {});
    }
  }

  Widget _body() => switch (screen) {
    DemoScreen.login => _login(),
    DemoScreen.register => _register(),
    DemoScreen.feed => _records(),
    DemoScreen.search => _search(),
    DemoScreen.detail => _recordDetail(),
    DemoScreen.notifications => _notifications(),
    DemoScreen.profile => _profile(),
    DemoScreen.editProfile => _editProfile(),
    DemoScreen.settings => _settings(),
    DemoScreen.meter => _meter(),
    DemoScreen.map => _map(),
    DemoScreen.report => _report(),
    DemoScreen.protection => _protection(),
  };
  Widget _navigation() {
    final targets = acoustic
        ? [
            DemoScreen.meter,
            DemoScreen.map,
            DemoScreen.report,
            DemoScreen.protection,
          ]
        : [
            DemoScreen.feed,
            DemoScreen.search,
            DemoScreen.notifications,
            DemoScreen.profile,
          ];
    final labels = acoustic
        ? ['Medidor', 'Mapa', 'Relato', 'Proteção']
        : ['Feed', 'Buscar', 'Notificações', 'Perfil'];
    final icons = acoustic
        ? ['7d8ec.svg', '26a96.svg', 'ca785.svg', '68a74.svg']
        : ['c1d69.svg', '4b730.svg', 'e783c.svg', 'ef89d.svg'];
    final active = acoustic
        ? ['f0474.svg', '76112.svg', '87dfe.svg', 'da37e.svg']
        : ['04ebd.svg', '515c0.svg', '2145c.svg', 'e4762.svg'];
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: Theme.of(_ui).brightness == Brightness.dark
            ? Design.acousticSurface
            : const Color(0xfff0edf4),
        border: const Border(top: BorderSide(color: Design.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(4, (i) {
          final selected = screen == targets[i];
          return SizedBox(
            width: 72,
            child: TapTarget(
              label: labels[i],
              selected: selected,
              onTap: () => _select(targets[i]),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FigmaAsset(selected ? active[i] : icons[i], size: 22),
                  const SizedBox(height: 4),
                  _text(
                    labels[i],
                    size: 10,
                    weight: FontWeight.w600,
                    color: selected ? Design.magenta : Design.acousticMuted,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _measureFab() => TapTarget(
    label: 'Medir',
    onTap: () {
      data.measurementRegionId = _mapRegionId ?? data.measurementRegionId;
      _go(DemoScreen.meter);
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Design.purple,
        borderRadius: BorderRadius.circular(100),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 6,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FigmaAsset('21d6c.svg', size: 18),
          const SizedBox(width: 8),
          _text(
            'Medir',
            size: 15,
            weight: FontWeight.w700,
            color: Colors.white,
          ),
        ],
      ),
    ),
  );
  Widget _records() => _scroll([
    if (data.storageError) ...[
      _text(
        'Não foi possível acessar o armazenamento. Os registros desta sessão continuam disponíveis.',
        color: Design.red,
      ),
      _gap(16),
    ],
    if (data.reports.isEmpty) ...[
      _text('Nenhum relato salvo', size: 20, weight: FontWeight.w700),
      _gap(8),
      _text('Registre um incômodo fictício para testar o fluxo.'),
      _gap(16),
      DemoButton(
        'Criar relato',
        onPressed: () => _update(
          () => _history
            ..clear()
            ..add(DemoScreen.report),
        ),
      ),
    ],
    ...data.reports.map(
      (report) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TapTarget(
          label: 'Abrir relato ${report.id}',
          onTap: () {
            _selectedReportId = report.id;
            _go(DemoScreen.detail);
          },
          child: DemoCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _text(report.displayTitle, weight: FontWeight.w700),
                      _gap(6),
                      _text(
                        '${report.intensity} · ${DemoState.region(report.regionId).name}',
                        size: 12,
                        color: Design.muted,
                      ),
                    ],
                  ),
                ),
                DbBadge('${report.level} dB', color: noiseColor(report.level)),
              ],
            ),
          ),
        ),
      ),
    ),
  ]);
  Widget _recordDetail() {
    final report = data.report(_selectedReportId);
    if (report == null) {
      return _scroll([
        _text('Este relato não está mais disponível.'),
        TextButton(onPressed: _back, child: const Text('Voltar')),
      ]);
    }
    return _scroll([
      DemoCard(
        child: Row(
          children: [
            Expanded(
              child: _text(
                '${report.level} dB',
                size: 36,
                weight: FontWeight.w800,
                color: noiseColor(report.level),
              ),
            ),
            DbBadge(
              DemoState.classification(report.level),
              color: noiseColor(report.level),
            ),
          ],
        ),
      ),
      _gap(16),
      _text(report.displayTitle, size: 20, weight: FontWeight.w700),
      _gap(10),
      _text(
        '${report.when.day}/${report.when.month}/${report.when.year} · ${report.when.hour.toString().padLeft(2, '0')}:${report.when.minute.toString().padLeft(2, '0')}',
      ),
      _gap(8),
      _text(
        report.anonymous ? 'Relato anônimo' : report.author,
        size: 12,
        color: Design.muted,
      ),
      _gap(16),
      _text(report.note.isEmpty ? 'Sem observação adicional.' : report.note),
      _gap(24),
      DemoButton(
        'Excluir relato',
        destructive: true,
        onPressed: () => _deleteRecord(report),
      ),
    ]);
  }

  Future<void> _deleteRecord(DemoReport report) async {
    final confirmed = await showDialog<bool>(
      context: _ui,
      builder: (context) => AlertDialog(
        title: const Text('Excluir este relato?'),
        content: const Text(
          'Você poderá desfazer a exclusão pela mensagem de confirmação.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    data.deleteReport(report.id);
    _update(
      () => _history
        ..clear()
        ..add(DemoScreen.feed),
    );
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Relato excluído.'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => data.restoreReport(report),
          ),
        ),
      );
  }
}

extension _PendingModules on _SomBomAppState {
  Widget _map() => _pending('Mapa — entrega do Felipe');
  Widget _login() => _pending('Conta — entrega da Emily');
  Widget _register() => _pending('Conta — entrega da Emily');
  Widget _profile() => _pending('Conta — entrega da Emily');
  Widget _editProfile() => _pending('Conta — entrega da Emily');
  Widget _settings() => _pending('Conta — entrega da Emily');
  Future<void> _forgotPassword() =>
      _message('Conta', 'Disponível após a entrega da Emily.');
  Widget _search() => _pending('Comunidade — entrega da Kailaine');
  Widget _notifications() => _pending('Comunidade — entrega da Kailaine');
  Widget _protection() => _pending('Comunidade — entrega da Kailaine');
  Widget _commentBar() => const SizedBox.shrink();
  Widget _pending(String title) => _scroll([
    _text(title, size: 20),
    _gap(16),
    DemoButton('Registrar relato', onPressed: () => _go(DemoScreen.report)),
    _gap(12),
    DemoButton('Meus registros', onPressed: () => _go(DemoScreen.feed)),
  ]);
}
